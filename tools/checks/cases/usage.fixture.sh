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
# newline. Between the session's requests sit the lines --context reads, each of a size pad writes: the
# files of the start, a rule a path match loaded, a system prompt, a meta line, a tool result that holds an
# image, a thinking block and a compaction after which the start files load again; the agent's tool
# definitions arrive in a snapshot after its first request, and a rule a path match loaded after it.
# The project limit beside it sets limit and holds the session w of the priced models, the projects zero and
# word a limit of 0 and one that is no number, and the project dateless a limit with no limit_date.
# The project attempts holds what --agents, --reviews and --issues read, over the sessions s and t: wf_6666aaaa-006, an
# implement-issue run resumed twice, whose record in s is of its last attempt, at 1000, and the older one in t
# of its first; its implementer of the second attempt left no result, its reviewer left one, and the last ran
# an implementer whose transcript continues in t with no meta file, and a build on two models, one unpriced;
# wf_7777bbbb-007, whose second attempt still runs, its last agent with no answer yet; wf_8888cccc-008, a run
# with no record; and review-pr runs, one launched with no reviewer, one killed with no result and one that
# did not return ready.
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

# pad <bytes> prints that many bytes, so a kind's share is known from the fixture
pad() {
	printf '%*s' "$1" '' | tr ' ' x
}

user() {
	case $2 in
		prompt) jq -nc --arg t "$(at "$1")" '{type: "user", timestamp: $t, origin: {kind: "human"},
			message: {role: "user", content: "go on"}}' ;;
		notification) jq -nc --arg t "$(at "$1")" '{type: "user", timestamp: $t, origin: {kind: "task-notification"},
			message: {role: "user", content: "a task ended"}}' ;;
		result) jq -nc --arg t "$(at "$1")" --arg text "$(pad "${3-4}")" '{type: "user", timestamp: $t,
			message: {role: "user", content: [{type: "tool_result", content: $text}]}}' ;;
		image) jq -nc --arg t "$(at "$1")" --arg text "$(pad "$3")" --arg data "$(pad "$4")" '{type: "user", timestamp: $t,
			message: {role: "user", content: [{type: "tool_result", content: [{type: "text", text: $text},
			{type: "image", source: {type: "base64", media_type: "image/png", data: $data}}]}]}}' ;;
		summary) jq -nc --arg t "$(at "$1")" --arg text "$(pad "$3")" '{type: "user", timestamp: $t, isCompactSummary: true,
			message: {role: "user", content: $text}}' ;;
		meta) jq -nc --arg t "$(at "$1")" --arg text "$(pad "$3")" '{type: "user", timestamp: $t, isMeta: true,
			message: {role: "user", content: $text}}' ;;
		*) jq -nc --arg t "$(at "$1")" --arg text "$3" '{type: "user", timestamp: $t, message: {role: "user", content: $text}}' ;;
	esac
}

send() {
	jq -nc --arg t "$(at "$1")" '{type: "api-request", timestamp: $t}'
}

# answer <second> <request> <model> <input> <cache write> <cache read> <output> [<command> [<thinking bytes> [<1 hour>]]]
# writes the cache as 5 minutes for all of it, or for <1 hour> of it the hour and the rest 5 minutes, as
# usage.cache_creation does; "sum" leaves the split out, a request that carries only the sum
answer() {
	jq -nc --arg t "$(at "$1")" --arg id "$2" --arg model "$3" --argjson in "$4" --argjson cw "$5" --argjson cr "$6" \
		--argjson out "$7" --arg command "${8-}" --arg think "$(pad "${9-0}")" --arg hour "${10-0}" '{type: "assistant", timestamp: $t,
		requestId: $id, effort: "high", message: {id: ("msg_" + $id), model: $model,
		content: ((if $think == "" then [] else [{type: "thinking", thinking: $think, signature: "sig"}] end) +
			(if $command == "" then [{type: "text", text: "ok"}]
			else [{type: "tool_use", name: "Bash", input: {command: $command}}] end)),
		usage: ({input_tokens: $in, cache_creation_input_tokens: $cw, cache_read_input_tokens: $cr, output_tokens: $out} +
			(if $hour == "sum" then {} else {cache_creation: {ephemeral_5m_input_tokens: ($cw - ($hour | tonumber)),
			ephemeral_1h_input_tokens: ($hour | tonumber)}} end))}}'
}

# the lines usage.sh --context reads beside the requests: attach <second> <attachment>, the system prompt and
# the tool definitions of a snapshot, the files of the start and a rule a path match loaded
attach() {
	jq -nc --arg t "$(at "$1")" --argjson a "$2" '{type: "attachment", timestamp: $t, attachment: $a}'
}

snapshot() {
	attach "$1" "$(jq -nc --arg prompt "$(pad "$2")" --arg tool "$(pad "${3-0}")" '{type: "prompt_snapshot",
		systemPrompt: [$prompt]} + (if $tool == "" then {} else {tools: [{name: "t", description: $tool}]} end)')"
}

instructions() {
	attach "$1" "$(jq -nc --arg a "$(pad "$2")" --arg b "$(pad "$3")" '{type: "instructions",
		files: [{path: "CLAUDE.md", content: $a}, {path: "AGENTS.md", content: $b}]}')"
}

rule() {
	attach "$1" "$(jq -nc --arg c "$(pad "$2")" '{type: "nested_memory", path: "rule.md",
		content: {path: "rule.md", content: $c, rawContent: ("---\n" + $c)}}')"
}

compaction() {
	jq -nc --arg t "$(at "$1")" '{type: "system", subtype: "compact_boundary", timestamp: $t}'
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
	snapshot 0 1000
	instructions 0 3000 1000
	user 0 prompt
	send 1
	answer 5 s1 claude-opus-5-5 3 30000 0 100
	answer 8 s1 claude-opus-5-5 3 30000 0 400
	user 10 result 600
	answer 20 syn '<synthetic>' 50000 50000 0 9000
	user 50 other "a hook's text"
	send 60
	answer 62 s2 claude-opus-5-5 1000 25000 1000 200
	rule 900 2000
	user 950 meta 300
	user 1000 notification
	send 1001
	answer 1003 s3 claude-opus-5-5 10 30000 2000 300
	user 5000 prompt
	send 5001
	answer 5003 s4 claude-opus-5-5 10 40000 3000 500
	user 5010 image 300 5000
	send 5400
	send 5500
	answer 5502 s5 claude-opus-5-5 10 45000 4000 600 "" 100
	user 5510 result 1000
	send 5900
	answer 5902 s6 claude-opus-5-5 10 50000 5000 50
	answer 6300 s6 claude-opus-5-5 10 50000 5000 700
	user 6310 result
	compaction 6315
	user 6316 summary 700
	instructions 6317 3000 1000
	send 6320
	answer 6322 s7 claude-opus-5-5 10 55000 6000 800
	user 6800 result
	send 6810
	answer 6812 s8 claude-opus-5-5 10 60000 50000 900
	printf '{"type":"assistant","timestamp":"2026-11-02T1'
} > "$session.jsonl"

{
	snapshot 90 200
	answer 100 a1 claude-sonnet-5-5 5 5000 0 40
	snapshot 110 200 800
	rule 120 1000
	answer 200 a2 claude-sonnet-5-5 5 41000 1000 60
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
	answer 305 i1 claude-opus-5-5 5 20000 0 1000
	user 310 result
	send 320
	answer 325 i2 claude-opus-5-5 5 2000 20000 1500 "git commit -m change"
} | workflow wf_1111aaaa-001 i1 implementer implementer
{
	user 400 other "You implement the issue. CONTEXT CEILING: 100000 tokens, checkpoint IMPLEMENT.md"
	send 401
	answer 405 j1 claude-opus-5-5 5 40000 0 2000 "git -c color.ui=never show commit; git log --grep 'git commit'"
	user 410 result
	send 420
	answer 425 j2 claude-opus-5-5 5 5000 45000 2500 'git --work-tree "a tree" commit -m change'
	user 430 result
	send 440
	answer 445 j3 claude-opus-5-5 5 1000 50000 100
} | workflow wf_1111aaaa-001 i2 implementer implementer:1

record wf_2222bbbb-002 review-pr failed 2000
{
	send 2001
	answer 2005 r1 claude-sonnet-5-5 5 15000 0 300
} | workflow wf_2222bbbb-002 r1 reviewer reviewer

record wf_3333cccc-003 release completed 7000 "" 7
{
	send 7001
	answer 7005 e1 claude-sonnet-5-5 5 12000 0 200
} | workflow wf_3333cccc-003 e1 releaser releaser

{
	send 8001
	answer 8005 n1 claude-opus-5-5 5 11000 0 100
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
	answer 525600 p1 claude-opus-5-5 0 50000000 0 0
	answer 604800 p2 claude-opus-5-5 0 10000000 0 0
} > "$elsewhere/p.jsonl"
answer 608400 w1 claude-opus-5-5 0 20000000 0 0 > "$elsewhere/p/subagents/workflows/wf_5555eeee-005/agent-w1.jsonl"
{
	jq -nc '{type: "derived-from", v: 1, sessionId: "c", sessions: [{type: "claude_code_session", id: "c", via: "compact"},
		{type: "claude_code_session", id: "p", via: "clear"}]}'
	user 687000 prompt
	answer 687600 c1 claude-opus-5-5 0 30000000 0 1000000
	answer 687700 c1 claude-opus-5-5 0 30000000 0 3000000
} > "$elsewhere/c.jsonl"


# the project limit, whose ceiling and shares read in percent of a weekly limit that weighs US$ 380, calibrated on
# 2026-11-09, and its session w, whose requests cover each price of the table and each kind of cache write: an Opus
# request with the hour and the 5 minutes of its write split (US$ 21, its first line carrying less output),
# a Sonnet one carrying the sum only (US$ 9), a Fable one writing all in the hour (US$ 46), and a Haiku one the
# table leaves out, which weighs nothing
mkdir -p "$1/limit/.agents" || exit 1
git -C "$1/limit" init -q || exit 1
printf 'week=2026-11-09T09:00:00Z\ncap=40\nlimit=380\nlimit_date=2026-11-09\n' > "$1/limit/.agents/harness.conf"
priced=$1/config/projects/$(cd "$1/limit" && pwd -P | sed 's/[^A-Za-z0-9]/-/g')
mkdir -p "$priced" || exit 1
{
	user 700000 prompt
	answer 700001 w1 claude-opus-5-6 1000000 2000000 10000000 1 "" 0 1000000
	answer 700002 w1 claude-opus-5-6 1000000 2000000 10000000 100000 "" 0 1000000
	answer 700100 w2 claude-sonnet-5-6 1000000 2000000 10000000 100000 "" 0 sum
	answer 700200 w3 claude-fable-5-2 1000000 2000000 10000000 100000 "" 0 2000000
	answer 700300 w4 claude-haiku-5-5 1000000 1000000 0 500000 "" 0 sum
} > "$priced/w.jsonl"

# a limit of 0, which divides each share by nothing, in a project that reads none of the transcripts
mkdir -p "$1/zero/.agents" || exit 1
git -C "$1/zero" init -q || exit 1
printf 'week=2026-11-09T09:00:00Z\ncap=40\nlimit=0.0\n' > "$1/zero/.agents/harness.conf"

# a limit that is no number, and one with no limit_date, which the header then dates nowhere
mkdir -p "$1/word/.agents" "$1/dateless/.agents" || exit 1
git -C "$1/word" init -q && git -C "$1/dateless" init -q || exit 1
printf 'week=2026-11-09T09:00:00Z\ncap=40\nlimit=abc\n' > "$1/word/.agents/harness.conf"
printf 'week=2026-11-09T09:00:00Z\ncap=40\nlimit=380\n' > "$1/dateless/.agents/harness.conf"

# the project attempts: ran <session> <run> <workflow> <status> <start> <end> <args> <result> writes the record of
# an attempt of a run, and journal <run> <agent id>... the results its journal keeps
mkdir -p "$1/attempts" || exit 1
tries=$1/config/projects/$(cd "$1/attempts" && pwd -P | sed 's/[^A-Za-z0-9]/-/g')
session=$tries/s
mkdir -p "$session/workflows" "$tries/t/workflows" "$tries/t/subagents/workflows/wf_6666aaaa-006" || exit 1

ran() {
	jq -nc --arg run "$2" --arg name "$3" --arg status "$4" --argjson ms "$((1000 * (start + $5)))" --arg ended "$(at "$6")" \
		--argjson args "$7" --argjson result "$8" \
		'{runId: $run, workflowName: $name, status: $status, startTime: $ms, timestamp: $ended, args: $args, result: $result}' |
		tr -d '\n' > "$tries/$1/workflows/$2.json"
}

journal() {
	local run=$1 id
	for id in "${@:2}"; do
		jq -nc --arg id "$id" '{type: "result", key: "v2:0", agentId: $id, result: {}}'
	done > "$session/subagents/workflows/$run/journal.jsonl"
}

# agent <run> <agent id> <type> <label> <second> <request> <model> <output>: an agent of one request
agent() {
	{
		user "$5" prompt
		answer "$(($5 + 1))" "$6" "$7" 10 1000 2000 "$8"
	} | workflow "$1" "$2" "$3" "$4"
}

reviewed='{"pr": 3, "review": {"reviewer": {"ready": true, "findings": [{}, {}], "fixups": ["abc"]}}}'
ran s wf_6666aaaa-006 implement-issue completed 1000 2000 '{"github": "example/widget", "issue": 5}' "$reviewed"
ran t wf_6666aaaa-006 implement-issue killed 0 50 '{"github": "example/widget", "issue": 5}' null
agent wf_6666aaaa-006 k1 harness-implementer implement:5 100 k1a claude-opus-5-5 100
agent wf_6666aaaa-006 k2 harness-reviewer review:claude_x 200 k2a claude-opus-5-5 200
# its transcript opens with a message of the session, older than the attempt that started it
{
	user 10 prompt
	answer 1101 k3a claude-opus-5-5 10 1000 2000 300
} | workflow wf_6666aaaa-006 k3 harness-implementer implement:5
answer 1500 k3b claude-opus-5-5 10 1000 3000 400 > "$tries/t/subagents/workflows/wf_6666aaaa-006/agent-k3.jsonl"
{
	user 1800 prompt
	answer 1801 k4a claude-opus-5-5 10 1000 2000 500
	answer 1802 k4b claude-haiku-5-5 10 1000 2000 600
} | workflow wf_6666aaaa-006 k4 harness-host build:claude_x
journal wf_6666aaaa-006 k2 k3 k4

ran s wf_7777bbbb-007 implement-issue killed 3000 3500 '{"github": "example/widget", "issue": 5}' null
agent wf_7777bbbb-007 m1 harness-groomer groom:6 3100 m1a claude-opus-5-5 100
agent wf_7777bbbb-007 m2 harness-implementer implement:6 3200 m2a claude-opus-5-5 200
user 4000 prompt | workflow wf_7777bbbb-007 m3 harness-implementer implement:6
journal wf_7777bbbb-007 m1

agent wf_8888cccc-008 n1 harness-reader vehicle:7 4500 n1a claude-sonnet-5-5 100

ran s wf_9999dddd-009 review-pr completed 5000 5100 '{"github": "example/widget", "reviewer": false}' '{"reviewer": null}'
agent wf_9999dddd-009 o1 harness-body-reader read:claude_y 5000 o1a claude-opus-5-5 100

ran s wf_aaaa0000-010 review-pr killed 6000 6100 '{"github": "example/gadget", "issue": "9"}' null
agent wf_aaaa0000-010 q1 harness-reviewer review:claude_z 6000 q1a claude-sonnet-5-5 100

ran s wf_bbbb1111-011 review-pr completed 7000 7200 '{"github": "example/gadget"}' \
	'{"reviewer": {"ready": false, "findings": [{}, {}, {}], "fixups": []}}'
agent wf_bbbb1111-011 r1 harness-reviewer review:claude_w 7000 r1a claude-sonnet-5-5 100
agent wf_bbbb1111-011 r2 harness-body-reader read:claude_w 7100 r2a claude-opus-5-5 100

