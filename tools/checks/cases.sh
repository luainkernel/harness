#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs the command guards over the cases each one was proved against, so a later change to a guard,
# or to commands.sh beneath them, is read against them again: tools/checks/cases/<guard>.cases holds
# one case a line, `block` or `pass`, a tab and the tool input the guard reads, a command, where `\n`
# is a newline and `\t` a tab, unless a `# tool: Agent` or `# tool: Workflow` line names the subagent
# type or the script instead, or a `# tool:` line that names any other tool, Write or Read, the whole
# input, as JSON, until a `# tool: Bash` line, and a second
# tab the description the call carries beside it, which a guard reads for no verdict; a
# `# agent: <id>` line gives the cases after it the agent_id of a subagent's call, and `# agent:` takes
# it away; a `# env: <name>=<value>` line sets that variable for the guard in the cases after it, as a
# session's settings set LUNATIK_CONSUMERS, a relative path in it read from the fixture's directory; a
# `# transcript: <path>` line gives them the transcript_path of the session's calls, read from there too,
# and `# transcript:` takes it away; a `# cwd: <path>` line gives them that cwd, the directory a
# session's cd left, in place of the fixture's directory, a relative path read from there, and
# `# cwd:` takes it away.
# Only the guards whose verdict the command decides, alone or with the repository it runs in, the
# directory the session's cd left or the processes beside it, have cases, and no case asks GitHub: the
# gh first on PATH, cases/stub/gh, prints <answer> at a call that names <word> among its arguments
# after a `# gh <word>: <answer>` line of the cases file, and fails at every other, unless an
# `# env: PATH=` line puts a gh the fixture writes before it; <guard>.fixture.sh, beside the cases of one that reads the repository, builds it in a
# scratch directory the cases run in, and beside one that reads the process table, starts there a
# process that ends with the directory.
# A cases file runs the guard of its name beside the directory that holds it, a project's own guard
# under the project's tools/checks, or the harness's where that directory holds none.
# A case runs for ten seconds at most, so a guard that never returns, or one that exits neither 0 nor 2,
# is a wrong verdict, its status, and the run goes on.
# Prints each wrong verdict and a count, and exits 1 when one is wrong.
#
# Usage: bash tools/checks/cases.sh [<cases file>...]   (default every file under tools/checks/cases, the
#        harness's, a layer's the project mounts it through and the project's)

dir=$(cd "$(dirname "$0")" && pwd)
. "$dir/project.sh"
if [ $# -eq 0 ]; then
	set -- "$dir"/cases/*.cases
	# the mount, where it is a layer over the harness, carries cases of the harness too
	for checks in "$(project_root)/$(project_mount)/tools/checks" "$(project_root)/tools/checks"; do
		[ "$checks" -ef "$dir" ] || for cases in "$checks"/cases/*.cases; do
			[ -f "$cases" ] && set -- "$@" "$cases"
		done
	done
fi
# shellcheck disable=SC2046 # git rebase -x and a hook export GIT_DIR, where a fixture would write
unset $(git rev-parse --local-env-vars)

limit=10
answers=$(mktemp)
trap 'rm -f "$answers"' EXIT
export GH_ANSWERS=$answers PATH=$dir/cases/stub:$PATH
wrong=0
total=0
for cases in "$@"; do
	guard="$(cd "$(dirname "$cases")/.." && pwd)/$(basename "$cases" .cases).sh"
	[ -f "$guard" ] || guard="$dir/$(basename "$cases" .cases).sh"
	fixture=${cases%.cases}.fixture.sh
	cwd=
	if [ -f "$fixture" ]; then
		cwd=$(mktemp -d)
		bash "$fixture" "$cwd" > /dev/null 2>&1 || { rm -rf "$cwd"; echo "$(basename "$fixture"): fails"; exit 1; }
	fi
	tool=Bash
	agent=
	transcript=
	casecwd=
	envs=()
	: > "$answers"
	while IFS=$'\t' read -r want value description; do
		[[ $want =~ ^#\ gh\ ([^ ]+):\ (.*)$ ]] && { printf '%s\t%s\n' "${BASH_REMATCH[@]:1}" >> "$answers"; continue; }
		case "$want" in
			"# tool: "*) tool=${want#\# tool: }; continue ;;
			"# agent:"*) agent=${want#\# agent:}; agent=${agent# }; continue ;;
			"# transcript:"*) transcript=${want#\# transcript:}; transcript=${transcript# }; continue ;;
			"# cwd:"*) casecwd=${want#\# cwd:}; casecwd=${casecwd# }
				[[ -z $casecwd || -z $cwd || $casecwd == /* ]] || casecwd=$cwd/$casecwd; continue ;;
			"# env: "*) envs+=("${want#\# env: }"); continue ;;
			""|"#"*) continue ;;
		esac
		case "$tool" in
			Agent) field=subagent_type ;;
			Workflow) field=script ;;
			Bash) field=command ;;
			*) field= ;;
		esac
		[ -z "$field" ] || { value=${value//\\n/$'\n'}; value=${value//\\t/$'\t'}; }
		jq -nc --arg tool "$tool" --arg field "$field" --arg value "$value" --arg description "$description" --arg agent "$agent" --arg transcript "$transcript" --arg cwd "${casecwd:-$cwd}" \
			'{tool_name: $tool, tool_input: ((if $field == "" then $value | fromjson else {($field): $value} end)
			+ if $description == "" then {} else {description: $description} end)}
			+ if $agent == "" then {} else {agent_id: $agent} end
			+ if $transcript == "" then {} else {transcript_path: $transcript} end + if $cwd == "" then {} else {cwd: $cwd} end' |
			(cd "${cwd:-.}" && env "${envs[@]}" timeout "$limit" bash "$guard") > /dev/null 2>&1
		rc=$?
		case $rc in
			0) got=pass ;;
			2) got=block ;;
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

