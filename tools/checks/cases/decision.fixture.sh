#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args case of decision.cases reads: a=b.md, a decision
# whose answer to its merit does not say who uses the path.
# Beside them named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/decision.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" || exit 1
printf 'Decision D1: which lock the walk takes.\n\nD1A) the mutex\nD1B) the spinlock\n\n\360\237\224\216 defect: refused whole: A; a run reproduced it\nRecommendation: D1 B, because over A it takes no sleep.\n' > a=b.md

