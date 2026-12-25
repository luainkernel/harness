#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints each tool call of the turn that ends <transcript>, a JSON object a line, its `name` and its
# `input`, read through turn.sh from the end of the transcript back to its last prompt: an entry the
# maintainer typed, and not a tool's result, a note of Claude Code's, a compaction's summary or a subagent's
# prompt. Prints nothing where the transcript cannot be read.
#
# Usage: bash tools/checks/turn-calls.sh <transcript>

. "$(dirname "$(readlink -f "$0")")/turn.sh"
turn_open prompt < <(jq -nc --arg path "$1" '{transcript_path: $path}') || exit 0
turn calls | jq -c '{name, input}'

