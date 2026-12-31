#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Workflow) hook: a script whose agent() calls name no effort runs every agent at the session's
# default, the mistake agent-guard.sh exists for, and a review nested in a call without args.github is one
# tools/write.sh agent-review does not count. Blocks (exit 2) a workflow script, inline or by scriptPath,
# that calls agent() and never says effort; a script that names it once, in a wrapper or in a shorthand
# property, passes. Blocks too one that names review-pr/review.js while the call's args carry no github,
# review.js itself by scriptPath aside, which refuses the lack on its own. The script is read as text and not
# run, so one that nests review.js with reviewer: false, and so runs no review, needs args.github too; of a launch
# by name, which hands the hook no script, only the args are read. Blocks too a launch of implement.js by
# scriptPath on an issue assigned to nobody, whatever the args say, and on one assigned to others and not to the
# account gh is logged in as, unless args.assigned carries the maintainer's words that order the launch; where
# GitHub does not answer who holds the issue, the launch is not blocked for it, and additionalContext says so.
# Blocks too a launch that names fable under a model key, anywhere in its args or as a quoted string in its script,
# unless args.confirmed carries the maintainer's words that ask for it; a model the script computes is not read.
# Blocks too a launch whose args.prototype.file is no absolute path of a file that exists.
# Blocks too a launch of implement.js or review.js by scriptPath whose groomer, implementer, fix or reviewer runs on
# another model or effort than the agents key of the project it works on names (project.sh), unless args.confirmed
# carries the maintainer's words that ask for it.
# Reads the tool call on stdin.

# args a launch passes as a string of JSON are read as the object it holds
input=$(cat)
input=$(jq -c 'if .tool_input.args? | type == "string" then .tool_input.args |= (fromjson? // .) else . end' \
	<<< "$input" 2> /dev/null || printf '%s' "$input")

script=$input
code=$(printf '%s' "$input" | jq -r '.tool_input.script // ""' 2> /dev/null)
path=$(printf '%s' "$input" | jq -r '.tool_input.scriptPath // ""' 2> /dev/null)
[ -n "$path" ] && [ -r "$path" ] && script=$(cat "$path") && code=$script

# tools/write.sh agent-review finds a run by the args.github of its launch, not by what its script spells
if ! [[ $path =~ (^|/)review-pr/review\.js$ ]] && printf '%s' "$code" | grep -qF review-pr/review.js &&
	! printf '%s' "$input" | jq -e '(.tool_input.args.github? // "") != ""' > /dev/null 2>&1; then
	echo "workflow-effort-guard: this script names review-pr/review.js and the call's args carry no github, so the merge counts no review it nests. Add to args github (owner/name), repo (the checkout) and, where the project's .agents/harness.conf has the key, replaces: tools/write.sh agent-review reads the three from the run's record." >&2
	exit 2
fi

if { printf '%s' "$input" | jq -r '.tool_input.args? | .. | objects | .model? | strings' 2> /dev/null
	printf '%s' "$code" | grep -oE "model['\"]?[[:space:]]*:[[:space:]]*['\"\`][^'\"\`]*"; } | grep -qi fable &&
	! printf '%s' "$input" | jq -e '.tool_input.args.confirmed? // "" | test("[^[:space:]]")' > /dev/null 2>&1; then
	echo "workflow-effort-guard: this launch runs an agent on fable, which only the maintainer asks for: name opus, or sonnet for tests and the harness (.agents/skills/implement-issue/SKILL.md, *Launching agents*), or launch it with his words in args.confirmed." >&2
	exit 2
fi

# the model and effort each agent would run at, from the launch or else the scripts' defaults, are compared with
# those the project's agents key names, and a launch that differs is blocked
if [[ $path =~ (^|/)(implement-issue/implement|review-pr/review)\.js$ ]]; then
	. "$(dirname "$(readlink -f "$0")")/project.sh"
	repo=$(printf '%s' "$input" | jq -r '.tool_input.args | (.repo // ".") + "/" + (.project // "")' 2> /dev/null)
	read -r model effort <<< "$(project_conf agents "$repo")"
	beyond=$([ -z "$model" ] || printf '%s' "$input" | jq -r --arg model "$model" --arg effort "$effort" '.tool_input.args
		| select(.confirmed // "" | test("[^[:space:]]") | not)
		| {model: (.model // "opus"), effort: (.effort // "high")} as $own
		| [$own, ((.agents // {}) | .groom, .implement, .fix, .review | values | $own + .)
			| select((.model | contains($model) | not) or .effort != $effort) | "\(.model) at \(.effort)"]
		| unique | join(" and ")')
	if [ -n "$beyond" ]; then
		echo "workflow-effort-guard: the maintainer holds this project's agents to $model at $effort, and this launch runs one on $beyond: launch it with model: '$model' and effort: '$effort', or with his words in args.confirmed." >&2
		exit 2
	fi
fi

# implement.js reads no file, so whether the prototype a launch names exists is read here
prototype=$(printf '%s' "$input" | jq -r '.tool_input.args.prototype.file? // empty' 2> /dev/null)
if [ -n "$prototype" ] && ! { [[ $prototype == /* ]] && [ -e "$prototype" ]; }; then
	echo "workflow-effort-guard: args.prototype.file, $prototype, names no file: give the absolute path of the prototype where it stands on this machine, or take the row of a change with none (.agents/skills/implement-issue/SKILL.md)." >&2
	exit 2
fi

# who holds the issue <issue> of <github> is read before a run works on it: another person's is the maintainer's to
# give, and one nobody holds would be taken twice
assignees() {
	local issue github holders account
	issue=$(printf '%s' "$input" | jq -r '.tool_input.args.issue? // empty' 2> /dev/null)
	github=$(printf '%s' "$input" | jq -r '.tool_input.args.github? // empty' 2> /dev/null)
	[ -n "$issue" ] && [ -n "$github" ] || return 0
	if ! holders=$(timeout 10 gh api "repos/$github/issues/$issue" --jq '.assignees[].login' 2> /dev/null) ||
		! account=$(timeout 10 gh api user --jq .login 2> /dev/null); then
		jq -nc --arg text "workflow-effort-guard: GitHub did not answer who $github#$issue is assigned to, so nothing compared it." \
			'{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext: $text}}'
		return
	fi
	if [ -z "$holders" ]; then
		echo "workflow-effort-guard: $github#$issue is assigned to nobody, so whoever reads the tracker cannot see it is taken. Assign it, to $account where the project names no one else, then launch: gh api -X POST repos/$github/issues/$issue/assignees -f 'assignees[]=$account'" >&2
		exit 2
	fi
	grep -qxiF -e "$account" <<< "$holders" && return
	printf '%s' "$input" | jq -e '.tool_input.args.assigned? // "" | test("[^[:space:]]")' > /dev/null 2>&1 && return
	echo "workflow-effort-guard: $github#$issue is assigned to $(paste -sd ' ' <<< "$holders"), not to $account: bring it to the maintainer as a decision, and launch it once he orders it, his words in args.assigned." >&2
	exit 2
}
[[ $path =~ (^|/)implement-issue/implement\.js$ ]] && assignees

printf '%s' "$script" | grep -qE '(^|[^[:alnum:]_.])agent\(' || exit 0
printf '%s' "$script" | grep -qE '(^|[^[:alnum:]_])effort([^[:alnum:]_]|$)' && exit 0

echo "workflow-effort-guard: every agent() names its effort, agent(PROMPT, {model: '<model>', effort: '<effort>'}); one without it runs at the session's default." >&2
exit 2

