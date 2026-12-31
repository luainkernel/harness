#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the tree lua-style.cases reads for the lines a change adds: tree/,
# whose modules kept/mod.lua and added/mod.lua are committed with a parameter and a local of one letter,
# and uncommitted gain a line each, a local named for what it holds in the first and a local of one letter
# in the second; and carried/mod.lua and formatted/mod.lua, committed with a ("%d"):format(1) and an if that
# only clears a local, which gain an uncommitted line each, a call of string.format in the first and a second
# ("%d"):format in the second.
#
# Usage: bash tools/checks/cases/lua-style.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master tree && mkdir -p tree/kept tree/added || exit 1
for module in kept added; do
	printf 'local n = 1\n\nlocal function register(f, pc)\n\treturn pc\nend\n' > "tree/$module/mod.lua"
done
mkdir tree/carried tree/formatted || exit 1
for module in carried formatted; do
	printf 'local text = ("%%d"):format(1)\nif text and #text > 1 then text = nil end\n' > "tree/$module/mod.lua"
done
git -C tree add . && git -C tree commit -q -m base || exit 1
printf 'local more = string.format("%%d", 2)\n' >> tree/carried/mod.lua
printf 'local more = ("%%d"):format(2)\n' >> tree/formatted/mod.lua
printf 'local count = 2\n' >> tree/kept/mod.lua
printf 'local m = 2\n' >> tree/added/mod.lua
# c=d.lua, a local of one letter, and a=b/, two scripts that share a block, each name one awk reads as an
# assignment
printf 'local m = 2\n' > c=d.lua
mkdir a=b || exit 1
for script in x y; do
	printf 'local %s = 1\nlocal first = run("gh issue edit --body-file one")\nlocal second = run("gh issue edit --body-file two")\nlocal third = run("gh issue edit --body-file six")\nlocal fourth = run("gh issue edit --body-file ten")\n' "$script$script" > "a=b/$script.lua"
done

