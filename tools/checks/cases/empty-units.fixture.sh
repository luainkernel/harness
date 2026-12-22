#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees empty-units.cases reads, each a repository whose conf names
# lib/ as its code, a file that defines a symbol and one under a guard that is unset, built with the host's
# compiler: empty/, carrying that, whose conf names lib/linux/ as generated and lib/vendored/ as vendored,
# under which a unit is empty too, and a source outside lib/; clean/ and unbuilt/, without the empty one's
# object, nokey/, whose conf names no code, and accented/, whose one unit built to nothing is lib/é.c.
#
# Usage: bash tools/checks/cases/empty-units.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# a repository <name> whose conf is <conf>, with the sources of every tree in lib/ and the one outside
tree() {
	git init -q -b master "$1" && mkdir -p "$1/.agents" "$1/lib/linux" "$1/lib/vendored" "$1/src" || exit 1
	printf '%b' "$2" > "$1/.agents/harness.conf"
	printf 'int luaset_new(void)\n{\n\treturn 0;\n}\n' > "$1/lib/luaset.c"
	printf '#ifdef CONFIG_CRYPTO_ECDH\nint luakpp_new(void)\n{\n\treturn 0;\n}\n#endif\n' > "$1/lib/luakpp.c"
	cp "$1/lib/luakpp.c" "$1/lib/linux/table.c"
	cp "$1/lib/luakpp.c" "$1/lib/vendored/lua.c"
	cp "$1/lib/luakpp.c" "$1/src/outside.c"
	git -C "$1" add . && git -C "$1" commit -q -m sources || exit 1
}

build() {
	for source in "$@"; do gcc -c -o "${source%.c}.o" "$source" || exit 1; done
}

tree empty 'code=^lib/\ngenerated=^lib/linux/\nvendored=^lib/vendored/\n'
tree clean 'code=^lib/\n'
tree unbuilt 'code=^lib/\n'
tree nokey '# no code\n'
tree accented 'code=^lib/\n'
cp accented/lib/luakpp.c accented/lib/é.c && git -C accented add . && git -C accented commit -q -m accented || exit 1
(cd empty && build lib/*.c lib/linux/table.c lib/vendored/lua.c src/outside.c)
(cd clean && build lib/luaset.c && rm lib/luakpp.o 2> /dev/null; true)
(cd nokey && build lib/luaset.c lib/luakpp.c)
(cd accented && build lib/luaset.c lib/é.c)

