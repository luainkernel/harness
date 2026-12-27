#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees copied.cases reads: tree/, whose .agents/harness.conf names
# lib/ and tests/ as its code, vendor/ as vendored and tests/ as its tests, with a function of vendor/lmath.c
# and a file of lib/ that shares nothing with it committed, and uncommitted beside them the function copied
# into lib/copy.c and tests/copy.c, copied under a note that names it in lib/note.c, copied into the vendored
# vendor/copy.c, a function under a note that names one of vendor/lib.h in lib/callable.c, and a function of
# its own in lib/own.c; and bare/, whose conf names no vendored code, holding the copy.
#
# Usage: bash tools/checks/cases/copied.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# a function of <name> that sums an array the way the vendored code does
sum() {
	printf 'static int %s(int *a, int n)\n{\n\tint i, sum = 0;\n\tfor (i = 0; i < n; i++) {\n' "$1"
	printf '\t\tif (a[i] > 0)\n\t\t\tsum += a[i] * 3 + (a[i] >> 2);\n\t\telse\n\t\t\tsum -= a[i] ^ 0x55;\n\t}\n\treturn sum;\n}\n'
}

for tree in tree bare; do
	git init -q -b master "$tree" && mkdir -p "$tree/.agents" "$tree/lib" "$tree/tests" "$tree/vendor" || exit 1
	sum project > "$tree/vendor/lmath.c"
	printf 'LIB_API int (lib_total) (int *a, int n);\n' > "$tree/vendor/lib.h"
	printf 'static int idiom(int x)\n{\n\treturn x + 1;\n}\n' > "$tree/lib/idiom.c"
done
printf 'code=^(lib|tests)/\nvendored=^vendor/\ntests=^tests/\n' > tree/.agents/harness.conf
printf 'code=^(lib|tests)/\n' > bare/.agents/harness.conf
for tree in tree bare; do
	git -C "$tree" add . && git -C "$tree" commit -q -m base || exit 1
done
# accented/, as tree/ with its vendored function in vendor/é.c, and spelled/, whose lib/é.c spells the function
# the vendored code does, so the tree's own: names git quotes in a list of a path a line
for tree in accented spelled; do
	git init -q -b master "$tree" && mkdir -p "$tree/.agents" "$tree/lib" "$tree/vendor" && cp tree/.agents/harness.conf "$tree/.agents/" || exit 1
done
sum project > accented/vendor/é.c
sum project > spelled/vendor/lmath.c
sum mine > spelled/lib/é.c
for tree in accented spelled; do
	git -C "$tree" add . && git -C "$tree" commit -q -m base && sum total > "$tree/lib/copy.c" || exit 1
done
sum total > tree/lib/copy.c
cp tree/lib/copy.c tree/tests/copy.c
cp tree/lib/copy.c tree/vendor/copy.c
cp tree/lib/copy.c bare/lib/copy.c
{ printf '/* based on project() @ vendor/lmath.c */\n'; sum total; } > tree/lib/note.c
{ printf '/* based on lib_total() @ vendor/lib.c */\n'; cat tree/lib/idiom.c; } > tree/lib/callable.c
printf 'static int own(int x, int y)\n{\n\treturn x * y - 1;\n}\n' > tree/lib/own.c
# assigned/, as tree/ with its vendored code in a=b/, lib/a=b.c, the copy under such a name, and lib/a\\tb.c,
# the noted one under a name that holds a backslash
git init -q -b master assigned && mkdir -p assigned/.agents assigned/lib assigned/a=b &&
	printf 'code=^(lib|tests)/\nvendored=^a=b/\n' > assigned/.agents/harness.conf && sum project > assigned/a=b/lmath.c &&
	git -C assigned add . && git -C assigned commit -q -m base && sum total > assigned/lib/copy.c || exit 1
cp tree/lib/copy.c tree/lib/a=b.c && cp tree/lib/note.c 'tree/lib/a\tb.c' || exit 1

