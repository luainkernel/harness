#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Hands tools/checks/merge-idle.sh the reply and the transcript of the Stop input on the standard input, as
# on-stop.sh does, and exits 2, the verdict block, where the check refuses the reply.
#
# Usage: bash tools/checks/cases/merge-idle.sh < <Stop input>

input=$(cat)
reply=$(mktemp) || exit 1
trap 'rm -f "$reply"' EXIT
jq -r '.last_assistant_message // empty' <<< "$input" > "$reply"
bash "$(dirname "$0")/../merge-idle.sh" "$reply" "$(jq -r .transcript_path <<< "$input")" || exit 2

