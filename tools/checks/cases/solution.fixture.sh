#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what solution.cases reads: replaced/, a repository whose
# .agents/harness.conf replaces the solution rule.
#
# Usage: bash tools/checks/cases/solution.fixture.sh <dir>

git init -q "$1/replaced" && mkdir "$1/replaced/.agents" && printf 'replaces=solution\n' > "$1/replaced/.agents/harness.conf"

