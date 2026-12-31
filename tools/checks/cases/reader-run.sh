#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the run of a decision's reader where Claude Code keeps it, beside the session's transcript
# <transcript>, so a case reads a pass with no agent run: the run reads the packet of the item <ID> of <items>
# and answers <answer>, the JSON of its StructuredOutput, or nothing where <answer> is empty. Writes that
# packet too, in read/ beside <items>, under the name decision-packet.sh gives it and holding the item alone.
# The agent type is <type>, default the reader's.
#
# Usage: bash tools/checks/cases/reader-run.sh <transcript> <items> <ID> <answer> [<type>]

sum=$(bash "$(dirname "$0")/../decision-read.sh" --sum "$2" "$3")
packet=$(dirname "$2")/read/$3-$sum.md
mkdir -p "$(dirname "$packet")" && bash "$(dirname "$0")/../decision-read.sh" --item "$2" "$3" > "$packet" || exit 1
runs=${1%.jsonl}/subagents/workflows/wf_1
mkdir -p "$runs" || exit 1
run=$(mktemp "$runs/agent-XXXXXX.jsonl") || exit 1
echo "{\"agentType\":\"${5:-harness-decision-reader}\"}" > "${run%.jsonl}.meta.json" || exit 1
jq -nc --arg packet "/session/read/${packet##*/}" --arg answer "$4" '
	def call($name; $input): {type: "assistant", message: {content: [{type: "tool_use", name: $name, input: $input}]}};
	call("Read"; {file_path: $packet}), if $answer == "" then empty else call("StructuredOutput"; $answer | fromjson) end' > "$run"

