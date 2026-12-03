#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the projects on-start.cases starts sessions in: <dir>, whose
# scratch/handoff/ holds a hand-off, and empty/, which holds none.
#
# Usage: bash tools/checks/cases/on-start.fixture.sh <dir>

mkdir -p "$1/scratch/handoff" "$1/empty" && echo "D1 waits" > "$1/scratch/handoff/4242-s.md"

