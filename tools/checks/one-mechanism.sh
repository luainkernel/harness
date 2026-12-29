#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names the commits of a rev-range that each change code and a test, where two or more do, with the lines each
# adds and removes in every file of code, and exits 1. A second test hints at a second fix, which "A pull request
# is one mechanism", in the pr-prep skill's conventions.md, is about. It is a hint alone: a feature in steps is
# named too, and a second fix with no test of its own is not, so advisory.sh annotates a change with this and
# fails nothing, and whoever reads the change decides. A test is a file the tests key of the project's
# .agents/harness.conf matches, and code one its code key matches outside the top directories of the commit's own
# tests (project.sh); a project that leaves out either key has no commit named. A fixup!, amend! or squash!
# commit counts with the one it names.
#
# Usage: bash tools/checks/one-mechanism.sh <base>..<head>

[ -n "$1" ] || { echo "usage: one-mechanism.sh <base>..<head>" >&2; exit 2; }
. "$(dirname "$(readlink -f "$0")")/project.sh"
code=$(project_conf code)
tests=$(project_conf tests)
[ -n "$code" ] && [ -n "$tests" ] || exit 0

declare -A first files plus minus
subjects=()
for commit in $(git rev-list --reverse "$1"); do
	subject=$(git show -s --format=%s "$commit")
	while [[ $subject =~ ^(fixup|amend|squash)!\ (.*) ]]; do subject=${BASH_REMATCH[2]}; done
	: "${subject:=$commit}"
	[ -n "${first[$subject]}" ] || { first[$subject]=${commit:0:9}; subjects+=("$subject"); }
	while IFS=$'\t' read -r -d '' added removed file; do
		key=$subject$'\t'$file
		[ -n "${plus[$key]}" ] || files[$subject]+=$file$'\n'
		# a binary file counts no lines, which git writes as -
		plus[$key]=$((${plus[$key]:-0} + ${added/-/0}))
		minus[$key]=$((${minus[$key]:-0} + ${removed/-/0}))
	done < <(git diff-tree -r --root --no-commit-id --no-renames --numstat -z "$commit")
done

named=0
report=
for subject in "${subjects[@]}"; do
	trees=' '
	while IFS= read -r file; do
		[[ $file =~ $tests ]] && trees+="${file%%/*} "
	done <<< "${files[$subject]}"
	[ "$trees" != ' ' ] || continue
	lines=
	while IFS= read -r file; do
		[[ -n $file && $file =~ $code && $trees != *" ${file%%/*} "* ]] || continue
		key=$subject$'\t'$file
		lines+="    +${plus[$key]} -${minus[$key]} $file"$'\n'
	done <<< "${files[$subject]}"
	[ -n "$lines" ] || continue
	report+="  ${first[$subject]} $subject"$'\n'$lines
	named=$((named + 1))
done

[ $named -gt 1 ] || exit 0
echo "$named commits each change code and a test; read them against \"A pull request is one mechanism\", the pr-prep skill's conventions.md:"
printf '%s' "$report"
exit 1

