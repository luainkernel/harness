#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks and hooks that read what a change does to one file, a renamed one against the
# name it had, and by those that list the files a change writes to read them.

# of the records git diff --raw -z writes, the path each writes where it is a regular file there, NUL ended: a
# link's blob is its target and a submodule's a commit, neither the text of a file
regular() {
	local meta path
	while IFS= read -r -d '' meta && IFS= read -r -d '' path; do
		# a rename and a copy give the old path, then the new one
		[[ ${meta##* } != [RC]* ]] || IFS= read -r -d '' path
		# ./ keeps a name that opens with a hyphen from being read as an option
		[[ $path != -* ]] || path=./$path
		[[ ${meta#* } != 100* ]] || printf '%s\0' "$path"
	done
}

# <file> as $dir, a directory that is there, and $name, its path from it: the directory of a staged file may be
# gone from the working tree
located() {
	dir=$(dirname "$1")
	while [ ! -d "$dir" ]; do dir=$(dirname "$dir"); done
	name=${1#"$dir"/}
}

# the path <file> had where git diff <args> starts, from the top of its tree: its own, unless that diff
# renames it
former() {
	local dir name path status from to
	located "$1"; path=$(git -C "$dir" rev-parse --show-prefix 2> /dev/null)$name; shift
	while IFS= read -r -d '' status && IFS= read -r -d '' from && IFS= read -r -d '' to; do
		[ "$to" != "$path" ] || path=$from
	done < <(git -C "$dir" diff -z -M --name-status --diff-filter=R "$@" 2> /dev/null)
	printf '%s\n' "$path"
}

# what git diff <args> changes in <file>, with no context: the pathspec names both paths of a renamed file,
# since under the new one alone git detects no rename and prints the whole file as added
filediff() {
	local file=$1 dir name
	shift
	located "$file"
	git -C "$dir" diff -M -U0 "$@" -- ":(literal)$name" ":(top,literal)$(former "$file" "$@")" 2> /dev/null
}

# what <file> held at $base, under the name it had there
atbase() {
	local dir name
	located "$1"
	git -C "$dir" show "$base:$(former "$1" "$base")" 2> /dev/null
}

# the lines the change adds to a file, or "all" for one git does not track or whose base does not resolve, as
# a repository with no commit; CHECK_STAGED reads the index
added() {
	local dir name
	located "$1"
	git -C "$dir" ls-files --error-unmatch ":(literal)$name" > /dev/null 2>&1 || { echo all; return; }
	git -C "$dir" rev-parse -q --verify "$base" > /dev/null 2>&1 || { echo all; return; }
	filediff "$1" ${CHECK_STAGED:+--cached} "$base" |
		awk '/^@@/ { split($3, h, /[+,]/); n = (h[3] == "" ? 1 : h[3]); for (i = 0; i < n; i++) print h[2] + i }'
}

