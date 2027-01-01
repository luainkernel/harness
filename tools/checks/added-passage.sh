#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each passage a change adds to a Markdown file that sessions load as instructions, which each session
# that loads it pays for: an AGENTS.md, a CLAUDE.md, a CONVENTIONS.md, or a file under the rules, the skills
# or the agents of .agents/ or .claude/, but their cases. A passage is the lines of a hunk that holds more
# letters than it replaces, so a cut and a rewrap add none. Neither side of that count holds a line the change
# both removes and adds, which it moves; a row of a table, an index entry, unless the change adds a table; a
# line that is an @ import alone, as claude-md.sh writes it; or a copyright line.
#
# Prints `<file>:<line>: added-passage: ...` for the first line of each passage, and exits 1 when there is one.
# Reads the working tree against CHECK_BASE (default HEAD), and with CHECK_STAGED=1 the index; any other file
# is skipped silently, so callers can pass any path. on-edit.sh hands a finding back at the edit, pre-commit
# refuses the commit unless PASSAGE_OK=1 says each passage was judged, and advisory.sh lists them for the
# review.
#
# Heuristic: it counts letters, so a new passage written over a longer one passes, and the review reads it.
#
# Usage: [CHECK_BASE=origin/master] [CHECK_STAGED=1] bash tools/checks/added-passage.sh <file>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

status=0
base=${CHECK_BASE:-HEAD}
for file; do
	# an edit through a link of .claude/ changes the file it names, and the link holds no text
	[ ! -h "$file" ] || file=$(readlink -f "$file")
	dir=$(dirname "$file")
	top=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null) || continue
	path=/$(git -C "$dir" rev-parse --show-prefix)${file##*/}
	[[ $path =~ /(AGENTS|CLAUDE|CONVENTIONS)\.md$|/\.(agents|claude)/(rules|skills|agents)/.*\.md$ && $path != */cases/* ]] || continue
	if git -C "$dir" rev-parse -q --verify "$base" > /dev/null 2>&1 &&
	   { [ -n "$CHECK_STAGED" ] || git -C "$dir" ls-files --error-unmatch ":(literal)${file##*/}" > /dev/null 2>&1; }; then
		diff=$(filediff "$file" ${CHECK_STAGED:+--cached} "$base")
	else
		diff=$(plaindiff "$dir" --no-index -U0 /dev/null "./${file##*/}")
	fi

	# the file's diff, with the text emptied of each line the change moves, of each @ import and copyright line, and,
	# unless the change adds a table, of each table row, so that grown counts no letters in them
	lines=$(awk '
		function text(s) { s = substr(s, 2); gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
		/^diff / { hunk = 0; next }
		/^@@/ { hunk = 1; if (NR != FNR) print; next }
		!hunk { next }
		{ sign = substr($0, 1, 1); t = text($0) }
		NR == FNR {
			if (sign == "-") gone[t]
			else if (sign == "+") { come[t]; if (t ~ /^\|[ \t:|-]*-[ \t:|-]*$/) table = 1 }
			next
		}
		{
			moved = sign == "+" ? t in gone : t in come
			aside = t ~ /^@[^ \t]+$/ || t ~ /SPDX-FileCopyrightText/ || !table && t ~ /^\|/
			print sign (moved || aside ? "" : t)
		}' <(plaindiff "$top" ${CHECK_STAGED:+--cached} -M -U0 "$base"; echo) <(printf '%s\n' "$diff") |
		grown | awk '$1 != previous + 1 { said = 0 } !said && $2 { print $1; said = 1 } { previous = $1 }')
	for line in $lines; do
		printf '%s:%d: added-passage: keep it only where a session would do otherwise without it and no other file says it. Else it goes where its reader is, in the header of the file it speaks of, the rule of its kind of file, the skill of its step or a check, with at most a table row here\n' "$file" "$line"
		status=1
	done
done
exit $status

