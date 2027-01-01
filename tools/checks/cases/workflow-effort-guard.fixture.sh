#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the scripts workflow-effort-guard.cases launches by scriptPath:
# review.js, security-review.js, implement.js and post.js as the harness carries them, the copies Claude Code keeps of
# a run's review.js, security-review.js and implement.js, wrapper.js, which nests the review and spells its github
# inside the script, opus-wrapper.js, which nests it on opus, and held, a checkout whose agents key names sonnet at high.
#
# Usage: bash tools/checks/cases/workflow-effort-guard.fixture.sh <dir>

skills=$(cd "$(dirname "$0")/../../../.agents/skills" && pwd) || exit 1
cd "$1" || exit 1
mkdir review-pr implement-issue pr-prep
cp "$skills/review-pr/review.js" review-pr/ && cp "$skills/implement-issue/implement.js" implement-issue/ &&
	cp "$skills/pr-prep/post.js" pr-prep/ && cp review-pr/review.js review-pr-wf_1.js &&
	cp implement-issue/implement.js implement-issue-wf_1.js &&
	cp "$skills/review-pr/security-review.js" review-pr/ && cp review-pr/security-review.js security-review-wf_1.js || exit 1
printf "return await workflow({ scriptPath: '/h/.agents/skills/review-pr/review.js' }, { github: 'o/r', model: 'opus' })\n" > opus-wrapper.js
printf "return await workflow({ scriptPath: '/h/.agents/skills/review-pr/review.js' }, { github: 'o/r' })\n" > wrapper.js
git init -q held && mkdir held/.agents && echo 'agents=sonnet high' > held/.agents/harness.conf

