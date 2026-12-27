#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Watches workflow runs for the session that launched them, as a Monitor's command: a line naming
# the agents each run has running as the watch starts, one when an agent of a run starts, returns or
# fails, read from the run's newest journal.jsonl, and one when the run has written nothing for IDLE
# seconds, naming each agent still running and the last entry of its log, so a request the provider
# never answered (`api-request`) reads apart from a command that waits on the host
# (`assistant Bash`). The journal has no line for the end of a run: the workflow's own notification
# says it, and the session stops the watch then.
#
# Usage: bash tools/workflow-watch.sh <run id>...

IDLE=900
EVERY=60
[ $# -gt 0 ] || { echo "usage: $0 <run id>..." >&2; exit 2; }

projects=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects

# a line the runner is still writing does not parse yet, and is read on the next pass
journal() {
	jq -cR 'fromjson? // empty' "$1/journal.jsonl"
}

# the agent each label started last, while the last entry of its call is that start, each with the
# last entry of its log: a resume that changes an agent's options starts it under another key, and
# the call it stopped keeps a start with no result
running() {
	journal "$1" | jq -rs 'map(select(.key)) as $entries | $entries | map(select(.type == "started"))
		| group_by(.label) | map(last)[]
		| select(.key as $key | last($entries[] | select(.key == $key)).type == "started")
		| "\(.agentId) \(.label)"' |
	while read -r id label; do
		# an agent a run started after a /clear keeps its log in the session the clear started
		log=$(printf '%s\n' "${1%/*/subagents/workflows/*}"/*/subagents/workflows/"${1##*/}/agent-$id.jsonl" | head -n 1)
		last=$(tail -n 1 "$log" 2>/dev/null | jq -r '[.type,
			(.message.content? // [] | if type == "array" then map(select(.type == "tool_use") | .name) | join(",") else "" end)]
			| map(select(. != "")) | join(" ")')
		printf '; running %s (last: %s)' "$label" "${last:-no log}"
	done
}

dirs=()
for run in "$@"; do
	# a run resumed in another session leaves its older journal in the one that launched it
	dir=$(find "$projects" -maxdepth 6 -path "*/subagents/workflows/$run/journal.jsonl" -printf '%T@ %h\n' |
		sort -rn | sed -n '1s/^[^ ]* //p')
	[ -n "$dir" ] || { echo "workflow-watch: no journal for $run" >&2; exit 2; }
	dirs+=("$dir")
done

# the runs the process <pid> watches, when it is a watch
watched() {
	local argv
	mapfile -d '' -t argv < "/proc/$1/cmdline" 2> /dev/null || return 1
	[[ ${argv[1]} == *workflow-watch.sh ]] || return 1
	printf '%s\n' "${argv[@]:2}"
}

# a Monitor runs on through a /clear, in the Claude Code process the clear keeps, and the session that
# follows arms the watch its hand-off names beside it, so each event reaches it twice: this watch stops
# an older one of the same process whose runs it covers
for pid in $(pgrep -f 'workflow-watch\.sh'); do
	[ "$pid" != $$ ] && [ -n "$CLAUDE_PID" ] || continue
	grep -qzx "CLAUDE_PID=$CLAUDE_PID" "/proc/$pid/environ" 2> /dev/null || continue
	runs=$(watched "$pid") || continue
	watched "$(ps -o ppid= -p "$pid" | tr -d ' ')" > /dev/null && continue # a subshell of a watch
	LC_ALL=C comm -23 <(LC_ALL=C sort <<<"$runs") <(printf '%s\n' "$@" | LC_ALL=C sort) | grep -q . && continue
	kill "$pid" 2> /dev/null && echo "$(paste -sd ' ' <<<"$runs"): stopped the watch $pid this process armed before"
done

declare -A seen idle
while true; do
	now=$(date +%s)
	for dir in "${dirs[@]}"; do
		run=$(basename "$dir")
		entries=$(journal "$dir")
		lines=$(grep -c . <<<"$entries")
		if [ -z "${seen[$run]}" ]; then # a re-armed Monitor would read a replay as new starts
			echo "$run: watching$(running "$dir")"
		elif [ "$lines" -gt "${seen[$run]}" ]; then
			jq -rs --arg run "$run" --argjson from "${seen[$run]}" '
				(map(select(.type == "started") | {key: .agentId, value: .label}) | from_entries) as $labels
				| to_entries[] | select(.key >= $from) | .value
				| select(.type == "started" or .type == "result" or .type == "failed")
				| "\($run): \(if .type == "result" then "returned" else .type end) \($labels[.agentId] // .agentId)"
			' <<<"$entries"
		fi
		seen[$run]=$lines

		newest=$(find "${dir%/*/subagents/workflows/*}"/*/subagents/workflows/"$run" -maxdepth 1 -type f -printf '%T@\n' | sort -n | tail -n 1)
		quiet=$(( now - ${newest%.*} ))
		if [ "$quiet" -ge "$IDLE" ]; then
			[ -n "${idle[$run]}" ] || echo "$run: nothing written for ${quiet}s$(running "$dir")"
			idle[$run]=1
		elif [ -n "${idle[$run]}" ]; then
			echo "$run: writing again"
			unset "idle[$run]"
		fi
	done
	sleep "$EVERY"
done

