#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what long-answer.cases reads: a reply of 31 lines under a name that holds
# a | and a &, a transcript of a turn that wrote no file, and named.sh.
#
# Usage: bash tools/checks/cases/long-answer.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" && cd "$1" || exit 1
printf 'line %s\n' $(seq 31) > 'a|&.md'
: > turn.jsonl

