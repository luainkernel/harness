#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints each tool call of the turn that ends <transcript>, a JSON object a line, its `name` and its
# `input`, read from the end of the transcript back to its last prompt: an entry the maintainer typed,
# and not a tool's result, a note of Claude Code's, a compaction's summary or a subagent's prompt.
# Prints nothing where the transcript cannot be read.
#
# Usage: bash tools/checks/turn-calls.sh <transcript>

tac "$1" 2> /dev/null | jq -cR 'fromjson? |
	if .type == "user" and (.isCompactSummary | not) and (.isMeta | not) and (.isSidechain | not)
		and (.message.content | type == "string" or (map(.type?) | index("text") and (index("tool_result") | not)))
	then "prompt"
	else select(.type == "assistant") | .message.content[]? | select(.type? == "tool_use") | {name, input} end' 2> /dev/null |
	awk '$0 == "\"prompt\"" { exit } 1'

