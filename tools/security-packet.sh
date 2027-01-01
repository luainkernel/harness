#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Gathers with no model what the reviewer of a security review reads before it tries anything: the review packet of
# <base> to <head>, whose checks are the linters, the cases the change reaches, run at <head>, and each attack kept
# for <head>, run there. With <last>, the head of the last review, the attacks kept for it join those of <head>, and
# the cases files the fix changes, as <head> holds them, run over the code of <last> too, where a case the fix was
# due fails.
#
# An attack is <attacks>/<sha>/<id>.sh, run with bash from the root of a checkout of <sha>: it exits 0 where the
# change holds it and 1 where it gets through, and reads its data beside it.
#
# Runs in a checkout that holds the commits, in worktrees it makes and removes. The programs are those of this
# file's checkout, but the project's checks of the review packet are those of the tree under review, and the cases
# run by its cases.sh where it carries one. The checks, the cases and the attacks may run the code of the change,
# so each runs in a box of security-box.sh, and where none can be made nothing runs. The last line is
# "security-packet: " and the JSON of {head, attacks: [{id, result}]}, result "held", "got through" or "not run".
#
# Usage: bash tools/security-packet.sh <base> <head> <attacks> [<last>]

die() {
	# on a line of its own, since what a boxed program printed last may end in no newline
	printf '\nsecurity-packet: %s\n' "$*" >&2
	exit 2
}
commit() {
	git rev-parse -q --verify "$1^{commit}" || die "$1 names no commit"
}

[ $# -eq 3 ] || [ $# -eq 4 ] || die "usage: security-packet.sh <base> <head> <attacks> [<last>]"
tools=$(cd "$(dirname "$0")" && pwd)
# git rebase -x and a hook export GIT_DIR, which every git below would obey over the directory it names
unset $(git rev-parse --local-env-vars)
# no hook or fsmonitor that a configuration names by a relative path runs a program out of the trees checked out
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=core.hooksPath GIT_CONFIG_VALUE_0=/dev/null
export GIT_CONFIG_KEY_1=core.fsmonitor GIT_CONFIG_VALUE_1=
top=$(git rev-parse --show-toplevel) || exit 2
head=$(commit "$2") || exit 2
base=$(git merge-base "$1" "$head") || die "$1 and $2 share no commit"
last=
[ -z "${4-}" ] || last=$(commit "$4") || exit 2
mkdir -p "$3/$head" || exit 2
attacks=$(cd "$3" && pwd)
if [ -n "$last" ]; then
	for kept in "$attacks/$last"/*; do
		[ ! -e "$kept" ] || [ -e "$attacks/$head/${kept##*/}" ] || cp -r "$kept" "$attacks/$head/" || exit 2
	done
fi

run=$(mktemp -d) || exit 2
drop() {
	local tree
	cd "$top" || return
	for tree in "$run"/tree-*; do
		[ ! -e "$tree" ] || bash "$tools/worktree.sh" rm "$tree" --force
	done
	rm -rf "$run"
}
trap drop EXIT
trap 'exit 130' HUP INT TERM

for sha in "$head" $last; do
	[ ! -e "$run/tree-$sha" ] || continue
	# worktree.sh fetches, outside any box, what .gitmodules names, which is the change's to pick where it edits that file
	if git diff --quiet "$base" "$sha" -- ':(top).gitmodules'; then
		bash "$tools/worktree.sh" add "$run/tree-$sha" "$sha" > /dev/null
	else
		echo "# Submodules of $sha left empty: it changes .gitmodules"
		git worktree add -q --detach "$run/tree-$sha" "$sha"
	fi || die "no worktree of $sha"
done

# prints the cases files that the paths of git diff <argument>... reach, a line each
reached() {
	local paths
	mapfile -t paths < <(git diff --name-only --no-renames "$@")
	[ ${#paths[@]} -eq 0 ] || bash "$tools/checks/local-gate.sh" --reached "${paths[@]}"
}

# runs the cases of <file>... in the checkout of the current directory
cases() {
	local runner=tools/checks/cases.sh
	[ -f "$runner" ] || runner=$tools/checks/cases.sh
	if [ $# -eq 0 ]; then
		echo "no cases file"
		return
	fi
	# a boxed program can open the file of this output again and truncate it, which it cannot do to a pipe
	bash "$tools/security-box.sh" . bash "$runner" "$@" 2>&1 < /dev/null | cat
}

cd "$run/tree-$head" || exit 2
bash "$tools/security-box.sh" . env REVIEW_OWN="$PWD/tools/checks" bash "$tools/review-packet.sh" "$base" "$head" \
	2>&1 < /dev/null | cat
[ "${PIPESTATUS[0]}" -eq 0 ] || die "no review packet of $base to $head"

echo "# Cases at $head"
mapfile -t files < <(reached "$base" "$head")
cases "${files[@]}"

if [ -n "$last" ]; then
	echo "# Cases of $head over the code of $last"
	mapfile -t files < <(reached "$last" "$head" -- tools/checks/cases)
	(cd "$run/tree-$last" && { [ ${#files[@]} -eq 0 ] || git checkout -q "$head" -- tools/checks/cases; } &&
		cases "${files[@]}")
fi

echo "# Attacks at $head"
results=()
for attack in "$attacks/$head"/*.sh; do
	[ -f "$attack" ] || continue
	id=$(basename "$attack" .sh)
	echo "## $id"
	timeout 300 bash "$tools/security-box.sh" --with "$attacks/$head" . bash "$attack" 2>&1 < /dev/null | cat
	case ${PIPESTATUS[0]} in
	0) result=held ;;
	1) result="got through" ;;
	*) result="not run" ;;
	esac
	echo "$id: $result"
	results+=("$(jq -nc --arg id "$id" --arg result "$result" '{$id, $result}')")
done
printf 'security-packet: %s\n' "$(printf '%s\n' "${results[@]}" | jq -sc --arg head "$head" '{$head, attacks: .}')"

