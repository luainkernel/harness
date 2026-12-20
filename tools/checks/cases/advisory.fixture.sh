#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the workspace of workspace.sh that advisory.cases runs in, whose
# .agents/harness.conf and project's name own as a check of their own advisory.sh runs: the workspace's
# own.sh prints nothing, and project-wt's prints that it ran. Beside it, adv, a checkout whose second commit
# adds an AGENTS.md with a bullet that names nothing of the project and whose keys name no check.
#
# Usage: bash tools/checks/cases/advisory.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
(. "$cases/workspace.sh" "$1") || exit 1
cd "$1" || exit 1
printf 'advisory=own\n' | tee -a workspace/.agents/harness.conf >> workspace/project/.agents/harness.conf
mkdir -p workspace/tools/checks project-wt/tools/checks || exit 1
printf 'exit 0\n' > workspace/tools/checks/own.sh
printf 'echo "own: the check of the project ran"\n' > project-wt/tools/checks/own.sh

git init -q -b master adv && cd adv || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git remote add origin https://github.com/example/proj
echo base > README.md && git add README.md && git commit -q -m 'lesson: start' || exit 1
printf '* A lesson about the kernel that holds for any project.\n' > AGENTS.md
git add AGENTS.md && git commit -q -m 'lesson: add a rule' || exit 1

