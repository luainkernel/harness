#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the transcripts send-guard.cases reads: a session's, s.jsonl,
# and beside it under s/subagents/workflows/wf_1/ three agents' of a workflow, waiting, whose run's
# journal.jsonl holds no result for it, done, whose result it holds, and failed, whose failure it holds,
# and under s/subagents/ that of an agent the session launched itself, own.
#
# Usage: bash tools/checks/cases/send-guard.fixture.sh <dir>

run=$1/s/subagents/workflows/wf_1
mkdir -p "$run" || exit 1
printf '{"type":"user","message":{"role":"user","content":"go"}}\n' > "$1/s.jsonl"
for agent in waiting done failed; do
	printf '{"type":"user","message":{"role":"user","content":"the prompt"}}\n' > "$run/agent-$agent.jsonl"
done
cp "$run/agent-done.jsonl" "$1/s/subagents/agent-own.jsonl"
printf '%s\n' '{"type":"launched"}' \
	'{"type":"started","key":"v2:1","agentId":"waiting","label":"implement:113","phase":"Implement"}' \
	'{"type":"started","key":"v2:2","agentId":"done","label":"review:113","phase":"Review"}' \
	'{"type":"result","key":"v2:2","agentId":"done","result":{"ready":true}}' \
	'{"type":"started","key":"v2:3","agentId":"failed","label":"build:113","phase":"Build"}' \
	'{"type":"failed","key":"v2:3","agentId":"failed","marksFollowers":true}' > "$run/journal.jsonl"

