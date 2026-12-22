#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories luals-guard.cases pushes from, each one commit
# past the trunk its origin/master names: added/, whose commit adds a local nobody reads; inherited/,
# whose trunk holds such a local and whose commit adds a line beside it; and bare/, as added/ with no
# .luarc.json; 'sp ace'/, as added/ under a path that holds a space; and slipped/ and kept/, whose commit renames
# a.lua to b.lua and edits it, adding such a local in the first and, in the second, leaving the one its trunk
# holds; and a"b\tc/, as added/ under a name that holds a double quote and a backslash. Then blank/, accented/
# and bracketed/, whose commit adds such a local in a file named with a space, with a byte past ASCII and with a
# glob that matches ab.lua of the trunk. Then declared/ and undeclared/, two
# directories under one .luarc.json, whose commit adds to a/ a field of the class Licences, which b/ declares
# in declared/ and no file does in undeclared/. Beside them a lua-language-server on stub/ reports each line
# that declares the local `unused`, and each field of a class no file under the directory it is given
# declares, as the server reads the workspace it is handed, so the verdicts read the guard and not the server
# a machine has.
#
# Usage: bash tools/checks/cases/luals-guard.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
# <repo> whose trunk holds <base> in a.lua and whose commit past it leaves <head> there, or in <name> where given,
# which the commit renames a.lua to
repo() {
	git init -q -b work "$1" && echo '{}' > "$1/.luarc.json" && printf '%s\n' "$2" > "$1/a.lua" &&
		git -C "$1" add . && git -C "$1" commit -q -m root &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD &&
		{ [ -z "$4" ] || git -C "$1" mv a.lua "$4"; } &&
		printf '%s\n' "$3" > "$1/${4:-a.lua}" && git -C "$1" commit -q -am "a: grow"
}
repo added 'return 1' $'local unused = 1\nreturn 1' || exit 1
repo inherited $'local unused = 1\nreturn 1' $'local unused = 1\nreturn 2' || exit 1
body=$'local a = 1\nlocal b = 2\nlocal c = 3\nlocal d = 4'
repo slipped "$body"$'\nreturn a + b + c + d' "$body"$'\nlocal unused = 1\nreturn a + b + c + d' b.lua || exit 1
repo kept $'local unused = 1\n'"$body"$'\nreturn a + b + c + d' $'local unused = 1\n'"$body"$'\nreturn a + b + c' b.lua || exit 1
repo 'sp ace' 'return 1' $'local unused = 1\nreturn 1' || exit 1
repo 'a"b\tc' 'return 1' $'local unused = 1\nreturn 1' || exit 1
repo bare 'return 1' $'local unused = 1\nreturn 1' && git -C bare rm -q .luarc.json && git -C bare commit -q -m "a: drop" || exit 1

# <repo> whose trunk holds ab.lua and whose commit adds such a local in <path>
odd() {
	git init -q -b work "$1" && echo '{}' > "$1/.luarc.json" && echo 'return 1' > "$1/ab.lua" &&
		git -C "$1" add . && git -C "$1" commit -q -m root &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD &&
		printf 'local unused = 1\nreturn 1\n' > "$1/$2" && git -C "$1" add . && git -C "$1" commit -q -m "a: grow"
}
odd blank 'a b.lua' || exit 1
odd accented 'é.lua' || exit 1
odd bracketed 'a[b].lua' || exit 1

# <repo> whose trunk holds a/x.lua and b/<other>.lua, the class <class> declared there, and whose commit
# gives a/x.lua a field of the class Licences
classes() {
	git init -q -b work "$1" && echo '{}' > "$1/.luarc.json" && mkdir "$1/a" "$1/b" &&
		echo 'return 1' > "$1/a/x.lua" && printf -- '---@class %s\nreturn {}\n' "$2" > "$1/b/$3.lua" &&
		git -C "$1" add . && git -C "$1" commit -q -m root &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD &&
		printf -- '---@class Holder\n---@field licences Licences\nreturn 1\n' > "$1/a/x.lua" &&
		git -C "$1" commit -q -am "a: grow"
}
classes declared Licences lic || exit 1
classes undeclared Other lic || exit 1
# typed/, whose trunk holds a link as a.lua and whose commit puts such a local in its place; and linked/,
# whose trunk holds one in a.lua and whose commit adds a link to it and puts another in place of c.lua
git init -q -b work typed && echo '{}' > typed/.luarc.json && ln -s t typed/a.lua && git -C typed add . &&
	git -C typed commit -q -m root && git -C typed update-ref refs/remotes/origin/master HEAD && rm typed/a.lua &&
	printf 'local unused = 1\nreturn 1\n' > typed/a.lua && git -C typed commit -q -am "a: grow" || exit 1
git init -q -b work linked && echo '{}' > linked/.luarc.json && printf 'local unused = 1\nreturn 1\n' > linked/a.lua &&
	echo 'return 1' > linked/c.lua && git -C linked add . && git -C linked commit -q -m root &&
	git -C linked update-ref refs/remotes/origin/master HEAD && ln -s a.lua linked/b.lua && ln -sf a.lua linked/c.lua &&
	git -C linked add . && git -C linked commit -q -m "a: link" || exit 1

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
# the path as the server spells it in a key, each byte but a letter, a digit, - . _ ~ and / percent-encoded
encoded() {
	local LC_ALL=C i byte
	for ((i = 0; i < ${#1}; i++)); do
		case ${1:i:1} in
			[A-Za-z0-9._~/-]) printf %s "${1:i:1}" ;;
			*) printf -v byte %d "'${1:i:1}"; printf '%%%02X' $((byte & 255)) ;;
		esac
	done
}
{
	while IFS= read -r -d '' file; do
		key=$(encoded "$file")
		grep -n '^local unused ' "$file" | while IFS=: read -r line _; do
			printf '%s\t%s\tunused-local\tUnused local `unused`.\n' "$key" "$line"
		done
		grep -nE '^---@field [^ ]+ [A-Za-z]+' "$file" | while IFS=: read -r line text; do
			class=$(awk '{ print $3 }' <<< "$text")
			grep -rqE "^---@class $class( |\$)" --include='*.lua' "$dir" ||
				printf '%s\t%s\tundefined-doc-name\tUndefined type or alias `%s`.\n' "$key" "$line" "$class"
		done
	done < <(find "$dir" -name '*.lua' -print0)
} | jq -Rs 'split("\n") | map(select(. != "") | split("\t")) | group_by(.[0]) | map({key: "file://\(.[0][0])",
	value: map({code: .[2], message: .[3], range: {start: {line: ((.[1] | tonumber) - 1)}}})}) | from_entries' > "$out"
STUB
chmod +x stub/lua-language-server

