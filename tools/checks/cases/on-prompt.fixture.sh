#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the transcripts on-prompt.cases reads: past.jsonl, whose last
# request carried 400000 tokens of context, and under.jsonl, whose last carried 100000.
#
# Usage: bash tools/checks/cases/on-prompt.fixture.sh <dir>

for transcript in past:400000 under:100000; do
	jq -nc --argjson context "${transcript#*:}" '{type: "assistant", message: {model: "claude-opus-5-5",
		usage: {input_tokens: 10, cache_creation_input_tokens: 990, cache_read_input_tokens: ($context - 1000)}}}' \
		> "$1/${transcript%:*}.jsonl" || exit 1
done

