#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A command handed to the maintainer is one he copies, with what stands beside it, into a shell of his own.
# Takes text files, a reply; prints each line that hands him "bash /tmp/<name>.sh", with or without the "!",
# anywhere but alone as the one line that is not blank of a fenced block, and each with a remote operand of scp
# or rsync that holds a glob and no quote and no backslash, which his own shell expands against his own files,
# and exits 1. So does a second remote operand of one scp or rsync right after another, wherever it stands, and a
# command of one with a remote operand, longer than WIDTH characters, which his terminal wraps where the copy
# breaks: a line of a fenced block, one that opens with it, or a code span. So does a line as long of any other
# command in a fenced block: one of a block marked as shell that opens with no #!, or, in a block with no mark, one
# that opens with a prompt or with a program SHELL_WORDS names, and each line that continues it. A line that is
# indented and continues nothing is read as a listing's. handoff.sh runs it over each text it
# reads, and a layer whose project keeps no other rule of a step handed over runs it alone.
#
# Usage: bash tools/checks/handoff-copy.sh <file>...
#        bash tools/checks/handoff-copy.sh - <name>    reads the standard input, and names it <name>

WIDTH=100
# the programs whose name opens a command in a block that says no language, where a long line may be output
SHELL_WORDS='sudo|ssh|curl|wget|git|gh|docker|podman|kubectl|make|cd|bash|sh|cat|cp|mv|rm|ln|tar|find|grep|sed|awk|jq|npm|npx|pip3?|python3?|systemctl|journalctl|apt|export|env|echo|tee|claude|lunatik|modprobe|insmod|bpftool|ip|nft'

status=0
name=
[ "$1" = - ] && { name=$2; set -- /dev/stdin; }
for file in "$@"; do
	[ -n "$name" ] || [ -f "$file" ] || continue
	copied=$(at="${name:-$file}:" awk -v width=$WIDTH -v programs="^($SHELL_WORDS)\$" '
		function found(said, why) { return ENVIRON["at"] NR ": hands the maintainer " said ", which " why }
		function block_end() { if (lone != "" && filled > 1) print lone; lone = ""; filled = 0 }
		# a line of backticks that closes on itself is a code span, and one with text after them closes no block
		(fenced ? /^[[:space:]]*(````*|~~~~*)[[:space:]]*$/ : /^[[:space:]]*(```[^`]*$|~~~)/) {
			block_end(); fenced = !fenced; opened = 0
			mark = $0; gsub(/^[[:space:]]*[`~]+[[:space:]]*|[[:space:]].*$/, "", mark)
			shell = mark ~ /^(sh|bash|zsh|shell|console|shell-session)$/
			next
		}
		fenced && NF && !opened++ && /^#!/ { shell = 0; mark = "listing" }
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
			if (!continued) {
				fetch = run = held = 0
				first = $0; sub(/^[$!] /, "", first); prompted = first != $0
				sub(/^([A-Za-z_][A-Za-z_0-9]*=[^[:space:]]* +)+/, "", first); sub(/[[:space:]].*/, "", first)
				typed = fenced && !/^([[:space:]]|#)/ && (shell || mark == "" && (prompted || first ~ programs))
			}
			continued = /\\$/
			n = split($0, word, /[[:space:]`]+/)
			for (i = 1; i <= n; i++) {
				if (word[i] ~ /^(scp|rsync)$/) { fetch = 1; run = 0 }
				# a colon past a slash is part of a local name, and a star ahead of one opens a bold label
				else if (fetch && word[i] ~ /^[^:\/*]+:.*[*?[]/ && word[i] !~ /["\047\\]/) {
					print found(word[i], "his own shell expands against his own files; write the command alone in a fenced block of its own, with the absolute path of the file, or of the directory of several with -r")
					break
				}
				# a sentence puts words between the paths it names, and a command none
				else if (fetch && word[i] !~ /^\\?$/) {
					# = opens the value of an option, and a digit after the colon a port
					run = word[i] ~ /^["\047]?[^:\/*=]+:[^0-9]/ ? run + 1 : 0
					if (run == 2) print found(word[i], "is the second remote operand of one command; put the files in a directory of their own and hand him that directory with -r")
					if (run) held = 1
				}
			}
			# what he would copy, and not the sentence around it: the line, or a code span of it
			handed = fenced || /^([[:space:]>*+-]|[0-9]+[.)])*([!$] ?)?(scp|rsync) / ? $0 : ""
			spans = fenced ? 0 : split($0, span, /`+/)
			for (s = 2; s <= spans; s += 2) if (span[s] ~ /(^|[[:space:]])(scp|rsync) /) handed = span[s]
			if (held && length(handed) > width)
				print found("a line of " length(handed) " characters", "his terminal wraps where the copy breaks; put the files in a directory with a short path and hand him that directory with -r")
			else if (typed && length($0) > width)
				print found("a command line of " length($0) " characters", "his terminal wraps where the copy breaks; write it to a script under /tmp and hand him the line that runs it, or break it with a backslash at the end of each line")
		}
		END { block_end() }' < "$file")
	if [ -n "$copied" ]; then
		printf '%s\n' "$copied"
		status=1
	fi
done
exit $status

