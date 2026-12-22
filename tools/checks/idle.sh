#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A turn the maintainer is away for ends only on his decision: a session he had left ended its turn on
# "the suite of one pull request is running" with an issue free to launch, and he wrote "vc ta errando
# constantemente isso.. sempre ficando ocioso.. isso deve ser corrigido"; another ended on "Nao ha
# outro item pronto agora" with the open issues of its backlog unread, and he wrote "vc ja tinha que
# ter corrigido isso.. eh um problema grave". Reads the reply's last paragraph, its quotes and code
# dropped, for his decision, and for a run in flight, a wait on one or the wake-up it waits for, which
# a wait on his decision alone does not name; names a reply that ends on anything else and exits 1,
# unless the transcript shows the session running the two workflows the implement-issue skill, *Launching agents*, lets it run
# at once, where it can launch nothing more and the rewrite would only say so again.
#
# Usage: bash tools/checks/idle.sh <reply> [<transcript>]

reply=$1 transcript=$2
[ -s "$reply" ] || exit 0

flight='\b(rodando|em (andamento|execução|voo|curso)|running|in (flight|progress))\b'
wait='\b(aguard|esper|wait|await)[a-z]* .*\b(suite|ci|run|workflow|build|review|revisão|agente?|notifica|task|tarefa|ciclo|cycle|teste?s?)'
wake='\b(quando|assim que|when|once)\b.*\b(termin|volt|retorn|acab|pass|return|finish|complet)'
decision='\bD[0-9]+\b|\b(sua|your|his) (decis|call)|decis(ã|a)o (é |e )?sua'
# a line that opens a recommendation, as decision.sh reads one, ends a decision brought to him
recommendation="^[[:space:]>*-]*(\*\*)?((recommendation|recomenda(ç|c)(ã|a)o)(\*\*)?:|recomendo([^[:alpha:]]|$))"

# the last paragraph: a wait quoted, or in code, is one talked about, not one the turn ends on
last=$(awk '/^[[:space:]]*$/ { gap = 1; next } gap { para = ""; gap = 0 } { para = para $0 "\n" } END { printf "%s", para }' < "$reply" |
	sed -E 's/`[^`]*`//g; s/"[^"]*"//g')
# a decision answered, "D1 B", reported taken or said to be none waits on nothing of his
last=$(sed -E "s/\bD[0-9]+ [A-E]\b//g; s/\b(foi|por|was|n(ã|a)o (pede|precisa de|exige)|nenhuma|needs no|is not)( a| the)? ($decision)//gI" <<< "$last")
grep -qiE "$flight|$wait|$wake" <<< "$last" || ! grep -qiE "$decision|$recommendation" <<< "$last" || exit 0
# the runs the session launched whose end, a notification or its stop, has not reached it
[ -f "$transcript" ] && [ "$(grep -E 'Workflow launched in background|<task-notification>|Successfully stopped task' "$transcript" |
	jq -r 'if .type == "queue-operation" and .operation == "enqueue" then .content
		elif .type == "user" then .message.content[]? | select(.type? == "tool_result") | .content | strings
		else empty end | capture("^(Workflow launched in background\\. Task ID: (?<run>[a-z0-9]+)|<task-notification>\\s*<task-id>(?<end>[a-z0-9]+)|\\{\"message\":\"Successfully stopped task: (?<stop>[a-z0-9]+))") |
		if .run then "+ " + .run else "- " + (.end // .stop) end' 2> /dev/null |
	awk '$1 == "+" { runs[$2] } $1 == "-" { delete runs[$2] } END { n = 0; for (run in runs) n++; print n }')" -ge 2 ] && exit 0
echo "$reply: ends a turn of the maintainer's absence on more than a wait on his decision; before the stop, launch, in parallel with what runs and within the bound the implement-issue skill, *Launching agents*, sets on what runs at once, each item of the hand-off or of the reply whose wait is met, an issue whose blocker merged, a pull request whose CI passed, a run that returned, and where none is ready, read the open issues of the repositories the session works on and launch the unblocked ones it can take (implement-issue), of the harness only those its budget in the implement-issue skill, *Launching agents*, lets in, or say in the reply why none can be taken, the bound or the budget reached among the reasons; say the wait each item left has"
exit 1

