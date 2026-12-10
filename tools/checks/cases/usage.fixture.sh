#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what usage.tables reads: under <dir>/config, which
# CLAUDE_CONFIG_DIR names, the project of <dir>/project, where usage.sh runs, with a session, an agent
# of the Agent tool and four runs. The session's requests from the second on each write the cache again
# after a user entry of every kind, each for a cause wait() names, and the agent's second for the one
# left, no send recorded. The session's first and sixth are written on two lines, the second carrying
# more output, the sixth's past the window of usage.tables, and it carries a <synthetic> line and ends
# in a half-written one. wf_1111aaaa-001, an implement-issue run, names its repository and opened #12,
# and its implementer relaunched under a ceiling runs a git -c whose value a verb follows and a git log
# whose pattern names a commit, neither one, before it commits through git --work-tree and a path a
# space holds; wf_2222bbbb-002, a review-pr run, failed; wf_3333cccc-003, of another workflow, opened #7
# and names no repository, and wf_4444dddd-004 has no record. No run record and no meta file ends in a
# newline.
#
# Usage: bash tools/checks/cases/usage.fixture.sh <dir>

mkdir -p "$1/project" || exit 1
projects=$1/config/projects/$(cd "$1/project" && pwd -P | sed 's/[^A-Za-z0-9]/-/g')
session=$projects/s
mkdir -p "$session/subagents/workflows" "$session/workflows" || exit 1
start=$(date -u -d 2026-11-02T10:00:00 +%s)

at() {
	date -u -d "@$((start + $1))" +%FT%T.000Z
}

user() {
	case $2 in
		prompt) jq -nc --arg t "$(at "$1")" '{type: "user", timestamp: $t, origin: {kind: "human"},
			message: {role: "user", content: "go on"}}' ;;
		notification) jq -nc --arg t "$(at "$1")" '{type: "user", timestamp: $t, origin: {kind: "task-notification"},
			message: {role: "user", content: "a task ended"}}' ;;
		result) jq -nc --arg t "$(at "$1")" '{type: "user", timestamp: $t,
			message: {role: "user", content: [{type: "tool_result", content: "done"}]}}' ;;
		*) jq -nc --arg t "$(at "$1")" --arg text "$3" '{type: "user", timestamp: $t, message: {role: "user", content: $text}}' ;;
	esac
}

send() {
	jq -nc --arg t "$(at "$1")" '{type: "api-request", timestamp: $t}'
}

# answer <second> <request> <model> <input> <cache write> <cache read> <output> [<command>]
answer() {
	jq -nc --arg t "$(at "$1")" --arg id "$2" --arg model "$3" --argjson in "$4" --argjson cw "$5" --argjson cr "$6" \
		--argjson out "$7" --arg command "${8-}" '{type: "assistant", timestamp: $t, requestId: $id, effort: "high",
		message: {id: ("msg_" + $id), model: $model, content: (if $command == "" then [{type: "text", text: "ok"}]
			else [{type: "tool_use", name: "Bash", input: {command: $command}}] end),
		usage: {input_tokens: $in, cache_creation_input_tokens: $cw, cache_read_input_tokens: $cr, output_tokens: $out}}}'
}

# meta <transcript> <agent type> <description>, and record <run> <workflow> <status> <second> [<repository> <pr>]
meta() {
	jq -nc --arg type "$2" --arg d "$3" '{agentType: $type, description: $d}' | tr -d '\n' > "${1%.jsonl}.meta.json"
}

record() {
	jq -nc --arg run "$1" --arg name "$2" --arg status "$3" --argjson ms "$((1000 * (start + $4)))" \
		--arg github "${5-}" --argjson pr "${6-null}" '{runId: $run, workflowName: $name, status: $status,
		startTime: $ms, args: (if $github == "" then {} else {github: $github} end), result: {pr: $pr}}' |
		tr -d '\n' > "$session/workflows/$1.json"
}

{
	user 0 prompt
	send 1
	answer 5 s1 claude-opus 3 30000 0 100
	answer 8 s1 claude-opus 3 30000 0 400
	user 10 result
	answer 20 syn '<synthetic>' 50000 50000 0 9000
	user 50 other "a hook's text"
	send 60
	answer 62 s2 claude-opus 1000 25000 1000 200
	user 1000 notification
	send 1001
	answer 1003 s3 claude-opus 10 30000 2000 300
	user 5000 prompt
	send 5001
	answer 5003 s4 claude-opus 10 40000 3000 500
	user 5010 result
	send 5400
	send 5500
	answer 5502 s5 claude-opus 10 45000 4000 600
	user 5510 result
	send 5900
	answer 5902 s6 claude-opus 10 50000 5000 50
	answer 6300 s6 claude-opus 10 50000 5000 700
	user 6310 result
	send 6320
	answer 6322 s7 claude-opus 10 55000 6000 800
	user 6800 result
	send 6810
	answer 6812 s8 claude-opus 10 60000 50000 900
	printf '{"type":"assistant","timestamp":"2026-11-02T1'
} > "$session.jsonl"

{
	answer 100 a1 claude-sonnet 5 5000 0 40
	answer 200 a2 claude-sonnet 5 41000 1000 60
} > "$session/subagents/agent-a1.jsonl"
meta "$session/subagents/agent-a1.jsonl" Explore "find the guard"

# workflow <run> <agent> <type> <description>, its transcript on stdin
workflow() {
	mkdir -p "$session/subagents/workflows/$1" || exit 1
	cat > "$session/subagents/workflows/$1/agent-$2.jsonl"
	meta "$session/subagents/workflows/$1/agent-$2.jsonl" "$3" "$4"
}

record wf_1111aaaa-001 implement-issue completed 300 example/widget 12
{
	user 300 other "You implement the issue."
	send 301
	answer 305 i1 claude-opus 5 20000 0 1000
	user 310 result
	send 320
	answer 325 i2 claude-opus 5 2000 20000 1500 "git commit -m change"
} | workflow wf_1111aaaa-001 i1 implementer implementer
{
	user 400 other "You implement the issue. CONTEXT CEILING: 100000 tokens, checkpoint IMPLEMENT.md"
	send 401
	answer 405 j1 claude-opus 5 40000 0 2000 "git -c color.ui=never show commit; git log --grep 'git commit'"
	user 410 result
	send 420
	answer 425 j2 claude-opus 5 5000 45000 2500 'git --work-tree "a tree" commit -m change'
	user 430 result
	send 440
	answer 445 j3 claude-opus 5 1000 50000 100
} | workflow wf_1111aaaa-001 i2 implementer implementer:1

record wf_2222bbbb-002 review-pr failed 2000
{
	send 2001
	answer 2005 r1 claude-sonnet 5 15000 0 300
} | workflow wf_2222bbbb-002 r1 reviewer reviewer

record wf_3333cccc-003 release completed 7000 "" 7
{
	send 7001
	answer 7005 e1 claude-sonnet 5 12000 0 200
} | workflow wf_3333cccc-003 e1 releaser releaser

{
	send 8001
	answer 8005 n1 claude-opus 5 11000 0 100
} | workflow wf_4444dddd-004 n1 worker worker


# the project's week, which opens on 2026-11-09 at 09:00, and its ceiling, which usage.sh --session reads
git -C "$1/project" init -q || exit 1
mkdir -p "$1/project/.agents" || exit 1
printf 'week=2026-11-09T09:00:00Z\ncap=100\n' > "$1/project/.agents/harness.conf"

# a session c started in another directory by a /clear of p, which started before the week: p's first
# request counts nowhere, its second and its run's agent count, and c's one request, on two lines, counts
# its context once and the larger output
elsewhere=$1/config/projects/-elsewhere
mkdir -p "$elsewhere/p/subagents/workflows/wf_5555eeee-005" "$elsewhere/c" || exit 1
{
	user 525000 prompt
	answer 525600 p1 claude-opus 0 50000000 0 0
	answer 604800 p2 claude-opus 0 10000000 0 0
} > "$elsewhere/p.jsonl"
answer 608400 w1 claude-opus 0 20000000 0 0 > "$elsewhere/p/subagents/workflows/wf_5555eeee-005/agent-w1.jsonl"
{
	jq -nc '{type: "derived-from", v: 1, sessionId: "c", sessions: [{type: "claude_code_session", id: "c", via: "compact"},
		{type: "claude_code_session", id: "p", via: "clear"}]}'
	user 687000 prompt
	answer 687600 c1 claude-opus 0 30000000 0 1000000
	answer 687700 c1 claude-opus 0 30000000 0 3000000
} > "$elsewhere/c.jsonl"

