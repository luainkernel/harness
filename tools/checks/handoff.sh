#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A step only the maintainer can take reaches him as a script the session wrote under /tmp and the
# one short line that runs it, "! bash /tmp/<name>.sh" in Claude Code: a command spelled out in the
# reply is one he copies by hand, and the terminal wraps it where the copy breaks. A write to GitHub
# is not such a step: the session posts it with no OK of his on the text (AGENTS.md, *Deciding what
# to change*), and tools/write.sh deletes a merged or closed branch under the one rule of its routes;
# one the auto mode classifier refuses takes a route it passes, as a route of tools/write.sh is, and is
# no step of his either.
# Takes text files, a reply; when one hands him a command, a line opening with "! " longer than 60
# characters or continued on the next, or a command such a line, one behind a list or a quote marker or
# a code span spells, a script under /tmp a "! bash" line runs or /tmp/<name>.sh its prose names, that
# deletes a branch, or that writes to GitHub with gh, gh auth aside, and runs nothing as root, prints it
# and exits 1; so does one that runs a route of tools/write.sh, with or without root, which is the
# session's own to run.
# So does one that spells a command where his copy of it breaks (handoff-copy.sh).
# Where DECISION_TRANSCRIPT names the session's transcript, as on-stop.sh exports it, it names too a
# command or a script handed to him that no refused call of the session names, by itself or by a file it
# names, gh auth and a reboot aside: a step is his once the session's own call of it was refused, by the
# auto mode classifier, a permission or a sudo that gives the session no root, and not by a guard alone, since a
# command he runs with "! " runs outside every hook. The refusal is read by the words Claude Code and sudo open
# it with, over the calls of the whole session and not a subagent's; a file the step shares with a refused call
# passes it, one under /tmp or /dev aside, and so does a step written with a `<name>` placeholder.
# The command a guard's own refusal has the person run, in the words "! <command> in Claude Code" or "the person
# runs <command> in a terminal, with no !", passes whatever its length, as that command alone in a fenced block, with
# the ! in the first form and without it in the second, until a call of the session succeeds: a guard that refuses
# every call leaves the session no other way out. A refusal that repeats those words from the call it refused names
# no command.
#
# Usage: bash tools/checks/handoff.sh <file>...

status=0
unset calls guarded

. "$(dirname "$(readlink -f "$0")")/turn.sh"

# what the error result of a refused call opens with, in Claude Code's words, or holds on a line, in those of
# sudo and sudo-rs where the machine gives the session no root, an \x73 keeping machine-leak.sh from reading
# a secret there; and what a guard's refusal opens with
refusal="$TURN_REFUSED"'|(^|\n)sudo: (a pa\x73sword is required|interactive authentication is required|[aA] terminal is required to )'
guard=$TURN_GUARDED

# why a command or a script, read on stdin, is the session's to run; gh auth logs in with his credentials
why() {
	local text
	text=$(sed -E 's/(^|[[:space:];&|(])gh[[:space:]]+auth([[:space:]]|$)/\1\2/g')
	if grep -qE 'tools/write\.sh' <<< "$text"; then
		echo "runs a route of tools/write.sh, which is the session's own: it runs that route itself, bare, as the permissions.allow rule that names the script spells it, and a refusal from the route's guard names what the route lacks, which the session meets"
	elif grep -qE 'push([[:space:]].*)?[[:space:]](--delete|-d|:[^[:space:]])|DELETE[[:space:]].*git/refs/heads/' <<< "$text"; then
		echo "deletes a branch; a merged or closed branch's delete is the session's, through tools/write.sh delete-branch"
	elif grep -qE '(^|[[:space:];&|(])gh[[:space:]]' <<< "$text" && ! grep -qE '(^|[[:space:];&|(])sudo[[:space:]]' <<< "$text"; then
		echo "writes to GitHub; that write is the session's: post it, and where the auto mode classifier refuses it, give it in this turn a route the classifier passes, a route of tools/write.sh, whose guard decides, under the one permissions.allow rule that names that script"
	fi
}

# stdin with each ~ and $HOME ahead of a / spelled out, so a path reads alike in a step and in a call
spelled() { sed -E "s#(~|\\\$HOME|\\\$\\{HOME\\})/#$HOME/#g"; }

# the command, or the path, of each call of the transcript whose error result <words> matches
refused() {
	local ids
	ids=$(grep -aF '"is_error":true' "$DECISION_TRANSCRIPT" | jq -Rr --arg words "$1" 'fromjson? | .message.content[]? |
		select(.type == "tool_result" and .is_error == true and
			(.content | if type == "array" then map(.text? // "") | join("") else tostring end |
			test($words)
			# an interrupted call, which the same words open
			and (contains("not refused before it ran") | not))) | .tool_use_id')
	[ -n "$ids" ] || return
	grep -aF -f <(printf '%s\n' "$ids") "$DECISION_TRANSCRIPT" | jq -Rr --arg ids "$ids" 'fromjson? |
		select(.type == "assistant") | .message.content[]? |
		select(.type == "tool_use" and (.id as $id | $ids / "\n" | index($id))) |
		.input.command // .input.file_path // (.input | tostring)' | spelled
}

# whether the session did not try <step>, a command or a script's path, its text on stdin, and why, in
# $reason: it runs no gh auth and no reboot, which are his, and no refused call names <step> or a file its
# text names; one a guard refused is told apart, since what he runs with "! " runs outside every hook
untried() {
	local text names placeholder='<[^[:space:]<>]+>'
	[ -f "$DECISION_TRANSCRIPT" ] || return 1
	# <name> stands for no step, and the script a command runs is read as a step of its own
	[[ $1 =~ $placeholder ]] && return 1
	[[ $1 =~ bash[[:space:]]+(/tmp/[^[:space:]]+\.sh) && -f ${BASH_REMATCH[1]} ]] && return 1
	text=$(grep -v '^[[:space:]]*#' | spelled)
	grep -qE '(^|[[:space:];&|(])(gh[[:space:]]+auth|reboot|shutdown)([[:space:];&|)]|$)' <<< "$text" && return 1
	# /dev/null and the scratch under /tmp turn up in calls that share nothing with the step
	names=$(spelled <<< "$1"; grep -oE '(^|[[:space:]"'\''=<>])/[^[:space:]"'\''`;|&()<>]+' <<< "$text" | sed 's|^[^/]||' |
		grep -vE '^/(tmp|dev)/')
	[ -n "${calls+read}" ] || calls=$(refused "$refusal")
	grep -qF -f <(printf '%s\n' "$names") <<< "$calls" && return 1
	[ -n "${guarded+read}" ] || guarded=$(refused "$guard")
	if grep -qF -f <(printf '%s\n' "$names") <<< "$guarded"; then
		reason="a guard refused the session, by itself or by a file it names, and he would run outside every hook: the session meets what the guard asks for"
	else
		reason="no refused call of the session names, by itself or by a file it names: the session takes the step, and hands it to him only once the auto mode classifier, a permission or sudo refused its own call"
	fi
}

# names <step> of $file, its text on stdin, where it is the session's to run or the session did not try it
step() {
	local text reason
	text=$(cat)
	reason=$(why <<< "$text")
	[ -n "$reason" ] || untried "$1" <<< "$text" || return
	echo "$file: hands the maintainer $1, which $reason"
	status=1
}

# the line the last refusal of a guard has the person run, "! " ahead of it where he runs it in Claude Code, none
# once a call ran after it
repair() {
	local found id words
	[ -f "$DECISION_TRANSCRIPT" ] || return
	found=$(grep -aF '"tool_result"' "$DECISION_TRANSCRIPT" | jq -Rnr --arg guard "$guard" '
		reduce (inputs | fromjson? | .message.content[]? | select(.type? == "tool_result")) as $result (null;
			if $result.is_error != true then null
			else ($result.content | if type == "array" then map(.text? // "") | join("") else tostring end) as $text |
				([$text | select(test($guard)) | match("! [^!\n]+ in Claude Code|the person runs [^!\n]+ in a terminal, with no !"; "g").string] | last) as $words |
				if $words then "\($result.tool_use_id) \($words)" else . end end) // empty')
	[ -n "$found" ] || return
	id=${found%% *} words=${found#* }
	grep -aF "\"$id\"" "$DECISION_TRANSCRIPT" | jq -Rr 'fromjson? | select(.type == "assistant") | .message.content[]? |
		select(.type? == "tool_use") | .input | .. | strings' | grep -qF "$words" ||
		sed -E 's/^the person runs (.*) in a terminal, with no !$/\1/; s/^(! .*) in Claude Code$/\1/' <<< "$words"
}

# stdin with the line <handed> emptied where it is alone in a fenced block, each other line at its number
without() {
	handed=$1 awk '
		{ line[NR] = $0 }
		# a line with text after its backticks closes no block
		(fenced ? /^[[:space:]]*(````*|~~~~*)[[:space:]]*$/ : /^[[:space:]]*(```[^`]*$|~~~)/) {
			if (filled == 1 && lone) line[lone] = ""
			fenced = !fenced; filled = lone = 0
			next
		}
		fenced && NF {
			filled++
			gsub(/^[[:space:]]+|[[:space:]]+$/, "")
			if ($0 == ENVIRON["handed"]) lone = NR
		}
		END { for (i = 1; i <= NR; i++) print line[i] }'
}

for file in "$@"; do
	[ -f "$file" ] || continue
	text=$(without "$(repair)" < "$file")
	long=$(awk '/^[[:space:]]*! / {
		cmd = $0; sub(/^[[:space:]]+/, "", cmd); sub(/[[:space:]]+$/, "", cmd)
		if (length(cmd) > 60 || cmd ~ /\\$/)
			printf "%d: %s...\n", NR, substr(cmd, 1, 40)
	}' <<< "$text")
	if [ -n "$long" ]; then
		printf '%s\n' "$long" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: hands the maintainer a command to copy; write it to a script under /tmp and give him the line that runs it, ! bash /tmp/<name>.sh"
		status=1
	fi
	bash "$(dirname "$(readlink -f "$0")")/handoff-copy.sh" - "$file" <<< "$text" || status=1
	while IFS= read -r command; do
		step "$command" <<< "$command"
	done < <(sed -nE 's/^([[:space:]>*+-]|[0-9]+[.)])*! //p' <<< "$text"
		grep -oE '`! [^`]+`' <<< "$text" | sed -E 's/^`! //; s/`$//')
	for script in $(grep -oE '! bash /tmp/[^[:space:]`]+\.sh|(^|[^[:alnum:]_.~/-])/tmp/[^/[:space:]`"'\'')]+\.sh' <<< "$text" | sed 's|^[^/]*||' | sort -u); do
		[ -f "$script" ] || continue
		step "$script" < "$script"
	done
done
exit $status

