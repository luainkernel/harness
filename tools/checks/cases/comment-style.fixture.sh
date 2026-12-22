#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args case of comment-style.cases reads: a=b.lua, a line
# that carries a second comment.
#
# Usage: bash tools/checks/cases/comment-style.fixture.sh <dir>

cd "$1" || exit 1
printf 'local function f()\n\t-- why\n\tlocal cmd = 1 -- and why\nend\n' > a=b.lua

