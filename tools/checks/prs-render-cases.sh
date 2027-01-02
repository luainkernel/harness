#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs tools/prs-render.sh over a checkout this writes, of the repository example/one with example/two in its
# repos key, and a gh that answers from a GitHub this writes: pull requests in each state the list sorts them
# by. It takes a first list, one it refuses because the note of a pull request to read now says not to read
# it, one after a pull request merged, one in English, one it refuses because a line of prs-items.txt is no
# item's, one where GitHub refuses the search and one where it does not answer. It compares what each run
# prints, the prs.txt and prs.state it leaves and what pr-status.sh --ready keeps with cases/prs-render.txt,
# since no verdict of cases.sh reads a file's text. Prints the diff and exits 1 when they differ.
#
# Usage: bash tools/checks/prs-render-cases.sh

dir=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d) || exit 1
trap 'rm -rf "$scratch"' EXIT
export TZ=UTC GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
# shellcheck disable=SC2046 # a hook exports GIT_DIR, which the scratch checkout must not read
unset HARNESS_LANG LUNATIK_REPO GH_TOKEN $(git rev-parse --local-env-vars)

# the checkout the render runs from, a copy of the scripts it is made of
top=$scratch/one
mkdir -p "$top/tools/checks" "$top/.agents" "$scratch/session" "$scratch/bin" "$scratch/gh"
cp "$dir/project.sh" "$top/tools/checks/"
cp "$dir/../prs-render.sh" "$dir/../pr-status.sh" "$top/tools/"
printf '%s\n' 'repos=example/two owner' projects=absent > "$top/.agents/harness.conf"
git -C "$top" init -q && git -C "$top" remote add origin https://github.com/example/one.git || exit 1

# the file that holds the token of gh, which each script takes as its last argument
echo cases > "$scratch/cred"

# gh api <endpoint>, answered from the file of that name, through the filter -q gives, only where GH_TOKEN is what cred holds
cat > "$scratch/bin/gh" << 'GH'
#!/bin/bash
[ "$GH_TOKEN" = cases ] || exit 1
shift
filter=. endpoint=
while [ $# -gt 0 ]; do
	case $1 in
	-q|--jq) filter=$2; shift ;;
	-X|-f) [ "$1" = -X ] || query=$2; shift ;;
	--paginate) ;;
	*) endpoint=$1 ;;
	esac
	shift
done
if [ "$endpoint" = search/issues ]; then
	# a refusal, which gh prints on stdout as it is
	[ ! -e "$GH_DIR/refused" ] || { echo '{"message":"API rate limit exceeded"}'; exit 1; }
	echo '{"items":[]}' | jq -r "$filter"
	exit
fi
file=$GH_DIR/$(tr '/?&=:' '_____' <<< "$endpoint").json
[ -f "$file" ] && jq -r "$filter" "$file"
GH
chmod +x "$scratch/bin/gh"
export PATH=$scratch/bin:$PATH GH_DIR=$scratch/gh

answer() { jq -n "$2" > "$scratch/gh/$(tr '/?&=:' '_____' <<< "$1").json"; }
# the head of the pull request <N>
sha() { printf '%-40s' "${1}abc" | tr ' ' 0; }
# the pull request <repo> <N> with the fields of <jq>, its commits and its CI <conclusions>, a jq stream
pull() {
	local repo=$1 n=$2
	answer "repos/$repo/pulls/$n" "{number: $n, title: \"the change of $n\", html_url: \"https://github.com/$repo/pull/$n\",
		head: {ref: \"b$n\", sha: \"$(sha "$n")\"}, base: {ref: \"master\"}, commits: 1, mergeable: true,
		additions: $n, deletions: 1, merged_at: null, state: \"open\", draft: false, body: \"\",
		user: {login: \"me\"}, labels: [{name: \"workflow-reviewed\"}]} + ($3)"
	answer "repos/$repo/pulls/$n/commits" '[{commit: {message: "a change"}}]'
	answer "repos/$repo/commits/$(sha "$n")/check-runs" "{check_runs: [($4) | {conclusion: .}]}"
}
# the answer to the open pull requests of <repo>: those of the numbers given after it, as pull wrote each
listed() {
	local repo=$1 n
	shift
	for n; do cat "$scratch/gh/$(tr / _ <<< "repos_$repo")_pulls_$n.json"; done |
		jq -s '.' > "$scratch/gh/$(tr / _ <<< "repos_$repo")_pulls_state_open_per_page_100.json"
}
# the answer to the pull request of <repo> whose branch is b<N>, merged at <time> or null
base() {
	answer "repos/$1/pulls?head=example:b$2&state=all" "[{number: $2, merged_at: $3}]"
}

answer user '{login: "me"}'
answer repos/example/one '{default_branch: "master"}'
answer repos/example/two '{default_branch: "master"}'
pull example/one 1 '{body: "Closes #11\nFixes #12"}' '"skipped", "success"'
pull example/one 2 '{draft: true, base: {ref: "b1"}}' '"success"'
pull example/one 3 '{}' '"failure"'
pull example/one 4 '{labels: []}' '"success"'
pull example/one 5 '{labels: [{name: "workflow-reviewed"}, {name: "on hold"}], mergeable: false}' '"success"'
pull example/one 6 '{base: {ref: "b3"}, labels: [{name: "workflow-reviewed"}, {name: "approved"}]}' '"success"'
pull example/one 7 '{base: {ref: "b3"}, draft: true}' '"success"'
pull example/two 1 '{labels: [], draft: true}' null
pull example/two 2 '{user: {login: "other"}, draft: true}' '"success"'
pull example/two 3 '{base: {ref: "b9"}}' '"success"'
pull example/two 4 '{labels: [{name: "maintainer-approved"}]}' '"success"'
pull example/one 8 '{}' '"success"'
base example/one 1 null
base example/one 3 null
base example/two 9 '"2026-01-01T00:00:00Z"'
listed example/one 1 2 3 4 5 6 7 8
listed example/two 1 2 3 4

mkdir "$scratch/session-two"
echo 'Example/One#4 de outra sessão' > "$scratch/session-two/prs-items.txt"
cat > "$scratch/session/prs-items.txt" << 'ITEMS'
# in the order he reads them
example/two#3 a base que já entrou
example/one#2 o segundo, sobre o primeiro
  muda um nome de opção, veja o README antes de ler, que é longo o bastante para que a linha quebre em duas
example/one#1 o primeiro
example/one#3
example/one#5
  vai ser fechada: não precisa ler
example/one#6
example/one#7
example/two#1
example/two#2 de outra conta
example/two#4
ITEMS

# what a run prints and its exit, and the files it leaves where <label> is empty; a <label> names a run that writes none
run() {
	echo "\$ ${HARNESS_LANG:+HARNESS_LANG=$HARNESS_LANG }prs-render.sh $1"
	bash "$top/tools/prs-render.sh" "$scratch/session" "$scratch/cred" 2>&1
	echo "exit $?"
	[ "$1" = "" ] || return 0
	cat "$scratch/session/prs.txt"
	echo "--- prs.state"
	cat "$scratch/session/prs.state"
}
{
	run ""
	# what pr-status.sh --ready keeps of the same GitHub, the rule the list reads by
	echo '$ pr-status.sh --ready 1 2 3 4 5 6 7'
	LUNATIK_REPO=example/one bash "$top/tools/pr-status.sh" --ready 1 2 3 4 5 6 7 "$scratch/cred"
	cp "$scratch/session/prs.txt" "$scratch/kept"
	sed -i '/^example.one#1 /a\  vai ser fechada: não precisa ler' "$scratch/session/prs-items.txt"
	run unread
	cmp -s "$scratch/kept" "$scratch/session/prs.txt" && echo "prs.txt: as before"
	sed -i '/^example.one#1 /{n;d}' "$scratch/session/prs-items.txt"
	# one merges, and leaves the list with no edit of the items; the one stacked on it sits on a merged base
	pull example/one 1 '{state: "closed", merged_at: "2026-01-02T00:00:00Z"}' '"success"'
	base example/one 1 '"2026-01-02T00:00:00Z"'
	listed example/one 2 3 4 5 6 7 8
	run ""
	HARNESS_LANG=en run ""
	cp "$scratch/session/prs.txt" "$scratch/kept"
	echo 'um texto solto' >> "$scratch/session/prs-items.txt"
	run refused
	cmp -s "$scratch/kept" "$scratch/session/prs.txt" && echo "prs.txt: as before"
	sed -i '$d' "$scratch/session/prs-items.txt"
	touch "$scratch/gh/refused"
	run limited
	cmp -s "$scratch/kept" "$scratch/session/prs.txt" && echo "prs.txt: as before"
	rm "$scratch/gh/refused"
	rm "$scratch/gh/repos_example_one_pulls_3.json"
	run unanswered
	cmp -s "$scratch/kept" "$scratch/session/prs.txt" && echo "prs.txt: as before"
} | sed -e "s|$scratch|<scratch>|g" -e 's/^\(.*GitHub [eo][mn]\) [0-9].*/\1 <now>/' -e 's/^[0-9]\{10,\}$/<now>/' > "$scratch/got"
diff <(sed '1,/^$/d' "$dir/cases/prs-render.txt") "$scratch/got" && echo "prs-render-cases: same"

