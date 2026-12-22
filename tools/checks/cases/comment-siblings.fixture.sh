#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args case of comment-siblings.cases reads: a=b.lua, a
# block of two constants of which one carries a comment.
#
# Usage: bash tools/checks/cases/comment-siblings.fixture.sh <dir>

cd "$1" || exit 1
printf 'local N <const> = 3 -- a reason\nlocal M <const> = 4\n' > a=b.lua

