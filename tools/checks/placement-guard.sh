#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash, Write and Edit) hook: an agent that meets a defect of the harness while it works in a
# project fixes it in the project's own file of the same path, and the fix stays there: the harness never
# gets it, and the project's file never gets the harness's next fix. This blocks
# (exit 2) a Write, an Edit or a shell write of a file of a checkout that mounts the harness when the file is
# one the mount tracks, under tools/, .agents/ or .claude/hooks/, or is in a skill directory, or is an agent
# or a rule, under a .agents/ of any depth that bears the name of one of the mount's, and says where the change
# goes (.agents/rules/placement.md). Silent (exit 0) on everything else: a file of another name, one outside
# those paths, one the checkout's .agents/harness.conf names in its own key as the project's own at a path
# of the mount's, a path its converging key lists, a path through a link into the mount, and a checkout
# that mounts no harness, the harness's own, its worktrees and the mount edited from a project among
# them. The checkout is the one the file is in, so a layer's file is read against the layer's conf and
# against the mount the layer carries.
# A shell write is a file call_writes of commands.sh names: the word of a redirection that writes, each word
# of a tee, a truncate or a sed -i, its script among them, the of= of a dd, and the last word of a cp, mv, ln
# or install or the directory its -t names; and, as the file a cp lands in a directory keeps its own name, the
# name of each word of the call's cp, mv, ln and install under each of those. The link a symbolic ln makes is
# no such write, a link being no copy.
# Not read: a write a program makes of itself, as python, perl -i, awk -i inplace, rsync, patch, tar, curl -o
# or git apply, checkout, mv and restore; a write a script file the call runs makes; the files xargs or
# find -exec hand a command; what a directory copied whole holds; a write on another machine, as through
# ssh; and a Bash call whose input, its command and its cwd among them, spells none of tools, .agents and
# hooks. Of what the shell expands in a path, only $HOME, ~ and a variable the same call sets plainly, as
# D=proj, are substituted. Any other expansion in a file's name is compared as spelled, so tools/checks/*.sh
# names no file of the mount, and a path whose directory still holds a $ or a backtick, as
# "$UNSET"/tools/checks/foo.sh or a relative one past cd "$UNSET", is passed.

input=$(cat)

. "$(dirname "$(readlink -f "$0")")/project.sh"

# refuses, exit 2, a write of <path> where it is a file of a checkout that mounts the harness that the mount holds
placement() {
	local file dir top rel mount held kind name
	file=$(readlink -m "$1")
	case $file in
		*/tools/*|*/.agents/*|*/.claude/hooks/*) ;;
		*) return 0 ;;
	esac

	# a write may create the directories above its file, so the checkout is the one of the nearest that exists
	dir=$(dirname "$file")
	while [ ! -d "$dir" ]; do
		dir=$(dirname "$dir")
	done
	top=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null) || return 0
	rel=${file#"$top"/}

	mount=$(project_mounted "$top")
	[ -n "$mount" ] || return 0

	project_listed "$(project_conf own "$top")" "$(project_conf converging "$top")" "$rel" && return 0

	held=
	# a directory is no file the mount tracks, and call_writes names the directory a cp writes into
	[[ ! $rel =~ ^(tools|\.agents|\.claude/hooks)/ ]] || [ -d "$top/$mount/$rel" ] ||
		held=$(git -C "$top/$mount" ls-files -- ":(literal)$rel")
	if [[ $rel =~ (^|/)\.agents/(skills|agents|rules)/([^/]+) ]]; then
		kind=${BASH_REMATCH[2]}
		name=${BASH_REMATCH[3]%.md}
		case $kind in
			skills) name=.agents/skills/$name/ ;;
			*) name=.agents/$kind/$name.md ;;
		esac
		[ -n "$held" ] || held=$(git -C "$top/$mount" ls-files -- ":(literal)$name" | head -n 1)
	fi
	[ -n "$held" ] || return 0

	echo "placement-guard: $rel is the harness's: the mount holds $mount/$held, and a file of the project at that name is a copy the next fix of the harness never reaches (AGENTS.md, \"The harness in a project\"). Make the fix in the mount, $mount/$held, as a pull request of $(project_repo "$top/$mount"); a value a shared script reads of this project goes to a key of its .agents/harness.conf, and what speaks of this project alone to its own AGENTS.md, rule, check or skill, under a name the mount does not use: $mount/.agents/rules/placement.md. A file a layer still converges is listed under the converging key of its .agents/harness.conf, and one the project keeps its own at a path of the mount's under the own key." >&2
	exit 2
}

bash_call='"tool_name"[[:space:]]*:[[:space:]]*"Bash"'
if [[ ! $input =~ $bash_call ]]; then
	file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
	[ -z "$file" ] || placement "$file"
	exit 0
fi

# a path placement refuses is under a directory one of these spells, so a call that spells none is not read
case $input in
	*tools*|*.agents*|*hooks*) ;;
	*) exit 0 ;;
esac
. "$(dirname "$(readlink -f "$0")")/commands.sh"
written=$(call_writes "$input")
[ -n "$written" ] || exit 0

words=$(fields "$input")
# what a symbolic ln makes, as its last word spells it: a link into the mount is no copy
links=$(awk '$1 ~ /(^|\/)ln$/ && / -([A-Za-z]*s|-symbolic)/ { sub(/^\.\//, "", $NF); print $NF }' <<< "$words")
# the names the files of a cp, mv, install or hard ln keep where they land in a directory
names=$(awk '
	$1 !~ /(^|\/)(cp|mv|ln|install)$/ || $1 ~ /ln$/ && / -([A-Za-z]*s|-symbolic)/ { next }
	{
		for (i = 2; i <= NF; i++) {
			sub(/\/+$/, "", $i)
			sub(/.*\//, "", $i)
			print $i
		}
	}' <<< "$words")
while IFS= read -r file; do
	# a directory that still holds an expansion, as "$D"/tools/, is known to the shell alone, so its file is passed
	[[ ${file%/*} != *[\$\`]* ]] || continue
	while IFS= read -r link; do
		[[ -z $link || $file != "$link" && $file != */"$link" ]] || continue 2
	done <<< "$links"
	placement "$file"
	while IFS= read -r name; do
		[ -z "$name" ] || placement "$file/$name"
	done <<< "$names"
done <<< "$written"
exit 0

