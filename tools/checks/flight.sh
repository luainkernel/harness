#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks that read in a reply that a run is in flight, idle.sh, queue-idle.sh, merge-idle.sh and
# orders.sh, or that an item waits, next-idle.sh and orders.sh: `flight` and `waits`, the words a reply says each
# in, patterns of grep -iE; `goes_on`; and `affirmed`, which prints its standard input with each word of `flight`
# that a negation denies or a past tense ends taken out, as in `nada em voo`, `nothing is running` and `o que
# estava rodando`, and each wait a negation denies, as in `nada mais espera você` and `no longer blocked`; and
# `continues`, the hand-off a session continues.

flight='\b(rodando|em (andamento|execução|voo|curso)|running|in (flight|progress))\b'
holds='\b(esper|aguard|a?wait|blocked\b|bloquead|depend)'
waits="\bD[0-9]+\b|$holds|\b(quando|assim que|when|once)\b"

# sets `continued`, the hand-off on-start.sh named, `continues <path>`, in the transcript <file>, and `said`,
# what the session said and called, one text a line; fails unless `said` names the hand-off, by its file name,
# since a call made after a cd spells no path
continues() {
	continued=$(grep -m 1 -oE 'continues [^ "\\]*/handoff/[^ "\\]*\.md' "$1" 2> /dev/null | head -n 1 | cut -d ' ' -f 2-)
	[ -s "$continued" ] || return
	said=$(jq -r 'select(.type == "assistant" and (.isSidechain | not)) | .message.content[]? |
		if .type == "text" then .text elif .type == "tool_use" then .input | tostring else empty end' "$1" 2> /dev/null)
	[[ $said == *"${continued##*/}"* ]]
}

# `no` takes its noun, since `no host` is Portuguese for `on the host`
affirmed() {
	local nothing='(nada|nenhuma?|nothing)( +[^ .!?;,:]+){0,3}'
	sed -E -e "s/\b($nothing|no (runs?|workflows?)( (is|are))?|estavam?|was|were) +$flight//gI" \
		-e "s/\b($nothing|n(ã|a)o( +est(á|a))?( +mais)?|not|no longer|sem) +$holds//gI"
}

# whether the reply in <file> leaves work going on: a run it says is in flight, or the clear notice, which names
# the runs and leaves the rest to the hand-off
goes_on() {
	grep -qiE "THE SESSION CAN BE CLEARED|$flight" <(affirmed < "$1")
}

