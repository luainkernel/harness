#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs tools/security-packet.sh with the words of the first line of <file> in the repository it runs in, or in its
# directory PACKET_FROM, and exits 1, naming each, where its output, kept in a file, lacks a string of a later line of
# <file>.
#
# Usage: bash tools/checks/cases/security-packet.sh <file>

read -ra words < "$1"
# in a file, as security-review.js keeps the packet
out=$(mktemp) || exit 2
trap 'rm -f "$out"' EXIT
program=$(cd "$(dirname "$0")/../.." && pwd)/security-packet.sh
(cd "${PACKET_FROM:-.}" && bash "$program" "${words[@]}") > "$out" 2>&1
status=0
while IFS= read -r want; do
	grep -qaF -- "$want" "$out" || { echo "lacks $want"; status=1; }
done < <(tail -n +2 "$1"; echo)
exit $status

