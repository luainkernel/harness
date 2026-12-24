#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names what lua-language-server reports at its warning level in the Lua files given, read with the
# tree's .luarc.json: a local or a function declared and never read, and a global assigned where a
# local was meant; a require nobody reads loads its module into the kernel for the runtime's life. That
# configuration turns off what the server infers about types the bindings' C never declares to it, and says
# why beside each. The tree is checked once, as the editor opens it, so a name another directory declares
# resolves, and only the files given are reported, but what the generated and vendored keys of the project's
# .agents/harness.conf name. Silent without a Lua file; says so when the server is absent. The server does
# not read a file whose name, or a directory's on its path, holds a colon, so nothing is reported for it.
#
# Usage: bash tools/checks/luals.sh <file>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
generated=$(project_conf generated)
vendored=$(project_conf vendored)

# each file is reported as it was given, which is how the edit hook matches a finding to its lines
given=()
files=()
for file in "$@"; do
	[ -n "$generated" ] && [[ $file =~ $generated ]] && continue
	[ -n "$vendored" ] && [[ $file =~ $vendored ]] && continue
	[[ $file == *.lua && -f $file ]] && given+=("$file") && files+=("$(realpath "$file")")
done
[ ${#files[@]} -gt 0 ] || exit 0

if ! command -v lua-language-server > /dev/null; then
	echo "luals: not run, it needs lua-language-server"
	exit 0
fi

root=$(git -C "$(dirname "${files[0]}")" rev-parse --show-toplevel 2> /dev/null) || exit 0
[ -f "$root/.luarc.json" ] || exit 0

# the server writes the definitions of the standard library under its metapath, which must be writable
meta=${XDG_CACHE_HOME:-$HOME/.cache}/lunatik/luals-meta
mkdir -p "$meta"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# the server reads comments in a workspace's own .luarc.json and not in the file --configpath names
grep -v '^[[:space:]]*//' "$root/.luarc.json" > "$tmp/luarc.json"

lua-language-server --check "$root" --configpath "$tmp/luarc.json" --checklevel=Warning \
	--metapath "$meta" --logpath "$tmp/log" --check_format=json --check_out_path "$tmp/check.json" > /dev/null 2>&1

# the server keys its report by URI, with each byte of the path but a letter, a digit, - . _ ~ and / percent-encoded,
# and @uri leaves !*'() as they are
for i in "${!files[@]}"; do
	jq -r --arg file "${files[$i]}" --arg path "${given[$i]}" '
		def encoded: @uri | gsub("(?<c>[!*\u0027()])"; {"!": "%21", "*": "%2A", "\u0027": "%27", "(": "%28", ")": "%29"}[.c]);
		[.["file://" + ($file | split("/") | map(encoded) | join("/"))][]?] | unique_by(.range.start.line, .code)[] |
		"\($path):\(.range.start.line + 1): \(.code): \(.message | split("\n")[0])"' "$tmp/check.json" 2> /dev/null
done

