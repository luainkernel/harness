#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The decisions that wait on the maintainer live in /tmp/session-<name>/decisions.txt, the directory
# session-dir.sh names, which tools/decisions-render.sh writes from decisions-items.txt beside it
# (CONVENTIONS.md, *Deciding what to change*): several sessions run at once, and a decision laid out in a
# reply scrolls away in its terminal, "assim nao preciso ficar scrollando o terminal". Reads the turn
# that ends on <reply>, from the end of <transcript> to its last prompt, for each write of the file or of
# its items, a Write, an Edit or a MultiEdit of one or a Bash call that names one after a redirection,
# tee, sed -i, mv or cp, and for each run of decisions-render.sh; what a write of decisions.txt wrote is
# the text of its call, and the render holds the layout of the items. Names the options a write of
# decisions.txt puts under a question with no ID, or, in a turn that wrote neither file nor ran the
# render, a reply that lays out a decision, a recommendation beside two lettered options, and exits 1;
# silent where the transcript cannot be read and in a project that replaces the decision convention
# (project.sh). A reply already shown is not taken back, so a turn that wrote the file passes.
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
items='/tmp/session-[^/[:space:]]+/decisions-items\.txt'
# a run of the render, by bash or sh or as the command itself, and not a read of it
render='(^|[;&|(]|(^|[[:space:];&|(/])(ba)?sh) *[^[:space:];&|]*decisions-render\.sh'

# the calls of the turn, since the last prompt
calls=$(bash "$(dirname "$(readlink -f "$0")")/turn-calls.sh" "$transcript")
written=$(jq -r --arg file "$file" --arg items "$items" --arg render "$render" '.input |
	(has("content") or has("new_string") or has("edits")) as $text |
	"(>|\\btee\\b|\\bsed -i|\\bmv\\b|\\bcp\\b)[^;&|]*" as $writes |
	if $text and (.file_path // "" | test("^" + $file + "$"))
	then [.content, .new_string, .edits[]?.new_string] | map(strings) | join("\n")
	elif ($text and (.file_path // "" | test("^" + $items + "$")))
		or (.command // "" | test($render) or test($writes + $items)) then "the items"
	elif .command // "" | test($writes + $file) then .command
	else empty end' 2> /dev/null <<< "$calls")

if [ -n "$written" ]; then
	# the line above each first option, where an item's ID and question stand
	lines=$(awk '/^[[:space:]]*\(?[Aa]\)/ && prev !~ /^[[:space:]]*D[0-9]+\./ { print prev } NF { prev = $0 }' <<< "$written")
	[ -n "$lines" ] || exit 0
	printf '%s\n' "$lines" | sed "s|^|$reply: |"
	echo "$reply: the file of the decisions puts these options under a question with no ID; open each item with its ID and its question in one line, \"D<number>. <the question>\", then its options"
	exit 1
fi

lines=$(grep -iE "$recommendation" "$reply")
[ -n "$lines" ] && [ "$(grep -ciE "$option" "$reply")" -ge 2 ] || exit 0
printf '%s\n' "$lines" | sed "s|^|$reply: |"
echo "$reply: lays out a decision in a turn that wrote no /tmp/session-<name>/decisions.txt, the directory of the session; write each decision it asks in decisions-items.txt there, run tools/decisions-render.sh on the directory, and name the file and the IDs in the reply instead of listing them"
exit 1

