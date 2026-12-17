#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the transcripts on-batch.cases reads, each the thread of one
# turn as a request leaves it, the context of its requests in tokens after the name: before.jsonl,
# whose last request is the one under the hand-off limit, crossed.jsonl, whose last is the first past
# it and the one before Claude Code's window, near 367k, later.jsonl, which the window's request ends,
# split.jsonl, whose crossing request is written as the two lines a text and a tool call make, and
# compacted.jsonl, a compaction away from a context past the limit and a crossing after it.
#
# Usage: bash tools/checks/cases/on-batch.fixture.sh <dir>

request() {
	jq -nc --arg id "$1" --argjson context "$2" '{type: "assistant", message: {id: $id, model: "claude-opus-5-5",
		usage: {input_tokens: 10, cache_creation_input_tokens: 990, cache_read_input_tokens: ($context - 1000)}}}'
}

prompt='{"type":"user","message":{"role":"user","content":"go"}}'
{
	echo "$prompt"
	request m1 250000
	request m2 290000
} > "$1/before.jsonl" || exit 1
{
	cat "$1/before.jsonl"
	request m3 340000
} > "$1/crossed.jsonl" || exit 1
{
	cat "$1/crossed.jsonl"
	request m4 380000
} > "$1/later.jsonl" || exit 1
{
	cat "$1/before.jsonl"
	request m3 340000
	request m3 340000
} > "$1/split.jsonl" || exit 1
{
	request m1 399000
	echo '{"type":"system","subtype":"compact_boundary","compactMetadata":{"preTokens":399000,"postTokens":40000}}'
	request m2 290000
	request m3 310000
} > "$1/compacted.jsonl" || exit 1
exit 0

