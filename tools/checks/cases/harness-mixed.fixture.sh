#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository harness-mixed.cases reads, a project's: one commit
# each, at a tag of its name, that moves a file of lib/ into tools/ (out), one of tools/ into lib/ (in),
# one inside tools/ (within), and that changes a file of tools/ whose name git quotes beside one of lib/
# (quoted), and that adds a file of lib/ beside tools/checks/copyright-exempt (exempted).
#
# Usage: bash tools/checks/cases/harness-mixed.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master . && mkdir lib tools || exit 1
for file in lib/out.lua tools/in.sh tools/within.sh lib/a.c tools/é.sh; do
	printf 'the %s line of a file that a move leaves as it was\n' first second third > "$file"
done
git add lib tools && git commit -q -m base || exit 1
move() {
	git mv "$2" "$3" && git commit -q -m "$1" && git tag "$1"
}
move out lib/out.lua tools/out.lua && move in tools/in.sh lib/in.sh && move within tools/within.sh tools/moved.sh || exit 1
echo more >> lib/a.c && echo more >> tools/é.sh && git add lib/a.c tools/é.sh && git commit -q -m quoted && git tag quoted || exit 1
mkdir tools/checks && echo 'lib/b.json' > tools/checks/copyright-exempt && echo '{}' > lib/b.json &&
	git add lib/b.json tools/checks/copyright-exempt && git commit -q -m exempted && git tag exempted

