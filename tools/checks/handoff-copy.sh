#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A command handed to the maintainer is one he copies, with what stands beside it, into a shell of his own.
# Takes text files, a reply; prints each line that hands him "bash /tmp/<name>.sh", with or without the "!",
# anywhere but alone as the one line that is not blank of a fenced block, and each with a remote operand of scp
# or rsync that holds a glob and no quote and no backslash, which his own shell expands against his own files,
# and exits 1. A code span is read as the text it is in. handoff.sh runs it over each text it reads, and a
# layer whose project keeps no other rule of a step handed over runs it alone.
#
# Usage: bash tools/checks/handoff-copy.sh <file>...

status=0
for file in "$@"; do
	[ -f "$file" ] || continue
	copied=$(at="$file:" awk '
		function found(said, why) { return ENVIRON["at"] NR ": hands the maintainer " said ", which " why }
		function block_end() { if (lone != "" && filled > 1) print lone; lone = ""; filled = 0 }
		# a line of backticks that closes on itself is a code span, and one with text after them closes no block
		(fenced ? /^[[:space:]]*(````*|~~~~*)[[:space:]]*$/ : /^[[:space:]]*(```[^`]*$|~~~)/) { block_end(); fenced = !fenced; next }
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
done
exit $status

