#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs tools/usage.sh over the transcripts cases/usage.fixture.sh writes and compares what it prints with
# cases/usage.tables, which holds, under each line `$ [HARNESS_LANG=<value>] usage.sh <arguments>`, what those
# arguments print, in the project of the fixture or, under `usage.sh@<project>`, in the one of that name:
# what it counts rests on what Claude Code writes in a transcript, and no verdict of cases.sh reads a table.
# Prints each case whose tables differ, with the diff, and a count, and exits 1 when one differs.
#
# Usage: bash tools/checks/usage-cases.sh

dir=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
bash "$dir/cases/usage.fixture.sh" "$scratch" > /dev/null 2>&1 || { echo "usage.fixture.sh: fails"; exit 1; }
awk -v cases="$scratch/" '/^\$ (HARNESS_LANG=[a-z]+ )?usage\.sh/ { n++; print > (cases n ".args"); next } n { print > (cases n ".tables") }' \
	"$dir/cases/usage.tables"
wrong=0
total=0
for args in "$scratch"/*.args; do
	read -ra words < "$args"
	case=${args%.args}
	lang=()
	[[ ${words[1]} == usage.sh* ]] || { lang=("${words[1]}"); words=("${words[@]:1}"); }
	where=${words[1]#usage.sh}
	where=${where#@}
	(cd "$scratch/${where:-project}" && env -u HARNESS_LANG "CLAUDE_CONFIG_DIR=$scratch/config" "${lang[@]}" bash "$dir/../usage.sh" "${words[@]:2}") > "$case.got" 2>&1
	total=$((total + 1))
	diff "$case.tables" "$case.got" > "$case.diff" && continue
	echo "$(< "$args"): wrong tables"
	cat "$case.diff"
	wrong=$((wrong + 1))
done
echo "usage-cases: $((total - wrong)) of $total"
[ $wrong -eq 0 ]

