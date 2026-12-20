#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the session transcripts stop-guard.cases reads, each a few
# messages of the session's thread, the run b7k2 launched in the first: asked.jsonl, a question that
# names it and the maintainer's answer; unanswered.jsonl, the same question with no answer after it;
# unasked.jsonl, a reply that names the run and asks nothing, and a message of his; vague.jsonl, his
# "we finish the implementation but not the review", which names no run; ordered.jsonl, his message
# that names the run and says to stop it; other.jsonl, a question that names another run; sidechain.jsonl,
# a question of a subagent's thread and his answer; and result.jsonl, a question and a tool result,
# which is no message of his; killed.jsonl, a question that names the process 4242
# and the pattern suite.sh, and his answer; and para.jsonl, his message that names the run beside the
# Portuguese "para", a preposition and no order; and unnamed.jsonl, his order to stop "the review", which
# names no run.
#
# Usage: bash tools/checks/cases/stop-guard.fixture.sh <dir>

dir=$1
mkdir -p "$dir" || exit 1
user() { jq -nc --arg t "$1" '{type: "user", message: {role: "user", content: $t}}'; }
reply() { jq -nc --arg t "$1" --argjson side "${2:-false}" '{type: "assistant", isSidechain: $side, message: {role: "assistant", content: [{type: "text", text: $t}]}}'; }
result() { jq -nc '{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t", content: "ok"}]}}'; }
launched='Workflow launched in background. Task ID: b7k2'
question='The review b7k2 has run 16 turns and read 1.36M tokens; stopping it loses them, and left alone it writes its findings. Stop it?'

{ user "implement #500"; reply "$launched"; reply "$question"; user "yes, stop it"; } > "$dir/asked.jsonl"
{ user "implement #500"; reply "$launched"; reply "$question"; } > "$dir/unanswered.jsonl"
{ user "implement #500"; reply "Stopping b7k2 now."; user "ok"; } > "$dir/unasked.jsonl"
{ user "implement #500"; reply "$launched"; user "vamos terminar a implementacao, mas nao vamos fazer a revisao"; } > "$dir/vague.jsonl"
{ user "implement #500"; reply "$launched"; user "pare o b7k2"; } > "$dir/ordered.jsonl"
{ user "implement #500"; reply "The review c9d1 runs. Stop it?"; user "yes"; } > "$dir/other.jsonl"
{ user "implement #500"; reply "$question" true; user "yes"; } > "$dir/sidechain.jsonl"
{ user "implement #500"; reply "$question"; result; } > "$dir/result.jsonl"
{ user "run the suite"; reply "The suite run, process 4242 (suite.sh), hangs after 40 minutes; killing it loses that run, and left alone it holds the host. Kill it?"; user "yes"; } > "$dir/killed.jsonl"
{ user "implement #500"; reply "$launched"; user "mantem o b7k2 para depois"; } > "$dir/para.jsonl"
{ user "implement #500"; reply "$launched"; user "pare a revisao"; } > "$dir/unnamed.jsonl"

