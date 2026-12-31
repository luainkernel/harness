#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the scripts workflow-effort-guard.cases launches by scriptPath:
# review.js and implement.js as the harness carries them, and wrapper.js, which nests the review and spells
# its github inside the script, and held, a checkout whose agents key holds its agents to sonnet at high.
#
# Usage: bash tools/checks/cases/workflow-effort-guard.fixture.sh <dir>

skills=$(cd "$(dirname "$0")/../../../.agents/skills" && pwd) || exit 1
cd "$1" || exit 1
mkdir review-pr implement-issue
cp "$skills/review-pr/review.js" review-pr/ && cp "$skills/implement-issue/implement.js" implement-issue/ || exit 1
printf "return await workflow({ scriptPath: '/h/.agents/skills/review-pr/review.js' }, { github: 'o/r' })\n" > wrapper.js
git init -q held && mkdir held/.agents && echo 'agents=sonnet high' > held/.agents/harness.conf

