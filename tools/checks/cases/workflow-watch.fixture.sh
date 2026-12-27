#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what workflow-watch.cases reads: under claude/, the CLAUDE_CONFIG_DIR of
# its cases, the journals of two runs, each with an older journal in one session and a newer one in another. The
# older journal has the agent `before` running, the newer one the agent `after`. The newer journal of wf_ab is in
# session a and that of wf_ba in session b, so a watch that took the first journal it found, in either order of
# the sessions, would read the older one of one of the runs. once.sh, the BASH_ENV of the cases, ends the watch at
# its first sleep and prints `matched` if the watch printed the line EXPECT.
#
# Usage: bash tools/checks/cases/workflow-watch.fixture.sh <dir>

cd "$1" || exit 1
# <run> <session> <agent> <time>: a journal of the run, last written at <time>, with the agent running
journal() {
	local dir=claude/projects/cases/$2/subagents/workflows/$1
	mkdir -p "$dir" || exit 1
	printf '{"type":"started","key":"v2:%s","agentId":"%s","label":"%s"}\n' "$3" "$3" "$3" > "$dir/journal.jsonl"
	touch -d "$4" "$dir/journal.jsonl" || exit 1
}
journal wf_ab b before 2026-01-01
journal wf_ab a after 2026-01-02
journal wf_ba a before 2026-01-01
journal wf_ba b after 2026-01-02

cat > once.sh <<'ONCE'
unset BASH_ENV CLAUDE_PID
sleep() { exit 0; }
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; ! grep -qxF -- "$EXPECT" "$printed" || echo matched; rm -f "$printed"' EXIT
ONCE

