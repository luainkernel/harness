#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the transcripts on-prompt.cases reads, each named for the state of
# the session it shows, and said.sh, which a case names as its BASH_ENV to have what the hook prints only
# where it holds $FOUND.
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
record() {
	local text
	for text; do
		jq -nc --arg text "$text" '{type: "attachment", attachment: {type: "hook_additional_context", content: [$text]}}'
	done
}
# a text made up here could lack the words on-prompt.sh looks for
ask() { CLAUDE_PROJECT_DIR=$1 bash "$(dirname "$0")/../handoff-ask.sh" "$2" s "$1/past.jsonl" "$3"; }
held=('[question] Asked.' '[table] Cells.' '[orders] This message is O1.' "$(ask "$1" 300000)")
{ cat "$1/titled.jsonl"; record "${held[@]}"; cat "$1/past.jsonl"; } > "$1/held.jsonl" || exit 1
{ cat "$1/held.jsonl"; jq -nc '{type: "system", subtype: "compact_boundary", compactMetadata: {trigger: "auto"}}'
	cat "$1/past.jsonl"; } > "$1/compacted.jsonl" || exit 1
{ cat "$1/held.jsonl"
	jq -nc '{type: "user", message: {role: "user", content: [{type: "tool_result", content: "Command running in background with ID: bb1"}]}}'
	cat "$1/past.jsonl"; } > "$1/running.jsonl" || exit 1
{ cat "$1/resumed.jsonl"; record "${held[@]}"; cat "$1/past.jsonl"; } > "$1/carried.jsonl" || exit 1
{ cat "$1/ended.jsonl"; record '[woken] Record it.'; } > "$1/woken.jsonl" || exit 1
{ record '[handoff] Write it, then go on working.'; cat "$1/past.jsonl"; } > "$1/away.jsonl" || exit 1
{ record "$(ask "$1" "" woken)"; cat "$1/past.jsonl"; } > "$1/noticed.jsonl" || exit 1
{ jq -nc '{type: "assistant", message: {content: [{type: "tool_use", input: {type: "hook_additional_context", content: "[question] Asked."}}]}}'
	cat "$1/past.jsonl"; } > "$1/mentioned.jsonl" || exit 1
exit 0

