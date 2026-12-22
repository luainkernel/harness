#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args cases of idle.cases read: wait, a reply that ends
# on a run in flight, and the transcripts of a session that launched the workflows wa and wb, as Claude
# Code records them: two, where neither has ended; notified, where wa's notification came; stopped,
# where the session stopped wb; and three, where wc launched after wa's notification.
#
# Usage: bash tools/checks/cases/idle.fixture.sh <dir>

cd "$1" || exit 1
printf 'A suite da #123 está rodando.\n' > wait
launch() {
	printf '{"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t%s","content":"Workflow launched in background. Task ID: %s\\nSummary: Implement an issue"}]}}\n' "$1" "$1"
}
notify() {
	printf '{"type":"queue-operation","operation":"enqueue","content":"<task-notification>\\n<task-id>%s</task-id>\\n<status>completed</status>\\n</task-notification>"}\n' "$1"
}
stop() {
	printf '{"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"s%s","content":"{\\"message\\":\\"Successfully stopped task: %s (Implement an issue)\\"}"}]}}\n' "$1" "$1"
}
{ launch wa; launch wb; } > two
{ launch wa; launch wb; notify wa; } > notified
{ launch wa; launch wb; stop wb; } > stopped
{ launch wa; launch wb; notify wa; launch wc; } > three
printf 'D3 aguarda a sua decis\303\243o.\n' > a=b

