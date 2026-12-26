#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, the transcripts findings.cases reads. The cases have GitHub answer that
# issue 7 was created at 10:00:30, and each transcript holds a call placed around that time:
# - created.jsonl: the call ran across the creation and printed the issue's URL
# - bare.jsonl: the same, with the number printed bare
# - skew.jsonl: the call ended 3s before the creation, as where the two clocks differ
# - before.jsonl: the issue was created an hour before the call, which only read it
# - unprinted.jsonl: the call ran across the creation and printed 70
# - subagent.jsonl: empty, the call being in a subagent's transcript
# - cleared.jsonl: a session a /clear started from created.jsonl, which only read the issue
# The others are created.jsonl followed by a message to the session named harness:
# - sent.jsonl: it opens with $mark and names issue 7
# - refused.jsonl: the same, which the tool answered as not sent
# - denied.jsonl: the same, which a hook refused
# - unmarked.jsonl: it names issue 7 without $mark
# - other.jsonl: it opens with $mark and names issue 70
#
# Usage: bash tools/checks/cases/findings.fixture.sh <dir>

. "$(dirname "$(readlink -f "$0")")/../project.sh"

mount=$(project_mount)
repos="$(project_repo "$(harness_root)") ${mount:+$(project_repo "$(project_root)/$mount")}"
cd "$1" || exit 1

# the entries of a call of <tool> with <input> from <begun> to <ended>, which printed <text>
call() {
	local id=$1 begun=$2 ended=$3 tool=$4 input=$5 text=$6 failed=${7:-false} success=${8:-true}
	jq -nc --arg id "$id" --arg at "2026-12-20T$begun.500Z" --arg name "$tool" --argjson input "$input" \
		'{type: "assistant", timestamp: $at, message: {role: "assistant", content: [{type: "tool_use", id: $id, name: $name, input: $input}]}}'
	jq -nc --arg id "$id" --arg at "2026-12-20T$ended.500Z" --arg text "$text" --argjson failed "$failed" \
		--argjson success "$success" '{type: "user", timestamp: $at, toolUseResult: {success: $success},
		message: {role: "user", content: [{type: "tool_result", tool_use_id: $id, content: $text, is_error: $failed}]}}'
}
create() { call "$1" "$2" "$3" Bash '{"command": "gh api"}' "$4"; }
# the entries of a SendMessage call whose text opens with <text> and names <issue> in each of $repos; <failed>
# and <success>, false and true by default, are what its result says
# message <text> <issue> [<failed> [<success>]]
message() {
	local text=$1 repo
	for repo in $repos; do
		text+=$'\n'"- $repo#$2: Seven"
	done
	call m1 10:05:00 10:05:01 SendMessage "$(jq -nc --arg text "$text" '{to: "harness", message: $text}')" sent "${3:-false}" "${4:-true}"
}

create c1 10:00:00 10:00:40 "https://github.com/$(project_repo "$(harness_root)")/issues/7" > created.jsonl
create c1 10:00:00 10:00:40 $'6\t7' > bare.jsonl
create c1 10:00:00 10:00:27 7 > skew.jsonl
create c1 11:00:00 11:00:01 7 > before.jsonl
create c1 10:00:00 10:00:40 70 > unprinted.jsonl
: > subagent.jsonl
mkdir -p subagent/subagents/workflows/w1 && create c1 10:00:00 10:00:40 7 > subagent/subagents/workflows/w1/agent-a1.jsonl
{ echo '{"type":"derived-from","sessions":[{"id":"created"}]}'; call r1 10:05:00 10:05:01 Read '{}' 7; } > cleared.jsonl

mark='[harness-findings] to triage'
{ cat created.jsonl; message "$mark" 7; } > sent.jsonl
{ cat created.jsonl; message "$mark" 7 false false; } > refused.jsonl
{ cat created.jsonl; message "$mark" 7 true; } > denied.jsonl
{ cat created.jsonl; message 'Look at these.' 7; } > unmarked.jsonl
{ cat created.jsonl; message "$mark" 70; } > other.jsonl
exit 0

