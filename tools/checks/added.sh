#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks and hooks that read what a change does to one file, a renamed one against the
# name it had, and by those that list the files a change writes to read them.

# of the records git diff --raw -z writes, the path each writes where it is a regular file there, NUL ended: a
# link's blob is its target and a submodule's a commit, neither the text of a file; with an argument, the path it
# had before goes ahead of each, its own unless the record renames or copies it
regular() {
	local meta path was
	while IFS= read -r -d '' meta && IFS= read -r -d '' path; do
		was=$path
		# a rename and a copy give the old path, then the new one
		[[ ${meta##* } != [RC]* ]] || IFS= read -r -d '' path
		# ./ keeps a name that opens with a hyphen from being read as an option
		[[ $path != -* ]] || path=./$path
		[[ $was != -* ]] || was=./$was
		[[ ${meta#* } != 100* ]] || { [ -z "${1-}" ] || printf '%s\0' "$was"; printf '%s\0' "$path"; }
	done
}

# git -C <dir> diff <args>, printed the same whatever the developer or the repository sets to colour, replace,
# convert or order a diff, to widen its hunks, to choose which of two equal lines is new, to make it relative, to
# hide a file's lines or to drop a rename
plaindiff() {
	local dir=$1
	shift
	GIT_DIFF_OPTS= git -C "$dir" diff --no-color --no-ext-diff --no-textconv --text --no-relative \
		--inter-hunk-context=0 --indent-heuristic --diff-algorithm=myers -l0 -O/dev/null "$@" 2> /dev/null
}

# the path <file> had where git diff <args> starts, from the top of its tree: its own, unless that diff
# renames it
former() {
	local dir path status from to
	dir=$(dirname "$1"); path=$(git -C "$dir" rev-parse --show-prefix 2> /dev/null)$(basename "$1"); shift
	while IFS= read -r -d '' status && IFS= read -r -d '' from && IFS= read -r -d '' to; do
		[ "$to" != "$path" ] || path=$from
	done < <(plaindiff "$dir" -z -M --name-status --diff-filter=R "$@")
	printf '%s\n' "$path"
}

# what git diff <args> changes in <file>, with no context: the pathspec names both paths of a renamed file,
# since under the new one alone git detects no rename and prints the whole file as added
filediff() {
	local file=$1
	shift
	plaindiff "$(dirname "$file")" -M -U0 "$@" -- ":(literal)$(basename "$file")" ":(top,literal)$(former "$file" "$@")"
}

# what <file> held at $base, under the name it had there
atbase() {
	git -C "$(dirname "$1")" show "$base:$(former "$1" "$base")" 2> /dev/null
}

# of the hunks of the diff on stdin, as filediff prints it, the lines added by each that holds more letters than it
# replaces, each a line "<line> <its letters>"
grown() {
	awk '
		function flush(   i) { if (new > old) for (i = 0; i < n; i++) print start + i, letters[i]; new = old = n = 0 }
		/^@@/ { flush(); split($3, h, /[+,]/); start = h[2]; hunk = 1; next }
		hunk && /^\+/ { new += letters[n++] = gsub(/[A-Za-z]/, "&") }
		hunk && /^-/ { old += gsub(/[A-Za-z]/, "&") }
		END { flush() }'
}

# the lines the change adds to a file, or "all" for one git does not track or whose base does not resolve, as
# a repository with no commit; CHECK_STAGED reads the index
added() {
	local dir name
	dir=$(dirname "$1"); name=$(basename "$1")
	git -C "$dir" ls-files --error-unmatch ":(literal)$name" > /dev/null 2>&1 || { echo all; return; }
	git -C "$dir" rev-parse -q --verify "$base" > /dev/null 2>&1 || { echo all; return; }
	filediff "$1" ${CHECK_STAGED:+--cached} "$base" | hunklines
}

# the text of the lines of the hunks of the diff on stdin that open with <sign>, without it
hunktext() {
	awk -v sign="$1" '/^diff / { hunk = 0 } hunk && index($0, sign) == 1 { print substr($0, 2) } /^@@/ { hunk = 1 }'
}

# the lines the diff on stdin adds, by their number in the new file
hunklines() {
	awk '/^@@/ { split($3, h, /[+,]/); n = (h[3] == "" ? 1 : h[3]); for (i = 0; i < n; i++) print h[2] + i }'
}

# the count of the lines git -C <dir> diff <args> adds, then of those it removes, read from its hunks: --numstat
# counts none of a file whose attributes hide its diff, --text or not
difflines() {
	local dir=$1
	shift
	plaindiff "$dir" --no-renames -U0 "$@" |
		awk '/^@@/ { for (f = 2; f < 4; f++) { split($f, h, ","); n[f] += h[2] == "" ? 1 : h[2] } }
			END { print n[3] + 0, n[2] + 0 }'
}

# whether <file> is Lua, by its name or, where that has no extension, by its first line
islua() {
	[[ $1 == *.lua ]] || [[ ${1##*/} != *.* && $(head -n 1 "$1" 2> /dev/null) =~ ^#!.*[/\ ]lua ]]
}

# an awk program's luacode(s): the code of the line s of a Lua file, its strings emptied and its comment and
# long brackets out; one that reads several files sets inlong to 0 at the first line of each
lua_awk='
	function luaown(s,   out, ends, i) {
		while (s != "") {
			if (inlong) {
				ends = "]" level "]"
				if (!(i = index(s, ends))) break
				s = substr(s, i + length(ends)); inlong = 0
			}
			else if (match(s, /(--)?\[=*\[/)) {
				out = out substr(s, 1, RSTART - 1); level = substr(s, RSTART, RLENGTH); sub(/^(--)?\[/, "", level); sub(/\[$/, "", level)
				inlong = 1; s = substr(s, RSTART + RLENGTH)
			}
			else return out s
		}
		return out
	}
	function luacode(s) {
		s = luaown(s)
		gsub(/"([^"\\]|\\.)*"|\047([^\047\\]|\\.)*\047/, "\"\"", s); sub(/--.*$/, "", s)
		return s
	}'

# an awk program's ccode(s): the code of the line s of a C file, its comments out and its literals emptied;
# one that reads several files sets incomment to 0 at the first line of each
c_awk='
	function ccode(s) {
		if (incomment) { if (s !~ /\*\//) return ""; sub(/^.*\*\//, "", s); incomment = 0 }
		gsub(/\/\*([^*]|\*+[^*\/])*\*+\//, "", s)
		if (s ~ /\/\*/) { sub(/\/\*.*$/, "", s); incomment = 1 }
		gsub(/"([^"\\]|\\.)*"/, "\"\"", s); gsub(/\047([^\047\\]|\\.)\047/, "\047\047", s); sub(/\/\/.*$/, "", s)
		return s
	}'

