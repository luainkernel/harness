#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names, after a build, an object of the project's own C that defines no symbol, and exits 1 when there is
# one: a unit wholly under a guard the kernel it built against leaves unset compiles to nothing, and the
# build passes without it. luainkernel/lunatik#2360's lib/luacrypto_kpp.c sits under
# IS_REACHABLE(CONFIG_CRYPTO_ECDH), which no defconfig the CI builds sets, and the job compiled crypto.kpp on
# no kernel until #2360 set it. The sources are the tracked C of the tree that the code key of the
# .agents/harness.conf names (project.sh), less the generated and the vendored, and the object each is
# built into is the one beside it.
#
# Usage: bash tools/checks/empty-units.sh [tree], after the build in that tree

. "$(dirname "$(readlink -f "$0")")/project.sh"

tree=${1:-.}
code=$(project_conf code "$tree")
generated=$(project_conf generated "$tree")
vendored=$(project_conf vendored "$tree")
[ -n "$code" ] || exit 0
empty=$(git -C "$tree" ls-files '*.c' | grep -E "$code" | grep -vE "${generated:-^$}|${vendored:-^$}" |
	while read -r source; do
		object=${source%.c}.o
		[ -f "$tree/$object" ] && [ -z "$(nm --defined-only "$tree/$object")" ] && echo "$object"
	done)
[ -n "$empty" ] || exit 0
echo "empty-units: these compiled to nothing, so the build sets no option their guard asks for; the job's options set it:"
printf '%s\n' "$empty" | sed 's/^/  /'
exit 1

