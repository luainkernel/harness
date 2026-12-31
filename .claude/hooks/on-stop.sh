#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Stop adapter: sends a reply back once when one of the reply checks refuses it. It reads the reply a
# turn ends on through tools/checks/decision.sh,
# tools/checks/own-access.sh, tools/checks/reboot-capture.sh, tools/checks/handoff.sh,
# tools/checks/citation.sh, tools/checks/tldr.sh, tools/checks/settled.sh, tools/checks/bare-codes.sh,
# tools/checks/no-decision-claim.sh, tools/checks/questions-file.sh, tools/checks/long-answer.sh,
# tools/checks/session-prs.sh, tools/checks/prs-reply.sh, tools/checks/merge-idle.sh,
# tools/checks/clear-notice.sh, tools/checks/next-idle.sh and tools/checks/queue-idle.sh, or
# tools/checks/idle.sh in place of the last three while the maintainer is away, tools/checks/session-files.sh over the directory
# tools/checks/session-dir.sh names for the session, and tools/checks/handoff-wait.sh over its
# hand-off, and sends it back once when it hands the maintainer a decision without the question, the
# options and a recommendation, plans on a third party before the session's own access failed,
# recommends an option for keeping an API, for what it leaves undone, its size or a path nothing uses,
# brings one without the `🔎` line of its merit, lays out a decision in a turn that wrote no file of the
# decisions, or ends a turn that wrote one with options under a question with no ID, asks him to choose
# with no ID the file holds, runs past 30
# lines naming no txt of the session the turn wrote, names one whose pull requests GitHub shows ended or
# at another head, sends him to a pull request the list of them has as not ready, or to that list after a push or a
# merge it was not read after, asks for a reboot nothing captured for, hands him
# a long command to copy, cites a rule it does not quote from the tree, runs long without a TL;DR,
# asks him whether to file a finding or to launch an item, names an issue or a pull request by its
# number alone, once a session, or says the session can be cleared, or ends
# the turn that wrote its hand-off, or one a run's return woke after the notice, without the clear
# notice, or ends on more than a wait on his decision while he is away, says no decision of his is
# open beside a wait on him with no ID, names its next item as ready in a turn that took no step of
# it, ends idle with an item of the hand-off it continued neither taken nor named, merged a pull request and
# launched nothing with no reason, or leaves a decisions.txt or a prs.txt of the session's directory that its render did not
# write, or a hand-off that holds a step for his word with no ID, or leaves a message of his with no
# verdict, a rule of his with no change of the harness behind it, or a task of his whose issue is open and that
# the reply or the hand-off drops (tools/checks/orders.sh); the checks
# are plain path-taking scripts (tools/checks.md), this only translates.

input=$(cat)
command -v jq > /dev/null || exit 0
[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false')" = true ] && exit 0

reply=$(mktemp) || exit 0
trap 'rm -f "$reply"' EXIT
printf '%s' "$input" | jq -r '.last_assistant_message // empty' > "$reply"
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty')
if [ ! -s "$reply" ]; then
	[ -f "$transcript" ] || exit 0
	tail -n 200 "$transcript" | jq -rs '[.[] | select(.type == "assistant") | .message.content[]? |
		select(.type == "text") | .text] | last // empty' > "$reply" 2> /dev/null
fi
[ -s "$reply" ] || exit 0

checks="$(dirname "$0")/../../tools/checks"
session=$(printf '%s' "$input" | jq -r '.session_id')
# the hand-off and the mark of an absence on-prompt.sh names for this process and session
handoff=${CLAUDE_PROJECT_DIR:-.}/scratch/handoff/${CLAUDE_PID:+$CLAUDE_PID-}$session.md
away=${CLAUDE_PROJECT_DIR:-.}/scratch/auto/${CLAUDE_PID:-$session}
export DECISION_TRANSCRIPT=$transcript
findings=$(for check in decision own-access reboot-capture handoff citation tldr settled no-decision-claim; do bash "$checks/$check.sh" "$reply"; done
	# a session is handed one reply back for a number named alone, whose feedback its transcript then holds
	bare=$(bash "$checks/bare-codes.sh" "$reply") ||
		grep -qsE '"(content|text)":"Stop hook feedback:.*by its number alone' "$transcript" || printf '%s\n' "$bare"
	bash "$checks/session-files.sh" "$(bash "$checks/session-dir.sh" "$transcript")"
	bash "$checks/handoff-wait.sh" "$handoff"
	bash "$checks/orders.sh" "$(bash "$checks/session-dir.sh" "$transcript")" "$reply" "$transcript" "$handoff"
	bash "$checks/questions-file.sh" "$reply" "$transcript"
	bash "$checks/long-answer.sh" "$reply" "$transcript"
	bash "$checks/session-prs.sh" "$reply"
	bash "$checks/prs-reply.sh" "$reply" "$transcript"
	bash "$checks/merge-idle.sh" "$reply" "$transcript"
	if [ -e "$away" ]; then
		bash "$checks/idle.sh" "$reply" "$transcript"
	else
		bash "$checks/clear-notice.sh" "$reply" "$handoff" "$transcript"
		bash "$checks/next-idle.sh" "$reply" "$transcript"
		bash "$checks/queue-idle.sh" "$reply" "$transcript"
	fi)
[ -n "$findings" ] || exit 0
# the maintainer's screen may keep only the last reply, so a correction sent alone loses the answer before it
whole='Write the reply again whole, each line named above corrected, and not the correction alone.'
jq -n --arg reason "${findings//$reply/the reply}"$'\n'"$whole" '{decision: "block", reason: $reason}'
exit 0

