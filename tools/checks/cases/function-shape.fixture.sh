#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository function-shape.cases reads: ab.c, committed, and beside it
# a[b].c, untracked, whose name is a pattern ab.c matches, with a function of 34 lines, and a=b.c, a copy of it.
#
# Usage: bash tools/checks/cases/function-shape.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master . && echo 'int ab;' > ab.c && git add ab.c && git commit -q -m base || exit 1
{ printf 'static int long_one(int n)\n{\n'; printf '\tn += %d;\n' {1..33}; printf '\treturn n;\n}\n'; } > 'a[b].c'
cp 'a[b].c' a=b.c

