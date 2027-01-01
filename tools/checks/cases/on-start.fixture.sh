#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the projects on-start.cases starts sessions in: <dir>, whose
# scratch/handoff/ holds a hand-off, and empty/, which holds none. s.jsonl is the transcript of the session that
# wrote it, and 7-gone.md a hand-off whose transcript is not there. found.sh, which a case names as its BASH_ENV,
# has the hook print only the lines that hold $FOUND.
#
# Usage: bash tools/checks/cases/on-start.fixture.sh <dir>

mkdir -p "$1/scratch/handoff" "$1/empty" && cd "$1" || exit 1
echo "D1 waits" > scratch/handoff/4242-s.md
echo "D2 waits" > scratch/handoff/7-gone.md
human() { jq -nc --arg text "$1" '{type: "user", origin: {kind: "human"}, message: {content: $text}}'; }
feedback() { jq -nc '{type: "user", isMeta: true, message: {content: "Stop hook feedback:\nwrite it again"}}'; }
reply() { jq -nc --arg text "$1" '{type: "assistant", message: {stop_reason: "end_turn", content: [{type: "text", text: $text}]}}'; }
{
	human "is it needed?"
	reply "an older answer"
	human "why not the pin?"
	reply "the reply sent back"
	feedback
	reply "I would close it"
	reply "the run returned"
} > s.jsonl
cat > found.sh <<'END'
unset BASH_ENV
printed=$(bash "$0" "$@")
grep -F -- "$FOUND" <<< "$printed"
exit 0
END

