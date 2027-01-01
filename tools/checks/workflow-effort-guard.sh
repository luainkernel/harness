#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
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
# A launch of implement.js, review.js, security-review.js or post.js by scriptPath, or of a run's kept copy of one, names
# the kind of its change in args.kind, a row of the table of the implement-issue card, which is read here since a
# workflow's script reads no file: the row, with the model and the effort of the agents key of the project it works on
# in each cell where it names them (project.sh), is written into args.row through updatedInput, and each agent takes its
# model from it but where the args name another.
# Blocks a kind the table lacks, and a launch of implement.js, review.js or security-review.js that names none, but
# for a review of an issue's body alone, whose reader takes no model of a row. A launch that runs an agent on opus is
# shown to the maintainer in systemMessage, with its args.reason; and one whose script nests implement.js, review.js or
# security-review.js and names opus is blocked, since its models are not read into that message.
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

# whether a model key anywhere in the args, or a quoted string under one in the script, holds <name>
names() {
	{ printf '%s' "$input" | jq -r '.tool_input.args? | .. | objects | .model? | strings' 2> /dev/null
		printf '%s' "$code" | grep -oE "model['\"]?[[:space:]]*:[[:space:]]*['\"\`][^'\"\`]*"; } | grep -qi "$1"
}
refuse() {
	echo "workflow-effort-guard: $1" >&2
	exit 2
}

if names fable && ! printf '%s' "$input" | jq -e '.tool_input.args.confirmed? // "" | test("[^[:space:]]")' > /dev/null 2>&1; then
	refuse "this launch runs an agent on fable, which only the maintainer asks for: name opus, or sonnet (.agents/skills/implement-issue/SKILL.md, *Launching agents*), or launch it with his words in args.confirmed."
fi

# the workflow a scriptPath launches: the harness's own script, or the copy Claude Code keeps of a run's, which a
# resume launches
workflow=
case $path in
	*implement-issue/implement.js | *implement-issue-wf_*.js) workflow=implement ;;
	*review-pr/review.js | *review-pr-wf_*.js) workflow=review ;;
	*review-pr/security-review.js | *security-review-wf_*.js) workflow=security ;;
	*pr-prep/post.js | post-wf_*.js | */post-wf_*.js) workflow=post ;;
esac
if [ -z "$workflow" ] && printf '%s' "$code" | grep -qE '(implement-issue/implement|review-pr/(security-)?review)\.js' && names opus; then
	refuse "this script nests a workflow on opus, which the maintainer is not shown before it starts: launch implement.js, review.js or security-review.js by its scriptPath, with args.kind and args.reason."
fi

filled=null shown=
if [ -n "$workflow" ]; then
	dir=$(dirname "$(readlink -f "$0")")
	. "$dir/project.sh"
	# a line a kind: its name and the cells of the groomer, the implementer and the reviewer
	rows=$(awk -F '|' '$2 ~ /^ `[a-z]+` $/ { gsub(/[ `]/, "", $2); print $2 "|" $4 "|" $5 "|" $6 }' \
		"$dir/../../.agents/skills/implement-issue/SKILL.md")
	repo=$(printf '%s' "$input" | jq -r '.tool_input.args | (.repo // ".") + "/" + (.project // "")' 2> /dev/null)
	read -r model effort <<< "$(project_conf agents "$repo")"
	kind=$(printf '%s' "$input" | jq -r '.tool_input.args.kind? // ""' 2> /dev/null)
	row=$(jq -Rc --arg kind "$kind" --arg model "$model" --arg effort "$effort" '
		def cell: (capture("^ (?<model>[a-z]+), (?<effort>[a-z]+)") // {}) + ({$model, $effort} | map_values(select(. != "")));
		split("|") | select(.[0] == $kind)
		| {groom: (.[1] | cell), implement: (.[2] | cell), review: (.[3] | cell)} | map_values(select(has("model")))' <<< "$rows")
	needs=
	case $workflow in
		implement | security) needs=1 ;;
		review) ! printf '%s' "$input" | jq -e '.tool_input.args | .reviewer != false or (.issues // "") == ""' \
			> /dev/null 2>&1 || needs=1 ;;
	esac
	if [ -z "$row" ] && [ -n "$needs$kind" ]; then
		refuse "args.kind names no kind of change ('$kind'): name one of $(cut -d '|' -f 1 <<< "$rows" | paste -sd ' '), a row of the table of .agents/skills/implement-issue/SKILL.md, from which each agent takes its model and effort."
	fi
	if [ -n "$row" ]; then
		filled=$(printf '%s' "$input" | jq -c --argjson row "$row" '.tool_input
			| .args as $args | .args.row = $row | select(.args != $args)' 2> /dev/null)
		shown=$(printf '%s' "$input" | jq -r --argjson row "$row" --arg workflow "$workflow" '.tool_input.args as $a
			| [if $workflow == "implement" then (if $a.agents.groom then "groom" else empty end), "implement",
				(if $a.agents.fix then "fix" else empty end) else empty end, if $workflow == "implement" and $a.inline == true then empty else "review" end]
			| map(. as $role | [$a.agents[$role].model // $a.model // $row[$role].model // "",
				$a.agents[$role].effort // $a.effort // $row[$role].effort // ""]
				| select(.[0] | test("opus")) | "\($role) on \(.[0]) at \(.[1])")
			| select(length > 0)
			| "workflow-effort-guard: this launch runs \(join(", ")). Reason: " + ([$a.reason, $a.confirmed]
				| map(strings | select(test("[^[:space:]]"))) | first // "none given, so its script refuses it")' 2> /dev/null)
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
		unread="workflow-effort-guard: GitHub did not answer who $github#$issue is assigned to, so nothing compared it."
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
unread=
[[ $path =~ (^|/)implement-issue/implement\.js$ ]] && assignees

jq -nc --arg text "$unread" --arg shown "$shown" --argjson filled "${filled:-null}" '
	({additionalContext: ($text | select(. != ""))} // {}) + (if $filled then {updatedInput: $filled} else {} end)
	| (if . == {} then {} else {hookSpecificOutput: ({hookEventName: "PreToolUse"} + .)} end)
		+ (if $shown == "" then {} else {systemMessage: $shown} end)
	| select(. != {})'

printf '%s' "$script" | grep -qE '(^|[^[:alnum:]_.])agent\(' || exit 0
printf '%s' "$script" | grep -qE '(^|[^[:alnum:]_])effort([^[:alnum:]_]|$)' && exit 0

echo "workflow-effort-guard: every agent() names its effort, agent(PROMPT, {model: '<model>', effort: '<effort>'}); one without it runs at the session's default." >&2
exit 2

