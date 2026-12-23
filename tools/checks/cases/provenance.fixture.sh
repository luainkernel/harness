#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts provenance.cases runs the check in:
#   harness  a checkout of luainkernel/harness, whose rules each hold a committed line that names an issue:
#            old.md with a clean line staged after it, added.md with a line that names another staged, and
#            unstaged.md with one in the working tree alone; new.md, staged, is not in the commit
#   other    a checkout of example/proj, whose AGENTS.md has a line that names an issue staged
#
# Usage: bash tools/checks/cases/provenance.fixture.sh <dir>

dir=$1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master "$dir/harness" && cd "$dir/harness" || exit 1
git remote add origin https://github.com/luainkernel/harness
mkdir -p .agents/rules && cd .agents/rules || exit 1
for rule in old added unstaged; do echo '* A lesson #12 taught.' > $rule.md; done
git add . && git commit -q -m base || exit 1
echo '* A lesson that names nothing.' >> old.md
echo '* A lesson #13 taught.' >> added.md
echo '* A lesson #14 taught.' > new.md
git add . && echo '* A lesson #15 taught.' >> unstaged.md || exit 1

git init -q -b master "$dir/other" && cd "$dir/other" || exit 1
git remote add origin https://github.com/example/proj
echo '# Project' > AGENTS.md && git add . && git commit -q -m base || exit 1
echo '* A lesson #12 taught.' >> AGENTS.md && git add .

