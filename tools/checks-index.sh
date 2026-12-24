#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the index of tools/checks.md, the lines between its two index comments: a line for each script of
# tools/checks and .claude/hooks, under the event its header declares it a hook of (hooks.sh) and under
# "On no event" where it declares none, each with the first sentence of its header, up to a period or a
# semicolon that a space follows. A list kept by hand leaves out the script nobody added to it.
# It names a script whose header opens with no sentence, and exits 1. Run from the root of the harness;
# pre-commit runs it with --check, which writes nothing, names an index that is not what it would write and
# exits 1. It reads nothing where the checkout holds no tools/checks.md with the two comments, as a project
# that mounts the harness.
#
# Usage: bash tools/checks-index.sh [--check]

. "$(dirname "$(readlink -f "$0")")/checks/hooks.sh"

# the scripts come in one order in every locale, a session's and the local gate's
export LC_ALL=C

file=tools/checks.md
open='<!-- index: bash tools/checks-index.sh writes it -->'
close='<!-- index end -->'
{ grep -qxF -- "$open" "$file" && grep -qxF -- "$close" "$file"; } 2> /dev/null || exit 0

# the first sentence of the header of <script>, without the declaration of a hook that opens it
sentence() {
	awk 'NR > 1 && !/^#/ { exit }
		NR == 1 && /^#!/ || /SPDX-/ || /^# shellcheck / { next }
		/^#$/ { if (text != "") exit; next }
		{ text = text substr($0, 2) }
		END {
			sub(/^ /, "", text)
			sub(/^[A-Za-z]+( \([^)]*\))? (hook|adapter)[:,] /, "", text)
			if (match(text, /[.;]( |$)/)) text = substr(text, 1, RSTART - 1)
			print text
		}' "$1"
}

lines=$(for script in tools/checks/*.sh tools/checks/*.awk tools/checks/pre-commit .claude/hooks/*.sh; do
	[ -f "$script" ] || continue
	events=$(hook_declared "$script" | cut -f 1 | sort -u)
	text=$(sentence "$script")
	for event in ${events:-none}; do
		printf '%s\t- `%s`: %s\n' "$event" "${script#tools/checks/}" "$text"
	done
done)

index=$(for event in $hook_events none; do
	held=$(awk -F '\t' -v event="$event" '$1 == event { print $2 }' <<< "$lines")
	[ -n "$held" ] || continue
	[ "$event" = none ] && event="On no event"
	printf '\n### %s\n\n%s\n' "$event" "$held"
done)

written=$(awk -v open="$open" -v close_="$close" -v index_="${index//\\/\\\\}" '
	$0 == close_ { print index_ "\n"; skip = 0 }
	!skip
	$0 == open { skip = 1 }' "$file")
status=0
if [ "${1:-}" != --check ]; then
	printf '%s\n' "$written" > "$file" || exit 1
elif [ "$written" != "$(cat "$file")" ]; then
	echo "checks-index: the index of $file is not what tools/checks-index.sh writes: run bash tools/checks-index.sh"
	status=1
fi
silent=$(sed -n 's/.*\t- `\(.*\)`: $/\1/p' <<< "$lines" | sort -u)
[ -z "$silent" ] || { sed 's/^/checks-index: the header opens with no sentence: /' <<< "$silent"; status=1; }
exit $status

