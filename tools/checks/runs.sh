#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints the runs a session launched whose end has not reached it, the id of each a line, the oldest
# first: a workflow and a background command, which the transcript shows launched by the result of the
# call, "Workflow launched in background. Task ID: <id>" and "Command running in background with ID:
# <id>", and ended by the notification that carries a <status>, or by the stop of the task. A run's
# return wakes the session, which the clear notice names for the maintainer (luainkernel/harness#430).
# A monitor is not read: its events carry no <status>, and the notice at its expiry, which no transcript
# of this host holds, is no end this reads. Nor is a background subagent, whose return reaches the
# session as an <agent-message>. Prints nothing where the transcript cannot be read.
#
# Usage: bash tools/checks/runs.sh <transcript>

[ -f "$1" ] || exit 0
grep -E 'Workflow launched in background|running in background with ID|<task-notification>|Successfully stopped task' "$1" |
	jq -rR 'fromjson? | if .type == "queue-operation" and .operation == "enqueue" then .content
		elif .type == "user" then .message.content | if type == "string" then . else .[]? | select(.type? == "tool_result") | .content | strings end
		else empty end | capture("^((?:Workflow launched in background\\. Task ID: |Command running in background with ID: )(?<run>[a-z0-9]+)|<task-notification>\\s*<task-id>(?<end>[a-z0-9]+)(?=(?s:.*)<status>)|\\{\"message\":\"Successfully stopped task: (?<stop>[a-z0-9]+))") |
		if .run then "+ " + .run else "- " + (.end // .stop) end' 2> /dev/null |
	awk '$1 == "+" { at[$2] = ++n } $1 == "-" { delete at[$2] } END { for (run in at) print at[run], run }' | sort -n | cut -d' ' -f2
exit 0

