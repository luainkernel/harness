#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The decisions.txt and the prs.txt a session keeps for the maintainer in its directory are what
# tools/decisions-render.sh and tools/prs-render.sh wrote, and neither is written or edited by hand. Reads
# <directory>, which tools/checks/session-dir.sh names for a session: the sums each render wrote beside its file,
# decisions.sum and prs.sum, cover the file and what it was rendered from, and a file with no sums, or one that
# does not match them, is named, with the render that writes it again; so is what was edited after the render,
# which leaves the file a render behind. A directory with neither file and one that is not there are silent.
# Exits 1 where it names one.
#
# Usage: bash tools/checks/session-files.sh <directory>

dir=${1%/}
named=0
for list in decisions prs; do
	[ -f "$dir/$list.txt" ] || continue
	render="bash tools/$list-render.sh $dir"
	if [ ! -f "$dir/$list.sum" ]; then
		echo "$dir/$list.txt: written by hand, no $list.sum beside it; keep what it holds in the items and render it with $render"
		named=1
		continue
	fi
	while read -r failed; do
		case $failed in
			"$list.txt") echo "$dir/$list.txt: edited since the render wrote it; edit the items and render it again with $render" ;;
			*) echo "$dir/$failed: changed since $list.txt was rendered from it; render it again with $render" ;;
		esac
		named=1
	done < <(cd "$dir" && sha256sum -c "$list.sum" 2> /dev/null | sed -n "s/: FAILED.*//p")
done
exit $named

