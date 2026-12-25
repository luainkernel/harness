#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the project merge-idle.cases names as queued/: a repository whose
# .agents/harness.conf names QUEUE.md as its queue.
#
# Usage: bash tools/checks/cases/merge-idle.fixture.sh <dir>

cd "$1" || exit 1
git init -q queued && mkdir queued/.agents && echo queue=QUEUE.md > queued/.agents/harness.conf

