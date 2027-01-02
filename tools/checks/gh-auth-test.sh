#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Holds each script that takes the file of the token of gh as its last argument to handing gh that token; a gh that
# answers nothing stands first in PATH and writes the token it runs with. Each script runs once with a file that
# holds one, where each call of gh must run with it and no script it runs may miss the file, and once with a path of
# no file, which must exit 2 before any call.
#
# Prints each script that fails and a count, and exits 1 when one fails.
#
# Usage: bash tools/checks/gh-auth-test.sh

tools=$(cd "$(dirname "$0")/.." && pwd)
scratch=$(mktemp -d) || exit 1
trap 'rm -rf "$scratch"' EXIT
export HOME=$scratch GIT_CONFIG_NOSYSTEM=1
# shellcheck disable=SC2046 # a hook exports GIT_DIR, which the scratch checkout must not read
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME GH_TOKEN GH_REPO LUNATIK_REPO $(git rev-parse --local-env-vars)

mkdir "$scratch/bin" "$scratch/session" &&
	printf '#!/bin/sh\necho "$GH_TOKEN" >> "%s"\n' "$scratch/calls" > "$scratch/bin/gh" &&
	chmod +x "$scratch/bin/gh" && echo cases > "$scratch/cred" &&
	printf '%s\n' 'D1. Which one?' 'A) one' 'B) two' > "$scratch/session/decisions-items.txt" &&
	git init -q "$scratch/repo" && git -C "$scratch/repo" remote add origin https://github.com/example/one.git &&
	git -C "$scratch/repo" -c user.name=t -c user.email=t@t commit -q --allow-empty -m t || exit 2
export PATH=$scratch/bin:$PATH

failed=0
total=0
# runs the script and arguments after <file> in the checkout, <file> last
run() {
	local file=$1 script=$2
	shift 2
	: > "$scratch/calls"
	(cd "$scratch/repo" && bash "$tools/$script" "$@" "$file") > /dev/null 2> "$scratch/said" < /dev/null
}

while read -r script args; do
	total=$((total + 1))
	args=${args//SESSION/$scratch/session}
	# shellcheck disable=SC2086 # the row's arguments are words
	run "$scratch/cred" "$script" $args
	if [ ! -s "$scratch/calls" ] || grep -qvx cases "$scratch/calls" || grep -q 'cannot read the token file' "$scratch/said"; then
		echo "gh-auth-test: $script runs gh, or a script, without the token of the file its last argument names"
		failed=$((failed + 1))
		continue
	fi
	# shellcheck disable=SC2086
	run "$scratch/none" "$script" $args
	status=$?
	[ $status -eq 2 ] && [ ! -s "$scratch/calls" ] && continue
	echo "gh-auth-test: $script ends with status $status on a token file that is none, or calls gh before"
	failed=$((failed + 1))
done <<'SCRIPTS'
checks/findings.sh --untriaged
checks/unanswered.sh 1
complexity.sh 1
decision-packet.sh SESSION D1
issue-packet.sh 1
issue-since.sh 1
issues.sh 1
pr-status.sh 1
prs-render.sh SESSION
release.sh facts HEAD
restack.sh example/one 1
review-stat.sh 1
stale-branches.sh example/one
SCRIPTS

echo "gh-auth-test: $((total - failed)) of $total"
[ $failed -eq 0 ]

