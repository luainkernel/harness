#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Reads the part $PART of the turn as a Stop hook that sources tools/checks/turn.sh does, from the Stop
# input on the standard input, or in the file $INPUT where it is set, with `turn_open $FROM`. Prints what
# it read after `read: `, so that an empty part prints too, where that is not $WANT: a case of turn.cases is
# silent on the part it names and injects any other; `closed` stands for a turn_open that fails.
#
# Usage: bash tools/checks/cases/turn.sh < <Stop input>

. "$(dirname "$0")/../turn.sh"
[ -z "${INPUT-}" ] || exec < "$INPUT"
if turn_open "${FROM-}"; then got=$(turn "$PART"); else got=closed; fi
[ "$got" = "$WANT" ] || printf 'read: %s\n' "$got"

