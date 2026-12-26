#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the projects copyright.cases runs the check in, each a checkout whose
# .agents/harness.conf names Example Company Ltd under its copyright key but in nokey/, with its files and its
# tools/checks/copyright-exempt tracked unless said otherwise:
#   <dir>     the project of the cases that give a file's contents, with no list
#   listed    a list of two patterns under a reason, the files each leaves out, one beside them, and deps/
#   vendored  whose vendored key names deps/
#   nokey     no copyright key, and a file with no header
#   noreason, headeronly, pastblank, emptyhash  a pattern with no reason: with no comment, under the list's
#             copyright header alone, past a blank line under a reason, under an empty # line
#   dead, untracked  a pattern that matches no file, and one that matches an untracked file alone
#   block     patterns that one reason opens the block of
#   utf8, quote, backslash, newline  a pattern whose file holds that byte, which git quotes in a list of a path
#             a line
#   exempted, listless, reasonless  the index holds a list that the working tree emptied, the working tree a
#             list the index holds none of, and the index a pattern whose reason the working tree alone holds
#   special   a symbolic link and a submodule, both staged, and a staged file with a NUL beside it without
#   removed, removedlast, renamedout, removedlist, removedadds  a list and two files of its pattern committed,
#             then staged: one file removed, both, both moved out of the pattern, both with the list, and one
#             removed beside a new file with no header
#   unchanged a list whose pattern matches no file committed, and a new file with its header staged
#   message   a file of each form of comment with no header
# and lines.sh, which a case names as its BASH_ENV: what the check prints, its year written YEAR, is compared
# with the lines EXPECT holds as it ends.
#
# Usage: bash tools/checks/cases/copyright.fixture.sh <dir>

dir=$1
header='# SPDX-FileCopyrightText: (c) 2026 Example Company Ltd'
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# the checkout <name>, its conf the lines <line>..., which is where the cases after it write
repo() {
	git init -q -b master "$dir/$1" && cd "$dir/$1" && mkdir -p .agents tools/checks || exit 1
	shift
	printf '%s\n' "$@" > .agents/harness.conf
}
keyed() {
	repo "$1" 'copyright=Example Company Ltd' "${@:2}"
}
# the files <path>..., each of the line <text> and tracked
tracked() {
	local text=$1 path
	shift
	for path; do
		mkdir -p "$(dirname "./$path")" && printf '%s\n' "$text" > "./$path" && git add -- ":(literal)$path" || exit 1
	done
}
# the list of the lines <line>..., tracked
list() {
	printf '%s\n' "$@" > tools/checks/copyright-exempt && git add tools/checks/copyright-exempt || exit 1
}
commit() {
	git commit -q -m base || exit 1
}

repo . 'copyright=Example Company Ltd'

keyed listed
tracked 'Package: example' deb/control deb/nested/control
tracked 'local n = 1' contrib/vendor/json.lua deps/json.lua
list "$header" '' '# a package control file, which takes no comment' \
	'deb/control' 'contrib/*'

keyed vendored 'vendored=^deps/'
tracked 'local n = 1' deps/json.lua

repo nokey 'budget=24576'
tracked 'echo x' unheaded.sh

# each list opens with its own header, so that its patterns alone can be refused
keyed noreason
tracked '{}' a/b.json
list "$header" '' 'a/*'
keyed headeronly
tracked '{}' a/b.json
list "$header" 'a/*'
keyed pastblank
tracked '{}' a/b.json
list "$header" '' '# read by jq' '' 'a/*'
keyed emptyhash
tracked '{}' a/b.json
list "$header" '' '#' 'a/*'
keyed dead
tracked '{}' a/b.json
list "$header" '' '# read by jq' 'a/*' 'c/*'
keyed untracked
tracked '{}' a/b.json
list "$header" '' '# read by jq' 'a/*' 'c/*'
mkdir c && echo '{}' > c/d
keyed block
tracked '{}' a/b.json c/d
list "$header" '# read by jq' 'a/*' 'c/d'
for byte in utf8:$'\303\251' quote:'"' backslash:'\' newline:$'\n'; do
	keyed "${byte%%:*}"
	tracked '{}' "a/x${byte#*:}b"
	list "$header" '' '# read by jq' 'a/*b'
done

keyed exempted
tracked 'true' a/b.sh
list '# read by sh' 'a/*'
: > tools/checks/copyright-exempt
keyed listless
tracked 'true' a/b.sh
printf '# read by sh\na/*\n' > tools/checks/copyright-exempt
keyed reasonless
tracked 'true' a/b.sh
list "$header" '' 'a/*'
printf '%s\n\n# read by sh\na/*\n' "$header" > tools/checks/copyright-exempt

keyed special
tracked 'echo x' target.sh
ln -s target.sh link.sh && git add link.sh || exit 1
mkdir sub && git update-index --add --cacheinfo 160000,1111111111111111111111111111111111111111,sub || exit 1
printf 'data\0\1\2\n' > blob && printf 'data\1\2\n' > text && git add blob text || exit 1

for name in removed removedlast renamedout removedlist removedadds; do
	keyed $name
	tracked "$header" a/x.sh a/y.sh
	list "$header" '' '# read by sh' 'a/*'
	commit
done
cd "$dir/removed" && git rm -q a/x.sh || exit 1
cd "$dir/removedlast" && git rm -q a/x.sh a/y.sh || exit 1
cd "$dir/renamedout" && mkdir b && git mv a/x.sh a/y.sh b || exit 1
cd "$dir/removedlist" && git rm -qr a tools/checks/copyright-exempt || exit 1
cd "$dir/removedadds" && git rm -q a/x.sh && tracked 'true' d.sh

keyed unchanged
list "$header" '' '# read by sh' 'a/*'
commit
tracked "$header" c.sh

keyed message
tracked 'x' a.lua b.sh c.js d.css e.svg f.md
tracked '---' g.md

cat > "$dir/lines.sh" <<'LINES'
unset BASH_ENV
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") <(sed "s/(c) $(date +%Y) /(c) YEAR /g" "$printed"); rm -f "$printed"' EXIT
LINES

