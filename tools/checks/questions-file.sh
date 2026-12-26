#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The decisions that wait on the maintainer live in /tmp/session-<name>/decisions.txt, the directory
# session-dir.sh names, which tools/decisions-render.sh writes from decisions-items.txt beside it
# (CONVENTIONS.md, *Deciding what to change*): several sessions run at once, and a decision laid out in a
# reply scrolls away in its terminal. Reads the turn that ends on <reply>, from the end of <transcript>
# to its last prompt, for each run of decisions-render.sh and each write of the file, a Write, an Edit or
# a MultiEdit of it or a Bash call that names it after a redirection, tee, sed -i, mv or cp, whose text
# is what it wrote; the render holds the layout of the items, and an item written and not rendered
# reaches no file. Names the first of three it finds and exits 1:
# - the options a write puts under a question with no ID;
# - in a turn that neither ran the render nor wrote the file, a reply that lays out a decision, a
#   recommendation beside two lettered options;
# - a choice the reply asks, where it names no ID that the file holds: a question that joins two courses with
#   or, instead of, ou or em vez de, a question that lettered options follow, or a recommendation beside two
#   lettered options.
# Silent where the transcript cannot be read and in a project that replaces the decision convention
# (project.sh). A reply already shown is not taken back, so a turn that wrote the file passes the second.
# A write by another route, a script or an interpreter, is not read.
#
# A choice is read by its words. A fenced block and a quoted line ask nothing, what a sentence holds in code,
# in quotes or in parentheses is not read, `ou seja` restates, and `or not` and `ou não` leave a yes or no
# question. A line settled.sh refuses is left to it, so it is refused once. A question of what the maintainer
# meant, which offers two readings, is taken for a choice. A transcript with no title names no directory of
# the session, and there a reply that names any ID passes.
#
# Usage: bash tools/checks/questions-file.sh <reply> <transcript>

. "$(dirname "$(readlink -f "$0")")/project.sh"
project_keeps decision || exit 0
. "$(dirname "$(readlink -f "$0")")/decision-lines.sh"

reply=$1
transcript=$2
[ -s "$reply" ] && [ -f "$transcript" ] || exit 0
checks=$(dirname "$(readlink -f "$0")")

file='/tmp/session-[^/[:space:]]+/decisions\.txt'
# a run of the render, by bash or sh or as the command itself, and not a read of it
render='(^|[;&|(]|(^|[[:space:];&|(/])(ba)?sh) *[^[:space:];&|]*decisions-render\.sh'

# the calls of the turn, since the last prompt
calls=$(bash "$checks/turn-calls.sh" "$transcript")
written=$(jq -r --arg file "$file" --arg render "$render" '.input |
	if (has("content") or has("new_string") or has("edits")) and (.file_path // "" | test("^" + $file + "$"))
	then [.content, .new_string, .edits[]?.new_string] | map(strings) | join("\n")
	elif .command // "" | test($render) then "the render"
	elif .command // "" | test("(>|\\btee\\b|\\bsed -i|\\bmv\\b|\\bcp\\b)[^;&|]*" + $file) then .command
	else empty end' 2> /dev/null <<< "$calls")

if [ -n "$written" ]; then
	# the line above each first option, where an item's ID and question stand
	lines=$(awk '/^[[:space:]]*\(?[Aa]\)/ && prev !~ /^[[:space:]]*D[0-9]+\./ { print prev } NF { prev = $0 }' <<< "$written")
	if [ -n "$lines" ]; then
		printf '%s\n' "$lines" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
		echo "$reply: the file of the decisions puts these options under a question with no ID; open each item with its ID and its question in one line, \"D<number>. <the question>\", then its options"
		exit 1
	fi
else
	lines=$(grep -iE "$recommendation" "$reply")
	if [ -n "$lines" ] && [ "$(grep -ciE "$option" "$reply")" -ge 2 ]; then
		printf '%s\n' "$lines" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
		echo "$reply: lays out a decision in a turn that wrote no /tmp/session-<name>/decisions.txt, the directory of the session; write each decision it asks in decisions-items.txt there, run tools/decisions-render.sh on the directory, and name the file and the IDs in the reply instead of listing them"
		exit 1
	fi
fi

# the numbers of the lines settled.sh refuses
refused=$(bash "$checks/settled.sh" "$reply" | at="$reply:" awk 'index($0, ENVIRON["at"]) == 1 {
	n = substr($0, length(ENVIRON["at"]) + 1); if (n ~ /^[0-9]+:/) print n + 0 }')
# the questions of the reply that ask a choice, a sentence each
asked=$(opt="$option" refused="$refused" awk '
	function choice(s,   t) {
		t = " " tolower(s) " "
		gsub(/[[:punct:][:space:]]+/, " ", t)
		gsub(/ (ou seja|ou n(ã|a)o|or not) /, " ", t)
		return t ~ / (or|ou|instead of|em vez de) /
	}
	function read(s) {
		if (s !~ /\?[*_]*[[:space:]]*$/)
			return
		sub(/^[[:space:]>#*_|-]+/, "", s)
		last = s
		if (choice(s))
			print s
	}
	# the sentences of a paragraph; the question it asks last is the one options below it answer
	function flush(   s) {
		s = paragraph
		paragraph = last = ""
		if (s == "")
			return
		while (match(s, /[.!?][*_]*[[:space:]]+/)) {
			read(substr(s, 1, RSTART + RLENGTH - 1))
			s = substr(s, RSTART + RLENGTH)
		}
		read(s)
		if (!options)
			above = last
	}
	BEGIN { n = split(ENVIRON["refused"], numbers); for (i = 1; i <= n; i++) skip[numbers[i]] = 1 }
	/^[[:space:]]*(```|~~~)/ { flush(); fenced = !fenced; next }
	fenced || /^[[:space:]]*>/ || NR in skip { flush(); next }
	/^[[:space:]]*$/ { flush(); next }
	tolower($0) ~ ENVIRON["opt"] {
		flush()
		if (above != "" && ++options == 2) {
			if (!choice(above))
				print above
			above = ""
			options = 0
		}
	}
	/^[[:space:]]*([-*+|]|#+|[0-9]+[.)])[[:space:]]/ { flush() }
	{
		line = $0
		gsub(/`[^`]*`/, "x", line)
		gsub(/"[^"]*"/, "x", line)
		while (sub(/\([^()]*\)/, "", line)) {}
		paragraph = paragraph " " line
	}
	END { flush() }' "$reply")
# a recommendation beside two lettered options asks one too, and gets here where the turn wrote the file
[ -n "$asked" ] || [ "$(grep -ciE "$option" "$reply")" -lt 2 ] || asked=$(grep -iE "$recommendation" "$reply")
[ -n "$asked" ] || exit 0

session=$(bash "$checks/session-dir.sh" "$transcript")
named=$(grep -oE '\bD[0-9]+\b' "$reply")
if [ -n "$named" ]; then
	[ -n "$session" ] || exit 0
	grep -qxF -f <(grep -oE '^D[0-9]+\.' "$session/decisions.txt" 2> /dev/null | tr -d .) <<< "$named" && exit 0
fi
printf '%s\n' "$asked" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
echo "$reply: asks him to choose and names no decision ID that ${session:-/tmp/session-<name>}/decisions.txt holds; the decisions that wait on him live in that file (CONVENTIONS.md, *Deciding what to change*): write the choice as an item of decisions-items.txt beside it, run tools/decisions-render.sh on the directory, and name the ID and the file in the reply"
exit 1

