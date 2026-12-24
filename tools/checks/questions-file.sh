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
# reaches no file. Names the options a write puts under a question with no ID, or, in a turn that neither
# ran the render nor wrote the file, a reply that lays out a decision, a recommendation beside two
# lettered options, and exits 1; silent where the transcript cannot be read and in a project that
# replaces the decision convention (project.sh). A reply already shown is not taken back, so a turn that
# wrote the file passes. A write by another route, a script or an interpreter, is not read.
#
# Usage: bash tools/checks/questions-file.sh <reply> <transcript>

. "$(dirname "$(readlink -f "$0")")/project.sh"
project_keeps decision || exit 0

reply=$1
transcript=$2
[ -s "$reply" ] && [ -f "$transcript" ] || exit 0

# the lines decision.sh reads as a recommendation and as an option
recommendation='^[[:space:]>*-]*(\*\*)?((recommendation|recomenda(ç|c)(ã|a)o)(\*\*)?:|recomendo([^[:alpha:]]|$))'
option='^[[:space:]>*-]*(\*\*)?(\(?[a-e]\)|op(c|ç)(a|ã)o [a-e1-9]|option [a-e1-9])'
file='/tmp/session-[^/[:space:]]+/decisions\.txt'
# a run of the render, by bash or sh or as the command itself, and not a read of it
render='(^|[;&|(]|(^|[[:space:];&|(/])(ba)?sh) *[^[:space:];&|]*decisions-render\.sh'

# the calls of the turn, since the last prompt
calls=$(bash "$(dirname "$(readlink -f "$0")")/turn-calls.sh" "$transcript")
written=$(jq -r --arg file "$file" --arg render "$render" '.input |
	if (has("content") or has("new_string") or has("edits")) and (.file_path // "" | test("^" + $file + "$"))
	then [.content, .new_string, .edits[]?.new_string] | map(strings) | join("\n")
	elif .command // "" | test($render) then "the render"
	elif .command // "" | test("(>|\\btee\\b|\\bsed -i|\\bmv\\b|\\bcp\\b)[^;&|]*" + $file) then .command
	else empty end' 2> /dev/null <<< "$calls")

if [ -n "$written" ]; then
	# the line above each first option, where an item's ID and question stand
	lines=$(awk '/^[[:space:]]*\(?[Aa]\)/ && prev !~ /^[[:space:]]*D[0-9]+\./ { print prev } NF { prev = $0 }' <<< "$written")
	[ -n "$lines" ] || exit 0
	printf '%s\n' "$lines" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
	echo "$reply: the file of the decisions puts these options under a question with no ID; open each item with its ID and its question in one line, \"D<number>. <the question>\", then its options"
	exit 1
fi

lines=$(grep -iE "$recommendation" "$reply")
[ -n "$lines" ] && [ "$(grep -ciE "$option" "$reply")" -ge 2 ] || exit 0
printf '%s\n' "$lines" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
echo "$reply: lays out a decision in a turn that wrote no /tmp/session-<name>/decisions.txt, the directory of the session; write each decision it asks in decisions-items.txt there, run tools/decisions-render.sh on the directory, and name the file and the IDs in the reply instead of listing them"
exit 1

