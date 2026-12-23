#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what clear-notice.cases reads: the replies plain.txt, which
# ends on no notice, notice.txt, which ends on it, and flight.txt, which ends on it with the run in
# flight named; the hand-offs fresh.md, written at 10:05 after the notification that woke the session
# at 10:00, and stale.md, written at 09:00 before it; and the transcripts of a session whose reply
# ended on the notice: woken.jsonl, which a notification follows, unwritten.jsonl, the same before the
# notification is written to the transcript, spoken.jsonl, where a message of the maintainer's comes
# between, plain.jsonl, where the reply before the notification ended on no notice, chain.jsonl, which
# a notification wakes twice, each turn ending on the notice, flight.jsonl, which a run launched before
# the notice and still in flight precedes, and returned.jsonl, the same run returned.
#
# Usage: bash tools/checks/cases/clear-notice.fixture.sh <dir>

dir=$1

notice() { printf -- '---\n\n# 🧹🧹🧹 THE SESSION CAN BE CLEARED 🧹🧹🧹\n\n1. `/clear`\n2. `continue`\n\nHand-off: `fresh.md`\n%s\n---\n' "${1:+$1$'\n'}"; }
reply() { jq -nc --arg text "$1" '{type: "assistant", message: {role: "assistant", content: [{type: "text", text: $text}]}}'; }
human() { jq -nc '{type: "user", timestamp: "2026-12-17T09:30:00Z", message: {role: "user", content: "continue"}}'; }
wake() { jq -nc --arg text "<task-notification>
<task-id>$1</task-id>
<status>completed</status>
</task-notification>" '{type: "user", timestamp: "2026-12-17T10:00:00Z", message: {role: "user", content: $text}}'; }
launch() { jq -nc --arg text "Workflow launched in background. Task ID: $1" '{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t", content: $text}]}}'; }

printf 'Recebi o resultado, sigo com o próximo passo.\n' > "$dir/plain.txt" || exit 1
notice '' > "$dir/notice.txt" || exit 1
notice 'In flight, whose return wakes the session: wrun1' > "$dir/flight.txt" || exit 1
echo > "$dir/fresh.md"
echo > "$dir/stale.md"
touch -d '2026-12-17T10:05:00Z' "$dir/fresh.md" || exit 1
touch -d '2026-12-17T09:00:00Z' "$dir/stale.md" || exit 1

{ human; reply "$(notice '')"; } > "$dir/unwritten.jsonl" || exit 1
{ cat "$dir/unwritten.jsonl"; wake wrun1; } > "$dir/woken.jsonl" || exit 1
{ cat "$dir/unwritten.jsonl"; human; reply 'Segue.'; wake wrun1; } > "$dir/spoken.jsonl" || exit 1
{ human; reply 'Segue com o próximo passo.'; wake wrun1; } > "$dir/plain.jsonl" || exit 1
{ cat "$dir/woken.jsonl"; reply "$(notice '')"; wake wrun2; } > "$dir/chain.jsonl" || exit 1
{ human; launch wrun1; reply "$(notice 'In flight, whose return wakes the session: wrun1')"; wake wrun2; } > "$dir/flight.jsonl" || exit 1
{ human; launch wrun1; reply "$(notice '')"; wake wrun1; } > "$dir/returned.jsonl" || exit 1
cp "$dir/notice.txt" "$dir/a=b.txt" || exit 1
exit 0

