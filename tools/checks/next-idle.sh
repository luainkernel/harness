#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A turn that names the session's own next item as ready takes it: a turn that ends there, with nothing
# waiting, leaves the work stopped until the maintainer asks. Reads the reply a sentence at a time, its fenced
# blocks, quoted lines and text in double quotes or backticks left out.
# A sentence that names its next item, `o próximo trabalho`, `the next task`, `agora faço`, says in it or in
# the one after it on the line what the item waits for, a decision's ID, `espera`, `aguardo`, `waiting`,
# `blocked`, `depende`, or the event it starts at, `quando`, `once`: a wait an earlier sentence gives is
# another item's. One that says neither is refused where the turn took no step, a Write, an Edit, a Workflow,
# an Agent or a Monitor call, or a shell call run in the background or that commits, pushes or writes to
# GitHub. A transcript that cannot be read holds no step.
# A sentence that puts off work under way to his answer, `sigo depois da sua resposta`, `I resume once you
# answer`, is refused whatever the turn did, unless it names the decision's ID: a question holds the step it
# asks about, and the rest goes on.
# Names each such sentence and exits 1.
#
# Usage: bash tools/checks/next-idle.sh <reply> [<transcript>]

. "$(dirname "$(readlink -f "$0")")/unquoted.sh"
. "$(dirname "$(readlink -f "$0")")/flight.sh"

reply=$1 transcript=$2
[ -s "$reply" ] || exit 0

next='pr(ó|o)xim(a|o) (tarefa|trabalho|item|passo)|\bnext (task|item|work|step)\b|\b(agora|em seguida) (eu )?(fa(ç|c)o|come(ç|c)o|escrevo|abro|disparo|lan(ç|c)o)\b'

resumes='\b(sigo|continuo|retomo|prossigo|(go|going|carry|keep) on|continue|resume|proceed)\b'
answered='\b(depois|ap(ó|o)s|assim que|quando|after|once|when)\b.*\b(sua (resposta|confirma(ç|c)(ã|a)o|palavra)|voc(ê|e) (responde|confirma)r?|your (answer|reply|word|confirmation)|you (answer|reply|confirm))\b'

# each sentence, a tab and the one after it on its line
sentences=$(unquoted "$reply" | awk '{
		gsub(/\t/, " ")
		gsub(/[.!?][*_)]*[[:space:]]+/, "&\n")
		n = split($0, part, "\n")
		for (i = 1; i <= n; i++)
			print part[i] "\t" part[i + 1]
	}')
put_off=$(cut -f 1 <<< "$sentences" | grep -iE "$resumes.*$answered|$answered.*$resumes" | grep -vE '\bD[0-9]+\b')
if [ -n "$put_off" ]; then
	printf '%s\n' "$put_off" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
	echo "$reply: puts off work under way to the maintainer's answer; a question holds the one step it asks about, so go on with the rest in this turn, or name by its ID the decision the work waits for"
	exit 1
fi
named=$(grep -iE "^[^"$'\t'"]*($next)" <<< "$sentences")
# a wait is read with the denied ones taken out, and the sentence is printed as the reply has it
lines=$(paste <(cut -f 1 <<< "$named") <(affirmed <<< "$named") | grep -viE $'\t'".*($waits)" | cut -f 1)
[ -n "$lines" ] || exit 0
# gh api sends a field, -f, -F or --input, as POST unless the method says GET, and a GraphQL query reads
step=$(bash "$(dirname "$(readlink -f "$0")")/turn-calls.sh" "$transcript" | jq -r '
	select((.name | IN("Write", "Edit", "MultiEdit", "NotebookEdit", "Workflow", "Agent", "Monitor"))
		or (.name == "Bash" and (.input.run_in_background == true or (.input.command // "" |
			test("\\bgit\\b[^;&|]* (commit|push)\\b|\\bgh\\b[^;&|]* (issue|pr|release|label|workflow|run) (create|comment|edit|merge|close|reopen|review|ready|delete|upload|run|rerun|cancel|enable|disable)\\b|\\bgh api\\b[^;&|]* (-X|--method)[ =]?(POST|PATCH|PUT|DELETE)\\b")
			or (test("\\bgh api\\b[^;&|]* (-f|-F|--field|--raw-field|--input)[ =]")
				and (test("\\bgh api\\b[^;&|]* (-X|--method)[ =]?GET\\b|\\bgh api graphql\\b") | not))
			or test("\\bgh api graphql\\b[^;&|]*\\bmutation\\b")))))
	| .name' 2> /dev/null | head -n 1)
[ -z "$step" ] || exit 0
printf '%s\n' "$lines" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
echo "$reply: names the session's own next item as ready, and the turn took no step of it; an item that waits on nobody is taken in the same turn, so start it before the stop, or say on its line what it waits for"
exit 1

