#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what resume-run.cases reads: the projects directory of a
# Claude Code, config/projects, with two project directories, here, the checkout's, and elsewhere,
# another checkout's. The session of the cases, session-b, has a transcript in here and nothing else,
# as one a /clear started; session-a and session-c are earlier sessions of here, and the runs are
#   wf_plain-1   journal and record in session-a
#   wf_split-1   journal in session-c, its record in session-a
#   wf_nojson-1  journal in session-a, no record in any session
#   wf_newer-1   a journal in session-b, older, and one in session-c, newer: the run was resumed in c
#   wf_older-1   a journal in session-a, older, and one in session-b, newer
#   wf_other-1   journal and record in a session of elsewhere
# Every file is touched at a time of its own, so the newest of two is read from the time and not from
# the order the shell lists them.
#
# Usage: bash tools/checks/cases/resume-run.fixture.sh <dir>

cd "$1" || exit 1
here=config/projects/here
journal() { # <session> <run> <time>
	mkdir -p "$here/$1/subagents/workflows/$2"
	echo '{"type":"launched"}' > "$here/$1/subagents/workflows/$2/journal.jsonl"
	touch -d "$3" "$here/$1/subagents/workflows/$2/journal.jsonl"
}
record() { # <session> <run> <time>
	mkdir -p "$here/$1/workflows"
	echo '{}' > "$here/$1/workflows/$2.json"
	touch -d "$3" "$here/$1/workflows/$2.json"
}
mkdir -p "$here" config/projects/elsewhere/session-d/subagents/workflows/wf_other-1 config/projects/elsewhere/session-d/workflows
: > "$here/session-b.jsonl"
journal session-a wf_plain-1 '2026-12-10 10:00'
record session-a wf_plain-1 '2026-12-10 10:00'
journal session-c wf_split-1 '2026-12-10 10:00'
record session-a wf_split-1 '2026-12-10 10:00'
journal session-a wf_nojson-1 '2026-12-10 10:00'
journal session-b wf_newer-1 '2026-12-10 10:00'
journal session-c wf_newer-1 '2026-12-10 11:00'
record session-b wf_newer-1 '2026-12-10 10:00'
journal session-a wf_older-1 '2026-12-10 10:00'
journal session-b wf_older-1 '2026-12-10 11:00'
record session-b wf_older-1 '2026-12-10 11:00'
echo '{"type":"launched"}' > config/projects/elsewhere/session-d/subagents/workflows/wf_other-1/journal.jsonl
echo '{}' > config/projects/elsewhere/session-d/workflows/wf_other-1.json

