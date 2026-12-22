#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the scripts that read the pass of a reader from its own run, in the transcript Claude Code
# keeps beside the session's, <session>/subagents/workflows/<run>/agent-<id>.jsonl, with
# agent-<id>.meta.json naming the agent's type, so no agent records a pass: body-read.sh and
# decision-read.sh.
#
# reader_runs <session transcript> <agent type> [<hours>] prints each run of an agent of that type, its
# agent-<id>.jsonl, a tab and the bound the run's last entry is read against, a line each. With <hours>,
# the runs of the session and of one a /clear ended, with no bound, then those of every session of the same
# directory, which is the checkout's, last written within them; with none, those of every session of the
# directory, which holds the others, so no transcript is walked.

# of the meta files on stdin, the runs of the agent type <type>, each with the bound <since>
reader_typed() {
	tr '\n' '\0' | xargs -0 -r grep -lsE "\"agentType\"[[:space:]]*:[[:space:]]*\"$1\"" |
		sed "s/\.meta\.json\$/.jsonl\t$2/"
}

reader_runs() {
	local transcript=$1 type=$2 hours=$3 since= recent=()
	local -A walked
	# the transcript of a session resumed, or compacted before any /clear, names that session: its runs are read once
	while [ -n "$hours" ] && [ -n "$transcript" ] && [ -z "${walked[${transcript##*/}]}" ]; do
		walked[${transcript##*/}]=1
		printf '%s\n' "${transcript%.jsonl}"/subagents/workflows/*/agent-*.meta.json | reader_typed "$type" ""
		# the session the clear ended, which the next one's transcript names and whose runs stay under it
		transcript=$(grep -F '"derived-from"' "$transcript" 2> /dev/null | jq -r 'select(.type == "derived-from") | .sessions[0].id // empty' 2> /dev/null | head -n 1)
		[ -z "$transcript" ] || transcript=$(dirname "$1")/$transcript.jsonl
	done
	# the other sessions of the checkout; none where no transcript is named. A run last written before the bound
	# has no entry after it, so the mtime spares the read of every older run
	[ -n "$1" ] || return 0
	if [ -n "$hours" ]; then
		since=$(date -u -d "$hours hours ago" +%FT%T)
		recent=(-mmin "-$((hours * 60))")
	fi
	find "$(dirname "$1")"/*/subagents/workflows -name 'agent-*.jsonl' "${recent[@]}" 2> /dev/null |
		sed 's/\.jsonl$/.meta.json/' | reader_typed "$type" "$since"
}

