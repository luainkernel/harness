#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# UserPromptSubmit adapter: adds to a turn what the message that opens it asks of the reply. It
# reads the maintainer's message through tools/checks/question.sh and, when
# it asks rather than directs, adds to the turn that the reply opens on the answer and takes no step
# it opens, and through tools/checks/table.sh and, when it asks for a table, how much a cell holds for
# the table to be drawn, and reads the session's transcript through tools/checks/context.sh and, when
# its last request carried 300k tokens or more of context, that the session writes a hand-off at the
# next boundary and ends the reply on the clear notice tools/checks/clear-notice.sh prints, and a task's
# notification, a subagent's hand-back or another session's message that starts a turn after that notice,
# with no message of his since, that the turn records it in the hand-off and ends on the notice again,
# taking no other step. A message of only "auto" or "auto on", in any case,
# marks the maintainer away, a file under scratch/auto/ named by the process, which a compaction and a clear
# keep, until one of only "auto off", whatever he sends between: past the limit the
# session keeps its hand-off current and goes on, read on a notification too, and Claude Code compacts
# it in place of his clear. Each message of his but those, "continue" and the prompts
# Claude Code words for him is recorded by tools/checks/orders.sh in the session's orders.txt, its
# verdict asked of the turn, and the place a decision it takes is written in, since one the conversation
# alone holds goes with it. The checks are plain path-taking scripts (tools/checks.md), this only translates.

input=$(cat)
command -v jq > /dev/null || exit 0

prompt=$(mktemp) || exit 0
trap 'rm -f "$prompt"' EXIT
printf '%s' "$input" | jq -r '.prompt // empty' > "$prompt"
session=$(printf '%s' "$input" | jq -r '.session_id')
# keyed by the process, which a compaction and a clear keep
away=${CLAUDE_PROJECT_DIR:-.}/scratch/auto/${CLAUDE_PID:-$session}
checks="$(dirname "$0")/../../tools/checks"
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty')
ctx=

bare=$(tr -d '[:space:]' < "$prompt" | tr '[:upper:]' '[:lower:]')
# a background task's notification, a subagent's hand-back and another session's message reach the turn as a prompt, and the maintainer wrote none
if grep -qE '^<(task-notification>|agent-message |cross-session-message )' "$prompt"; then
	# one after the session ended a reply on the clear notice, with no message of his since, is told to record
	# it in the hand-off and end on the notice again
	if [ ! -e "$away" ]; then
		bash "$checks/clear-notice.sh" --woken "$transcript" || exit 0
		jq -cn --arg ctx "$(bash "$checks/handoff-ask.sh" "" "$session" "$transcript" woken)" \
			'{hookSpecificOutput: {hookEventName: "UserPromptSubmit", additionalContext: $ctx}}'
		exit 0
	fi
elif [ "$bare" = auto ] || [ "$bare" = autoon ]; then
	mkdir -p "${away%/*}" && touch "$away"
	ctx='[auto] The maintainer is away until a message of only "auto off", and a message of his before it, a question or a request for the status among them, answers what it asks and keeps the absence: the session goes on with the work his orders and the conventions give it, with no word of his awaited, as a first message of "continue" would, and brings a decision only he can take in its reply, where he reads it on his return. Past the context limit it keeps its hand-off current and goes on working, and Claude Code compacts the session in place of his clear.'
elif [ "$bare" = autooff ]; then
	rm -f "$away"
else
	[ -e "$away" ] &&
		ctx='[auto] The maintainer is still away, until a message of only "auto off": the reply answers this message, and the session then goes on with the work his orders and the conventions give it, with no word of his awaited.'
	# no order of his: "continue", and what Claude Code words for him on a permission he grants or a limit that resets
	if ! grep -qxiE 'continue|Permissiongrantedforthisexactcommandonly,.*|Yourclaude\.aiusagelimithasreset\..*' <<< "$bare"; then
		order=$(bash "$checks/orders.sh" --record "$(bash "$checks/session-dir.sh" "$transcript")" "$prompt" "$transcript")
		[ -z "$order" ] || ctx="${ctx:+$ctx }[orders] This message is ${order% *} of ${order#* }: before the turn ends, write its verdict under it, one line: task, work this turn finishes; task <owner>/<repo>#<N>, work that goes on past it, the issue that holds all of it; question; rule <owner>/<repo>#<N>, for how work is done from now on, the harness pull request whose script holds it; or rule text <owner>/<repo>#<N>: <why no script can hold it>. A decision it takes, a requirement, a choice between options, a refusal or a base to start from, is written before the turn ends in the issue it decides, the document it changes or an issue of its own, and the reply names where."
	fi
	[ -n "$(bash "$checks/question.sh" "$prompt")" ] &&
		ctx="${ctx:+$ctx }"'[question] The maintainer asked, and did not direct: the reply opens on the answer to the question as he asked it, a "why" (pq, por que) answered by the cause and not by what will be done about it, and the turn takes no step the question opens. No edit, commit, push, workflow, agent or GitHub write he has not ordered and no convention gives the session; a step the answer recommends is proposed with its decision, not taken. Work an earlier order or a convention gives the session goes on: the step the question finds ready, a merge whose CI passed among them, is taken in this turn, after the answer, with no go awaited. A question mark after text that directs, "...; entendido?", still asks: say what you would do and wait for the go.'
	[ -n "$(bash "$checks/table.sh" "$prompt")" ] &&
		ctx="${ctx:+$ctx }"'[table] A table in the reply is drawn as one only while it fits: Claude Code wraps each cell to the width its column gets, and when a cell runs past four lines, or the table past the terminal, it prints every row as "Header: value" lines instead, which is not the table asked for. Each cell holds a few words, under 40 characters, in five columns at most; what does not fit goes in a list below the table, keyed by the first column.'
fi
context=$(bash "$checks/context.sh" "$transcript")
[ -z "$context" ] || ctx="${ctx:+$ctx }$(bash "$checks/handoff-ask.sh" "$context" "$session" "$transcript")"
[ -n "$ctx" ] || exit 0

jq -cn --arg ctx "$ctx" \
	'{hookSpecificOutput: {hookEventName: "UserPromptSubmit", additionalContext: $ctx}}'
exit 0

