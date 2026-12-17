#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PostToolBatch adapter: after the tool calls of a request resolve, and before the next one, reads
# the session's transcript through tools/checks/context.sh, with CROSSING set, and, when the request
# before the batch carried the hand-off limit and the one before it did not, tells the turn through
# tools/checks/handoff-ask.sh to write its hand-off with its next call. on-prompt.sh asks at a
# message, and a turn that crosses the limit and Claude Code's window with no message between never
# reads it (luainkernel/harness#429). A subagent's call carries the session's transcript_path, the main
# thread's, so it is left to its own: its context is its own, which ceiling-guard.sh reads. The check
# is a plain path-taking script (tools/checks.md), this only translates.

input=$(cat)
command -v jq > /dev/null || exit 0
printf '%s' "$input" | jq -e '.agent_id // empty' > /dev/null && exit 0

checks="$(dirname "$0")/../../tools/checks"
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty')
context=$(CROSSING=1 bash "$checks/context.sh" "$transcript")
[ -n "$context" ] || exit 0

jq -cn --arg ctx "$(bash "$checks/handoff-ask.sh" "$context" "$(printf '%s' "$input" | jq -r '.session_id')" "$transcript" now)" \
	'{hookSpecificOutput: {hookEventName: "PostToolBatch", additionalContext: $ctx}}'
exit 0

