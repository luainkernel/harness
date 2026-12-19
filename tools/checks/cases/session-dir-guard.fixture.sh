#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the transcripts session-dir-guard.cases reads: alpha.jsonl, a
# session retitled, whose last title is alpha, and untitled.jsonl, one /rename never named.
#
# Usage: bash tools/checks/cases/session-dir-guard.fixture.sh <dir>

dir=$1
printf '%s\n' '{"type":"user","message":{"role":"user","content":"go"}}' \
	'{"type":"custom-title","customTitle":"beta"}' \
	'{"type":"custom-title","customTitle":"alpha"}' > "$dir/alpha.jsonl" || exit 1
printf '%s\n' '{"type":"user","message":{"role":"user","content":"go"}}' > "$dir/untitled.jsonl"

