#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what cases.cases reads: under tools/checks, three scripts
# that read their stdin and ignore their arguments, and a cases file of each beside them, run under a
# `# file:` line, under an `# args` line, and under an `# args` line again with every verdict right.
# The first two hold the same three cases, whose second one is wrong, so a script that read the cases
# after its own would leave the run counting one case and no wrong verdict. And slow.sh, whose one case
# returns after two seconds. And own.sh, a hook under .claude/hooks that blocks, with its cases right, and
# wrong in a directory of their own. And pre-commit, a gate with no .sh whose name the harness's own gate
# has too, which fails at each file. And title.sh, beside its cases, which passes the title with no area
# that the harness's own refuses. And holds.sh, which prints what the jq of SAYS makes of its input, $turn
# the entries of its transcript, over a case for each entry of a turn and for what a call printed; a
# holds.cases for each row that cannot be read, under a directory of its own, whose one case would be
# right if the hook ran; and said.sh, which finds in a run of one the line that says it cannot be read.
# And asks.sh, which prints where gh answers its arguments with $SAYS, the body where the answer is JSON.
# And signal.sh, which sends the signal <name> to the group of a run whose one case is in flight, and prints
# where the run ends with <status>, its guard ended before it and its two directories gone, or, with a
# <count>, that of a run of as many files, a guard of each in flight, which starts no other case.
# And split.sh, which prints where the report of cases.sh over the cases files of a directory is that of <name>.said:
# order/ holds three, the first the slowest and the last of two parts, a wrong case in the first and in each part of
# the last; and dies/ one whose fixture fails and one whose guard kills its part, beside one that passes.
# And list.sh, which prints where --list over the cases files of a directory prints that of <name>.said: listed/ holds
# one whose guard and whose fixture each leave a file, which list.sh finds, and one of more than one part.
#
# Usage: bash tools/checks/cases/cases.fixture.sh <dir>

checks=$(cd "$(dirname "$0")/.." && pwd)
cd "$1" || exit 1
mkdir -p tools/checks/cases
for name in stdin-file stdin-args stdin-ok; do
	printf '#!/bin/bash\ncat > /dev/null\n' > "tools/checks/$name.sh"
done
printf '# file: x\nsilent\tone\nnamed\ttwo\nsilent\tthree\n' > tools/checks/cases/stdin-file.cases
printf '# args\nsilent\tone\nnamed\ttwo\nsilent\tthree\n' > tools/checks/cases/stdin-args.cases
printf '# args\nsilent\tone\nsilent\ttwo\nsilent\tthree\n' > tools/checks/cases/stdin-ok.cases
printf '#!/bin/bash\nsleep 2\n' > tools/checks/slow.sh
printf '# args\nsilent\tone\n' > tools/checks/cases/slow.cases
mkdir -p .claude/hooks tools/checks/wrong
printf '#!/bin/bash\nexit 2\n' > .claude/hooks/own.sh
printf '# event: Stop\nblock\tdone\n' > tools/checks/cases/own.cases
printf '# event: Stop\nsilent\tdone\n' > tools/checks/wrong/own.cases
printf '#!/bin/bash\necho refused\nexit 1\n' > tools/checks/pre-commit
printf '# file: x\nfails\tone\n' > tools/checks/cases/pre-commit.cases
mkdir tools/live
printf '#!/bin/bash\n' > tools/live/title.sh
printf '# args\nsilent\tuntitled\n' > tools/live/title.cases

# the rows cases.sh builds into what a hook reads
cat > tools/checks/holds.sh <<'EOF'
#!/bin/bash
input=$(cat)
transcript=$(jq -r '.transcript_path // empty' <<< "$input")
[ -f "$transcript" ] || transcript=/dev/null
jq -c --slurpfile turn "$transcript" "$SAYS" <<< "$input"
EOF
cat > tools/checks/cases/holds.cases <<'EOF'
# event: Stop
# env: SAYS=select($turn == [{type: "user", message: {role: "user", content: "go\non"}, origin: {kind: "human"}}] and (has("last_assistant_message") | not)) | {decision: "block"}
block	prompt: go\non
# env: SAYS=select(.last_assistant_message == "done\nand more") | {decision: "block"}
block	prompt: go\nreply: first\nreply: done\nand more
# env: SAYS=select(has("last_assistant_message") | not) | {decision: "block"}
block	prompt: go\nreply: first\ntool: ls
# env: SAYS=select($turn[1] == {type: "user", message: {role: "user", content: "hi"}, isMeta: true, origin: {kind: "peer"}}) | {decision: "block"}
block	prompt: go\npeer: hi
# env: SAYS=select($turn[1].message.content == [{type: "tool_use", id: "toolu_2", name: "Bash", input: {command: "ls"}}] and $turn[2].message.content == [{type: "tool_result", tool_use_id: "toolu_2", content: "a\nb", is_error: false}]) | {decision: "block"}
block	prompt: go\ntool: ls\nresult: a\nb
# env: SAYS=select($turn[1].message.content == [{type: "tool_use", id: "toolu_2", name: "Read", input: {file_path: "/x"}}] and $turn[2].message.content == [{type: "tool_result", tool_use_id: "toolu_2", content: "no", is_error: true}]) | {decision: "block"}
block	prompt: go\ncall: Read {"file_path": "/x"}\nfailed: no
# env: SAYS=select($turn[3] == {type: "attachment", attachment: {type: "read_truncation_notice", banner: "cut", toolUseID: "toolu_2"}}) | {decision: "block"}
block	prompt: go\ncall: Read {}\nresult: 1\npartial: cut
# env: SAYS=select($turn[3].attachment | .type == "hook_success" and .hookEvent == "PreToolUse" and .toolUseID == "toolu_2" and .exitCode == 2 and .command == "a guard" and .stderr == "no\nmore\n") | {decision: "block"}
block	prompt: go\ntool: ls\nresult: x\nhook: 2 [a guard]: no\nmore
# env: SAYS=select($turn[1] == {type: "user", message: {role: "user", content: "before"}, isCompactSummary: true}) | {decision: "block"}
block	prompt: go\nsummary: before
# env: SAYS=select([$turn[].message.content] == ["before", "go"] and $turn[0].isCompactSummary) | {decision: "block"}
block	summary: before\nprompt: go
# env: SAYS=select($turn[2:] == [{type: "system", subtype: "stop_hook_summary", hookErrors: ["missing"]}, {type: "system", subtype: "turn_duration", hookErrors: []}]) | {decision: "block"}
block	prompt: go\nreply: ok\nended: stop_hook_summary+missing turn_duration
# a row that is no turn is the reply alone, with the transcript a # transcript: line names
# transcript: kept.jsonl
# env: SAYS=select(.last_assistant_message == "reply: x" and (.transcript_path | endswith("kept.jsonl"))) | {decision: "block"}
block	reply: x
# env: SAYS=select(.transcript_path | endswith("kept.jsonl")) | {decision: "block"}
silent	prompt: go
# transcript:
# event: PostToolUse
# env: SAYS=select(.tool_name == "Bash" and .tool_input == {command: ""} and .tool_response == {stdout: "a\nb", stderr: "", interrupted: false, isImage: false}) | {decision: "block"}
block	result: a\nb
# env: SAYS=select(.tool_input == {command: "echo result: x"} and .tool_response == {}) | {decision: "block"}
block	echo result: x
# env: SAYS=.tool_response.stdout | if . == "note" then "note" elif . == "plain" then empty else {hookSpecificOutput: ({updatedToolOutput: {stdout: sub("secret"; "x")}} + if . == "quiet secret" then {} else {additionalContext: "told"} end)} end
redact	result: a secret
redact	result: a secret	a x
inject	result: a secret	another
inject	result: quiet secret
inject	result: same
inject	result: note
silent	result: plain
# event: PostToolUseFailure
# env: SAYS=select(.tool_name == "Bash" and .error == "Exit code 1\nno" and .is_interrupt == false and (has("tool_response") | not)) | {decision: "block"}
block	failed: Exit code 1\nno
# env: SAYS={hookSpecificOutput: {updatedToolOutput: {stdout: "x"}}}
inject	failed: a secret
# env: SAYS=select(.error == "hi \\x68i") | {decision: "block"}
block	failed: \x68i \x5cx68i
EOF
# <name> <event> <row>: a holds.cases of one row that cannot be read
unread() {
	mkdir "tools/checks/$1" &&
		printf '# env: SAYS=empty\n# event: %s\nsilent\t%s\n' "$2" "$3" > "tools/checks/$1/holds.cases"
}
unread no-json Stop 'prompt: go\ncall: Read nothing'
unread no-call Stop 'prompt: go\nresult: x'
unread no-hook Stop 'prompt: go\ntool: ls\nhook: refused'
unread no-failed PostToolUseFailure 'some output'
unread failed-at-use PostToolUse 'failed: x'
printf '#!/bin/bash\nbash %q "$1" | grep -F "wants silent, got a row that cannot be read:"\n' "$checks/cases.sh" > tools/checks/said.sh
{ echo '# args'; printf 'named\ttools/checks/%s/holds.cases\n' no-json no-call no-hook no-failed failed-at-use; } > tools/checks/cases/said.cases

cat > tools/checks/asks.sh <<'EOF'
#!/bin/bash
got=$(gh "$@") || exit 3
[ "${got:0:1}" != "{" ] || got=$(jq -r .body <<< "$got")
[ "$got" != "$SAYS" ] || echo said
EOF
cat > tools/checks/cases/asks.cases <<'EOF'
# args
status 3	api repos/a
# gh: any\nanswer
# env: SAYS=any\nanswer
named	api repos/a
# gh repos/a: {"body": "x\ny"}
named	api repos/b
# env: SAYS=x\ny
named	api repos/a
# gh:
status 3	api repos/a
status 3	api repos/b
EOF

mkdir tools/checks/listed
printf '#!/bin/bash\ntouch %q\n' "$PWD/ran" | tee tools/checks/listed/a-forms.sh > tools/checks/listed/a-forms.fixture.sh
cat > tools/checks/listed/a-forms.cases <<'EOF'
pass	a\nb \x5cn \x41	a description
# gh: any
# gh pr: one
# gh pr: two
# env: A=1\n2
# env: B=
# agent: x
# cwd: sub
block	under each
# gh:
# env:
# agent:
# cwd:
# file: d/x.lua
fails	"q\t"
# file:
# tool: Write
pass	{"a": "x\ny"}
# event: Stop
silent	prompt: go\nreply: done
# args
silent	a b
EOF
{ echo '# args'; for i in {1..151}; do printf 'silent\t%s\n' "$i"; done; } > tools/checks/listed/b-large.cases
{
	cat <<'EOF'
a-forms.cases:1	pass	PreToolUse	Bash	a\nb \x5cn A
a-forms.cases:9	block	PreToolUse	Bash	under each	gh: any	gh pr: two	agent: x	cwd: sub	env: A=1\n2	env: B=
a-forms.cases:15	fails	file	d/x.lua	"q\t"
a-forms.cases:18	pass	PreToolUse	Write	{"a": "x\x5cny"}
a-forms.cases:20	silent	Stop	Write	prompt: go\nreply: done
a-forms.cases:22	silent	args		a b
EOF
	for i in {1..151}; do printf 'b-large.cases:%s\tsilent\targs\t\t%s\n' $((i + 1)) "$i"; done
} > tools/checks/listed.said
{
	printf '#!/bin/bash\nrunner=%q\n' "$checks/cases.sh"
	cat <<'EOF'
got=$(bash "$runner" --list tools/checks/"$1"/*.cases) && [ "$got" = "$(cat "tools/checks/$1.said")" ] && [ ! -e ran ] && echo same
EOF
} > tools/checks/list.sh
printf '# args\nnamed\tlisted\n' > tools/checks/cases/list.cases

mkdir tools/checks/flight tools/checks/flight/cases
printf '#!/bin/bash\necho $$ > "$FLIGHT/guard.$1"\nsleep 1\n' > tools/checks/flight/lag.sh
cp tools/checks/flight/lag.sh tools/checks/flight/late.sh
for name in lag late; do
	printf '# args\nsilent\t%s\nsilent\t%s-next\n' $name $name > "tools/checks/flight/cases/$name.cases"
	printf '#!/bin/bash\ntouch "$1/built"\n' > "tools/checks/flight/cases/$name.fixture.sh"
done
{
	printf '#!/bin/bash\nrunner=%q\n' "$checks/cases.sh"
	cat <<'EOF'
files=("$PWD"/tools/checks/flight/cases/*.cases)
files=("${files[@]:0:${3:-1}}")
export FLIGHT=$PWD/flight.$1.${#files[@]}
rm -rf "$FLIGHT"
mkdir -p "$FLIGHT/tmp"
# bash traps no signal it starts with ignored, as a background job starts with INT
TMPDIR=$FLIGHT/tmp env --default-signal=INT,HUP setsid bash "$runner" "${files[@]}" > /dev/null 2>&1 &
run=$!
for _ in {1..50}; do
	[ "$(cat "$FLIGHT"/guard.* 2> /dev/null | wc -l)" -eq ${#files[@]} ] && break
	sleep 0.1
done
kill -s "$1" -- "-$run"
wait "$run" 2> /dev/null
status=$?
for guard in "$FLIGHT"/guard.*; do
	! kill -0 "$(cat "$guard")" 2> /dev/null || exit
done
[ -z "$(ls "$FLIGHT" | grep next)" ] && [ "$status" = "$2" ] && [ -z "$(ls "$FLIGHT/tmp")" ] && echo ended
EOF
} > tools/checks/signal.sh
printf '# args\nnamed\tHUP 129\nnamed\tINT 130\nnamed\tTERM 143\nnamed\tHUP 129 2\nnamed\tINT 130 2\nnamed\tTERM 143 2\n' \
	> tools/checks/cases/signal.cases

mkdir -p tools/checks/order tools/checks/dies
printf '#!/bin/bash\nsleep 1\n' > tools/checks/order/a-slow.sh
printf '# args\nsilent\tone\nnamed\tslow\n' > tools/checks/order/a-slow.cases
printf '#!/bin/bash\n' | tee tools/checks/order/b-quick.sh tools/checks/order/c-large.sh > tools/checks/dies/quick.sh
printf '# args\nsilent\tone\n' | tee tools/checks/order/b-quick.cases > tools/checks/dies/quick.cases
{ echo '# args'; for i in {1..151}; do printf '%s\t%s\n' "$([[ $i = 2 || $i = 151 ]] && echo named || echo silent)" "$i"; done; } \
	> tools/checks/order/c-large.cases
printf '#!/bin/bash\n' > tools/checks/dies/built.sh
printf '#!/bin/bash\nexit 1\n' > tools/checks/dies/built.fixture.sh
printf '# args\nsilent\tone\n' > tools/checks/dies/built.cases
printf '#!/bin/bash\npkill -KILL -f "$TMPDIR/tools/checks/dies/killed.cases\\$"\n' > tools/checks/dies/killed.sh
cp tools/checks/dies/built.cases tools/checks/dies/killed.cases
cat > tools/checks/order.said <<'EOF'
a-slow.cases:3: wants named, got silent: slow
c-large.cases:3: wants named, got silent: 2
c-large.cases:152: wants named, got silent: 151
cases: 151 of 154
EOF
cat > tools/checks/dies.said <<'EOF'
built.fixture.sh: fails
built.cases: part 1 of 1 ends with status 1 and no count
killed.cases: part 1 of 1 ends with status 137 and no count
cases: 1 of 3
EOF
{
	printf '#!/bin/bash\nrunner=%q\n' "$checks/cases.sh"
	cat <<'EOF'
export TMPDIR=$PWD
said=$(bash "$runner" "$PWD/tools/checks/$1"/*.cases 2> /dev/null)
[ $? -eq 1 ] && [ "$said" = "$(cat "tools/checks/$1.said")" ] && echo same
EOF
} > tools/checks/split.sh
printf '# args\nnamed\torder\nnamed\tdies\n' > tools/checks/cases/split.cases

