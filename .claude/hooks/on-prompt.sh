#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# UserPromptSubmit adapter: reads the maintainer's message through tools/checks/question.sh and, when
# it asks rather than directs, adds to the turn that the reply opens on the answer and takes no step
# it opens, and through tools/checks/table.sh and, when it asks for a table, how much a cell holds for
# the table to be drawn, and through tools/checks/status.sh and, when it asks where the work stands,
# what the reply holds, and reads the session's transcript through tools/checks/context.sh and, when
# its last request carried more than 140k tokens of context, that the session writes a hand-off at the
# next boundary and ends the reply on the clear notice tools/checks/clear-notice.sh prints. A message of
# only "auto" marks the maintainer away until one of only "auto off", whatever he sends between: past
# the limit the session keeps its hand-off current and goes on, read on a notification too, and Claude
# Code compacts it in place of his clear. The checks are plain path-taking scripts
# (.agents/rules/checks.md), this only translates.

input=$(cat)
command -v jq > /dev/null || exit 0

prompt=$(mktemp) || exit 0
trap 'rm -f "$prompt"' EXIT
printf '%s' "$input" | jq -r '.prompt // empty' > "$prompt"
session=$(printf '%s' "$input" | jq -r '.session_id')
# keyed by the process, which a compaction and a clear keep
away=${CLAUDE_PROJECT_DIR:-.}/scratch/auto/${CLAUDE_PID:-$session}
checks="$(dirname "$0")/../../tools/checks"
ctx=
bare=$(tr -d '[:space:]' < "$prompt")
# a background task's notification, a subagent's hand-back and another session's message reach the turn as a prompt, and the maintainer wrote none
if grep -qE '^<(task-notification>|agent-message |cross-session-message )' "$prompt"; then
	[ -e "$away" ] || exit 0
elif [ "$bare" = auto ]; then
	mkdir -p "${away%/*}" && touch "$away"
	ctx='[auto] The maintainer is away until a message of only "auto off", and a message of his before it, a question or a request for the status among them, answers what it asks and keeps the absence: the session goes on with the work his orders and the conventions give it, with no word of his awaited, as a first message of "continue" would, and brings a decision only he can take in its reply, where he reads it on his return. Past the context limit it keeps its hand-off current and goes on working, and Claude Code compacts the session in place of his clear.'
elif [ "$bare" = autooff ]; then
	rm -f "$away"
else
	[ -e "$away" ] &&
		ctx='[auto] The maintainer is still away, until a message of only "auto off": the reply answers this message, and the session then goes on with the work his orders and the conventions give it, with no word of his awaited.'
	[ -n "$(bash "$checks/question.sh" "$prompt")" ] &&
		ctx="${ctx:+$ctx }"'[question] The maintainer asked, and did not direct: the reply opens on the answer to the question as he asked it, a "why" (pq, por que) answered by the cause and not by what will be done about it, and the turn takes no step the question opens. No edit, commit, push, workflow, agent or GitHub write he has not ordered and no convention gives the session; a step the answer recommends is proposed with its decision, not taken. Work an earlier order or a convention gives the session goes on: the step the question finds ready, a merge whose CI passed among them, is taken in this turn, after the answer, with no go awaited. A question mark after text that directs, "...; entendido?", still asks: say what you would do and wait for the go.'
	[ -n "$(bash "$checks/table.sh" "$prompt")" ] &&
		ctx="${ctx:+$ctx }"'[table] A table in the reply is drawn as one only while it fits: Claude Code wraps each cell to the width its column gets, and when a cell runs past four lines, or the table past the terminal, it prints every row as "Header: value" lines instead, which is not the table asked for. Each cell holds a few words, under 40 characters, in five columns at most; what does not fit goes in a list below the table, keyed by the first column.'
	[ -n "$(bash "$checks/status.sh" "$prompt")" ] &&
		ctx="${ctx:+$ctx }"'[status] The maintainer asks where the work stands, read from GitHub (tools/pr-status.sh, the issues), the runs and the hand-off, not from memory: a TL;DR that places the work in the project it serves, the epic and its phase of how many, read from the epic and its issues (tools/issues.sh), then a table with a row per piece of work, the phases of that epic among them, the issue or the pull request, where it stands and its next step with who takes it, the session, a run in flight or him, each cell under 40 characters and five columns at most; below it, what was done since the last status, and the decisions that wait on him by their IDs. What waits stays in the table: what is left is half of what he asked for. A step the status finds ready is taken after the reply, in the same turn.'
fi
context=$(bash "$checks/context.sh" "$(printf '%s' "$input" | jq -r '.transcript_path // empty')")
if [ -n "$context" ]; then
	handoff=${CLAUDE_PROJECT_DIR:-.}/scratch/handoff/${CLAUDE_PID:+$CLAUDE_PID-}$session.md
	ctx="${ctx:+$ctx }[handoff] This session's last request carried $((context / 1000))k tokens of context, and every request after it carries them again. At the next boundary, a run returned or a pull request merged, write the hand-off to $handoff: the open decisions by their IDs, the runs in flight with their scratch directories and the pull requests that wait; "
	if [ -e "$away" ]; then
		ctx+="then go on working: the maintainer is away, and Claude Code compacts the session at its window, after which the session reads that hand-off before anything else."
	else
		ctx+="then end the reply on these lines, the clear notice, exactly, a blank line above them, and say nowhere else that the session can be cleared:
$(bash "$checks/clear-notice.sh" --block "$handoff")
The session started after the clear is shown the hand-offs there."
	fi
fi
[ -n "$ctx" ] || exit 0

jq -cn --arg ctx "$ctx" \
	'{hookSpecificOutput: {hookEventName: "UserPromptSubmit", additionalContext: $ctx}}'
exit 0

