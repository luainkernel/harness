#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A call the conventions settle is made, not handed to the maintainer: a finding goes to an issue, and
# the reply says its number. "Decisão: o ponto cego do crash-guard.sh vira issue?" asked him twice
# what the review's filing stage does unasked, and "gravo o `Update:` do groomer na #2118?" asked him,
# a fourth time, to post what an implement-issue run returns, which he ordered posted always, as he
# ordered every post on 2026-11-27. "Posso lançar a #882 agora?" asked him for the next item of a queue
# he had ordered, the hand-off carried the question as a wait, and he found the session with nothing
# running: "ja devia ter lancado". Takes text files, a reply among them; prints each decision line
# that asks one of the first two and each line with no decision's ID that asks the third, and exits 1.
#
# Usage: bash tools/checks/settled.sh <file>...

settled='(decis(a|ã)o|decision):.*\b(vira(r)?|abr(e|ir|o)|registr(a|ar|o)|file|open)\b( (uma|um|an?|the))? (issue|issues)\b'
# the Update a run returns is named in code, `Update:`, so this reads the line with its code; a post
# is any, asked as a verb before its object or the question mark, since the noun, `-X POST` and a
# hyphen's name, review-post-guard, ask nothing
posted='(decis(a|ã)o|decision):.*(\b(grav(a|ar|o)|append|write)\b.*\b(update|label)\b|(^|[^-[:alnum:]_])(post(a|ar|o)?|publi(ca|car|co|sh))( (o|a|os|as|um|uma|the|this|these|that|it|them|an?|agora|now|j(a|á))\b|[[:space:]]*(\?|$)))'
launched='\b(posso|devo|quer que eu)( j(a|á)| agora)? (lan(c|ç)|dispar)(ar|o|e)\b[^?]*\?|(^|[.;:!?] +)(lan(c|ç)o|disparo)\b[^.!?]*\?|\b((may|can|shall|should) i|want me to)( now)? (launch|dispatch)\b[^?]*\?'

status=0
# names the lines of <file> that ask <pattern>, <drop> the sed -E expression that takes out what is
# talked about and not said, a phrase quoted or code, and says <why> each is not asked
name() {
	local file=$1 drop=$2 pattern=$3 why=$4 asks
	asks=$(sed -E "$drop" "$file" | grep -niE "$pattern") || return
	printf '%s\n' "$asks" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
	echo "$file: $why"
	status=1
}

for file in "$@"; do
	[ -f "$file" ] || continue
	name "$file" 's/`[^`]*`//g; s/"[^"]*"//g; s/[*_]//g' "$settled" \
		"asks whether to file a finding, which the conventions settle; file it and say its number"
	name "$file" 's/"[^"]*"//g; s/[*_`]//g' "$posted" \
		"asks whether to post, which the maintainer ordered done with no OK of his on the text; post it"
	name "$file" 's/`[^`]*`//g; s/"[^"]*"//g; s/[*_]//g; s/.*\bD[0-9]+\b.*//' "$launched" \
		"asks whether to launch; an item of the queue he ordered is launched in this turn, and the reply says so, and work nobody ordered is a decision with its ID"
done
exit $status

