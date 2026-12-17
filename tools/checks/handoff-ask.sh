#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints what a session past the hand-off limit is told: that its last request carried the context
# the first argument names, in tokens, that every request after it carries again, and that it writes
# the hand-off to the project's scratch/handoff/, under its process and the session's id, which the
# second argument names, and then goes on while the maintainer is away, a mark under scratch/auto/,
# or ends its reply on the clear notice, the hand-off waiting for the next boundary, a run returned or
# a pull request merged. on-prompt.sh prints it.
#
# Usage: bash tools/checks/handoff-ask.sh <context> <session>

context=$1
session=$2
handoff=${CLAUDE_PROJECT_DIR:-.}/scratch/handoff/${CLAUDE_PID:+$CLAUDE_PID-}$session.md
away=${CLAUDE_PROJECT_DIR:-.}/scratch/auto/${CLAUDE_PID:-$session}
checks="$(dirname "$0")"

text="[handoff] This session's last request carried $((context / 1000))k tokens of context, and every request after it carries them again. "
text+="At the next boundary, a run returned or a pull request merged, write the hand-off to $handoff: the open decisions by their IDs, the runs in flight with their scratch directories and the pull requests that wait; "
if [ -e "$away" ]; then
	text+="then go on working: the maintainer is away, and Claude Code compacts the session at its window, after which the session reads that hand-off before anything else."
else
	text+="then end the reply on these lines, the clear notice, exactly, a blank line above them, and say nowhere else that the session can be cleared:
$(bash "$checks/clear-notice.sh" --block "$handoff")
The session started after the clear is shown the hand-offs there."
fi
printf '%s\n' "$text"
exit 0

