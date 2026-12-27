#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (SendMessage) hook: an agent a workflow launched is not messaged while the workflow waits
# on it. The message resumes a copy of the agent from its transcript, and the copy runs beside the
# original, in its worktree and on the host: two writers in one tree and two cycles against one device.
# Blocks (exit 2) a message to an agent whose transcript sits under the session's
# subagents/workflows/<run>/ and whose run's journal.jsonl holds neither its
# result nor its failure yet. What one session hands another is an issue, which the message only names, so its
# state is read there and no receipt is asked for (AGENTS.md, "Skills"): blocks too a message with a text
# that names no issue or pull request, #N or its URL, to a recipient other than main and the agents whose
# transcripts sit under the session's subagents/. An agent of the session's addressed by a name and not by
# its id reads as a session. The guard reads that a number is there, not that the issue holds the finding.
# Reads the tool call on stdin, and the session's directory from its
# transcript_path, the layout Claude Code writes; where that layout is not found the guard passes.

input=$(cat)

field() {
	printf '%s' "$input" | grep -oE "(^|[^\\\\])\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | head -n 1 |
		sed -E 's/.*"([^"]*)"$/\1/'
}

to=$(field to)
to=${to%% \[*}
transcript=$(field transcript_path)
[ -n "$to" ] && [ -n "$transcript" ] || exit 0

for agent in "${transcript%.jsonl}"/subagents/workflows/*/"agent-$to.jsonl"; do
	[ -f "$agent" ] || continue
	grep -qE "\"type\":\"(result|failed)\",[^}]*\"agentId\":\"$to\"" "$(dirname "$agent")/journal.jsonl" 2>/dev/null && continue
	echo "send-guard: $to is an agent of a workflow that is still waiting on it, and a message to it resumes a copy that runs beside it, in its worktree and on the host: act on its result when it returns, or, where the run cannot finish as launched, stop it and relaunch it with notes." >&2
	exit 2
done

[ "$to" != main ] && [ -f "$transcript" ] && command -v jq > /dev/null || exit 0
[ -z "$(find "${transcript%.jsonl}/subagents" -name "agent-$to.jsonl" -print -quit 2> /dev/null)" ] || exit 0
message=$(printf '%s' "$input" | jq -r '.tool_input.message // empty' 2> /dev/null)
[ -n "$message" ] && ! printf '%s' "$message" | grep -qE '#[0-9]+|/(issues|pull)/[0-9]+' || exit 0
echo "send-guard: this message to $to names no issue: file what it hands over, a finding, a request or a hand-off, as an issue of the repository that owns the work, or as a comment on the one that covers it, and send its number. An agent of this session's own is addressed by its id." >&2
exit 2

