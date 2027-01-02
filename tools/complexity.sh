#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints the complexity label a pull request carries, read from the lines it adds as GitHub counts
# them against its base: up to 40 `complexity: small`, up to 150 `complexity: medium`, past that
# `complexity: large`. The maintainer picks what he reviews by that label, the small first; the lines
# a change removes do not count, since a removal reads at a glance.
#
# With --set it labels the pull request too: it removes each other `complexity:` label, adds that one,
# reads the labels back and prints what it replaced, and it writes nothing where that one is the only
# one carried. It exits 1 where GitHub does not answer a read, nothing written where that read comes
# before the write, and where the labels read back are not that one alone.
#
# Usage: bash tools/complexity.sh [--set] <number> [<owner>/<repo>] <token file>   (by default, the repository origin names)

write=
[ "$1" != --set ] || { write=1; shift; }
[ $# -eq 2 ] || [ $# -eq 3 ] || { echo "usage: $0 [--set] <number> [<owner>/<repo>] <token file>" >&2; exit 2; }
. "$(dirname "$(readlink -f "$0")")/checks/project.sh"
project_token "${!#}"
set -- "${@:1:$#-1}"
die() { echo "complexity: $1" >&2; exit 1; }

repo=${2:-$(project_repo)}
added=$(gh api "repos/$repo/pulls/$1" -q .additions) || die "$repo#$1 cannot be read"
if [ "$added" -le 40 ]; then
	size=small
elif [ "$added" -le 150 ]; then
	size=medium
else
	size=large
fi
label="complexity: $size"
[ "$write" ] || { echo "$label"; exit; }

labels=repos/$repo/issues/$1/labels
# the complexity: labels the pull request carries, one a line
carried() { gh api "$labels?per_page=100" -q '.[].name | select(startswith("complexity:"))'; }

old=$(carried) || die "the labels of $repo#$1 cannot be read, so nothing was written"
[ "$old" != "$label" ] || { echo "$label"; exit; }
others=$(grep -vxF "$label" <<< "$old")
while read -r name; do
	[ -z "$name" ] || gh api -X DELETE "$labels/$(jq -rn --arg name "$name" '$name | @uri')" > /dev/null
done <<< "$others"
gh api -X POST "$labels" -f "labels[]=$label" > /dev/null

now=$(carried) || die "the labels of $repo#$1 cannot be read back after the write"
[ "$now" = "$label" ] || die "the labels of $repo#$1 read back as ${now:-none}, not as $label alone"
echo "$label${others:+, replacing ${others//$'\n'/, }}"

