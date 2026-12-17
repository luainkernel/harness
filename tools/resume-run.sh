#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Makes a workflow run of this checkout resumable from the session that runs it. The Workflow tool
# resumes a run with `resumeFromRunId` only from the journal kept under the id of the session that
# resumes it, `<project>/<session>/subagents/workflows/<run>/` and `<project>/<session>/workflows/<run>.json`
# under Claude Code's projects directory, and a /clear, a compaction and a restart each give the session
# a new id. This copies the newest journal of the run and the newest record of its script that the sessions
# of the project directory hold into the session's own, and prints a line where it copied; it copies and
# prints nothing where the session holds both already. It refuses, exit 2, a run no session of the project
# directory kept: one another checkout launched, whose sessions sit in another project directory, or none.
# The session is the CLAUDE_CODE_SESSION_ID of the Bash tool's environment and the project directory the
# one its transcript sits in, whatever directory the shell is in. The layout is the one Claude Code 2.1.346
# writes on the host that proved it, which no source of Claude Code confirms.
# Usage: bash tools/resume-run.sh <run id>

[[ $# -eq 1 && $1 =~ ^wf_[A-Za-z0-9-]+$ ]] || { echo "usage: $0 <run id>" >&2; exit 2; }
run=$1

shopt -s nullglob
[[ $CLAUDE_CODE_SESSION_ID =~ ^[A-Za-z0-9_-]+$ ]] || { echo "resume-run: CLAUDE_CODE_SESSION_ID names no session" >&2; exit 2; }
transcripts=("${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/projects/*/"$CLAUDE_CODE_SESSION_ID".jsonl)
[ ${#transcripts[@]} -eq 1 ] || { echo "resume-run: Claude Code keeps no single transcript of the session $CLAUDE_CODE_SESSION_ID" >&2; exit 2; }
project=${transcripts[0]%/*} session=${transcripts[0]%.jsonl}

journals=("$project"/*/subagents/workflows/"$run"/journal.jsonl)
records=("$project"/*/workflows/"$run.json")
[ ${#journals[@]} -gt 0 ] && [ ${#records[@]} -gt 0 ] ||
	{ echo "resume-run: no session of $project kept the journal and the record of $run" >&2; exit 2; }

journal=$(ls -t -- "${journals[@]}" | head -n 1)
record=$(ls -t -- "${records[@]}" | head -n 1)
mkdir -p "$session/subagents/workflows" "$session/workflows" || exit 1
copied=
if [ "$journal" != "$session/subagents/workflows/$run/journal.jsonl" ]; then
	cp -R -- "${journal%/journal.jsonl}" "$session/subagents/workflows/" || exit 1
	copied=1
fi
if [ "$record" != "$session/workflows/$run.json" ]; then
	cp -- "$record" "$session/workflows/" || exit 1
	copied=1
fi
[ -z "$copied" ] || echo "resume-run: $run copied into the session $CLAUDE_CODE_SESSION_ID, to resume it with resumeFromRunId"

