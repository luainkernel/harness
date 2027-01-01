#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names the files a change touches in what the host cycle reads, the build, the install and the suite,
# or, with --content, the files it changes in more than comments, headers and spacing.
# A change to comments and spacing alone, or to a document, the harness, a .gitignore or what the
# project's .agents/harness.conf names unread (project.sh), alters no module and no script, and the
# suite would measure what it measured already. A C
# file counts when its tokens differ once the comments are gone, a Lua file when the listing of its
# stripped bytecode does, read without the lines its functions span and the addresses it was loaded at,
# a shell script when a line other than a comment does, a submodule when the commit it points at does,
# and any other file when its bytes or its mode do; one the compiler cannot read counts too. The base is
# read from where the head forked from it, so a base that moved past the fork lends the change none of its later
# commits, and a file the change moved is named by its old path and its new one. Exits 1 when it names one: the
# review's build phase runs nothing for a head that moved past the validated one with none named.
#
# --content asks whether a change holds more than comments, headers and spacing, which review.js reads before
# an opus reviews it: every file counts, a document and the harness among them, and in each the copyright line,
# trailing spaces and empty lines count for nothing, and in a .js file a line that is a // comment.
#
# The Lua compiler is luac5.5, or luac where the host holds it under that name.
#
# Usage: bash tools/checks/functional.sh [--content] <base> [<head>]   (default head HEAD)

set -o pipefail # a compiler that cannot read the file fails the pipe it feeds
content=
[ "$1" != --content ] || { content=1; shift; }
base=$1
head=${2:-HEAD}
[ -n "$base" ] || { echo "usage: $0 [--content] <base> [<head>]" >&2; exit 2; }
# a base past the fork point, master's tip once it moved, would show its later commits reversed
base=$(git merge-base "$base" "$head") || exit 2

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

. "$(dirname "$(readlink -f "$0")")/project.sh"
unread=$(project_conf unread)
tools=$(project_conf tools)
mount=$(project_mount)
luac=$(command -v luac5.5 || command -v luac)

# what the build reads of <path> at <rev>, as a checksum; nothing when the file is not there
code() {
	local rev=$1 path=$2

	# a submodule's commit is in its own objects, not here: the commit it points at stands for it
	git show "$rev:$path" > "$tmp/file" 2> /dev/null || { git rev-parse --verify -q "$rev:$path"; return 0; }
	git ls-tree "$rev" -- "$path" | cut -c1-6
	case "$path" in
		# -fpreprocessed joins no continuation, and reads a "#name" that opens one as a directive
		*.c|*.h) sed -e ':a' -e '/\\$/N; s/\\\n//; ta' "$tmp/file" | gcc -fpreprocessed -dD -E -P -x c - 2> /dev/null |
			tr -s ' \t\n' ' ' > "$tmp/code" ;;
		# a stripped chunk keeps the lines each function spans, which its listing's header carries
		*.lua) "$luac" -s -o - "$tmp/file" 2> /dev/null | "$luac" -p -l -l - | sed -E \
			-e 's/^(main|function) <[^>]*> \((.*) at 0x[0-9a-f]+\)$/\1 (\2)/' \
			-e 's/ for 0x[0-9a-f]+:$/:/' -e 's/(CLOSURE.*; )0x[0-9a-f]+$/\1/' > "$tmp/code" ;;
		*.sh) sed '1!{/^[[:space:]]*#/d;}' "$tmp/file" | tr -s ' \t\n' ' ' > "$tmp/code" ;;
		*.js) if [ -n "$content" ]; then sed '/^[[:space:]]*\/\//d' "$tmp/file"; else cat "$tmp/file"; fi > "$tmp/code" ;;
		*) cp "$tmp/file" "$tmp/code" ;;
	esac || { echo "$rev: unreadable"; return; }
	# the copyright line in the comment of any kind of file, and the spacing a reader skips
	[ -z "$content" ] || sed -i -E -e '/^[[:space:]]*([#*;]|\/\/|\/\*|--|<!--)?[[:space:]]*SPDX-FileCopyrightText: \(c\) [0-9]/d' \
		-e 's/[[:space:]]+$//' -e '/^$/d' "$tmp/code"
	cksum < "$tmp/code"
}

status=0
while IFS= read -r -d '' path; do
	if [ -z "$content" ]; then
		[ -n "$unread" ] && [[ $path =~ $unread ]] && continue
		[ -n "$mount" ] && [ "$path" = "$mount" ] && continue
		# the project's tools under the harness's directories, which the host may read
		[ -n "$tools" ] && [[ $path =~ $tools ]] ||
		case "$path" in
			*.md|.agents/*|.claude/*|.github/*|tools/*|.gitignore|*/.gitignore) continue ;;
		esac
	fi
	[ "$(code "$base" "$path")" = "$(code "$head" "$path")" ] && continue
	echo "$path"
	status=1
# a rename by both its names: the one the host read is the old one
done < <(git diff -z --name-only --no-renames "$base" "$head")
exit $status

