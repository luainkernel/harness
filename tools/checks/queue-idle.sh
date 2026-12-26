#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A session that continues a hand-off takes its queue: a turn that ends with nothing in flight, on a reply
# that reports the first item and forgets the others, leaves the work stopped until the maintainer asks.
# The hand-off is the one the session of <transcript> continues (continues, flight.sh). Its queue is each
# numbered item under a heading that opens with `Lançar primeiro`, `Depois`, `Fila`, `Launch first`, `Next` or
# `Queue`. Names each item none of whose issues, `<owner>/<repo>#<N>` or `<repo>#<N>` as the item spells it, a
# text or a call of the session names, and exits 1. A reply that names a run in flight passes, and so does one
# that ends on the clear notice, whose hand-off holds the queue. Not read: an item that names no issue, and
# whether an item that was named was also taken.
#
# Usage: bash tools/checks/queue-idle.sh <reply> <transcript>

. "$(dirname "$(readlink -f "$0")")/flight.sh"

reply=$1 transcript=$2
[ -s "$reply" ] && [ -f "$transcript" ] || exit 0

! goes_on "$reply" || exit 0

continues "$transcript" || exit 0
handoff=$continued

# each item of the queue on a line of its own, its wrapped lines joined
items=$(awk '
	function flush() { if (item != "") print item; item = "" }
	/^#+ / { flush(); queue = tolower($0) ~ /^#+ (lan(ç|c)ar primeiro|depois|fila|launch first|next|queue)/; next }
	queue && /^[0-9]+\. / { flush(); item = $0; next }
	queue && item != "" && NF { sub(/^[[:space:]]+/, ""); item = item " " $0 }
	END { flush() }' < "$handoff")

named=0
while IFS= read -r item; do
	issues=$(grep -oE '([A-Za-z0-9_.-]+/)?[A-Za-z0-9_.-]+#[0-9]+' <<< "$item") || continue
	taken=
	for issue in $issues; do
		grep -qE "(^|[^A-Za-z0-9_.-])${issue//./\\.}([^0-9]|\$)" < <(cat "$reply"; printf '%s\n' "$said") && taken=1 && break
	done
	[ -z "$taken" ] || continue
	printf '%s: %s\n' "$handoff" "${item:0:200}"
	named=1
done <<< "$items"
[ $named -eq 0 ] && exit 0
echo "$reply: ends with nothing in flight, and the queue of the hand-off holds the items above, which the session neither took nor named; take the first one that waits for nobody before the stop, and say of each other what it waits for"
exit 1

