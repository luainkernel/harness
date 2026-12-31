#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names the files where a change adds or rewrites what a person reads, a comment in code or a passage of a
# README or of a page under doc/; review.js hands such a change to a reader with none of its history, and
# launches none where this names no file.
# A passage is an added line of such a page that is not blank. A comment is an added line that opens one outside
# its strings, as comment.sh reads a line: // and /* of C and JavaScript, with a line of a block comment that
# opens with *, -- of Lua, and # of a shell script, Python, awk, a Makefile or YAML, the language told by the
# extension or, with none, by the shebang. A line is read alone, so one of a long string or of a template that
# holds an opener is named too, which costs a reader that answers for nothing, and one inside a long comment of
# Lua that holds no -- is not.
# The change is what <head> adds since it forked from <base>, a renamed file read against the name it had.
# Exits 1 when it names one, 0 when it names none and 2 where it cannot read the range.
#
# Usage: bash tools/checks/prose.sh <base> <head>

[ $# = 2 ] || { echo "usage: $0 <base> <head>" >&2; exit 2; }
head=$2
# a base past the fork point, master's tip once it moved, would show its later commits reversed
base=$(git merge-base "$1" "$head") || exit 2

. "$(dirname "$(readlink -f "$0")")/added.sh"
. "$(dirname "$(readlink -f "$0")")/comment.sh"

# whether <path> is a page a person reads
page() {
	local name=${1##*/}
	[[ ${name,,} == readme || ${name,,} == readme.* || /$1 == */doc/*.md ]]
}

# the language of the comments of <path>, as comment.sh names it, or nothing where it has none
language() {
	case ${1##*/} in
		*.c | *.h | *.js | *.ts | *.go) echo c ;;
		*.lua) echo lua ;;
		*.sh | *.bash | *.py | *.awk | *.mk | *.yml | *.yaml | *.toml | *.conf | Makefile | Kbuild | Kconfig) echo sh ;;
		*.*) ;;
		*)
			case $(git cat-file blob "$head:$1" 2> /dev/null | head -n 1) in
				'#!'*lua*) echo lua ;;
				'#!'*node*) echo c ;;
				'#!'*sh* | '#!'*python*) echo sh ;;
			esac ;;
	esac
}

status=0
while IFS= read -r -d '' was && IFS= read -r -d '' path; do
	lines=$(plaindiff . -M -U0 "$base" "$head" -- ":(top,literal)$was" ":(top,literal)$path" |
		awk '/^diff / { hunk = 0 } hunk && /^\+/ { print substr($0, 2) } /^@@/ { hunk = 1 }')
	if page "$path"; then
		[[ $lines =~ [^[:space:]] ]] || continue
	else
		lang=$(language "$path")
		[ -n "$lang" ] && awk -v lang="$lang" "$comment_awk"'
			/^#!/ { next }
			comment($0) || lang == "c" && /^[[:space:]]*\*([[:space:]\/]|$)/ { found = 1; exit }
			END { exit !found }' <<< "$lines" || continue
	fi
	printf '%s\n' "$path"
	status=1
done < <(plaindiff . -z --raw -M --diff-filter=ACMRT "$base" "$head" | regular was)
exit $status

