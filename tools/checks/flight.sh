#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks that read in a reply that a run is in flight, idle.sh and queue-idle.sh:
# the words a reply says it in, a pattern of grep -iE, and `affirmed`, which prints its standard input with each
# of them that a negation denies taken out, as in `nada em voo` and `nothing is running`.

flight='\b(rodando|em (andamento|execução|voo|curso)|running|in (flight|progress))\b'

# a negation and up to three words of its clause; `no` alone is Portuguese for `in the`, as `no run`
affirmed() {
	sed -E "s/\b((nada|nenhuma?|nothing)( +[^ .!?;,:]+){0,3}|no (runs?|workflows?)( (is|are))?) +$flight//gI"
}

