#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Refuses a file of a kind that takes a comment when it does not open with the copyright line of the holder
# the copyright key of the project's .agents/harness.conf names. That project's files carry one holder's line,
#
#   SPDX-FileCopyrightText: (c) <year or range> <holder>
#
# and no license identifier is asked of them. The line is written in the comment of the file's kind, which
# its name says and, where that has no extension, its shebang:
#
#   -- <line>                  Lua, config.ld and .luacheckrc among it
#   # <line>                   shell, Python, YAML, TOML, nft, awk, a Makefile, Kbuild, .cases, a systemd
#                              unit, an init script, a dotfile and a file of no extension
#   // <line> or /* <line> */  C, JavaScript, TypeScript and Go
#   /* <line> */               CSS and a linker script
#   <!-- <line> -->            HTML, SVG, XML, and Markdown with no front matter
#   # <line>                   Markdown with front matter, as the first comment of it
#
# The line stands first, or under what its kind lets come before it: a shebang, an XML declaration, the ---
# of a front matter, a line that only opens the comment, which Markdown with no front matter does not take.
# In HTML, SVG and XML, lines that each hold one declaration alone, <!-- <key>: <value> -->, a key of
# lowercase letters and hyphens and a value with no space and no angle bracket, may stand before it, after
# an XML declaration; the line still stands within the first four. The year is read as a form: that a range
# reaches the current year is the review's.
#
# Left alone are a symbolic link, a submodule, a binary file, as git tells one by a NUL among its first 8000
# bytes, a file the project's vendored key names and a kind not listed above, JSON among them. A project
# lists the other files it leaves out in tools/checks/copyright-exempt, a glob a line, where * matches any
# run of characters, / too, and # opens a comment; no directory is left out by its name. The list is held
# where the commit stages it or removes a path, and by hand where it is among the files given: it is refused
# for a pattern that has no # line of text above it in its block of lines, between blank lines, a copyright
# line aside, and for a pattern that matches no file git tracks.
#
# The working tree is read by default; CHECK_STAGED=1 reads the index, the list among it, as pre-commit does.
# Run at the top of the project, whose key and list it reads. Prints what each file wants and exits 1 where
# it refused one; with no key it reads nothing and says so on stderr.
#
# Usage: bash tools/checks/copyright.sh <file>...
#        CHECK_STAGED=1 bash tools/checks/copyright.sh <file>...

. "$(dirname "$(readlink -f "$0")")/project.sh"

holder=$(project_conf copyright)
[ -n "$holder" ] || { echo "copyright: .agents/harness.conf names no holder under copyright, so nothing was read" >&2; exit 0; }
vendored=$(project_conf vendored)
list=tools/checks/copyright-exempt
declaration='^<!-- [a-z][a-z-]*: [^ <>]+ -->$'
want="SPDX-FileCopyrightText: (c) $(date +%Y) $holder"

# each style of comment, as regexes what opens and ends its header line, then the line that only opens it, what
# opens and ends the header line under that one, and the header as the message writes it
declare -A lead=([dash]='-- ' [hash]='# ' [slash]='// ' [block]='/\* ' [tag]='<!-- ' [sole]='<!-- ')
declare -A tail=([block]='( \*/)?' [tag]=' -->' [sole]=' -->')
declare -A opening=([dash]='--' [hash]='#' [slash]='//' [block]='/*' [tag]='<!--')
declare -A under=([dash]='-- ' [hash]='# ' [slash]='// ' [block]=' ?\* ' [tag]='[[:space:]]*')
declare -A end=([block]='( \*/)?' [tag]='( -->)?')
declare -A form=([dash]='-- %s' [hash]='# %s' [slash]='// %s' [block]='/* %s */' [tag]='<!-- %s -->' [sole]='<!-- %s -->')

# the styles the header of <path> may take, <first> its first line; none for a kind that takes no comment
styles() {
	case ${1##*/} in
	*.lua|config.ld|.luacheckrc) echo dash ;;
	*.sh|*.bash|*.py|*.yml|*.yaml|*.toml|*.nft|*.awk|*.mk|Makefile|Kbuild|*.service|*.socket|*.mount|*.automount|*.swap|*.target|*.path|*.slice|*.timer|*.init|*.cases) echo hash ;;
	*.c|*.h|*.js|*.mjs|*.cjs|*.ts|*.tsx|*.mts|*.cts|*.go) echo slash block ;;
	*.css|*.ld) echo block ;;
	*.html|*.htm|*.svg|*.xml) echo tag ;;
	*.md) echo sole ;;
	?*.*) ;;
	*) case $2 in
		'#!'*lua*) echo dash ;;
		'#!'*node*) echo slash block ;;
		*) echo hash ;;
		esac ;;
	esac
}

# whether <line> holds the holder's line between what the regexes <lead> and <tail> match
says() {
	[[ $1 =~ ^$2"SPDX-FileCopyrightText: (c) "[0-9]{4}(-[0-9]{4})?" $holder"$3$ ]]
}

# whether <first>, or <second> under a line that only opens the comment, holds the header in the style <style>
headed() {
	says "$2" "${lead[$1]}" "${tail[$1]}" ||
		{ [ -n "${opening[$1]}" ] && [ "$2" = "${opening[$1]}" ] && says "$3" "${under[$1]}" "${end[$1]}"; }
}

# the text of <path>, the index's or the working tree's
text() {
	if [ -n "$CHECK_STAGED" ]; then
		git cat-file blob ":0:$1"
	else
		cat -- "$1"
	fi 2> /dev/null
}

# whether <path> is a file, and neither a symbolic link nor a submodule
plain() {
	if [ -n "$CHECK_STAGED" ]; then
		[[ $(git ls-files -s -- ":(literal)$1") == 100* ]]
	else
		[ -f "$1" ] && [ ! -L "$1" ]
	fi
}

listed=$(text "$list")
mapfile -t patterns < <(grep -v '^[[:space:]]*\(#\|$\)' <<< "$listed")

exempted() {
	local pattern
	for pattern in "${patterns[@]}"; do
		[[ $1 == $pattern ]] && return 0
	done
	return 1
}

# whether the commit removes a path, which may leave a pattern of the list with no file
removes() {
	[ -n "$CHECK_STAGED" ] && [ -n "$(git diff --cached --name-only --diff-filter=DR)" ]
}

status=0

if removes || printf '%s\n' "${@#./}" | grep -qxF "$list"; then
	unreasoned=$(list=$list awk '
		/^[[:space:]]*$/ { reason = 0; next }
		/^[[:space:]]*#/ { if ($0 ~ /^[[:space:]]*#[[:space:]]*[^[:space:]]/ && $0 !~ /SPDX-/) reason = 1; next }
		!reason { print ENVIRON["list"] ":" FNR ": copyright: " $0 " has no reason, a # line of text above it in its block of lines" }' <<< "$listed")
	[ -z "$unreasoned" ] || { printf '%s\n' "$unreasoned"; status=1; }
	mapfile -d '' -t tracked < <(git ls-files -z)
	for pattern in "${patterns[@]}"; do
		for path in "${tracked[@]}"; do
			[[ $path == $pattern ]] && continue 2
		done
		echo "$list: copyright: $pattern matches no file that git tracks, so it leaves nothing out"
		status=1
	done
fi

for path in "$@"; do
	path=${path#./}
	plain "$path" || continue
	[[ -n $vendored && $path =~ $vendored ]] && continue
	exempted "$path" && continue
	[ "$(text "$path" | head -c 8000 | tr -cd '\0' | wc -c)" -eq 0 ] || continue
	mapfile -t -n 4 lines < <(text "$path" | head -n 4 | tr -d '\r')
	read -ra kinds <<< "$(styles "$path" "${lines[0]}")"
	[ ${#kinds[@]} -gt 0 ] || continue

	# what a kind lets come before its comment
	case ${kinds[0]} in
	tag)
		[[ ${lines[0]} != '<?xml'* ]] || lines=("${lines[@]:1}")
		while [[ ${lines[0]} =~ $declaration ]]; do
			lines=("${lines[@]:1}")
		done ;;
	sole)
		[ "${lines[0]}" != --- ] || { kinds=(hash); lines=("${lines[@]:1}"); } ;;
	*)
		[[ ${lines[0]} != '#!'* ]] || lines=("${lines[@]:1}") ;;
	esac

	wants=
	for style in "${kinds[@]}"; do
		headed "$style" "${lines[0]}" "${lines[1]}" && continue 2
		printf -v header -- "${form[$style]}" "$want"
		wants+="${wants:+ or }\`$header\`"
	done
	echo "$path:1: copyright: opens with no copyright header; it wants $wants"
	status=1
done

exit $status

