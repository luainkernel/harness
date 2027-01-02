#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# What a groomer and an implementer read of an issue before they judge it, gathered once by the machine:
# its body, the Update: lines appended to it among it, its comments, what issue-since.sh says of it, each
# file it names as the base has it, each function it names, `luaset_next` or luaset_next(), whole where
# the base defines it, and the case files, under a tests/ or a cases/ directory, that name one of them in
# their text or carry a file's name before its first dot. An agent that gathers the same with its own
# reads pays for each of them on every turn after.
#
# Usage: bash tools/issue-packet.sh <issue> [<base>] <token file>   (base: origin's trunk, as fetched)

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"
[ $# -eq 2 ] || [ $# -eq 3 ] || { echo "usage: $0 <issue> [<base>] <token file>" >&2; exit 2; }
token=${!#}
project_token "$token"
set -- "${@:1:$#-1}"
repo=${LUNATIK_REPO:-$(project_repo)}
issue=$1
base=${2:-origin/$(project_trunk)}

body=$(gh api "repos/$repo/issues/$issue" -q '"#\(.number) \(.title)\n\n\(.body)"') || exit 1
echo "# Issue"
printf '%s\n\n' "$body"
echo "# Comments"
gh api --paginate "repos/$repo/issues/$issue/comments" -q '.[] | "## \(.user.login), \(.created_at)\n\n\(.body)\n"' || exit 1

since=$(bash "$(dirname "$0")/issue-since.sh" "$issue" "$base" "$token") || exit 1
echo "# Since"
printf '%s\n\n' "$since"
# the files issue-since.sh reads in the body, as its names: line lists them
files=$(sed -n 's/^names: //p' <<< "$since" | grep -vx "none on $base" | tr ' ' '\n' | sort -u)

echo "# Files"
for path in $files; do
	printf '== %s\n' "$path"
	git show "$base:$path"
	echo
done

# a function, called by its name, `luaset_next()`, or a C name in backticks, `luaset_next`, where a Lua
# method, `skb:data()`, or a word, `set`, would read every script that spells one
functions=$(grep -oE '(^|[^A-Za-z0-9_.:])[A-Za-z_][A-Za-z0-9_]*\(|`[A-Za-z_]*_[A-Za-z0-9_]*`' <<< "$body" |
	sed -E 's/^[^A-Za-z_`]//' | tr -d '`(' | sort -u)
echo "# Functions"
defined=()
for name in $functions; do
	# a definition at the first column: in C after its type, ending no statement and declaring nothing extern
	# as a prototype does, and elsewhere after the keyword function, or as a shell spells one
	def=$(git grep -W -n -E -e "^(#define[[:space:]]+|[A-Za-z_][A-Za-z0-9_ *]*[ *])$name *\\([^;]*$" --and --not -e '^extern ' \
			"$base" -- '*.c' '*.h'
		git grep -W -n -E "^((local|export|async) )*function ([A-Za-z0-9_.:]*[.:])?$name *\\(|^$name *\\(\\)" "$base" -- \
			':!*.c' ':!*.h' ':!*.md')
	[ -n "$def" ] || continue
	printf '%s\n' "$def"
	# a name of one word, data or match, spells a word of half the tree's tests
	[[ $name == *_* ]] && defined+=("$name")
done

echo "# Cases"
stems=$(for path in $files; do name=${path##*/}; echo "${name%%.*}"; done)
named=$(for path in $files; do echo "${path##*/}"; done)
words=()
for word in $named "${defined[@]}"; do
	words+=(-e "$word")
done
cases=$(git -c core.quotePath=false ls-tree -r --name-only "$base" | grep -E '(^|/)(tests|cases)/' | grep -v '\.md$' |
	awk -v stems="$stems" 'BEGIN { n = split(stems, s, "\n"); for (i = 1; i <= n; i++) stem[s[i]] }
		{ name = $0; sub(/.*\//, "", name); sub(/\..*/, "", name) } name in stem'
	[ ${#words[@]} -eq 0 ] || git -c core.quotePath=false grep -l -w -F "${words[@]}" "$base" -- 'tests/*' '*/tests/*' 'cases/*' '*/cases/*' ':!*.md' |
		sed "s|^$base:||")
for path in $(sort -u <<< "$cases"); do
	grep -qxF "$path" <<< "$files" && continue
	printf '== %s\n' "$path"
	git show "$base:$path"
	echo
done

