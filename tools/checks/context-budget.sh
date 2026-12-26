#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Holds to a ceiling of bytes the sum of what a session of the checkout <dir> loads before its first
# turn, and again on every request. It counts its CLAUDE.md and .claude/CLAUDE.md, or its AGENTS.md and
# .claude/AGENTS.md where it tracks neither, as Claude Code reads
# them, each file they import with @ followed to its end, and each rule .claude/rules holds that names no
# paths, a file reached twice counted once, each as the index of the repository that tracks it holds it,
# through the links into the mounts; a file the tree does not track, or outside it, is not counted. In
# the harness's own checkout the sum is of what a project loads of it, its AGENTS.md, its CONVENTIONS.md
# and its rules that name no paths, and its ceiling the line below; a project's is the budget key of its
# .agents/harness.conf (project.sh), and 24576 where it names none. A pull request that moves a ceiling
# says why, and a lesson that needs room moves an older passage to the check, the skill or the path rule
# that holds its subject. Where the mount the checkout holds, a worktree's own (project_harness), is no
# checkout of the harness, it says on stderr that nothing of it was counted and reads the rest.
# Prints the sum and each file, largest first, and exits 1 past the ceiling, silent otherwise. With --list it
# holds nothing to the ceiling: it prints each file, a line "<bytes> <path>", in the order it loads, and exits 0,
# for a report of what a session loads.
# pre-commit runs it, so it fails each commit and the `Checks` run of every tree that runs the mount's
# gate.
# Usage: bash tools/checks/context-budget.sh [--list] [<dir>]

. "$(dirname "$(readlink -f "$0")")/project.sh"

list=
[ "$1" != --list ] || { list=1; shift; }
cd "${1:-.}" && top=$(git rev-parse --show-toplevel) && cd "$top" || exit 1
harness=$(project_harness "$top")
if [ "$top" -ef "$harness" ]; then
	roots="AGENTS.md CONVENTIONS.md" rules=.agents/rules ceiling=12650
else
	[ -e "$harness/.git" ] || echo "context-budget: ${harness#"$top"/} holds no checkout of the harness, so nothing of it was counted" >&2
	roots="CLAUDE.md .claude/CLAUDE.md" rules=.claude/rules ceiling=$(project_conf budget)
	ceiling=${ceiling:-24576}
	[ -n "$(git ls-files -- $roots)" ] || roots="AGENTS.md .claude/AGENTS.md"
fi

# the bytes of <file>, a path with no link in it, as the index of the repository that holds it does; nothing
# where it lies outside the checkout or no index holds it
tracked() {
	local repo
	[ "${1#"$top"/}" != "$1" ] && repo=$(git -C "${1%/*}" rev-parse --show-toplevel 2> /dev/null) &&
		git -C "$repo" show ":${1#"$repo"/}" 2> /dev/null
}

declare -A seen
loaded=
sum=0
# counts <path> and what it imports, unless it was counted already
load() {
	local file size import
	file=$(readlink -f "$1") && [ -z "${seen[$file]}" ] || return
	seen[$file]=1
	size=$(tracked "$file" | wc -c)
	[ "$size" -gt 0 ] || return
	loaded+="$size ${file#"$top"/}"$'\n'
	sum=$((sum + size))
	# an import is an @ that opens a word outside a code span or block, its path read from the importing file
	while read -r import; do
		[[ $import == /* ]] || import=${file%/*}/$import
		load "$import"
	done < <(tracked "$file" | awk '/^[ \t]*(```|~~~)/ { fenced = !fenced; next } !fenced {
		line = " " $0; gsub(/`[^`]*`/, "", line)
		while (match(line, /[ \t]@[^ \t]+/)) { print substr(line, RSTART + 2, RLENGTH - 2); line = substr(line, RSTART + RLENGTH) }
	}')
}

for root in $roots; do
	load "$root"
done
# a rule names paths in the frontmatter that opens it, which a rule without loads at every start
while IFS= read -r -d '' rule; do
	tracked "$(readlink -f "$rule")" | awk 'NR == 1 && $0 != "---" || NR > 1 && $0 == "---" { exit } /^paths:/ { found = 1; exit }
		END { exit !found }' || load "$rule"
done < <(git ls-files -z -- "$rules" | xargs -r -0 -I {} find -L {} -type f -name '*.md' -print0)

[ -z "$list" ] || { printf '%s' "$loaded"; exit 0; }
[ "$sum" -le "$ceiling" ] && exit 0
echo "context-budget: $sum bytes load before a session's first turn, past the ceiling of $ceiling:"
printf '%s' "$loaded" | sort -rn | sed 's/^/  /'
echo "A passage that governs a step belongs to the skill of that step, one that governs a kind of file to the path rule of that kind, which load only when the step runs or the file is read."
exit 1

