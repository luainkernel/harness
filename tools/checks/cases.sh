#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs the command guards over the cases each one was proved against, so a later change to a guard,
# or to commands.sh beneath them, is read against them again: tools/checks/cases/<guard>.cases holds
# one case a line, `block` or `pass`, a tab and the tool input the guard reads, a command, where `\n`
# is a newline, `\t` a tab and `\x5c` a backslash, as `\x5cn` spells the two characters `\n`, unless
# a `# tool: Agent` or `# tool: Workflow` line names the subagent
# type or the script instead, a Workflow case that opens with `{` the whole input, as JSON, or a `# tool:`
# line that names any other tool, Write or Read, the whole input, as JSON, until a `# tool: Bash` line, and a second
# tab the description the call carries beside it, which a guard reads for no verdict; a
# `# agent: <id>` line gives the cases after it the agent_id of a subagent's call, and `# agent:` takes
# it away; a `# env: <name>=<value>` line sets that variable for the guard in the cases after it, as a
# session's settings set LUNATIK_CONSUMERS, a relative path in it read from the fixture's directory and
# a `\n` in it a newline, as HARNESS_MOUNTS holds a repository a line; a
# `# transcript: <path>` line gives them the transcript_path of the session's calls, read from there too,
# and `# transcript:` takes it away; a `# cwd: <path>` line gives them that cwd, the directory a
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
# A `# file: <name>` line makes the cases after it the contents of a file of that name, under its
# directory where it has one, a `\n` a newline, which a check that takes paths, as on-prompt.sh and on-stop.sh run them, is handed in place
# of an input, until `# file:`: its verdict is `named` where it prints, `fails` where it prints and exits
# 1, as a check CI runs does, and `silent` where it does neither. A `\xHH` there is the byte HH, so the
# cases of a check spell what it finds without the cases file carrying it. An `# args` line makes the
# cases after it the arguments the script runs with, split at blanks, in place of an input, its verdict
# read as under `# file:`; a script under either reads no stdin, since the cases after its own are there,
# and runs in the directory a `# cwd:` gives, as a script that reads the checkout it runs in needs.
# Only a verdict the input decides, alone or with the repository it runs in, the directory the
# session's cd left or the processes beside it, is a case, and no case asks GitHub: the
# gh first on PATH, cases/stub/gh, prints <answer> at a call that names <word> among its arguments
# after a `# gh <word>: <answer>` line of the cases file, and fails at every other, unless an
# `# env: PATH=` line puts a gh the fixture writes before it; <guard>.fixture.sh, beside the cases of one that reads the repository, builds it in a
# scratch directory the cases run in, and beside one that reads the process table, starts there a
# process that ends with the directory.
# A cases file runs the guard of its name beside the directory that holds it, a project's own guard
# under the project's tools/checks, or the harness's where that directory holds none, a hook of its
# .claude/hooks, a script of its tools/ or a file of tools/checks that carries no .sh, as pre-commit.
# A case runs for ten seconds at most, or the seconds CASES_LIMIT names, as local-gate.sh names more for
# a machine its own runs load, and once more where it reached them, so a guard that never returns is a
# wrong verdict, no verdict in that time twice, one that exits neither 0 nor 2 is one too, its status, and
# the run goes on.
# Prints each wrong verdict and a count, and exits 1 when one is wrong; run over every cases file, it
# names too each script the harness's or the project's .claude/settings.json wires that none holds,
# which fails nothing.
#
# Usage: bash tools/checks/cases.sh [<cases file>...]   (default every file under tools/checks/cases, the
#        harness's, a layer's the project mounts it through and the project's)

dir=$(cd "$(dirname "$0")" && pwd)
. "$dir/project.sh"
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

limit=${CASES_LIMIT:-10}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
answers=$scratch/gh.answers
export GH_ANSWERS=$answers PATH=$dir/cases/stub:$PATH
wrong=0
total=0
for cases in "$@"; do
	guard="$(cd "$(dirname "$cases")/.." && pwd)/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/../../.claude/hooks/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/../$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/$(basename "$cases" .cases)"
	fixture=${cases%.cases}.fixture.sh
	cwd=
	if [ -f "$fixture" ]; then
		cwd=$(mktemp -d)
		bash "$fixture" "$cwd" > /dev/null 2>&1 || { rm -rf "$cwd"; echo "$(basename "$fixture"): fails"; exit 1; }
	fi
	event=PreToolUse
	file=
	args=
	tool=Bash
	agent=
	transcript=
	casecwd=
	envs=()
	: > "$answers"
	while IFS=$'\t' read -r want value description; do
		[[ $want =~ ^#\ gh\ ([^ ]+):\ (.*)$ ]] && { printf '%s\t%s\n' "${BASH_REMATCH[@]:1}" >> "$answers"; continue; }
		case "$want" in
			"# event: "none|"# event: "PreToolUse|"# event: "PostToolUse|"# event: "PostToolBatch|"# event: "UserPromptSubmit|"# event: "Stop|"# event: "SessionStart)
				event=${want#\# event: }; continue ;;
			"# file:"*) file=${want#\# file:}; file=${file# }; continue ;;
			"# args") args=1; continue ;;
			"# tool: "*) tool=${want#\# tool: }; continue ;;
			"# agent:"*) agent=${want#\# agent:}; agent=${agent# }; continue ;;
			"# transcript:"*) transcript=${want#\# transcript:}; transcript=${transcript# }; continue ;;
			"# cwd:"*) casecwd=${want#\# cwd:}; casecwd=${casecwd# }
				[[ -z $casecwd || -z $cwd || $casecwd == /* ]] || casecwd=$cwd/$casecwd; continue ;;
			"# env: "*) setting=${want#\# env: }; envs+=("${setting//\\n/$'\n'}"); continue ;;
			""|"#"*) continue ;;
		esac
		case "$event:$tool" in
			UserPromptSubmit:*|Stop:*|SessionStart:*) field=text ;;
			*:Agent) field=subagent_type ;;
			*:Workflow) field=script
				[[ $value != "{"* ]] || field= ;;
			*:Bash) field=command ;;
			*) field= ;;
		esac
		[ -z "$file" ] || field=text
		[ -z "$field" ] || { value=${value//\\n/$'\n'}; value=${value//\\t/$'\t'}; value=${value//\\x5c/\\}; }
		while [ -n "$file" ] && [[ $value =~ \\x([[:xdigit:]]{2}) ]]; do
			printf -v byte %b "\\x${BASH_REMATCH[1]}"
			value=${value//"${BASH_REMATCH[0]}"/"$byte"}
		done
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
				out=$(jq -nc --arg event "$event" --arg tool "$tool" --arg field "$field" --arg value "$value" --arg description "$description" --arg agent "$agent" --arg transcript "$transcript" --arg cwd "${casecwd:-$cwd}" \
				'(if $event == "none" then {} else {session_id: "cases", hook_event_name: $event} end)
				+ if $event == "UserPromptSubmit" then {prompt: $value}
				elif $event == "Stop" then {stop_hook_active: false, last_assistant_message: $value}
				elif $event == "SessionStart" then {source: $value}
				elif $event == "PostToolBatch" then {tool_calls: []}
				else ((if $field == "" then $value | fromjson else {($field): $value} end)
					+ if $description == "" then {} else {description: $description} end) as $input
				| {tool_name: $tool, tool_input: $input}
				+ if $event == "PostToolUse" then {tool_response: (if $input.file_path then {filePath: $input.file_path} else {} end)}
				else {} end end
				+ if $agent == "" then {} else {agent_id: $agent} end
				+ if $transcript == "" then {} else {transcript_path: $transcript} end + if $cwd == "" then {} else {cwd: $cwd} end' |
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
			PreToolUse:0|none:0) got=pass ;;
			*:0) got=silent
				[ -z "$out" ] || { got=inject; printf '%s' "$out" | jq -e '.decision == "block"' > /dev/null 2>&1 && got=block; } ;;
			*) got="status $rc" ;;
		esac
		total=$((total + 1))
		[ "$got" = "$want" ] && continue
		echo "$(basename "$guard"): wants $want, got $got: $value"
		wrong=$((wrong + 1))
	done < "$cases"
	[ -z "$cwd" ] || rm -rf "$cwd"
done
echo "cases: $((total - wrong)) of $total"
[ $wrong -eq 0 ]

