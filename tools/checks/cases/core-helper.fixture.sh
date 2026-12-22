#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees core-helper.cases reads: tree/, whose .agents/harness.conf
# names lib/ and tests/ as its code, lib/linux/ as generated, lib/vendor/ as vendored and tests/ as its tests,
# and core.h as the header of its helpers, with lib/a.c, which spells a sequence of three calls, and lib/old.c,
# which spells it too, committed, and uncommitted beside them lib/b.c, which spells it over other values,
# lib/same.c, which calls one function three times, lib/p.c and lib/q.c, which spell a sequence of their
# own, and lib/o1.c to lib/o4.c, each a sequence that only a committed file of lib/vendor/, tests/, lib/linux/
# or src/ spells; lib/r[s].c and lib/t[u].c, which spell another of their own, their names patterns that
# lib/rs.c and lib/tu.c, committed, match; lib/x.c, which spells the sequence of lib/é.c, committed; lib/a=b.c,
# lib/a=p.c and lib/a=q.c, copies of the three they name; lib/b.c and lib/p.c again under tests/, lib/vendor/, lib/linux/ and, outside the code
# key, src/; and an edit of lib/old.c that adds a line of no call; and bare/, whose conf names no helper header,
# holding lib/a.c and lib/b.c.
#
# Usage: bash tools/checks/cases/core-helper.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# a function of <name> that fails with the sequence of three lines on <ret>, over <err>
fail() { printf 'static int %s(lua_State *L, int err)\n{\n\tlua_pushnil(L);\n\tpush_errname(L, %s);\n\treturn %s;\n}\n' "$1" "$2" "$3"; }
# a function of <name> whose three lines call the functions <name> names
seq() { printf 'static int %s(lua_State *L)\n{\n\t%s_open_all(L);\n\t%s_fill_all(L, 1);\n\treturn 1;\n}\n' "$1" "$1" "$1"; }
# the same shape over calls the tree spells nowhere else
other() { printf 'static int %s(lua_State *L)\n{\n\tlua_newtable(L);\n\tfill_fields(L, 3);\n\treturn 1;\n}\n' "$1"; }

for tree in tree bare; do
	git init -q -b master "$tree" && mkdir -p "$tree/.agents" "$tree/lib/linux" "$tree/tests" "$tree/lib/vendor" "$tree/src" || exit 1
	fail first err 2 > "$tree/lib/a.c"
	echo 'int rs;' > "$tree/lib/rs.c"
	echo 'int tu;' > "$tree/lib/tu.c"
done
printf 'code=^(lib|tests)/\ngenerated=^lib/linux/\nvendored=^lib/vendor/\ntests=^tests/\nhelper=core.h\n' > tree/.agents/harness.conf
printf 'code=^lib/\n' > bare/.agents/harness.conf
fail old errno 2 > tree/lib/old.c
for file in lib/vendor/o1 tests/o2 lib/linux/o3 src/o4; do seq "$(basename "$file")" > "tree/$file.c"; done
seq accented > tree/lib/é.c
for tree in tree bare; do
	git -C "$tree" add . && git -C "$tree" commit -q -m base || exit 1
done

fail second -EINVAL 2 > tree/lib/b.c
printf 'static int same(lua_State *L)\n{\n\tlua_pushnil(L);\n\tlua_pushnil(L);\n\tlua_pushnil(L);\n}\n' > tree/lib/same.c
third() { printf 'static int %s(lua_State *L)\n{\n\tlua_createtable(L, 0, 2);\n\tset_bounds(L, 3);\n\treturn 1;\n}\n' "$1"; }
third one > 'tree/lib/r[s].c'
third two > 'tree/lib/t[u].c'
other first > tree/lib/p.c
other second > tree/lib/q.c
for file in tests/p.c lib/vendor/p.c lib/linux/p.c src/p.c; do other third > "tree/$file"; done
for file in tests/b.c lib/vendor/b.c lib/linux/b.c src/b.c; do fail third -EINVAL 2 > "tree/$file"; done
for file in o1 o2 o3 o4; do seq "$file" > "tree/lib/$file.c"; done
seq accented > tree/lib/x.c
printf 'static int tail;\n' >> tree/lib/old.c
fail second -EINVAL 2 > bare/lib/b.c
for file in b p q; do cp "tree/lib/$file.c" "tree/lib/a=$file.c"; done

