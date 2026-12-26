#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository function-shape.cases reads: ab.c, committed, and beside it
# a[b].c, untracked, whose name is a pattern ab.c matches, with a function of 34 lines, and a=b.c, a copy of it;
# old.lua, committed with a loop that appends a sequence and changed below it; and, untracked, a file for each
# other shape the cases name, with the one that is none of it.
#
# Usage: bash tools/checks/cases/function-shape.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
# the lines of a Lua loop that appends each element of its second argument to its first
append() {
	printf 'local function %s(out, records)\n' "$1"
	printf '\tfor _, record in ipairs(records) do\n\t\ttable.insert(out, record)\n\tend\nend\n'
}

git init -q -b master . && echo 'int ab;' > ab.c && append copy > old.lua && git add ab.c old.lua &&
	git commit -q -m base || exit 1
echo 'local seen = {}' >> old.lua
{ printf 'static int long_one(int n)\n{\n'; printf '\tn += %d;\n' {1..33}; printf '\treturn n;\n}\n'; } > 'a[b].c'
cp 'a[b].c' a=b.c


# <file> holds <line>... as the body of a function, under the include of <header>
body() {
	local file=$1 header=$2
	shift 2
	{ printf '#include <%s>\n\nstatic int f(const char *s, int n)\n{\n' "$header"; printf '\t%s\n' "$@"; printf '}\n'; } > "$file"
}

body jobs.c stddef.h 'if (n > 1)' '	n++;' 'if (n > 2)' '	n++;' 'list_for_each_entry(e, &head, list)' '	break;' 'while (n)' '	n--;' \
	'switch (n) {' 'default:' '	break;' '}' 'return n;'
body four.c stddef.h '#if (CONFIG_X)' '#endif' '/* if (n) */' '// if (n)' 'if (n > 1)' '	n++;' 'if (n > 2)' '	n++;' \
	'for (;;)' '	break;' 'while (n)' '	s = "if (";' 'return n;'
body walk.c lua.h 'for (int i = 0; s[i]; i++) {' '	if (strncmp(s + i, ": ", 2) == 0)' '		return i;' '}' 'return n;'
body digits.c lunatik.h 'while (isdigit((unsigned char)*s))' '	s++;' 'return n;'
body header.c lauxlib.h 'for (; s != NULL;' '     s = strchr(s + 1, 58)) {' '	n++;' '}' 'return n;'
body lookup.c lua.h 'list_for_each_entry(e, &head, list) {' '	if (strncmp(e->name, s, n) == 0)' '		return 1;' '}' 'return 0;'
body quoted.c lua.h 'while (n > 0) {' '	s = "{";' '	n--;' '}' 'return strchr(s, 58) != NULL;'
body nolua.c stddef.h 'while (isdigit((unsigned char)*s))' '	s++;' 'return n;'
body past.c lua.h 'for (int i = 0; i < n; i++)' '	n += i;' 'return strchr(s, 58) != NULL;'
body braced.c lua.h 'do {' '	n--;' '} while (n > 0);' 'for (;;) {' '	break;' '}' 'return strchr(s, 58) != NULL;'
append segment > append.lua
printf 'local function values(out, map)\n\tfor _, value in pairs(map) do\n\t\ttable.insert(out, value)\n\tend\nend\n' > collect.lua
printf 'local function ult(a, b)\n\treturn a < b\nend\n' > ult.lua
printf 'local function find(a, b)\n\treturn a < b\nend\n' > find.lua

