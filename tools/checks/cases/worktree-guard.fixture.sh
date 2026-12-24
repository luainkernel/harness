#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, the session transcripts worktree-guard.cases reads, as Claude
# Code records them: none, with no run; command, a background command; workflow and ended, a workflow in
# flight and one whose notification came; agent, returned and stopped, a background agent in flight, one
# whose notification came and one the session stopped; skill and waited, a forked skill that runs in the
# background and one whose result the call waited for; resumed, an agent that returned and that a
# SendMessage resumed; before, the session two /clear end, which launched an agent; cleared and twice,
# the sessions after the first and the second; and late, one after the first that got the agent's
# notification.
#
# Usage: bash tools/checks/cases/worktree-guard.fixture.sh <dir>

cd "$1" || exit 1
# a tool result of the content <content> beside the fields <fields> Claude Code keeps of it
result() {
	jq -nc --argjson content "$1" --argjson fields "${2:-null}" \
		'{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t", content: $content}]}, toolUseResult: $fields}'
}
workflow() { result "\"Workflow launched in background. Task ID: $1\"" "{\"status\":\"async_launched\",\"taskId\":\"$1\"}"; }
command() { result "\"Command running in background with ID: $1.\"" "{\"backgroundTaskId\":\"$1\"}"; }
agent() {
	result "[{\"type\":\"text\",\"text\":\"Async agent launched successfully.\\nagentId: $1\"}]" \
		"{\"isAsync\":true,\"status\":\"async_launched\",\"agentId\":\"$1\"}"
}
# a forked skill, in the background where <fields> says so, and one the call waited for where none is named
skill() { result '"Skill launched"' "{\"status\":\"forked\"$2,\"agentId\":\"$1\"}"; }
resume() { result '[{"type":"text","text":"Resuming agent"}]' "{\"success\":true,\"resumedAgentId\":\"$1\"}"; }
notify() {
	jq -nc --arg text "<task-notification>
<task-id>$1</task-id>
<status>completed</status>
</task-notification>" '{type: "queue-operation", operation: "enqueue", content: $text}'
}
stop() { result "\"{\\\"message\\\":\\\"Successfully stopped task: $1 (Implement an issue)\\\"}\""; }
# the line a transcript opens with after a /clear ended the session <id>
clear() { jq -nc --arg id "$1" '{type: "derived-from", sessions: [{type: "claude_code_session", id: $id, via: "clear"}]}'; }

: > none.jsonl
command bb1 > command.jsonl
workflow wa1 > workflow.jsonl
{ workflow wa1; notify wa1; } > ended.jsonl
agent a1 > agent.jsonl
{ agent a1; notify a1; } > returned.jsonl
{ agent a1; stop a1; } > stopped.jsonl
skill a2 ',"background":true' > skill.jsonl
skill a2 > waited.jsonl
{ agent a1; notify a1; resume a1; } > resumed.jsonl
agent a3 > before.jsonl
clear before > cleared.jsonl
clear cleared > twice.jsonl
{ clear before; notify a3; } > late.jsonl
exit 0

