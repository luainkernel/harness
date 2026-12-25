#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A merge often unblocks the next piece of work: a turn whose own calls merged a pull request (merges.sh) and
# launched nothing, no Workflow and no Agent call that ran, says why, or the work waits for the maintainer to
# ask. The reply names a run in flight, no room for another run on the machine, or nothing left that waits on
# nobody, in Portuguese or English, and not only in what it quotes (unquoted.sh); where the queue key of the
# project's .agents/harness.conf names a file, a reason passes only in a turn that read it, by a Read, Grep or
# Bash call that named it and printed something. Names each merge and exits 1. Not read: a merge an agent of a
# workflow ran, and whether the reason is true.
#
# Usage: bash tools/checks/merge-idle.sh <reply> <transcript>

dir=$(dirname "$(readlink -f "$0")")
. "$dir/commands.sh"
. "$dir/turn.sh"
. "$dir/merges.sh"
. "$dir/flight.sh"
. "$dir/unquoted.sh"

reply=$1 transcript=$2
[ -s "$reply" ] && [ -f "$transcript" ] || exit 0

room='\b(sem|nenhuma|n(ã|a)o (h(á|a)|tem|sobra)( mais)?) (vaga|espa(ç|c)o)|\bvagas? (est(á|a|ão|ao) )?(ocupad|cheia|lotad)|\bvagas? est(á|a|ão|ao) com\b'
room+='|\b(m(á|a)quina|host|carga|load)\b[^.!?;]*\b(chei|lotad|ocupad|carregad|sobrecarregad|full|busy|loaded|acima|al(é|e)m|maior|alt[ao]|past|above|over|high)'
room+='|\bno (more )?(room|free slot|slot)\b|\b(both|all( the)?) slots\b'
none='\b(nada|nenhum(a)?)\b[^.!?;,]*\b(pront[oa]s?|sem esper|espera cumprida|livre|desbloquead|lan(ç|c)(ar|á?vel))'
none+='|\b(tud[oa]|todos?|todas?|o (resto|restante)|os demais|as demais)\b[^.!?;]*\b(espera[m]?|aguarda[m]?|depende[m]?)\b'
none+='|\b(nothing|no (other |further )?(item|task|work|block|issue)s?)\b[^.!?;,]*\b(ready|unblocked|left|waits? (on|for) nobody|to (launch|take|start))'
none+='|\b(everything|all|the rest)\b[^.!?;]*\b(wait|block|depend)'

turn_open < <(jq -nc --arg path "$transcript" '{transcript_path: $path}') || exit 0
merged=$(merges)
[ -n "$merged" ] || exit 0
! turn calls | jq -c 'select((.name | IN("Workflow", "Agent", "Task")) and (.error | not))' | grep -q . || exit 0

queue=$(project_conf queue "${CLAUDE_PROJECT_DIR:-.}")
was_read=1
[ -z "$queue" ] || was_read=$(turn calls | jq -c --arg file "$queue" 'select((.name | IN("Read", "Grep", "Bash"))
	and (.error | not) and .result != ""
	and ([.input | .. | strings | splits("[[:space:]\"\u0027=<>;|&()]+")] | any(. == $file or endswith("/" + $file))))' |
	head -n 1)
prose=$(unquoted "$reply")
[ -n "$was_read" ] && { grep -qiE "$room|$none" <<< "$prose" || grep -qiE "$flight" <<< "$(affirmed <<< "$prose")"; } && exit 0

printf '%s\n' "$merged" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
said="$reply: merged a pull request and launched nothing; launch what the merge unblocked, or say why none was: no room for another run on the machine, a run in flight, or nothing left that waits on nobody"
[ -z "$queue" ] || said+=", in a turn that read the queue in $queue"
echo "$said"
exit 1

