#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A reply that names an issue or a pull request by its number alone, `#12` or `owner/repo#12`, leaves
# the maintainer to look up what it is, so every id comes with what it names. A number is described as
# `what it is (#12)` or `what it is: #12`, with two words or more before it on its line; as `#12 (what
# it is)`, `#12: what it is`, a dash in place of the colon, or `#12, "its title"`; as a list item or a
# heading that opens on it and goes on; as a table cell that opens on it and goes on, or a row whose
# other cell says what it is; and as a number the reply described before. A run, `#12, #13 and #14`, is
# described as one. A word is a token of letters, each part of a compound name, as links.sh, counting,
# and a token with a digit, a SHA, a version or a run's id, is none. Fenced blocks, quoted lines and
# URLs are not read, nor a number in a code span or in double quotes, which mention it. A heuristic: it
# counts words and cannot tell what they say. Takes text files, a reply; prints each line that holds a
# number named alone and exits 1. on-stop.sh hands one such reply back a session, since a reply written again
# costs the whole context read again.
#
# Usage: bash tools/checks/bare-codes.sh <reply>...

status=0
for file in "$@"; do
	[ -f "$file" ] || continue
	bare=$(awk '
		# the words of <t>, the numbers and the punctuation left out
		function words(t,    token, part, m, i, j, n) {
			gsub(id, " ", t)
			gsub(/—|–|→/, " ", t)
			gsub(/[][,;:!?()|+=<>*"`\047\\{}$&%@^~#]/, "", t)
			m = split(t, token)
			for (i = 1; i <= m; i++) {
				if (token[i] ~ /[0-9]/)
					continue
				for (j = split(token[i], part, /[.\/_-]/); j > 0; j--)
					if (part[j] != "")
						n++
			}
			return n + 0
		}

		BEGIN {
			id = "([A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)?)?#[0-9]+"
			# what may stand before the first number after a colon, and between two numbers of a run
			lead = "((a|o|as|os|the|da|do|na|no|à|ao)[ \t]+)?((PR|issue)[ \t]+)?"
			gap = "^([ \t]*[,/+&]|[ \t]+(e|and|ou|or|a|to))+[ \t]*" lead "$"
			colon = "^[ \t]*(:|—|–| -)"
		}

		/^[ \t]*(```|~~~)/ { fenced = !fenced; next }
		fenced || /^[ \t]*>/ { next }

		{
			s = $0
			gsub(/\]\([^)]*\)/, "", s)
			gsub(/https?:\/\/[^] )>]+/, "", s)
			gsub(/\[|\]|\*\*|__/, "", s)
			gsub(/“|”/, "\"", s)
			# the words of code and of quoted text stay, the numbers in them go
			rest = s
			s = ""
			while (match(rest, /`[^`]*`|"[^"]*"/)) {
				span = substr(rest, RSTART, RLENGTH)
				gsub(/#[0-9]+|\|/, " ", span)
				s = s substr(rest, 1, RSTART - 1) span
				rest = substr(rest, RSTART + RLENGTH)
			}
			s = s rest

			n = off = 0
			rest = s
			while (match(rest, id)) {
				from = off + RSTART
				off = from + RLENGTH - 1
				rest = substr(s, off + 1)
				if (rest !~ /^[A-Za-z_]/) {
					start[++n] = from
					end[n] = off
				}
			}

			bare = 0
			for (first = 1; first <= n; first = last + 1) {
				for (last = first; last < n && substr(s, end[last] + 1, start[last + 1] - end[last] - 1) ~ gap;)
					last++
				before = substr(s, 1, start[first] - 1)
				after = substr(s, end[last] + 1)

				t = before
				open = gsub(/\(/, "", t)
				closed = gsub(/\)/, "", t)
				described = (open > closed || before ~ "(:|—|–| -)[ \t]*" lead "$") && words(before) >= 2
				if (!described && (match(after, /^[ \t]*\([^)]*\)/) || match(after, /^,?[ \t]*("[^"]*"|`[^`]*`)/)))
					described = words(substr(after, 1, RLENGTH)) >= 2
				# a list item, a heading or a table cell that opens on the number and goes on
				if (!described && before ~ /(^[ \t]*([-*+]|[0-9]+[.)]|#+)[ \t]+|\|[ \t]*)$/) {
					t = after
					sub(/\|.*/, "", t)
					described = words(t) >= 2
				}
				if (!described) {
					# `#12: what it is`, past a parenthesis it closes or one that follows it
					t = after
					sub(/^[ \t]*\)/, "", t)
					sub(/^[ \t]*\([^)]*\)/, "", t)
					described = sub(colon, "", t) && words(t) >= 2
				}
				if (!described && s ~ /^[ \t]*\|/) {
					cells = split(s, cell, "|")
					at = split(before, head, "|")
					for (i = 1; i <= cells; i++)
						if (i != at && words(cell[i]) >= 2)
							described = 1
				}

				for (k = first; k <= last; k++) {
					tok = substr(s, start[k], end[k] - start[k] + 1)
					num = tok
					sub(/.*#/, "", num)
					repo = tok
					sub(/#.*/, "", repo)
					sub(/.*\//, "", repo)
					if (described) {
						seen[num] = 1
						of[repo "#" num] = 1
					} else if (repo == "" ? !(num in seen) : !((repo "#" num) in of || ("#" num) in of))
						bare = 1
				}
			}
			if (bare)
				printf "%d:%s\n", FNR, substr($0, 1, 160)
		}' < "$file")
	[ -n "$bare" ] || continue
	printf '%s\n' "$bare" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
	echo "$file: names an issue or a pull request by its number alone; say what it is where the reply first names it, \"what it is (#12)\" or \"#12: what it is\""
	status=1
done
exit $status

