#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what questions-file.cases reads, under a name that holds a | and a &: a
# reply that lays out a decision; turn.jsonl, a turn that wrote no file, and wrote.jsonl, one that wrote a
# decisions.txt whose options stand under a question with no ID; and named.sh.
#
# Usage: bash tools/checks/cases/questions-file.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" && cd "$1" || exit 1
printf 'A) the mutex\nB) the spinlock\nRecommendation: D1 B, because over A it takes no sleep.\n' > 'a|&.md'
: > turn.jsonl
{
	printf '{"type":"user","message":{"content":"go"}}\n'
	printf '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Write","input":{%s}}]}}\n' \
		'"file_path":"/tmp/session-cases/decisions.txt","content":"Which lock?\nA) the mutex\nB) the spinlock\n"'
} > wrote.jsonl

