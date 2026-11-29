#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A step only the maintainer can take reaches him as a script the session wrote under /tmp and the
# one short line that runs it, "! bash /tmp/<name>.sh" in Claude Code: a command spelled out in the
# reply is one he copies by hand, and the terminal wraps it where the copy breaks. A write to GitHub
# is not such a step: the session posts it with no OK of his on the text (AGENTS.md, *Deciding what
# to change*), and tools/delete-branch.sh deletes a merged or closed branch under a rule of its own;
# one the auto mode classifier refuses takes a route it passes, as tools/merge.sh is, and is no step
# of his either.
# Takes text files, a reply; when one hands him a command, a line opening with "! " longer than 60
# characters or continued on the next, or a command such a line spells, a script under /tmp a "! bash"
# line runs or /tmp/<name>.sh its prose names, that deletes a branch, or that writes to GitHub with gh,
# gh auth aside, and runs nothing as root, prints it and exits 1. With the session's transcript, it
# also names each such command or script whose files no call of the session that the auto mode
# classifier or a permission refused names: a step reaches him only once the session's own call of it
# was refused, gh auth and a reboot aside.
#
# Usage: bash tools/checks/handoff.sh [--transcript <transcript>] <file>...

status=0
transcript=
[ "$1" = --transcript ] && { transcript=$2; shift 2; }

# what each call of the transcript that a classifier or a permission refused was given, its command or path
refused() {
	[ -f "$transcript" ] || return
	jq -Rrn '[inputs | fromjson?] |
		[.[] | select(.type == "user") | .message.content[]? | select(.type == "tool_result" and .is_error == true and
			((.content | tostring) | test("Permission (for this (action|command)|to use [A-Za-z]+) (was |has been )?denied"))) |
			.tool_use_id] as $ids |
		.[] | select(.type == "assistant") | .message.content[]? | select(.type == "tool_use" and (.id as $id | $ids | index($id))) |
		.input.command // .input.file_path // (.input | tostring)' < "$transcript" 2> /dev/null
}

# why a command or a script, read on stdin, is one the session did not try: the paths it names, ~ and $HOME
# spelled out, that no refused call names, or that it names none
untried() {
	local text paths path
	[ -n "$transcript" ] || return
	text=$(grep -v '^[[:space:]]*#' | sed -E 's/(^|[[:space:];&|(])gh[[:space:]]+auth([[:space:]].*)?$//; s/(^|[[:space:];&|(])(sudo[[:space:]]+)?(reboot|shutdown)([[:space:]].*)?$//')
	[ -n "${text//[[:space:]]/}" ] || return
	paths=$(grep -oE '(^|[[:space:]"'\''=<>])(~|\$HOME|\$\{HOME\})?/[^[:space:]"'\''`;|&()<>]+' <<< "$text" |
		sed -E "s#^[[:space:]\"'=<>]##; s#^(~|\\\$HOME|\\\$\\{HOME\\})#$HOME#" | grep -vE '^/(tmp|dev)/' | sort -u)
	[ -n "$paths" ] || { echo "names no file a refused call of the session named, and the session ran none of it"; return; }
	[ -n "$calls" ] || calls=$(refused | sed -E "s#(~|\\\$HOME|\\\$\\{HOME\\})/#$HOME/#g")
	for path in $paths; do
		grep -qF -- "$path" <<< "$calls" && return
	done
	echo "names $(paste -sd' ' <<< "$paths"), which no call of the session the auto mode classifier or a permission refused names: run it, and hand it to him only once such a refusal of the session's own call stands, quoted"
}

# why a command or a script, read on stdin, is the session's to run; gh auth logs in with his credentials
why() {
	local text
	text=$(sed -E 's/(^|[[:space:];&|(])gh[[:space:]]+auth([[:space:]]|$)/\1\2/g')
	if grep -qE 'push([[:space:]].*)?[[:space:]](--delete|-d|:[^[:space:]])|DELETE[[:space:]].*git/refs/heads/' <<< "$text"; then
		echo "deletes a branch; a merged or closed branch's delete is the session's, through tools/delete-branch.sh"
	elif grep -qE '(^|[[:space:];&|(])gh[[:space:]]' <<< "$text" && ! grep -qE '(^|[[:space:];&|(])sudo[[:space:]]' <<< "$text"; then
		echo "writes to GitHub; that write is the session's: post it, and where the auto mode classifier refuses it, give it in this turn a route the classifier passes, a script of the harness under a narrow permissions.allow rule whose guard decides, as tools/merge.sh is"
	fi
}

for file in "$@"; do
	[ -f "$file" ] || continue
	long=$(awk '/^[[:space:]]*! / {
		cmd = $0; sub(/^[[:space:]]+/, "", cmd); sub(/[[:space:]]+$/, "", cmd)
		if (length(cmd) > 60 || cmd ~ /\\$/)
			printf "%d: %s...\n", NR, substr(cmd, 1, 40)
	}' "$file")
	if [ -n "$long" ]; then
		printf '%s\n' "$long" | sed "s|^|$file:|"
		echo "$file: hands the maintainer a command to copy; write it to a script under /tmp and give him the line that runs it, ! bash /tmp/<name>.sh"
		status=1
	fi
	while IFS= read -r command; do
		reason=$(why <<< "$command")
		case $command in
			"bash /tmp/"*.sh) ;;
			*) [ -n "$reason" ] || reason=$(untried <<< "$command") ;;
		esac
		[ -n "$reason" ] || continue
		echo "$file: hands the maintainer $command, which $reason"
		status=1
	done < <(sed -nE 's/^[[:space:]]*! //p' "$file")
	for script in $(grep -oE '! bash /tmp/[^[:space:]`]+\.sh|(^|[^[:alnum:]_.~/-])/tmp/[^/[:space:]`"'\'')]+\.sh' "$file" | sed 's|^[^/]*||' | sort -u); do
		[ -f "$script" ] || continue
		reason=$(why < "$script")
		[ -n "$reason" ] || reason=$(untried < "$script")
		[ -n "$reason" ] || continue
		echo "$file: hands the maintainer $script, which $reason"
		status=1
	done
done
exit $status

