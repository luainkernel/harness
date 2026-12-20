#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the pr-open cases of write.cases read: key, the token file;
# body.md, a body a reader of the session passed, and unread.md, the same text no reader read, the
# transcripts Claude Code keeps of that session under config/ as CLAUDE_CONFIG_DIR names it, and a gh on
# stub/ that answers for luainkernel/harness that master is its default branch, that the branches open,
# fresh, stack and moved have as their tip 4444444444444444444444444444444444444444, a tip of 5555...
# for moved, that open has the open pull request #12 and the others none, and that a POST to its pulls
# opens #13 on master and #14 on stack, the latter only with -F draft=true, and fails otherwise, and that no
# POST of open's succeeds.
#
# Usage: bash tools/checks/cases/write.fixture.sh <dir>

cd "$1" || exit 1
printf cases > key
printf 'A pull request opens through an agent that a session of the project waits on.\n\nNothing a script calls changes.\n' > body.md
{ cat body.md; printf 'No reader passed this text.\n'; } > unread.md

# the session transcript and the workflow run of the reader that passed body.md, as pr-body-guard.fixture.sh writes them
run=config/projects/p/cases/subagents/workflows/wf_cases
mkdir -p "$run"
printf '{}\n' > config/projects/p/cases.jsonl
printf '{"agentType":"harness-body-reader","description":"read:1"}\n' > "$run/agent-r1.meta.json"
{
	jq -nc --arg path "$PWD/body.md" --rawfile content body.md '
		{type: "assistant", message: {role: "assistant", content: [{type: "tool_use", id: "toolu_w",
			name: "Write", input: {file_path: $path, content: $content}}]}},
		{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "toolu_w",
			content: "File created successfully at: \($path)"}]}},
		{type: "assistant", timestamp: (now | todate), message: {role: "assistant", content: [{type: "tool_use",
			id: "toolu_s", name: "StructuredOutput", input: {restated: "A pull request opens.", problems: [], verdict: "pass"}}]}}'
} > "$run/agent-r1.jsonl"

mkdir -p stub
cat > stub/gh <<'STUB'
#!/bin/sh
case "$*" in
	"api repos/luainkernel/harness/git/ref/heads/moved --jq .object.sha") echo 5555555555555555555555555555555555555555 ;;
	"api repos/luainkernel/harness/git/ref/heads/"*" --jq .object.sha") echo 4444444444444444444444444444444444444444 ;;
	"api repos/luainkernel/harness --jq .default_branch") echo master ;;
	"api repos/luainkernel/harness/pulls?head=luainkernel:open&state=open --jq .[0].number // empty") echo 12 ;;
	"api repos/luainkernel/harness/pulls?head=luainkernel:"*"&state=open --jq .[0].number // empty") ;;
	"api -X POST repos/luainkernel/harness/pulls "*"-f head=open "*) exit 1 ;;
	"api -X POST repos/luainkernel/harness/pulls "*"-f base=stack "*"-F draft=true "*) echo 14 ;;
	"api -X POST repos/luainkernel/harness/pulls "*"-f base=master "*) case "$*" in *draft*) exit 1 ;; esac; echo 13 ;;
	*) exit 1 ;;
esac
STUB
chmod +x stub/gh

