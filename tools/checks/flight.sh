#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks that read in a reply that a run is in flight, idle.sh, queue-idle.sh, merge-idle.sh and
# orders.sh, or that an item waits, next-idle.sh and orders.sh: `flight` and `waits`, the words a reply says each
# in, patterns of grep -iE, and `affirmed`, which prints its standard input with each word of `flight` that a
# negation denies or a past tense ends taken out, as in `nada em voo`, `nothing is running` and `o que estava rodando`.

flight='\b(rodando|em (andamento|execução|voo|curso)|running|in (flight|progress))\b'
waits='\bD[0-9]+\b|\b(esper|aguard|a?wait|blocked\b|bloquead|depend)|\b(quando|assim que|when|once)\b'

# `no` takes its noun, since `no host` is Portuguese for `on the host`
affirmed() {
	sed -E "s/\b((nada|nenhuma?|nothing)( +[^ .!?;,:]+){0,3}|no (runs?|workflows?)( (is|are))?|estavam?|was|were) +$flight//gI"
}

