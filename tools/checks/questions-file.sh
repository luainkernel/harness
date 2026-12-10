#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The decisions that wait on the maintainer live in /tmp/<repository>-decisoes.txt, each item opening
# with its ID and its question in one line (CONVENTIONS.md, *Deciding what to change*): several sessions
# run at once, and a decision laid out in a reply scrolls away in its terminal, "assim nao preciso
# ficar scrollando o terminal". Reads the turn that ends on <reply>, from the end of <transcript> to its
# last prompt, for each write of such a file, a Write, an Edit or a MultiEdit of it or a Bash call that
# names it after a redirection, tee, sed -i, mv or cp, and what it wrote is the text of that call.
# Names the options a write puts under a question with no ID, or, in a turn that wrote no such file, a
# reply that lays out a decision, a recommendation beside two lettered options, and exits 1; silent
# where the transcript cannot be read and in a project that replaces the decision convention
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
file='/tmp/[^/[:space:]]+-decisoes\.txt'

# the input of each tool call since the last prompt, a prompt being an entry the maintainer typed and
# not a tool's result, a note of Claude Code's, a compaction's summary or a subagent's prompt
calls=$(tac "$transcript" | jq -cR 'fromjson? |
	if .type == "user" and (.isCompactSummary | not) and (.isMeta | not) and (.isSidechain | not)
		and (.message.content | type == "string" or (map(.type?) | index("text") and (index("tool_result") | not)))
	then "prompt"
	else select(.type == "assistant") | .message.content[]? | select(.type? == "tool_use") | .input end' 2> /dev/null |
	awk '$0 == "\"prompt\"" { exit } 1')
written=$(jq -r --arg file "$file" '
	if (has("content") or has("new_string") or has("edits")) and (.file_path // "" | test("^" + $file + "$"))
	then [.content, .new_string, .edits[]?.new_string] | map(strings) | join("\n")
	elif .command // "" | test("(>|\\btee\\b|\\bsed -i|\\bmv\\b|\\bcp\\b)[^;&|]*" + $file) then .command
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
echo "$reply: lays out a decision in a turn that wrote no /tmp/<repository>-decisoes.txt, <repository> the name of the repository on GitHub; write each decision it asks there, its ID and its question in one line, its options a line each and the recommendation with its reason, and name the file and the IDs in the reply instead of listing them"
exit 1

