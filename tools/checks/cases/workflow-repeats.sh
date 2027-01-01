#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs tools/checks/workflow-repeats.sh over the tool call on the standard input, as the hook of
# workflow-repeats.cases: it exits 2, which a case reads as a block, where the hook wrote on its standard error
# or the context it adds does not match the extended regex $WANT, so a case that sets WANT and wants inject
# asserts what the notice says.
#
# Usage: bash tools/checks/cases/workflow-repeats.sh < <hook input>

err=$(mktemp) || exit 1
trap 'rm -f "$err"' EXIT
out=$(bash "$(dirname "$0")/../workflow-repeats.sh" 2> "$err") || exit
[ ! -s "$err" ] || exit 2
[ -z "$out" ] || [ -z "${WANT-}" ] ||
	jq -r '.hookSpecificOutput.additionalContext' <<< "$out" | grep -qE -- "$WANT" || exit 2
printf '%s' "$out"

