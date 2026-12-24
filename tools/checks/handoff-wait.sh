#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The session a clear starts obeys the hand-off, so a wait on the maintainer it carries holds the work
# until he asks, the next item of a queue he already ordered among it. A wait on him
# is a decision the file of the decisions holds by its ID (CONVENTIONS.md, *Deciding what to change*).
# Reads the hand-off, a phrase quoted or code left out, for a line that says a step waits for his OK
# or his go with no ID `D<number>` on it, names each, and exits 1. It reads no limit written with no word of
# his, and is silent in a project that replaces the decision convention (project.sh).
#
# Usage: bash tools/checks/handoff-wait.sh <hand-off>

. "$(dirname "$(readlink -f "$0")")/project.sh"
project_keeps decision || exit 0

handoff=$1
[ -s "$handoff" ] || exit 0

dele='(ok|aval|vai|sinal verde) (dele|do maintainer)\b'
his="(his|the maintainer.s) (ok|go|go-ahead)\\b"
wait="\\b(com|s(o|ó) com|(esper|aguard|depend)[a-z]*( d| pel)?) ?(o )?$dele|\\b((a?wait(s|ing)?|pending|hold(s|ing)?)( for| on)?|(only )?with|needs) $his"

lines=$(sed -E 's/`[^`]*`//g; s/"[^"]*"//g; s/[*_]//g; s/.*\bD[0-9]+\b.*//' "$handoff" | grep -niE "$wait") || exit 0
printf '%s\n' "$lines" | at="$handoff:" awk '{ print ENVIRON["at"] $0 }'
echo "$handoff: says a step waits for the maintainer's word with no decision's ID, and the session that continues would hold it; work he ordered is written as the step to launch first, and a real question takes its ID in the file of the decisions"
exit 1

