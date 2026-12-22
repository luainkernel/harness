#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: the harness reaches a project through its mount alone (AGENTS.md, "The harness
# in a project"), since the bumps of the merged skill move a mount and nothing moves a copy, which falls
# behind the trunk with every merge. This blocks (exit 2) a git commit whose index, its -a or its paths,
# or a git add in the same call, records a copy of a file of the harness, as copies.sh reads one. Silent
# (exit 0) on everything else.

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*"git "*commit*) ;;
	*) exit 0 ;;
esac

cmds=$(words "$input")
cwd=$(input_cwd "$input")
added=$(git_runs "$cmds" "$cwd" add)

# the blob of each file this call stages from the tree of <dir>, a tab and its path: what each git add of it
# would add, and what its git commit <words> takes past the index, a -a or its paths, as git add -u would
staging() {
	local top
	top=$(git -C "$1" rev-parse --show-toplevel 2> /dev/null) || return
	{
		printf '%s\n' "$added" | dir="$1" awk -F'\t' '$1 == ENVIRON["dir"] { print $2 }'
		printf '%s\n' "$2" | awk '/(^| )(-a|--all|-[a-zA-Z]*a[a-zA-Z]*)( |$)/ { print "-u"; next }
			{ for (i = 1; i <= NF; i++) if ($i !~ /^-/) paths = paths " " $i } paths != "" { print "-u --" paths }'
	} | while read -r words; do
		# shellcheck disable=SC2086 # the words of the add, as commands.sh split them
		(set -f; git -C "$1" add -n --ignore-missing $words 2> /dev/null)
	done | sed -n "s/^add '\(.*\)'\$/\1/p" | sort -u | while read -r path; do
		[ -f "$top/$path" ] && [ ! -L "$top/$path" ] && printf '%s\t%s\n' "$(git -C "$top" hash-object -- "$path")" "$path"
	done
}

copies=$(git_runs "$cmds" "$cwd" commit | while IFS=$'\t' read -r dir words; do
	staging "$dir" "$words" | bash "$(dirname "$0")/copies.sh" "$dir"
done | sort -u)
[ -n "$copies" ] || exit 0

echo "copy-guard: this commit records copies of the harness's files ($(paste -sd',' <<< "$copies" | sed 's/,/, /g')); the harness reaches a project through its mount alone, a submodule whose bumps the merged skill opens, where a copy is a pin nothing moves (AGENTS.md, \"The harness in a project\"). Mount it, git submodule add <harness's URL> harness, and run these files from there." >&2
exit 2

