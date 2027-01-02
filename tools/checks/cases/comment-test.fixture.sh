#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, the repository the range cases of comment-test.cases read: the tag base
# holds a Lua file with a header that names what the file defines and a comment of two lines, and each other tag one
# commit over it, named for what it does. The working tree is left at the tag added.
#
# Usage: bash tools/checks/cases/comment-test.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
mkdir lib .agents && git init -q -b master && echo 'vendored=^vendor/' > .agents/harness.conf || exit 1
printf -- '--\n-- SPDX-FileCopyrightText: (c) 2026 Ring Zero\n-- Reads LOG_DIR.\n--\n\nlocal LOG_DIR = "x"\n\n-- the first line\n-- the second\nlocal y = 2\n' > lib/y.lua
git add . && git commit -q -m base && git tag base || exit 1

# the tag <name>, over base, of what <change> makes of it
tagged() {
	git checkout -q base && eval "$2" && git add -A && git commit -q -m "$1" && git tag "$1" || exit 1
}
tagged code 'sed -i "s/local y = 2/local y = 3/" lib/y.lua'
tagged moved 'sed -i "/^-- the/d" lib/y.lua && printf "local z = 4\n\n-- the first line\n-- the second\nlocal y = 2\n" > lib/z.lua'
tagged year 'sed -i "s/2026/2026-2027/" lib/y.lua'
tagged edited 'sed -i "s/the second/the other/" lib/y.lua'
tagged large 'seq -f "local v%g = 0" 30000 > lib/z.lua'
tagged vendored 'mkdir vendor && printf -- "-- one\n-- two\nlocal w = 5\n" > vendor/v.lua'
tagged renamed 'git mv lib/y.lua lib/w.lua && printf -- "-- one\n-- two\nlocal w = 5\n" >> lib/w.lua'
tagged added 'printf -- "-- one\n-- two\nlocal w = 5\n" >> lib/y.lua'

