#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints each heading or bold label of an issue's body that names a solution. A solution is the maintainer's to
# settle, and an implementer would take one written in the body for the spec (.agents/skills/pr-prep/issues.md, the
# solution rule). Takes text files, exits 1 where it prints and is silent otherwise. It reads nothing where the
# replaces key names solution (project.sh): the key in TARGET_REPLACES, which pr-body-guard.sh sets to that of the
# repository the body is written to, else the key of the project it runs in. A fenced block is not read, nor a
# solution said in a sentence, which the body's reader and the session weigh. The line that opens a decision's
# recommendation with its ID and letter, the form CONVENTIONS.md gives one (decision-lines.sh), is not printed.
# pr-body-guard.sh runs it on what a write adds to an issue body.
#
# Usage: bash tools/checks/solution.sh <file>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
project_replaced solution <<< "${TARGET_REPLACES-$(project_conf replaces)}" && exit 0
. "$(dirname "$(readlink -f "$0")")/decision-lines.sh"

# the first word of a heading or a bold label, one a list item opens with among them, past a heading's number
# and bold marks and past an article
heading='#{1,6}[[:space:]]+([0-9]+[.)][[:space:]]+)?(\*\*)?'
label='(([-*+]|[0-9]+[.)])[[:space:]]+)?\*\*'
part="^ {0,3}($heading|$label)((the|a|an)[[:space:]]+)?"
words='fix(es)?|changes?|solutions?|propos(als?|ed)|designs?|implementation|approach(es)?'
words="$words|recommend(ations?|ed)?|prefer(red|ences?)?|suggest(ions?|ed)?"

status=0
for file in "$@"; do
	hits=$(awk '/^ {0,3}(```|~~~)/ { fenced = !fenced } { print fenced ? "" : $0 }' < "$file" |
		grep -niE "$part($words)([^[:alpha:]]|\$)" |
		grep -viE "^[0-9]+:${recommendation#^}.*\bD[0-9]+ ?[A-E]([^[:alpha:]]|\$)")
	[ -z "$hits" ] && continue
	printf '%s\n' "$hits" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
	echo "$file: names a solution; state the need, the contract and the requirements, and an API the maintainer settled under an Update: line (.agents/skills/pr-prep/issues.md)"
	status=1
done
exit $status

