#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The heuristic checks over a change, which annotate a pull request and do not fail it. They are the file
# checks over the files it adds, modifies, renames or changes the type of, links and submodules aside,
# read in the working tree against <base>, the commit checks over each of its commits, the harness's
# and those the advisory and commit keys of the project's .agents/harness.conf name under its tools/checks
# (project.sh), and one-mechanism.sh over its commits as a whole. Prints each check's lines under its name;
# --github prints them as the Checks workflow's annotations instead. It hands title.sh the subjects alone,
# with no pull request's title, and so skips its rules on a pull request's commits. Where the project's conf
# names no code key, a change of C or Lua is told that the checks that read the project's own code read none
# of it. tools/review-packet.sh hands a review the same lines, and the directory REVIEW_OWN names, where set, is
# read for the project's checks in place of the project's own.
#
# Usage: bash tools/checks/advisory.sh [--github] <base> <head>

github=0
[ "$1" = "--github" ] && { github=1; shift; }
base=$1
head=$2
[ -n "$base" ] && [ -n "$head" ] || { echo "usage: advisory.sh [--github] <base> <head>" >&2; exit 2; }

dir=$(dirname "$0")
. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"
own=${REVIEW_OWN:-$(project_checks)}
mapfile -d '' -t files < <(git diff --raw -z --diff-filter=ACMRT "$base" "$head" | regular)
commits=$(git rev-list --reverse "$base..$head")

report() {
	[ -n "$2" ] || return 0
	if [ $github -eq 1 ]
	then
		echo "::warning title=$1::$(printf '%s' "$2" | sed ':a;N;$!ba;s/\n/%0A/g')"
	else
		printf '== %s\n%s\n' "$1" "$2"
	fi
}

for check in comment-style comment-siblings lua-style function-shape terminator rename-orphaned luals inline-code shadowed-readers cppcheck-tests test-harness kthread copied hardcoded deferral core-helper unmarked added-passage; do
	report "$check" "$(CHECK_BASE=$base bash "$dir/$check.sh" "${files[@]}" 2>&1)"
done
for check in $(project_conf advisory); do
	report "$check" "$(CHECK_BASE=$base bash "$own/$check.sh" "${files[@]}" 2>&1)"
done

# an empty code key names no file, which reads as a change that repeats nothing and defers nothing
[ -n "$(project_conf code)" ] || for file in "${files[@]}"; do
	[[ $file == *.[ch] ]] || islua "$file" || continue
	report code "kthread, copied, deferral, core-helper and one-mechanism read none of this change: .agents/harness.conf names no code key"
	break
done

# a subject and a body belong to a commit, so these read each one
for check in $(project_conf commit); do
	report "$check" "$(for commit in $commits; do bash "$own/$check.sh" "$commit" 2>&1; done)"
done
report kernel-answer "$(for commit in $commits; do bash "$dir/kernel-answer.sh" "$commit" 2>&1; done)"
report one-mechanism "$(bash "$dir/one-mechanism.sh" "$base..$head" 2>&1)"
report title "$(git log --reverse --format=%s "$base..$head" | bash "$dir/title.sh" 2>&1)"
true

