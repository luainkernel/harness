#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories guard-removed.cases reads, those
# crash-guard.fixture.sh builds and g/, whose lib/moved.c and lib/kept.c are renamed in the index from files
# committed with a guard, which the edit of the first drops, and lib/ab.c, whose guard an edit drops, beside
# lib/a[b].c, which holds its own and takes no edit, and lib/nodiff.c, which an attribute marks -diff and an edit
# drops the guard of.
#
# Usage: bash tools/checks/cases/guard-removed.fixture.sh <dir>

bash "$(dirname "$0")/crash-guard.fixture.sh" "$1" || exit 1
git init -q -b master "$1/g" && cd "$1/g" && mkdir lib || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
for name in old other ab 'a[b]' nodiff; do
	printf 'static int %s(lua_State *L)\n{\n\tint n = lua_tointeger(L, 1);\n\tluaL_argcheck(L, n > 0, 1, "out of bounds");\n\tlua_pushinteger(L, n);\n\treturn 1;\n}\n' "$name" > "lib/$name.c"
done
git add lib && git commit -q -m base || exit 1
git mv lib/old.c lib/moved.c && sed -i '/luaL_argcheck/d' lib/moved.c || exit 1
git mv lib/other.c lib/kept.c && sed -i 's/return 1;/return 0;/' lib/kept.c || exit 1
sed -i '/luaL_argcheck/d' lib/ab.c lib/nodiff.c && echo 'nodiff.c -diff' > .git/info/attributes || exit 1

