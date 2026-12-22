#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees hardcoded.cases reads: tree/, whose .agents/harness.conf
# names lib/ as its api and lib/linux/ as generated, with a committed library module and, uncommitted beside
# it, one that spells a number by hand beside a comment naming the kernel symbol, one that picks constants by
# name beside a comment naming the C source that defines them, one whose comment heads a run of lines and one
# that spells a value no comment names; the first again in lib/linux/ and under src/, outside the api key; and
# bare/, whose conf names no api, holding it.
#
# Usage: bash tools/checks/cases/hardcoded.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
for tree in tree bare; do
	git init -q -b master "$tree" && mkdir -p "$tree/.agents" "$tree/lib/linux" "$tree/src" || exit 1
	printf 'local M = {}\n\nreturn M\n' > "$tree/lib/mod.lua"
done
printf 'api=^lib/\ngenerated=^lib/linux/\n' > tree/.agents/harness.conf
printf '# no api\n' > bare/.agents/harness.conf
for tree in tree bare; do
	git -C "$tree" add . && git -C "$tree" commit -q -m base || exit 1
done
printf 'local SKB_LOAD_BYTES <const> = 26 -- BPF_FUNC_skb_load_bytes\n' > tree/lib/number.lua
printf 'local action = require("linux.xdp").action\nlocal first = action.ABORTED -- luakfunc_action of lib/luaxdp.c\n' > tree/lib/picked.lua
printf -- '-- BPF_FUNC_skb_load_bytes and its kin\nlocal LOAD <const> = 26\nlocal STORE <const> = 27\n' > tree/lib/heading.lua
printf 'local TIMEOUT <const> = 26\nlocal first = math.max(TIMEOUT, 1)\n' > tree/lib/plain.lua
for file in lib/linux/number.lua src/number.lua; do cp tree/lib/number.lua "tree/$file"; done
cp tree/lib/number.lua bare/lib/number.lua
cp tree/lib/number.lua tree/lib/a=b.lua

