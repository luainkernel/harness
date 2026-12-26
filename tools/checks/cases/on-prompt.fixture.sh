#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the transcripts on-prompt.cases reads: past.jsonl, whose last
# request carried 300000 tokens of context, and under.jsonl, whose last carried 299000, and those of a
# session whose last reply ended on the clear notice: ended.jsonl, with no message after it,
# notified.jsonl, where the notification that woke it is written, spoken.jsonl, where a message of the
# maintainer's follows, and plain.jsonl, whose last reply ended on no notice; and titled.jsonl, a session
# whose directory under /tmp, a link to one here, holds the orders.txt its messages are recorded in;
# resumed.jsonl, that session past the limit once it read the hand-off it continues, which carries a task; and
# said.sh, which a case names as its BASH_ENV to have what the hook prints only where it holds $FOUND, as
# the hook's own trap takes the place of the one named.sh sets.
#
# Usage: bash tools/checks/cases/on-prompt.fixture.sh <dir>

for transcript in past:300000 under:299000; do
	jq -nc --argjson context "${transcript#*:}" '{type: "assistant", message: {model: "claude-opus-5-5",
		usage: {input_tokens: 10, cache_creation_input_tokens: 990, cache_read_input_tokens: ($context - 1000)}}}' \
		> "$1/${transcript%:*}.jsonl" || exit 1
done

reply() { jq -nc --arg text "$1" '{type: "assistant", message: {role: "assistant", content: [{type: "text", text: $text}]}}'; }
human() { jq -nc --arg text "$1" '{type: "user", timestamp: "2026-12-17T09:30:00Z", message: {role: "user", content: $text}}'; }
notice=$'Hand-off written.\n\n---\n\n# 🧹🧹🧹 THE SESSION CAN BE CLEARED 🧹🧹🧹\n\n1. `/clear`\n2. `continue`\n\nHand-off: `h.md`\n\n---'
{ human go; reply "$notice"; } > "$1/ended.jsonl" || exit 1
{ cat "$1/ended.jsonl"; jq -nc '{type: "user", message: {role: "user", content: "<task-notification>\n<status>completed</status>"}}'; } > "$1/notified.jsonl" || exit 1
{ cat "$1/ended.jsonl"; human continue; reply Segue.; } > "$1/spoken.jsonl" || exit 1
{ human go; reply Segue.; } > "$1/plain.jsonl" || exit 1
title=on-prompt-cases-${1##*/} # a run's own: two runs at once would share a link
find /tmp -maxdepth 1 -name 'session-on-prompt-cases-*' -xtype l -delete # the links of runs that ended
jq -nc --arg title "$title" '{type: "custom-title", customTitle: $title}' > "$1/titled.jsonl" || exit 1
cat > "$1/said.sh" << 'EOT' || exit 1
unset BASH_ENV
jq() { case $* in *hookSpecificOutput*) command jq "$@" | grep -F -- "$FOUND" ;; *) command jq "$@" ;; esac; }
EOT
mkdir "$1/session" && ln -sfn "$1/session" "/tmp/session-$title" || exit 1
mkdir "$1/handoff" && echo 'task example/project#1' > "$1/handoff/tasks.md" || exit 1
{ cat "$1/titled.jsonl"
	jq -nc --arg path "$1/handoff/tasks.md" '{type: "attachment", attachment: {content: ("continues " + $path + ":")}}'
	reply "$1/handoff/tasks.md"
	cat "$1/past.jsonl"; } > "$1/resumed.jsonl" || exit 1
exit 0

