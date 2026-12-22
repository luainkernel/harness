#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories crash-guard.cases and guard-removed.cases read: a
# C source carrying a crash guard, committed and unchanged since, so an install or run over it is refused
# only for a write the same command makes. Beside it, in p, a second project as clean, whose
# .agents/harness.conf names the guards, the shape of a class check and the identifier of a checker's body
# that Lunatik's does, with worktrees that drop a guard uncommitted, the tree another session leaves while it
# edits: d the Lua API's luaL_argcheck of lib/luaset.c, e a guard its guards key names, o a class check, and
# m and n a guard that only moved, a class check into a checker a macro writes and an argcheck onto the
# identifier that checker's body names. Beside both, q, a project whose conf names no guard, with a worktree f
# that drops the same line e does, and r, a project as clean whose worktree "s t", a name that holds a space,
# drops the luaL_argcheck d does; and a"b\tc, a project of its own whose directory's name holds a double quote and a
# backslash, which drops it too, with nocwd.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/crash-guard.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master . || exit 1
mkdir lib
printf 'static int luaset_new(lua_State *L)\n{\n\tluaL_argcheck(L, n > 0, 1, "empty");\n\treturn 0;\n}\n' > lib/luaset.c
git add lib/luaset.c && git commit -q -m guard

object() {
	printf 'static int luaobj_new(lua_State *L)\n{\n\tlunatik_checkobject(L, 1);\n'
	printf '\tlunatik_checkobjectclass(L, 1, &luaobj_class);\n\tluaL_argcheck(L, set->n > 0, 1, "empty");\n\treturn 0;\n}\n'
}

git init -q -b master p && mkdir p/lib p/.agents && cp lib/luaset.c p/lib/ || exit 1
{
	printf 'guards=lunatik_checkobject|lunatik_checkobjectclass|LUNATIK_PRIVATECHECKER\n'
	printf 'guardshape=s/.*(lunatik_checkobjectclass\\(L, N, |LUNATIK_PRIVATECHECKER\\([A-Za-z0-9_]+, [^,]+, )(&[A-Za-z0-9_]+).*/checkclass \\2/\n'
	printf 'guardwild=private\n'
} > p/.agents/harness.conf
object > p/lib/luaobj.c
git -C p add .agents lib && git -C p commit -q -m guard || exit 1
for tree in d e m n o; do git -C p worktree add -q -b $tree ../$tree || exit 1; done
sed -i '/luaL_argcheck/d' d/lib/luaset.c
sed -i '/lunatik_checkobject(/d' e/lib/luaobj.c
sed -i '/lunatik_checkobjectclass/d' o/lib/luaobj.c
sed -i 's/.*lunatik_checkobjectclass.*/LUNATIK_PRIVATECHECKER(luaobj_check, luaobj_t *, \&luaobj_class)/' m/lib/luaobj.c
sed -i 's/set->n/private->n/' n/lib/luaobj.c

git init -q -b master q && mkdir q/lib && object > q/lib/luaobj.c || exit 1
git -C q add lib && git -C q commit -q -m guard && git -C q worktree add -q -b f ../f || exit 1
sed -i '/lunatik_checkobject(/d' f/lib/luaobj.c

git init -q -b master r && mkdir r/lib && cp lib/luaset.c r/lib/ && git -C r add lib && git -C r commit -q -m guard &&
	git -C r worktree add -q -b s '../s t' || exit 1
sed -i '/luaL_argcheck/d' 's t/lib/luaset.c'

git init -q -b master 'a"b\tc' && mkdir 'a"b\tc/lib' && cp lib/luaset.c 'a"b\tc/lib/' && git -C 'a"b\tc' add lib &&
	git -C 'a"b\tc' commit -q -m guard && sed -i '/luaL_argcheck/d' 'a"b\tc/lib/luaset.c' || exit 1
cat > nocwd.sh <<'NOCWD'
unset BASH_ENV
cd d && exec <<< "$(jq -c 'del(.cwd)')"
NOCWD

