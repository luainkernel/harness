#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the workspace of workspace.sh that advisory.cases runs in, whose
# .agents/harness.conf and project's name own as a check of their own advisory.sh runs: the workspace's
# own.sh prints nothing, and project-wt's prints that it ran.
#
# Usage: bash tools/checks/cases/advisory.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
(. "$cases/workspace.sh" "$1") || exit 1
cd "$1" || exit 1
printf 'advisory=own\n' | tee -a workspace/.agents/harness.conf >> workspace/project/.agents/harness.conf
mkdir -p workspace/tools/checks project-wt/tools/checks || exit 1
printf 'exit 0\n' > workspace/tools/checks/own.sh
printf 'echo "own: the check of the project ran"\n' > project-wt/tools/checks/own.sh

