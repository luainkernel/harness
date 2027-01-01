#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs the command guards over the cases each one was proved against, so a later change to a guard,
# or to commands.sh beneath them, is read against them again. tools/checks/cases/<guard>.cases holds
# one case a line, `block`, `pass` or `rewrite`, which is a pass that replaces the call's input, a tab and
# the tool input the guard reads, a command, where `\n`
# is a newline, `\t` a tab and `\xHH` the byte HH, `\x5c` a backslash, as `\x5cn` spells the two characters
# `\n`, so a cases file spells what a check finds without carrying it, unless
# a `# tool: Agent` or `# tool: Workflow` line names the subagent
# type or the script instead, a Workflow case that opens with `{` the whole input, as JSON, or a `# tool:`
# line that names any other tool, Write or Read, the whole input, as JSON, until a `# tool: Bash` line, and a second
# tab the description the call carries beside it, which a guard reads for no verdict; a
# `# agent: <id>` line gives the cases after it the agent_id of a subagent's call, and `# agent:` takes
# it away; a `# env: <name>=<value>` line sets that variable for the guard in the cases after it, as a
# session's settings set LUNATIK_CONSUMERS, a relative path in it read from the fixture's directory and
# a `\n` in it a newline, as HARNESS_MOUNTS holds a repository a line, and `# env:` takes them all away; a
# `# transcript: <path>` line gives them the transcript_path of the session's calls, read from there too,
# and `# transcript:` takes it away; a `# scratchpad: <path>` line gives them that scratchpad_dir, and
# `# scratchpad:` takes it away; a `# cwd: <path>` line gives them that cwd, the directory a
# session's cd left, in place of the fixture's directory, a relative path read from there, and
# `# cwd:` takes it away.
# A `# event: <event>` line makes the cases after it inputs of a hook Claude Code runs at <event>, the
# script of the cases file's name under .claude/hooks or tools/checks, written as its hooks reference
# shows them: at PostToolUse the tool's input as above, with the tool_response that names its file, at
# UserPromptSubmit the prompt, at Stop the last_assistant_message, and at SessionStart the source, a
# `\n` a newline in the three, and at PostToolBatch no tool call, the row's text only labelling the
# case; `# event: PreToolUse` takes the guards back. The verdict of a hook is
# `block`, where it exits 2 or prints the decision to block, `inject`, where it prints anything else,
# which Claude Code adds to the turn, or `silent`; it runs, and CLAUDE_PROJECT_DIR names, the
# directory of the case, its `# cwd:` where one is given, so a hook settings.json hands
# "$CLAUDE_PROJECT_DIR" as its argument runs with none and reads that directory as `.`.
# A row under `# event: Stop` that opens with `prompt: ` or `summary: ` is a whole turn, one entry a
# line, `\n` between two: the hook gets the transcript Claude Code writes of it, in place of a `# transcript:`, and as its
# last_assistant_message the text of the last assistant entry, absent where that entry holds none. Each
# entry opens with its kind, and a line that opens with none continues the entry above it: `prompt: ` a
# message the person typed, `peer: ` one from another session, `tool: ` a Bash call of that command,
# `call: ` a call of another tool, its name, a space and its input as JSON, `result: ` what the call
# above printed, `failed: ` what it printed where it was refused or failed, `partial: ` the notice
# Claude Code writes when it cuts a Read short, `hook: ` the record of a PreToolUse hook that ran before
# the call, its exit status, a space, its command in brackets, `: ` and its standard error, `summary: `
# a compaction's summary, `ended: ` the entries written past a reply, their subtypes with a space
# between two, each with `+` and a hook's error, of no space, where it holds one, and `reply: ` the
# assistant's text.
# What a Bash call printed is a row that opens with `result: ` under `# event: PostToolUse`, the stdout
# of its tool_response, and one that opens with `failed: ` under `# event: PostToolUseFailure`, its
# error; the verdict `redact` is that of a hook that replaces that stdout with another and adds a context,
# the other being the third column of the row where it has one.
# A turn with a line that cannot be read, a `call: ` that holds no JSON or a `result: ` with no call
# above it, a row under PostToolUseFailure that does not open with `failed: ` and one under PostToolUse
# that does are wrong verdicts that say so, and the hook does not run.
# A `# file: <name>` line makes the cases after it the contents of a file of that name, under its
# directory where it has one, a `\n` a newline, which a check that takes paths, as on-prompt.sh and on-stop.sh run them, is handed in place
# of an input, until `# file:`: its verdict is `named` where it prints, `fails` where it prints and exits
# 1, as a check CI runs does, and `silent` where it does neither. An `# args` line makes the
# cases after it the arguments the script runs with, split at blanks, in place of an input, its verdict
# read as under `# file:`; a script under either reads no stdin, since the cases after its own are there,
# and runs in the directory a `# cwd:` gives, as a script that reads the checkout it runs in needs.
# Only a verdict the input decides, alone or with the repository it runs in, the directory the
# session's cd left or the processes beside it, is a case, and no case asks GitHub: the
# gh first on PATH, cases/stub/gh, prints <answer> at a call that names <word> among its arguments
# after a `# gh <word>: <answer>` line of the cases file, at any other call the answer of a
# `# gh: <answer>` line, and fails where neither gives one, until a `# gh:` line takes every answer away; a
# `\n` in an answer is a newline, but in one that opens with `{` or `[`, whose JSON holds it as an escape. An
# `# env: PATH=` line puts a gh the fixture writes before it; <guard>.fixture.sh, beside the cases of one that reads the repository, builds it in a
# scratch directory the cases run in, and beside one that reads the process table, starts there a
# process that ends with the directory.
# A cases file runs the guard of its name in its own directory or beside it, a project's own guard
# under the project's tools/checks, where its name may carry no .sh, as pre-commit, or its .claude/hooks, or
# the harness's where neither holds one, a hook of its .claude/hooks, a script of its tools/ or a file of
# tools/checks that carries no .sh.
# A case runs for ten seconds at most, or the seconds CASES_LIMIT names, as local-gate.sh names more for
# a machine its own runs load, and once more where it reached them, so a guard that never returns is a
# wrong verdict, no verdict in that time twice, one that exits neither 0 nor 2 is one too, its status, and
# the run goes on.
# More than one cases file, or one of more than 150 cases, runs in parts, each a run of this script with a
# fixture of its own, as many at once as the machine has processors and the largest first. $CASES_PART is how
# such a run is told its part, 0 for the first 150 cases, 1 for the next, which it reads under every directive
# above them. A part that dies or gives no count is a wrong verdict.
# Prints each wrong verdict, under the line of its cases file and in the order of the files, and a count,
# and exits 1 when one is wrong; run over every cases file, it
# names too each script the harness's or the project's .claude/settings.json wires that none holds,
# which fails nothing.
# With --list it runs no guard and no fixture: it prints each case as it reads it, for a tool that compares the
# cases of two trees, and exits 0. A case is a line of columns, a tab between: `<cases file>:<line>`, its verdict,
# its event, or `file` or `args` under such a line, its tool, or the name of its file, the input the guard reads,
# and a column for each other line it runs under that sets something, without its `# `. A newline in a column is
# `\n`, a tab `\t` and a backslash `\x5c`, and no other character is escaped, so one input has one spelling.
#
# Usage: bash tools/checks/cases.sh [--list] [<cases file>...]   (default every file under tools/checks/cases, the
#        harness's, a layer's the project mounts it through and the project's)

dir=$(cd "$(dirname "$0")" && pwd)
. "$dir/project.sh"

list=
[ "$1" != --list ] || { list=1; shift; }

# writes to <path> the transcript of the turn <text> and prints the text of its last assistant entry;
# fails at an entry that cannot be read
turn() {
	jq -nc --arg turn "$1" '
		def assistant: {type: "assistant", message: {role: "assistant", content: [.]}};
		def user: {type: "user", message: {role: "user", content: .}};
		reduce ($turn | split("\n")[]) as $line ([];
			if $line | test("^(prompt|peer|tool|call|result|failed|partial|hook|summary|ended|reply): ")
			then . + [{kind: ($line | sub(": .*"; "")), text: ($line | sub("^[a-z]+: "; ""))}]
			else .[-1].text += "\n" + $line end)
		| foreach .[] as {$kind, $text} ({n: 0, id: null};
			.n += 1 | if $kind == "tool" or $kind == "call" then .id = "toolu_\(.n)" else . end;
			.id as $id | def called: $id // error("no call above");
			if $kind == "prompt" then $text | user + {origin: {kind: "human"}}
			elif $kind == "peer" then $text | user + {isMeta: true, origin: {kind: "peer"}}
			elif $kind == "summary" then $text | user + {isCompactSummary: true}
			elif $kind == "reply" then {type: "text", text: $text} | assistant
			elif $kind == "tool" then {type: "tool_use", id: $id, name: "Bash", input: {command: $text}} | assistant
			elif $kind == "call" then
				($text | capture("^(?<name>\\S+) (?<input>.*)$"; "m") // error("no input")) as $call |
				{type: "tool_use", id: $id, name: $call.name, input: ($call.input | fromjson)} | assistant
			elif $kind == "result" or $kind == "failed" then
				[{type: "tool_result", tool_use_id: called, content: $text, is_error: ($kind == "failed")}] | user
			elif $kind == "partial" then
				{type: "attachment", attachment: {type: "read_truncation_notice", banner: $text, toolUseID: called}}
			elif $kind == "hook" then
				($text | capture("^(?<status>[0-9]+) \\[(?<command>[^\\n]*)\\]: (?<stderr>.*)$"; "m")
					// error("no hook")) as $hook |
				{type: "attachment", attachment: {type: "hook_success", hookName: "PreToolUse:Bash",
					hookEvent: "PreToolUse", toolUseID: called, stdout: "", stderr: ($hook.stderr + "\n"),
					exitCode: ($hook.status | tonumber), command: $hook.command}}
			else $text | split(" ")[] | split("+") | {type: "system", subtype: .[0], hookErrors: .[1:]} end)' > "$2" &&
		jq -rs 'map(select(.type == "assistant")) | last | [.message.content[]? | select(.type == "text") | .text]
			| join("\n")' "$2"
}

if [ $# -eq 0 ]; then
	set -- "$dir"/cases/*.cases
	# the mount, where it is a layer over the harness, carries cases of the harness too
	for checks in "$(project_root)/$(project_mount)/tools/checks" "$(project_checks)"; do
		[ "$checks" -ef "$dir" ] || for cases in "$checks"/cases/*.cases; do
			[ -f "$cases" ] && set -- "$@" "$cases"
		done
	done
	held=$(for cases; do basename "$cases" .cases; done)
	for settings in "$dir/../../.claude/settings.json" "$(project_root)/.claude/settings.json"; do
		[ -f "$settings" ] && jq -r '.hooks[][].hooks[].command' "$settings"
	done | grep -oE '[^/"]+\.sh' | sort -u | while read -r script; do
		grep -qxF "${script%.sh}" <<< "$held" || echo "cases: $script, which .claude/settings.json wires, has no cases"
	done
fi
# shellcheck disable=SC2046 # git rebase -x and a hook export GIT_DIR, where a fixture would write
unset $(git rev-parse --local-env-vars)
# a session exports its id, and in one decisions-render.sh refuses a fixture's items, which no reader read
unset CLAUDE_CODE_SESSION_ID

# prints <column>... as a line of --list
columns() {
	local column line=
	for column; do
		column=${column//\\/\\x5c}
		column=${column//$'\n'/\\n}
		line+=$'\t'${column//$'\t'/\\t}
	done
	printf '%s\n' "${line:1}"
}

# the cases of a part at most
most=150
# writes a line <file> <part> <parts> <cases>, tabs between, for each part of the cases files <file>...
parts() {
	local file count n k
	for file; do
		count=$(grep -cvE '^(#|[[:space:]]*$)' "$file")
		n=$(((count + most - 1) / most))
		[ "$n" -gt 0 ] || n=1
		for ((k = 0; k < n; k++)); do
			printf '%s\t%s\t%s\t%s\n' "$file" $k $n $((k + 1 < n ? most : count - k * most))
		done
	done
}
part=${CASES_PART-}
unset CASES_PART
[ -z "$list" ] || part=0
if [ -z "$part" ]; then
	mapfile -t plan < <(parts "$@")
	[ ${#plan[@]} -gt 1 ] || part=0
fi
if [ -z "$part" ]; then
	scratch=
	# each part has a session of its own, so a signal to the group reaches this run alone, which ends each part
	# after its case in flight; wait names them, since a bare one never returns in the trap of a child
	trap 'trap "" HUP INT TERM; kill $(jobs -p) 2> /dev/null; wait $(jobs -p) 2> /dev/null; rm -rf "$scratch"' EXIT
	trap 'exit 129' HUP
	trap 'exit 130' INT
	trap 'exit 143' TERM
	scratch=$(trap '' HUP INT TERM; mktemp -d)
	procs=$(nproc)
	while IFS=$'\t' read -r i file k _; do
		while [ "$(jobs -rp | wc -l)" -ge "$procs" ]; do
			wait -n
		done
		CASES_PART=$k setsid bash "$0" "$file" < /dev/null > "$scratch/$i" 2>&1 &
		runs[i]=$!
	done < <(for i in "${!plan[@]}"; do printf '%s\t%s\n' "$i" "${plan[i]}"; done | sort -t $'\t' -k 5,5rn)
	wrong=0
	total=0
	for i in "${!plan[@]}"; do
		wait "${runs[i]}"
		status=$?
		# the count is the last line a part prints
		if [[ $(tail -n 1 "$scratch/$i") =~ ^cases:\ ([0-9]+)\ of\ ([0-9]+)$ ]]; then
			sed '$d' "$scratch/$i"
			total=$((total + BASH_REMATCH[2]))
			wrong=$((wrong + BASH_REMATCH[2] - BASH_REMATCH[1]))
		else
			cat "$scratch/$i"
			IFS=$'\t' read -r file k n _ <<< "${plan[i]}"
			echo "$(basename "$file"): part $((k + 1)) of $n ends with status $status and no count"
			total=$((total + 1))
			wrong=$((wrong + 1))
		fi
	done
	echo "cases: $((total - wrong)) of $total"
	[ $wrong -eq 0 ]
	exit
fi

limit=${CASES_LIMIT:-10}
cwd=
scratch=$(mktemp -d)
trap 'rm -rf "$scratch" ${cwd:+"$cwd"}' EXIT
# a guard is in the group of its timeout, which a signal to the run's group does not reach, and holds the pipe
# its verdict is read from: bash runs a trap only once that read ends, so the run ends after its case in flight
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
answers=$scratch/gh.answers
export GH_ANSWERS=$answers PATH=$dir/cases/stub:$PATH
wrong=0
total=0
for cases in "$@"; do
	guard="$(cd "$(dirname "$cases")" && pwd)/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$(cd "$(dirname "$cases")/.." && pwd)/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="${guard%/*}/../../.claude/hooks/${guard##*/}"
	[ -f "$guard" ] || guard="$(cd "$(dirname "$cases")/.." && pwd)/$(basename "$cases" .cases)"
	[ -f "$guard" ] || guard="$dir/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/../../.claude/hooks/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/../$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/$(basename "$cases" .cases)"
	fixture=${cases%.cases}.fixture.sh
	cwd=
	if [ -z "$list" ] && [ -f "$fixture" ]; then
		cwd=$(mktemp -d)
		bash "$fixture" "$cwd" > /dev/null 2>&1 || { rm -rf "$cwd"; echo "$(basename "$fixture"): fails"; exit 1; }
	fi
	event=PreToolUse
	file=
	args=
	tool=Bash
	agent=
	transcript=
	scratchpad=
	casecwd=
	envs=()
	line=0
	row=0
	: > "$answers"
	while IFS=$'\t' read -r want value description; do
		line=$((line + 1))
		[[ $want =~ ^#\ gh\ ([^ ]+):\ (.*)$ ]] && { printf '%s\t%s\n' "${BASH_REMATCH[@]:1}" >> "$answers"; continue; }
		[[ $want == "# gh: "* ]] && { printf '\t%s\n' "${want#\# gh: }" >> "$answers"; continue; }
		case "$want" in
			"# event: "none|"# event: "PreToolUse|"# event: "PostToolUse|"# event: "PostToolUseFailure|"# event: "PostToolBatch|"# event: "UserPromptSubmit|"# event: "Stop|"# event: "SessionStart)
				event=${want#\# event: }; continue ;;
			"# file:"*) file=${want#\# file:}; file=${file# }; continue ;;
			"# args") args=1; continue ;;
			"# gh:") : > "$answers"; continue ;;
			"# tool: "*) tool=${want#\# tool: }; continue ;;
			"# agent:"*) agent=${want#\# agent:}; agent=${agent# }; continue ;;
			"# transcript:"*) transcript=${want#\# transcript:}; transcript=${transcript# }; continue ;;
			"# scratchpad:"*) scratchpad=${want#\# scratchpad:}; scratchpad=${scratchpad# }; continue ;;
			"# cwd:"*) casecwd=${want#\# cwd:}; casecwd=${casecwd# }
				[[ -z $casecwd || -z $cwd || $casecwd == /* ]] || casecwd=$cwd/$casecwd; continue ;;
			"# env:") envs=(); continue ;;
			"# env: "*) setting=${want#\# env: }; envs+=("${setting//\\n/$'\n'}"); continue ;;
			""|"#"*) continue ;;
		esac
		[ -n "$list" ] || [ $((row++ / most)) -eq "$part" ] || continue
		case "$event:$tool" in
			UserPromptSubmit:*|Stop:*|SessionStart:*) field=text ;;
			*:Agent) field=subagent_type ;;
			*:Workflow) field=script
				[[ $value != "{"* ]] || field= ;;
			*:Bash) field=command ;;
			*) field= ;;
		esac
		[ -z "$file" ] || field=text
		# a row that is a turn or what a call printed, told by the event and how it opens
		form=
		[ -n "$file$args" ] || case "$event:$value" in
			Stop:"prompt: "*|Stop:"summary: "*) form=turn field=text ;;
			PostToolUse:"result: "*|PostToolUseFailure:"failed: "*) form=printed field=text ;;
			PostToolUse:"failed: "*|PostToolUseFailure:*) form=unreadable ;;
		esac
		if [ -n "$field" ]; then
			value=${value//\\n/$'\n'}
			value=${value//\\t/$'\t'}
			# the backslash last, so the one it spells opens no escape
			while [[ $value =~ \\x([0-46-9A-Fa-f][[:xdigit:]]|5[0-9ABD-Fabd-f]) ]]; do
				printf -v byte %b "\\x${BASH_REMATCH[1]}"
				value=${value//"${BASH_REMATCH[0]}"/"$byte"}
			done
			value=${value//\\x5[cC]/\\}
		fi
		if [ -n "$list" ]; then
			kind=$event name=$tool under=()
			[ -z "$args" ] || kind=args name=
			[ -z "$file" ] || kind=file name=$file
			# the last answer of a word is the one cases/stub/gh gives
			[ ! -s "$answers" ] || mapfile -t under < <(awk -F '\t' '!($1 in said) { words[++n] = $1 } { said[$1] = $2 }
				END { for (i = 1; i <= n; i++) print "gh" (words[i] == "" ? "" : " " words[i]) ": " said[words[i]] }' "$answers")
			under+=(${agent:+"agent: $agent"} ${transcript:+"transcript: $transcript"}
				${scratchpad:+"scratchpad: $scratchpad"} ${casecwd:+"cwd: $casecwd"} "${envs[@]/#/env: }")
			columns "${cases##*/}:$line" "$want" "$kind" "$name" "$value" "${under[@]}"
			continue
		fi
		sent=$value
		path=$transcript
		case $form in
			turn) path=$scratch/turn.$total
				sent=$(turn "$value" "$path" 2> /dev/null) || form=unreadable ;;
			printed) sent=${value#*: } ;;
		esac
		if [ "$form" = unreadable ]; then
			total=$((total + 1))
			wrong=$((wrong + 1))
			echo "$(basename "$cases"):$line: wants $want, got a row that cannot be read: $value"
			continue
		fi
		run=${cwd:-.}
		[ "$event" = PreToolUse ] && [ -z "$file$args" ] || run=${casecwd:-$run}
		# a case the limit kills runs once more, since a loaded host delays a guard that returns
		for _ in 1 2; do
			if [ -n "$file" ]; then
				mkdir -p "$(dirname "$scratch/$file")" && printf '%s' "$value" > "$scratch/$file"
				out=$(cd "$run" && env "${envs[@]}" timeout "$limit" bash "$guard" "$scratch/$file" 2> /dev/null < /dev/null)
			elif [ -n "$args" ]; then
				read -ra words <<< "$value"
				out=$(cd "$run" && env "${envs[@]}" timeout "$limit" bash "$guard" "${words[@]}" 2> /dev/null < /dev/null)
			else
				out=$(jq -nc --arg event "$event" --arg tool "$tool" --arg field "$field" --arg form "$form" --arg value "$sent" --arg description "$description" --arg agent "$agent" --arg transcript "$path" --arg scratchpad "$scratchpad" --arg cwd "${casecwd:-$cwd}" \
				'(if $event == "none" then {} else {session_id: "cases", hook_event_name: $event} end)
				+ if $event == "UserPromptSubmit" then {prompt: $value}
				elif $event == "Stop" then {stop_hook_active: false}
					+ if $form == "turn" and $value == "" then {} else {last_assistant_message: $value} end
				elif $event == "SessionStart" then {source: $value}
				elif $event == "PostToolBatch" then {tool_calls: []}
				elif $form == "printed" then
					{tool_name: "Bash", tool_input: ({command: ""} + if $description == "" then {} else {description: $description} end)}
					+ if $event == "PostToolUse" then {tool_response: {stdout: $value, stderr: "", interrupted: false, isImage: false}}
					else {error: $value, is_interrupt: false} end
				else ((if $field == "" then $value | fromjson else {($field): $value} end)
					+ if $description == "" then {} else {description: $description} end) as $input
				| {tool_name: $tool, tool_input: $input}
				+ if $event == "PostToolUse" then {tool_response: (if $input.file_path then {filePath: $input.file_path} else {} end)}
				else {} end end
				+ if $agent == "" then {} else {agent_id: $agent} end
				+ if $transcript == "" then {} else {transcript_path: $transcript} end
				+ if $scratchpad == "" then {} else {scratchpad_dir: $scratchpad} end + if $cwd == "" then {} else {cwd: $cwd} end' |
				(cd "$run" && { [ "$event" = PreToolUse ] || export CLAUDE_PROJECT_DIR=$PWD; } &&
					env "${envs[@]}" timeout "$limit" bash "$guard") 2> /dev/null)
			fi
			rc=$?
			[ $rc -eq 124 ] || break
		done
		case ${file:+file}${args:+file}$event:$rc in
			file*:0) got=named
				[ -n "$out" ] || got=silent ;;
			file*:1) got="status 1"
				[ -z "$out" ] || got=fails ;;
			*:124) got="no verdict in $limit s, twice" ;;
			file*) got="status $rc" ;;
			*:2) got=block ;;
			PreToolUse:0|none:0) got=pass
				printf '%s' "$out" | jq -e '.hookSpecificOutput.updatedInput' > /dev/null 2>&1 && got=rewrite ;;
			*:0) got=silent
				[ -z "$out" ] || { got=inject; printf '%s' "$out" | jq -e '.decision == "block"' > /dev/null 2>&1 && got=block; }
				[ -n "$out" ] && [ "$event:$form" = PostToolUse:printed ] && printf '%s' "$out" | jq -e --arg printed "$sent" \
					--arg left "$description" '.hookSpecificOutput | .additionalContext != null and (.updatedToolOutput.stdout |
					strings | . != $printed and ($left == "" or . == $left))' > /dev/null 2>&1 && got=redact ;;
			*) got="status $rc" ;;
		esac
		total=$((total + 1))
		[ "$got" = "$want" ] && continue
		echo "$(basename "$cases"):$line: wants $want, got $got: $value"
		wrong=$((wrong + 1))
	done < "$cases"
	[ -z "$cwd" ] || rm -rf "$cwd"
done
[ -z "$list" ] || exit 0
echo "cases: $((total - wrong)) of $total"
[ $wrong -eq 0 ]

