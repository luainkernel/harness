#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A turn ends on a wait for a run in flight only once nothing it holds is ready: a session the
# maintainer left ended its turn on "the suite of one pull request is running" with an issue free to
# launch, and he wrote "vc ta errando constantemente isso.. sempre ficando ocioso.. isso deve ser
# corrigido". Reads the reply's last paragraph, its quotes and code dropped, for a run in flight, a
# wait on one or the wake-up it waits for; names a reply that ends on one and exits 1.
#
# Usage: bash tools/checks/idle.sh <reply>

reply=$1
[ -f "$reply" ] || exit 0

flight='\b(rodando|em (andamento|execução|voo|curso)|running|in (flight|progress))\b'
wait='\b(aguard|esper|wait|await)[a-z]* .*\b(suite|ci|run|workflow|build|review|revisão|agente?|notifica|task|tarefa|ciclo|cycle|teste?s?)'
wake='\b(quando|assim que|when|once)\b.*\b(termin|volt|retorn|acab|pass|return|finish|complet)'

# the last paragraph: a wait quoted, or in code, is one talked about, not one the turn ends on
awk '/^[[:space:]]*$/ { gap = 1; next } gap { para = ""; gap = 0 } { para = para $0 "\n" } END { printf "%s", para }' "$reply" |
	sed -E 's/`[^`]*`//g; s/"[^"]*"//g' | grep -qiE "$flight|$wait|$wake" || exit 0
echo "$reply: ends the turn on a wait for a run in flight; before the stop, launch, in parallel with what runs, each item of the hand-off or of the reply whose wait is met, an issue whose blocker merged, a pull request whose CI passed, a run that returned, and say in the reply the wait each item left has"
exit 1

