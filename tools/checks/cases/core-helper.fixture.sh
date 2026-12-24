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
# holding lib/a.c and lib/b.c; and lua/, whose conf names bin/, lib/ and tests/ as its code and tests/ as its
# tests, with lib/a.lua, the script bin/tool, lib/a.c, lib/before.lua and lib/old.lua committed, and mount/, a
# repository of its own that names src/ as its code, and uncommitted the files of lib/ the cases name.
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

# a Lua function of <name> whose lines are the ones that follow
luafn() { printf 'local function %s(frame, state)\n' "$1"; shift; printf '\t%s\n' "$@"; printf 'end\n'; }
jump() { luafn "$1" "frame:jump($2)" "local at = frame:reach($2, state)" 'return at'; }
stop() { luafn "$1" "reporter:write($2)" 'close(state)' "os.exit($2)"; }
load() { luafn "$1" "code:load(insn.$2, state)" "code:store(insn.$2, frame)" 'return code'; }
save() { luafn "$1" "file:write($2)" 'file:close()' 'return file'; }

git init -q -b master lua && mkdir -p lua/.agents lua/bin lua/lib lua/tests || exit 1
git init -q -b master lua/mount && mkdir -p lua/mount/.agents lua/mount/src lua/mount/doc || exit 1
printf 'code=^src/\n' > lua/mount/.agents/harness.conf
save first 1 > lua/mount/src/a.lua
# a project may keep a check of this name of its own
mkdir -p lua/mount/tools/checks && : > lua/mount/tools/checks/core-helper.sh
luafn unkeyed 'socket:bind(1)' 'socket:listen()' 'return socket' > lua/mount/doc/a.lua
git -C lua/mount add . && git -C lua/mount commit -q -m base || exit 1
printf 'code=^(bin|lib|tests)/\ntests=^tests/\n' > lua/.agents/harness.conf
{ jump first 1; load first R1; luafn quit 'report(1)' 'os.exit(1)'; } > lua/lib/a.lua
{ echo '#!/usr/bin/lua5.5'; stop first 1; } > lua/bin/tool
printf 'static int c(void)\n{\n\tqueue:push(1);\n\tqueue:flush();\n\treturn queue;\n}\n' > lua/lib/a.c
luafn first 'list:lock(1)' 'list:unlock()' 'return list' > lua/lib/before.lua
{ luafn one 'pool:take(1)' 'pool:give()' 'return pool'; luafn two 'pool:take(2)' 'pool:give()' 'return pool'; } > lua/lib/old.lua
git -C lua -c advice.addEmbeddedRepo=false add . && git -C lua commit -q -m base || exit 1

jump second 2 > lua/lib/b.lua
jump second 2 > lua/tests/b.lua
stop second 2 > lua/lib/tool.lua
{ luafn one 'timer:arm(1)' 'timer:wait()' 'return timer'; luafn two 'timer:arm(2)' 'timer:wait()' 'return timer'; } > lua/lib/twice.lua
{ luafn zero 'list:lock(0)' 'list:unlock()' 'return list'; git -C lua show HEAD:lib/before.lua; } > lua/lib/before.lua
save second 2 > lua/lib/mounted.lua
luafn second 'socket:bind(2)' 'socket:listen()' 'return socket' > lua/lib/unkeyed.lua
luafn second 'frame:jump(2)' 'local at = frame:reach(2, state)' > lua/lib/two.lua
load second R2 > lua/lib/constants.lua
luafn quit 'report(2)' 'os.exit(2)' > lua/lib/named.lua
luafn leave 'report(2)' 'os.exit(2)' > lua/lib/renamed.lua
printf 'frame:jump(2)\nlocal at = frame:reach(2, state)\nreturn at\n' > lua/lib/scope.lua
{ echo 'local function text()'; echo '	--[['; jump inner 3 | sed 1d | sed '$d'; echo '	]]'; echo 'end'; } > lua/lib/text.lua
luafn second 'queue:push(2)' 'queue:flush()' 'return queue' > lua/lib/c.lua
# <n> in a table of a function: calls that fill its fields, and the body of a function a field holds
fields() { luafn "$1" 'return {' "	name = text:lower($2)," "	size = text:len($2)," "	tail = text:rep($2)," '}'; }
held() { luafn "$1" 'return {' '	run = function()' "		wheel:turn($2)" "		wheel:brake($2)" '		return wheel' '	end,' '}'; }
{ fields one 1; fields two 2; } > lua/lib/fields.lua
{ held one 1; held two 2; } > lua/lib/held.lua
# and the steps past a table, with a loop and a condition before it
past() { luafn "$1" 'for i = 1, 2 do if i then i = {} end end' 'local t = {' "	a = $2," '}' "door:open($2)" 'door:close()' 'return door'; }
{ past one 1; past two 2; } > lua/lib/past.lua
printf 'local tail\n' >> lua/lib/old.lua

