#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, as Claude Code keeps it beside the session's transcript <transcript>, the run of a decision's
# reader that read the packet of the item <ID> of <items> and answered <answer>, the JSON of its
# StructuredOutput, none where it is empty: what the cases that read a pass stand on, with no agent. The
# agent type is <type>, default the reader's.
#
# Usage: bash tools/checks/cases/reader-run.sh <transcript> <items> <ID> <answer> [<type>]

sum=$(bash "$(dirname "$0")/../decision-read.sh" --item "$2" "$3" | sha256sum | cut -c1-16)
runs=${1%.jsonl}/subagents/workflows/wf_1
mkdir -p "$runs" || exit 1
run=$(mktemp "$runs/agent-XXXXXX.jsonl") || exit 1
echo "{\"agentType\":\"${5:-harness-decision-reader}\"}" > "${run%.jsonl}.meta.json" || exit 1
jq -nc --arg packet "/session/read/$3-$sum.md" --arg answer "$4" '
	def call($name; $input): {type: "assistant", message: {content: [{type: "tool_use", name: $name, input: $input}]}};
	call("Read"; {file_path: $packet}), if $answer == "" then empty else call("StructuredOutput"; $answer | fromjson) end' > "$run"

