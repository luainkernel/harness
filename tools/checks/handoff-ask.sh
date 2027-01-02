#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints what a session past the hand-off limit is told. The text says that its last request carried the context
# the first argument names, in tokens, that every request after it carries again, and that it writes
# the hand-off to the project's scratch/handoff/, under its process and the session's id, which the
# second argument names, and then goes on while the maintainer is away, a mark under scratch/auto/,
# or ends its reply on the clear notice. At a prompt, the hand-off waits for the next boundary, a run
# returned or a pull request merged; with `now` as the third argument, which a hook that runs inside a
# turn passes, it is written at the next call, since the turn may reach Claude Code's window before
# it ends. Either way it then sends the session named `harness`, where one is listed, what findings.sh
# prints. With `woken` as the fourth argument, which on-prompt.sh passes at the notification of a run
# that returned after the session ended a reply on the notice, with no message of the maintainer's
# since, it prints instead that the turn records the result in the hand-off and ends on the notice again,
# taking no other step. on-prompt.sh and on-batch.sh print it, so the one text
# is not kept twice. The notice names the runs in flight the transcript shows, and the text the rules of
# the session's orders.txt whose pull request has not merged and its tasks whose issue is open (tools/checks/orders.sh).
#
# Usage: bash tools/checks/handoff-ask.sh <context> <session> <transcript> [now|woken]

context=$1
session=$2
transcript=$3
handoff=${CLAUDE_PROJECT_DIR:-.}/scratch/handoff/${CLAUDE_PID:+$CLAUDE_PID-}$session.md
away=${CLAUDE_PROJECT_DIR:-.}/scratch/auto/${CLAUDE_PID:-$session}
checks="$(dirname "$0")"

notice=$(bash "$checks/clear-notice.sh" --block "$handoff" "$transcript")
if [ "$4" = woken ]; then
	printf '%s\n' "[woken] This session ended its last reply on the clear notice, and the maintainer has sent no message since: he is about to clear it, and this turn was started by the return of a run, not by him. Take no step the result opens, and rename, edit, launch and merge nothing: record what the run returned in the hand-off, $handoff, with the step it opens for the session that continues, which reads it there first, and end the reply on these lines, the clear notice, exactly, a blank line above them, naming the runs still in flight:
$notice"
	exit 0
fi

carries="the open decisions by their IDs, the runs in flight with their scratch directories, the pull requests that wait, the items of the queue the session that continues launches first, with the skill or the workflow that runs each queued issue, and each hold or limit of his still in force, in his words with what ends it, one he lifted left out"
# a rule of his whose pull request is open passes the turn and is carried, and so is a task whose issue is open
orders=$(bash "$checks/orders.sh" --carried "$(bash "$checks/session-dir.sh" "$transcript")" "$transcript")
[ -z "$orders" ] || carries+=", and his orders still open, each rule until its pull request merges and each task, with all that is left of it, read in its issue and not only the part under way ($orders)"
text="[handoff] This session's last request carried $((context / 1000))k tokens of context, and every request after it carries them again. "
if [ "$4" = now ]; then
	text+="The turn is still running, and Claude Code compacts the session at its window, which a turn can reach before it ends: with the next call, write the hand-off to $handoff, $carries, and keep it current as the turn goes on; "
else
	text+="At the next boundary, a run returned or a pull request merged, write the hand-off to $handoff: $carries; "
fi
# nothing weighs the harness issues this session opened once it ends, so the one named harness is sent them
text+="after each write of it, where ListAgents shows a session named harness in a state other than offline, run bash $(readlink -f "$checks")/findings.sh '$transcript' <token file> and send that session what it prints, whole, with SendMessage, where it prints anything; "
if [ -e "$away" ]; then
	text+="then go on working: the maintainer is away, and Claude Code compacts the session at its window, after which the session reads that hand-off before anything else."
else
	text+="then end the reply on these lines, the clear notice, exactly, a blank line above them, and say nowhere else that the session can be cleared:
$notice
The session started after the clear is shown the hand-offs there."
fi
printf '%s\n' "$text"
exit 0

