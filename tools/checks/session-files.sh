#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The decisions.txt a session keeps for the maintainer in its directory is what tools/decisions-render.sh
# wrote from the items beside it, and a turn that ends on one written or edited by hand loses the layout
# the maintainer corrected, as the sessions that rebuilt it by hand did (luainkernel/harness#385). Reads
# <directory>, which tools/checks/session-dir.sh names for a session: the sums the render wrote beside
# the file, decisions.sum, name it and the items it was rendered from, and a file with no sums, or one
# that does not match them, is named, with the render that writes it again; so are the items edited after
# the render, which leave it a render behind. A directory with no decisions.txt and one that is not there
# are silent. Exits 1 where it names one.
#
# Usage: bash tools/checks/session-files.sh <directory>

dir=${1%/}
[ -d "$dir" ] && [ -f "$dir/decisions.txt" ] || exit 0

render="bash tools/decisions-render.sh $dir"
if [ ! -f "$dir/decisions.sum" ]; then
	echo "$dir/decisions.txt: written by hand, no decisions.sum beside it; keep what it holds in the items and render it with $render"
	exit 1
fi
named=0
while read -r failed; do
	case $failed in
		decisions.txt) echo "$dir/decisions.txt: edited since the render wrote it; edit the items and render it again with $render" ;;
		*) echo "$dir/$failed: changed since decisions.txt was rendered from it; render it again with $render" ;;
	esac
	named=1
done < <(cd "$dir" && sha256sum -c decisions.sum 2> /dev/null | sed -n 's/: FAILED.*//p')
exit $named

