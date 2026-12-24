#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A reply that says the session can be cleared, or that ends a turn which wrote the session's hand-off,
# ends on the clear notice, the block --block prints, set apart from the text above it: the maintainer misses
# a line in bold inside a reply. The turn began at the last prompt the transcript holds. So does a turn a
# run's return woke after a reply that ended on the notice, with no message of the maintainer's between, which
# writes the hand-off and ends on the notice again, since the notice asked him for the clear. The notice names
# the runs in flight, those runs.sh reads from the transcript, since the return of one is what wakes the
# session. Names a reply that does not end on the block, with the block, or one that points at a hand-off
# never written, and exits 1. A monitor and a background subagent are not among the runs it names. No hook
# refuses a call of the woken turn: what asks it to take no step is the text of handoff-ask.sh and this check.
#
# Usage: bash tools/checks/clear-notice.sh <reply> <hand-off> [<transcript>]
#        bash tools/checks/clear-notice.sh --block <hand-off> [<transcript>]   prints the block
#        bash tools/checks/clear-notice.sh --woken <transcript>   exits 0 where the notice is the last word

title='# 🧹🧹🧹 THE SESSION CAN BE CLEARED 🧹🧹🧹'

block() {
	local runs
	runs=$(bash "$(dirname "$0")/runs.sh" "$2" | paste -sd, | sed 's/,/, /g')
	printf -- '---\n\n%s\n\n1. `/clear`\n2. `continue`\n\nHand-off: `%s`\n' "$title" "$1"
	[ -z "$runs" ] || printf 'In flight, whose return wakes the session: %s\n' "$runs"
	printf '\n---'
}

# the transcript's messages from its end back, a letter each: h, a message of his, which is what no tool
# result, note of Claude Code's or compaction's summary is, w, a message that wakes the session and he did
# not write, a task's notification, a subagent's hand-back or a message of another session, and n, a reply
# of the session that ended on the notice; the letters before the first h are what came since his last
# message, and the read stops there, since a transcript runs to hundreds of megabytes
messages() {
	tac "$1" 2> /dev/null | jq -Rr --unbuffered --arg title "$title" 'fromjson? |
		if .type == "user" and (.isMeta | not) and (.isSidechain | not) and (.isCompactSummary | not) and
			(.message.content | if type == "string" then test("^<(task-notification>|agent-message |cross-session-message )") | not
				else all(.[]?; .type != "tool_result") end) then "h"
		elif .type == "user" and (.isSidechain | not) and (.message.content | type == "string") and
			(.message.content | test("^<(task-notification>|agent-message |cross-session-message )")) then "w"
		elif .type == "assistant" and (.isSidechain | not) and
			([.message.content[]? | select(.type == "text") | .text | split("\n")[-14:] | index($title)] | any)
		then "n" else empty end' 2> /dev/null | awk '{ printf "%s", $0 } /h/ { exit }'
}

if [ "$1" = --block ]; then
	block "$2" "$3"
	echo
	exit 0
fi
# a notification that reaches the hook before its message is in the transcript leaves the notice the last
if [ "$1" = --woken ]; then
	[[ $(messages "$2") =~ ^w*n ]]
	exit
fi

reply=$1
handoff=$2
transcript=$3
[ -f "$reply" ] || exit 0
woken=

clears='\bpode(m)?( j[aá])? (ser limp|limpar a sess|dar (um )?/?clear)|\b(can|may) (now )?be cleared\b|\b(safe|ready) to (be )?clear\b|\bclear (the|this) session\b'

# whether the hand-off was written since the turn began: its mtime against the last prompt's timestamp,
# a prompt being what no tool result or note of Claude Code's is
written() {
	[ -f "$handoff" ] && [ -f "$transcript" ] || return 1
	local began
	# head, not jq's first(): jq 1.6's fromjson? catches the break first() stops on, and prints every prompt
	began=$(tac "$transcript" | jq -Rr 'fromjson? | select(.type == "user" and (.isMeta | not) and
		(.message.content | type == "string" or all(.[]?; .type != "tool_result"))) | .timestamp' | head -n 1)
	[ -n "$began" ] && [ "$(date -r "$handoff" +%s)" -ge "$(date -d "$began" +%s)" ]
}

# a turn that began on a notification, after a reply that ended on the notice and with no message of his between
[[ $(messages "$transcript") =~ ^n*w+n ]] && woken=1
# a phrase quoted, or code, is one talked about, not one said
sed -E 's/`[^`]*`//g; s/"[^"]*"//g; s/[*_]//g' "$reply" | grep -qiE "$clears" || written || [ -n "$woken" ] || exit 0

if [ ! -f "$handoff" ]; then
	echo "$reply: says the session can be cleared, and no hand-off was written to $handoff; write it, then end the reply on the clear notice"
	exit 1
fi
if [ -n "$woken" ] && ! written; then
	echo "$reply: a run's return woke the session after it ended on the clear notice, and the maintainer sent no message since; record what it returned in $handoff, take no other step, and end the reply on the clear notice, a blank line above it:"
	block "$handoff" "$transcript"
	echo
	exit 1
fi
# the reply's last lines, trailing spaces dropped, against the block's, a blank line above it
BLOCK=$(block "$handoff" "$transcript") awk 'BEGIN { n = split(ENVIRON["BLOCK"], want, "\n") }
	{ sub(/[[:space:]]+$/, ""); line[NR] = $0; if ($0 != "") last = NR }
	END {
		if (last < n) exit 1
		for (i = 1; i <= n; i++) if (line[last - n + i] != want[i]) exit 1
		exit !(last == n || line[last - n] == "")
	}' < "$reply" && exit 0
echo "$reply: ends without the clear notice, where it says the session can be cleared or ends the turn that wrote its hand-off; end it on these lines, a blank line above them:"
block "$handoff" "$transcript"
echo
exit 1

