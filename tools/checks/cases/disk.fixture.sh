#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what disk.cases reads: a repository whose directory, and the
# directory of its one worktree, hold a space and a backslash, and du.sh, which a case sources to stop
# disk.sh where it sizes a directory that is not there or that of the main checkout.
#
# Usage: bash tools/checks/cases/disk.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master 'main \t repo' && cd 'main \t repo' || exit 1
git commit -q --allow-empty -m base && touch .main && git worktree add -q -b wt '../w \t t' || exit 1
printf 'du() { [ -d "${@: -1}" ] && [ ! -e "${@: -1}/.main" ] || kill -TERM $$; command du "$@"; }\n' > ../du.sh

