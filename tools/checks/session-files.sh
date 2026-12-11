#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The status.txt and the decisions.txt a session keeps for the maintainer in its directory are what
# tools/status-render.sh and tools/decisions-render.sh wrote from the items beside them, and a turn that
# ends on one written or edited by hand loses the layout the maintainer corrected, as the sessions that
# rebuilt them by hand did (luainkernel/harness#369, luainkernel/harness#385). Reads <directory>, which
# tools/checks/session-dir.sh names for a session, for each of the two files that stands there: the
# sums its renderer wrote beside it, status.sum and decisions.sum, name the file and the items it was
# rendered from, and a file with no sums, or one that does not match them, is named, with the render
# that writes it again; so are the items edited after the render, which leave it a render behind. A file
# that stands in no directory, a directory with neither file and one that is not there are silent.
# Exits 1 where it names one.
#
# Usage: bash tools/checks/session-files.sh <directory>

dir=${1%/}
[ -d "$dir" ] || exit 0

named=0
for file in status decisions; do
	[ -f "$dir/$file.txt" ] || continue
	case $file in
		status) render="bash tools/status-render.sh --session <id> $dir/items.txt" ;;
		decisions) render="bash tools/decisions-render.sh $dir" ;;
	esac
	if [ ! -f "$dir/$file.sum" ]; then
		echo "$dir/$file.txt: written by hand, no $file.sum beside it; keep what it holds in the items and render it with $render"
		named=1
		continue
	fi
	while read -r failed; do
		case $failed in
			"$file.txt") echo "$dir/$file.txt: edited since the render wrote it; edit the items and render it again with $render" ;;
			*) echo "$dir/$failed: changed since $file.txt was rendered from it; render it again with $render" ;;
		esac
		named=1
	done < <(cd "$dir" && sha256sum -c "$file.sum" 2> /dev/null | sed -n 's/: FAILED.*//p')
done
exit $named

