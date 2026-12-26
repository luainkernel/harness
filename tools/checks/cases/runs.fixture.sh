#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, the transcripts the args cases of runs.cases read, as Claude
# Code records them: none, with no launch; flight, a workflow and a command launched; workflow, one
# whose notification came; command, one whose notification came; both, each ended; stopped, one the
# session stopped; monitor, a monitor started, whose events carry no status, and a subagent's hand-back;
# unstarted, a notification of a run whose launch the transcript does not hold; agent, a background
# subagent launched; end, the notification of the workflow flight launched; launched.jsonl, a session that
# launched a workflow, and chain.jsonl, the session a /clear of it started.
#
# Usage: bash tools/checks/cases/runs.fixture.sh <dir>

cd "$1" || exit 1
result() {
	jq -nc --arg text "$1" '{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t", content: $text}]}}'
}
launch() { result "Workflow launched in background. Task ID: $1
Summary: Implement an issue"; }
background() { result "Command running in background with ID: $1. Output is being written to: /tmp/$1.output"; }
notify() {
	jq -nc --arg text "<task-notification>
<task-id>$1</task-id>
<status>completed</status>
</task-notification>" '{type: "queue-operation", operation: "enqueue", content: $text}'
}
stop() { result "{\"message\":\"Successfully stopped task: $1 (Implement an issue)\"}"; }

: > none
{ launch wa1; background bb1; } > flight
{ launch wa1; background bb1; notify wa1; } > workflow
{ launch wa1; background bb1; notify bb1; } > command
{ launch wa1; background bb1; notify bb1; notify wa1; } > both
{ launch wa1; background bb1; stop bb1; } > stopped
{
	result "Monitor started (task mc1, timeout 300000ms)."
	jq -nc '{type: "queue-operation", operation: "enqueue", content: "<task-notification>\n<task-id>mc1</task-id>\n<event>line</event>\n</task-notification>"}'
	jq -nc '{type: "user", message: {role: "user", content: "<agent-message from=\"review:1\">done</agent-message>"}}'
} > monitor
notify wz9 > unstarted
jq -nc '{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t", content: [{type: "text", text: "Async agent launched successfully."}]}]}, toolUseResult: {isAsync: true, status: "async_launched", agentId: "a1"}}' > agent
notify wa1 > end
launch wa1 > launched.jsonl
jq -nc '{type: "derived-from", sessions: [{type: "claude_code_session", id: "launched", via: "clear"}]}' > chain.jsonl
exit 0

