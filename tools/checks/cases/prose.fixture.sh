#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository prose.cases runs the check in: the tag base holds a C
# file, a Lua script with no extension, a shell script, a README, a page under doc/ and a rule under .agents/,
# and each other tag one commit over it, named for what it adds or does, but ccontinued, over the tag opened.
#
# Usage: bash tools/checks/cases/prose.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
mkdir lib bin doc .agents && git init -q -b master || exit 1
printf 'static int x;\n' > lib/x.c
printf '#!/usr/bin/env lua\nprint(1)\n' > bin/tool
printf '#!/bin/sh\necho one\n' > lib/x.sh
printf 'A document.\n\nIts second paragraph.\n' > README.md
printf 'A page.\n' > doc/page.md
printf 'A rule.\n' > .agents/rule.md
git add . && git commit -q -m base && git tag base || exit 1

# the tag <name>, over base, of what <change> makes of it
tagged() {
	git checkout -q base && eval "$2" && git add -A && git commit -q -m "$1" && git tag "$1" || exit 1
}
tagged readme 'echo "Keep the controller." >> README.md'
tagged nested 'mkdir -p sub && echo "Run it." > sub/Readme'
tagged page 'echo "Run it." >> doc/page.md'
tagged blank 'echo >> README.md'
tagged removed 'sed -i 1d README.md'
tagged rule 'echo "Another rule." >> .agents/rule.md'
tagged c 'echo "static int y; /* the reason */" >> lib/x.c'
tagged ccontinued 'printf "/*\n* the reason\n*/\n" >> lib/x.c && git add -A && git commit -q -m open && git tag opened && sed -i "s/reason/other reason/" lib/x.c'
tagged pointer 'echo "static void f(int *p) { *p = 1; }" >> lib/x.c'
tagged string 'echo "static char *u = \"https://example.invalid\";" >> lib/x.c'
tagged code 'echo "static int y;" >> lib/x.c'
tagged lua 'echo "-- the reason" >> bin/tool'
tagged luacode 'echo "print(\"--\")" >> bin/tool'
tagged sh 'echo "echo two # the reason" >> lib/x.sh'
tagged shcode 'echo "echo \$# \"#\"" >> lib/x.sh'
tagged shebang 'printf "#!/bin/sh\necho two\n" > lib/y.sh'
tagged json 'echo "{\"a\": \"// not code\"}" > lib/x.json'
tagged moved 'git mv lib/x.c lib/z.c && git mv README.md doc/moved.md'
tagged edited 'git mv README.md doc/moved.md && echo "Keep the controller." >> doc/moved.md'

