#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints the runs a session launched whose end has not reached it, the id of each a line, the oldest
# first: a workflow and a background command, which the transcript shows launched by the result of the
# call, "Workflow launched in background. Task ID: <id>" and "Command running in background with ID:
# <id>", and ended by the notification that carries a <status>, or by the stop of the task. A run's
# return wakes the session, which the clear notice names for the maintainer.
# With --agents it prints the runs that hold agents, a workflow and a background subagent, no command:
# a subagent is one the result of its call gives with its agentId as async_launched, or in the background,
# as a forked skill's, or one a SendMessage resumed, its resumedAgentId, and it ends as a workflow does. A
# /clear and a compaction leave the runs going, so these are read over the transcripts of the sessions they
# ended too (session_chain).
# A monitor is not read: its events carry no <status>, and the notice at its expiry, which no transcript
# of this host holds, is no end this reads. Without --agents, nor is a background subagent. Prints nothing
# where the transcript cannot be read.
# With --checkout it prints the runs that hold agents too, over the transcripts it is handed, the oldest
# first, and walks none of their chains: a launch one of them shows and another ends is ended. It names a
# workflow by its run id, which names the directory of its logs under subagents/workflows/, and not by its
# task id.
#
# Usage: bash tools/checks/runs.sh [--agents] <transcript>
#        bash tools/checks/runs.sh --checkout <transcript>...

agents= checkout=
[ "$1" = --agents ] && { agents=1; shift; }
[ "$1" = --checkout ] && { agents=1; checkout=1; shift; }
[ -f "$1" ] || exit 0
launched='Workflow launched in background\. Task ID: '
transcripts=("$1")
if [ -n "$checkout" ]; then
	transcripts=("$@")
elif [ -n "$agents" ]; then
	. "$(dirname "$0")/reader-runs.sh"
	mapfile -t transcripts < <(session_chain "$1" | tac)
else
	launched+='|Command running in background with ID: '
fi
grep -hsE 'Workflow launched in background|running in background with ID|async_launched|"background":true|resumedAgentId|<task-notification>|Successfully stopped task' "${transcripts[@]}" |
	jq -rR --arg launched "$launched" --arg agents "$agents" 'fromjson? |
		(if .type == "queue-operation" and .operation == "enqueue" then .content
			elif .type == "user" then .message.content | if type == "string" then . else .[]? | select(.type? == "tool_result") | .content | strings end
			else empty end | . as $text | capture("^((?:" + $launched + ")(?<run>[a-z0-9]+)|<task-notification>\\s*<task-id>(?<end>[a-z0-9]+)(?=(?s:.*)<status>)|\\{\"message\":\"Successfully stopped task: (?<stop>[a-z0-9]+))") |
			if .run then "+ " + .run + " " + (($text | capture("Run ID: (?<id>wf_[a-z0-9-]+)").id) // .run)
			else "- " + (.end // .stop) end),
		# the content of a subagent launch is a list of blocks, and the fields beside it name the agent
		(select($agents != "") | .toolUseResult | objects | (select(.status == "async_launched" or .background == true) | .agentId), .resumedAgentId | strings | "+ " + .)' 2> /dev/null |
	awk -v checkout="$checkout" '$1 == "+" { at[$2] = ++n; id[$2] = NF > 2 ? $3 : $2 } $1 == "-" { delete at[$2] }
		END { for (run in at) print at[run], (checkout ? id[run] : run) }' | sort -n | cut -d' ' -f2
exit 0

