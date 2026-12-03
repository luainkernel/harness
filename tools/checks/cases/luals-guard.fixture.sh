#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories luals-guard.cases pushes from, each one commit
# past the trunk its origin/master names: added/, whose commit adds a local nobody reads; inherited/,
# whose trunk holds such a local and whose commit adds a line beside it; and bare/, as added/ with no
# .luarc.json. Beside them a lua-language-server on stub/ reports each line that declares the local
# `unused`, so the verdicts read the guard and not the server a machine has.
#
# Usage: bash tools/checks/cases/luals-guard.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
# <repo> whose trunk holds <base> in a.lua and whose commit past it leaves <head> there
repo() {
	git init -q -b work "$1" && echo '{}' > "$1/.luarc.json" && printf '%s\n' "$2" > "$1/a.lua" &&
		git -C "$1" add . && git -C "$1" commit -q -m root &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD &&
		printf '%s\n' "$3" > "$1/a.lua" && git -C "$1" commit -q -am "a: grow"
}
repo added 'return 1' $'local unused = 1\nreturn 1' || exit 1
repo inherited $'local unused = 1\nreturn 1' $'local unused = 1\nreturn 2' || exit 1
repo bare 'return 1' $'local unused = 1\nreturn 1' && git -C bare rm -q .luarc.json && git -C bare commit -q -m "a: drop" || exit 1

mkdir stub
cat > stub/lua-language-server <<'STUB'
#!/bin/bash
while [ $# -gt 0 ]; do
	case $1 in
		--check) dir=$2; shift ;;
		--check_out_path) out=$2; shift ;;
	esac
	shift
done
for file in "$dir"/*.lua; do
	grep -n '^local unused ' "$file" | jq -R --arg uri "file://$file" '{($uri): [{code: "unused-local",
		message: "Unused local `unused`.", range: {start: {line: ((split(":")[0] | tonumber) - 1)}}}]}'
done | jq -s 'add // {}' > "$out"
STUB
chmod +x stub/lua-language-server

