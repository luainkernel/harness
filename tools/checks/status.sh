#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names a message to the session that asks where the work stands, "status" or "andamento", in
# Portuguese or English, so the reply to it is told what a status holds.
# Prints "status" for such a message, nothing otherwise.
#
# Usage: bash tools/checks/status.sh <file>

[ -f "$1" ] || exit 0
grep -qiwE 'status|andamento' "$1" && echo status
exit 0

