#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A session that continues a hand-off takes its queue: a turn that ends with nothing in flight, on a reply
# that reports the first item and forgets the others, leaves the work stopped until the maintainer asks.
# The hand-off is the one on-start.sh named, `continues <path>`, in <transcript>, once a call of the
# session read it. Its queue is each numbered item under a heading that opens with `Lançar primeiro`,
# `Depois`, `Fila`, `Launch first`, `Next` or `Queue`. Names each item none of whose issues,
# `<owner>/<repo>#<N>` or `<repo>#<N>` as the item spells it, a text or a call of the session names, and exits 1.
# A reply that names a run in flight passes, and so does one that ends on the clear notice, whose hand-off holds
# the queue. Not read: an item that names no issue, and whether an item that was named was also taken.
#
# Usage: bash tools/checks/queue-idle.sh <reply> <transcript>

reply=$1 transcript=$2
[ -s "$reply" ] && [ -f "$transcript" ] || exit 0

# the clear notice names the runs in flight under `THE SESSION CAN BE CLEARED`
flight='THE SESSION CAN BE CLEARED|\b(rodando|em (andamento|execução|voo|curso)|running|in (flight|progress))\b'
! grep -qiE "$flight" < "$reply" || exit 0

handoff=$(grep -m 1 -oE 'continues [^ "\\]*/handoff/[^ "\\]*\.md' < "$transcript" | head -n 1 | cut -d ' ' -f 2-)
[ -s "$handoff" ] || exit 0

# what the session said and called, one text a line
said=$(jq -r 'select(.type == "assistant" and (.isSidechain | not)) | .message.content[]? |
	if .type == "text" then .text elif .type == "tool_use" then .input | tostring else empty end' "$transcript" 2> /dev/null)
[[ $said == *"$handoff"* ]] || exit 0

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

