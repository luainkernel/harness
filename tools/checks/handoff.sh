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
# So does one that hands him "bash /tmp/<name>.sh", with or without the "!", anywhere but alone as the
# one line that is not blank of a fenced block, since he copies what stands beside it, and one with a
# remote operand of scp or rsync that holds a glob and no quote and no backslash, which his own shell
# expands against his own files. A code span is read as the text it is in.
#
# Usage: bash tools/checks/handoff.sh <file>...

status=0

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

for file in "$@"; do
	[ -f "$file" ] || continue
	long=$(awk '/^[[:space:]]*! / {
		cmd = $0; sub(/^[[:space:]]+/, "", cmd); sub(/[[:space:]]+$/, "", cmd)
		if (length(cmd) > 60 || cmd ~ /\\$/)
			printf "%d: %s...\n", NR, substr(cmd, 1, 40)
	}' < "$file")
	if [ -n "$long" ]; then
		printf '%s\n' "$long" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: hands the maintainer a command to copy; write it to a script under /tmp and give him the line that runs it, ! bash /tmp/<name>.sh"
		status=1
	fi
	copied=$(at="$file:" awk '
		function found(said, why) { return ENVIRON["at"] NR ": hands the maintainer " said ", which " why }
		function block_end() { if (lone != "" && filled > 1) print lone; lone = ""; filled = 0 }
		# a line of backticks that closes on itself is a code span, not a fence
		/^[[:space:]]*(```[^`]*$|~~~)/ { block_end(); fenced = !fenced; next }
		fenced && NF { filled++ }
		match($0, /bash \/tmp\/[^[:space:]`<>]+\.sh/) {
			command = substr($0, RSTART, RLENGTH)
			finding = found(command, "he copies with what stands beside it; write the command alone in a fenced block of its own, on its one line, with nothing after it")
			line = $0; gsub(/^[[:space:]]*(! ?)?|[[:space:]]+$/, "", line)
			if (fenced && line == command) lone = finding
			else print finding
		}
		{
			# a command continued with a backslash is one command
			if (!continued) fetch = 0
			continued = /\\$/
			n = split($0, word, /[[:space:]`]+/)
			for (i = 1; i <= n; i++) {
				if (word[i] ~ /^(scp|rsync)$/) fetch = 1
				# a colon past a slash is part of a local name, and a star ahead of one opens a bold label
				else if (fetch && word[i] ~ /^[^:\/*]+:.*[*?[]/ && word[i] !~ /["\047\\]/) {
					print found(word[i], "his own shell expands against his own files; write the command alone in a fenced block of its own, with the absolute path of each file, or their directory with -r")
					break
				}
			}
		}
		END { block_end() }' < "$file")
	if [ -n "$copied" ]; then
		printf '%s\n' "$copied"
		status=1
	fi
	while IFS= read -r command; do
		reason=$(why <<< "$command")
		[ -n "$reason" ] || continue
		echo "$file: hands the maintainer $command, which $reason"
		status=1
	done < <(sed -nE 's/^([[:space:]>*+-]|[0-9]+[.)])*! //p' "$file" | awk 1
		grep -ohE '`! [^`]+`' "$file" | sed -E 's/^`! //; s/`$//')
	for script in $(grep -oE '! bash /tmp/[^[:space:]`]+\.sh|(^|[^[:alnum:]_.~/-])/tmp/[^/[:space:]`"'\'')]+\.sh' "$file" | sed 's|^[^/]*||' | sort -u); do
		[ -f "$script" ] || continue
		reason=$(why < "$script")
		[ -n "$reason" ] || continue
		echo "$file: hands the maintainer $script, which $reason"
		status=1
	done
done
exit $status

