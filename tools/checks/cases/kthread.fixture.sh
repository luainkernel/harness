#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees kthread.cases reads: tree/, whose .agents/harness.conf
# names lib/ and tests/ as its code, lib/linux/ as generated and tests/vendor/ as vendored, with a script
# under tests/ whose while loop polls shouldstop and pauses nowhere, one whose repeat loop does, one that
# pauses in its loop, one that pauses through a function of its own, and the loop again in a generated
# file, a vendored one and one outside the code key; and bare/, whose conf names no code, holding the loop.
#
# Usage: bash tools/checks/cases/kthread.fixture.sh <dir>

cd "$1" || exit 1
for tree in tree bare; do
	git init -q -b master "$tree" && mkdir -p "$tree/.agents" "$tree/tests/vendor" "$tree/lib/linux" "$tree/examples" || exit 1
done
printf 'code=^(lib|tests)/\ngenerated=^lib/linux/\nvendored=^tests/vendor/\n' > tree/.agents/harness.conf
printf '# no code\n' > bare/.agents/harness.conf
printf 'while not thread.shouldstop() do\n\tcount = count + 1\nend\n' > tree/tests/spin.lua
printf 'repeat\n\tcount = count + 1\nuntil thread.shouldstop()\n' > tree/tests/until.lua
printf 'while not thread.shouldstop() do\n\tcount = count + 1\n\tlinux.schedule(10)\nend\n' > tree/tests/pause.lua
printf 'local function nap()\n\tlinux.schedule(10)\nend\n\nwhile not thread.shouldstop() do\n\tnap()\nend\n' > tree/tests/helper.lua
for file in tests/vendor/spin.lua lib/linux/spin.lua examples/spin.lua; do cp tree/tests/spin.lua "tree/$file"; done
cp tree/tests/spin.lua bare/tests/spin.lua
cp tree/tests/spin.lua tree/tests/a=b.lua

