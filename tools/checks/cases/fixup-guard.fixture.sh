#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what fixup-guard.cases reads: the JSON gh api sends for a create
# of folded on master and of clean on master, and under sub/, read only after a cd into it, the one of
# folded; beside them a gh on stub/ that answers GitHub's compare of folded with master with a fixup!
# among its subjects and the compare of clean with plain subjects, in luainkernel/lunatik or the
# checkout's repository alone, and one on keyed/ that answers as it only with the token in key. sized/ is a
# checkout of example/sized, whose harness.conf limits a pull request to 2 lines of code, on a branch over of 3,
# with within of 2 beside it and above of 2 on over, and unkeyed/ and unlimited/ clones of it whose harness.conf
# has no code key and no pr_limit key; noted.sh, which a case names as its BASH_ENV, ends the guard with 3 where
# it prints no note that no limit was read; the gh on stub/ answers for its branches as pushed, unpushed aside,
# for a fork's branch within whose head is over's, and for the harness.conf of example/sized and of
# example/plain, which has none.
#
# Usage: bash tools/checks/cases/fixup-guard.fixture.sh <dir>

cd "$1" || exit 1
mkdir -p stub sub
jq -n '{head: "folded", base: "master", body: "A fifo."}' > folded.json
jq -n '{head: "clean", base: "master", body: "A fifo."}' > clean.json
cp folded.json sub/f.json
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.com GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.com
git init -q -b master sized
(
	cd sized || exit 1
	git remote add origin https://github.com/example/sized.git
	mkdir .agents
	printf '%s\n' pr_limit=2 'code=^src/' > .agents/harness.conf
	git add -A && git commit -q -m base
	# <branch> on <base>, of <n> lines
	opened() {
		git checkout -q -b "$1" "$2"
		mkdir -p src
		seq "$3" > "src/$1"
		git add -A && git commit -q -m "$1"
	}
	opened within master 2; opened unpushed master 1; opened over master 3; opened above over 2
	git checkout -q over
)
sha() {
	git -C sized rev-parse "$1"
}
git clone -q sized unkeyed
git -C unkeyed remote set-url origin https://github.com/example/sized.git
sed -i /^code=/d unkeyed/.agents/harness.conf
git clone -q sized unlimited
git -C unlimited remote set-url origin https://github.com/example/sized.git
sed -i /^pr_limit=/d unlimited/.agents/harness.conf
cat > noted.sh <<'NOTED'
unset BASH_ENV
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'ended=$?; exec >&3; grep -q "additionalContext.*no limit of lines was read" "$printed" || ended=3; rm -f "$printed"; exit $ended' EXIT
NOTED
for name in master within over above; do sha "$name" > "stub/$name"; done
cat > stub/gh <<'STUB'
#!/bin/sh
case "$*" in
	*/luainkernel/lunatik/compare/master...folded\ *|*/{owner}/{repo}/compare/master...folded\ *) printf '%s\n' 'fifo: add a fifo' 'fixup! fifo: add a fifo' ;;
	*/luainkernel/lunatik/compare/master...clean\ *|*/{owner}/{repo}/compare/master...clean\ *) printf '%s\n' 'fifo: add a fifo' 'fifo: drain it' ;;
	*repos/example/sized/branches/*) name=${2##*/}; cat "${0%/*}/$name" 2> /dev/null ;;
	*repos/example/sized/compare/*.sha*) name=${2#*/compare/} name=${name%...*}
		case $name in
		someone:within) name=over ;;
		*:*) exit 1 ;;
		esac
		cat "${0%/*}/$name" 2> /dev/null ;;
	*repos/example/sized/contents/.agents/harness.conf*) printf '%s\n' pr_limit=2 'code=^src/' ;;
	*repos/example/plain/contents/*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	*) exit 1 ;;
esac
STUB
chmod +x stub/gh

printf cases > key
mkdir -p keyed
cat > keyed/gh <<STUB
#!/bin/sh
[ "\$GH_TOKEN" = cases ] && exec "$PWD/stub/gh" "\$@"
exit 1
STUB
chmod +x keyed/gh

