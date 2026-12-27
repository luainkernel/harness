#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the guards that read what an edit of an issue adds to the text the issue has on GitHub, a
# layer's own among them.

# the lines of <file> with each line that <held> holds blank, so a line keeps its number, where a line that
# <held> holds once clears one copy. The line of a code fence stays, held or not, since a check reads by it
# whether an added line is code. With the argument call, <file> is the text of a shell command that passes
# the body inline, so a line that <held> holds may end in the quote of its text and what follows it there: a
# flag, a number, a redirection, or an operator and the next command
unheld() {
	awk -v call="${3-}" '
	{ sub(/\r$/, "") }
	NR == FNR { held[$0]++; next }
	{
		line = $0
		for (i = 2; call && !(held[line] > 0) && i <= length($0); i++)
			if (substr($0, i) ~ /^["\047]([ \t]+[-0-9]|[ \t]*([;&|<>)]|$))/)
				line = substr($0, 1, i - 1)
		print (held[line]-- > 0 && line !~ /^[ \t]*(```|~~~)/ ? "" : $0)
	}' "$1" "$2"
}

# the body in <file> that an edit gives issue <number>, with the lines the issue already carries blank as unheld
# leaves them, <call> its argument call or empty; the whole file for no number or an issue GitHub does not answer
# with, and nothing for an empty file, GitHub unasked. <command>... asks GitHub: it is run with the path of the
# issue under its repository and the options of gh api, and picks the repository, the directory and the credential
issue_added() {
	local number=$1 file=$2 call=$3 current
	shift 3
	[ -s "$file" ] || return 0
	if [ -z "$number" ] || ! current=$("$@" "issues/$number" --jq .body 2> /dev/null); then
		cat "$file"
		return
	fi
	unheld <(printf '%s\n' "$current") "$file" "$call"
}

