#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A turn that names the session's own next item as ready takes it: a session answered a status
# question, named the update of its guides as "minha próxima tarefa" with nothing waiting, and ended the
# turn, and the maintainer asked "pq nao disparou a continuacao do trabalho?". Reads the reply, its
# fenced blocks and quoted lines left out, for a line that names its next item, "o próximo trabalho",
# "the next task", "agora faço", and does not say what the item waits for, a decision's ID, "espera",
# "aguardo", "waiting", "blocked", "depende", or the event it starts at, "quando", "once"; names each
# such line and exits 1 where the turn took no step, a Write, an Edit, a Workflow, an Agent or a
# Monitor call, or a shell call run in the background or that commits, pushes or writes to GitHub. A
# transcript that cannot be read holds no step.
#
# Usage: bash tools/checks/next-idle.sh <reply> [<transcript>]

reply=$1 transcript=$2
[ -s "$reply" ] || exit 0

next='pr(ó|o)xim(a|o) (tarefa|trabalho|item|passo)|\bnext (task|item|work|step)\b|\b(agora|em seguida) (eu )?(fa(ç|c)o|come(ç|c)o|escrevo|abro|disparo|lan(ç|c)o)\b'
blocked='\bD[0-9]+\b|\b(esper|aguard|a?wait|blocked\b|bloquead|depend)|\b(quando|assim que|when|once)\b'

# a line quoted, or in a fenced block, is one talked about
lines=$(awk '/^[[:space:]]*```/ { fenced = !fenced; next } !fenced && !/^[[:space:]]*>/' < "$reply" |
	grep -iE "$next" | grep -viE "$blocked")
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

