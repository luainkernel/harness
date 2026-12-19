#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Whether a reader with none of a change's history passed a pull request body: an agent of the reader's
# type, which the reader key of the project's .agents/harness.conf names (project.sh) and harness-body-reader
# is where it names none, left this text, the last its Write tool wrote, as review.js hands it, and
# answered verdict pass with no problem listed, in one of the session's workflow runs. Both are read
# from the agent's own transcript, which Claude Code keeps beside the session's,
# <session>/subagents/workflows/<run>/agent-<id>.jsonl, with agent-<id>.meta.json naming the agent's
# type, so no agent records a pass. pr-body-guard.sh refuses any post of a body none passed. The checks
# read the form of a body, and #2527's passed them all and reached the maintainer unreadable. A text
# changed after the read is one nobody read.
# The runs of a session a /clear ended are the next session's too, however long ago they ran. So are the
# runs of any other session of the same directory, which is the checkout's, whose last entry's timestamp
# falls within the last day: a restart of its process starts a session that derives from none, and its
# reader's pass was read again before the body could be posted. The run file's mtime is no bound, since a
# session that adopts another's run holds a copy written later. A session of another checkout's
# directory is never listed, and the text compares byte for byte whatever the session. The
# reader's type is read from the checkout the post runs in, the one the guard reads its own project from.
# Usage: body-read.sh <body file> <session transcript> [<checkout>]   exits 0 when a reader passed this text, 1 otherwise

[ -f "$1" ] || { echo "body-read: no body file at $1" >&2; exit 2; }

. "$(dirname "$(readlink -f "$0")")/project.sh"

# how long a pass of a session this one did not derive from is read, in hours
hours=24
reader=$(project_conf reader "$3")
reader=${reader:-harness-body-reader}

# whether the run <run>, an agent-<id>.jsonl, is the reader's and left the text of the file $1 last with a pass,
# its last entry stamped <since> or later, any time where <since> is empty
passed() {
	grep -qE "\"agentType\"[[:space:]]*:[[:space:]]*\"$reader\"" "${2%.jsonl}.meta.json" 2> /dev/null || return
	# the text, whatever newlines end it: a body gh api reads out of JSON ends in one
	jq -se --rawfile body "$1" --arg since "$3" 'def text: sub("\n+\\z"; "");
		def call($tool): [.[] | select(.type == "assistant") | .message.content[]? |
			select(.type == "tool_use" and .name == $tool) | .input] | last;
		call("StructuredOutput") as $answer | $answer.verdict == "pass" and ($answer.problems | length) == 0 and
			(call("Write") | .content | strings | text) == ($body | text) and
			([.[].timestamp? | strings] | last // "") >= $since' \
		"$2" > /dev/null 2>&1
}

transcript=$2
# the transcript of a session resumed, or compacted before any /clear, names that session: its runs are read once
declare -A walked
while [ -n "$transcript" ] && [ -z "${walked[${transcript##*/}]}" ]; do
	walked[${transcript##*/}]=1
	for run in "${transcript%.jsonl}"/subagents/workflows/*/agent-*.jsonl; do
		passed "$1" "$run" && exit 0
	done
	# the session the clear ended, which the next one's transcript names and whose runs stay under it
	transcript=$(grep -F '"derived-from"' "$transcript" 2> /dev/null | jq -r 'select(.type == "derived-from") | .sessions[0].id // empty' 2> /dev/null | head -n 1)
	[ -z "$transcript" ] || transcript=$(dirname "$2")/$transcript.jsonl
done
# the other sessions of the checkout, while their run is recent; none where the post names no transcript. A
# run last written before the bound has no entry after it, so the mtime spares the jq of every older run
if [ -n "$2" ]; then
	since=$(date -u -d "$hours hours ago" +%FT%T)
	while IFS= read -r run; do
		passed "$1" "$run" "$since" && exit 0
	done < <(find "$(dirname "$2")"/*/subagents/workflows -name 'agent-*.jsonl' -mmin "-$((hours * 60))" 2> /dev/null)
fi
exit 1

