#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what tldr.cases reads: a=b.md, a long reply whose TL;DR runs
# past five lines.
#
# Usage: bash tools/checks/cases/tldr.fixture.sh <dir>

cd "$1" || exit 1
{ echo 'TL;DR'; printf 'line %d of the summary\n' 1 2 3 4 5 6 7; echo; printf 'line %d of the detail\n' {1..20}; } > a=b.md

