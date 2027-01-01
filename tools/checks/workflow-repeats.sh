#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PostToolUse (Workflow) hook: counts each inline workflow a session launches, by repository and function, and says
# at a limit that a saved script or workflow of the work is due. It is for the work a session writes again at each
# turn, and backs the implement-issue skill, "Launching agents". An inline launch carries a script and no
# scriptPath, name or resumeFromRunId. Its repository is the owner/name of the origin of the call's cwd, or the top
# of that checkout where it has no origin, and its function is what the meta of the script says (classify). At a
# limit of the repeats key (project.sh) it gives additionalContext, with each tracked .js of that checkout and of
# the project, mounts included, whose meta says the same function. It refuses nothing, since it runs after the
# launch, which also leaves uncounted one that a guard or the person refused. A launch outside a checkout, or whose
# meta gives no function, is not counted, and a state it cannot read or write gives no notice and no error. The
# state is ${XDG_STATE_HOME:-$HOME/.local/state}/harness/workflow-repeats, one file for every repository of the
# machine, a line "<repository><tab><function>" a launch. Reads the tool call on stdin, no transcript and nothing of
# GitHub.

command -v jq > /dev/null || exit 0
. "$(dirname "$(readlink -f "$0")")/commands.sh"

input=$(cat)
script=$(jq -r '.tool_input | select(.scriptPath == null and .name == null and .resumeFromRunId == null)
	| .script // empty' <<< "$input" 2> /dev/null)
[ -n "$script" ] || exit 0
top=$(git -C "$(input_cwd "$input")" rev-parse --show-toplevel 2> /dev/null) || exit 0

# classify [<script>]: the function of a workflow, nothing where its meta gives no row and no name. A launch that fixes what a
# review found names the review too, so a description that opens with a verb of a change takes no row of the table
classify() {
	jq -Rsr '
		def field($key): [match("\\b\($key)[\"\u0027]?\\s*:\\s*([\"\u0027`])((\\\\.|(?!\\1).)*)\\1"; "m")]
			| .[0].captures[1].string // "" | ascii_downcase | gsub("[[:cntrl:]]"; " ");
		[match("export\\s+const\\s+meta\\s*=\\s*\\{(.*)"; "m")] | .[0].captures[0].string // ""
		| field("name") as $name | field("description") as $what | "\($name) \($what)" as $text
		| [{function: "security review", has: ["secur|secrev", "review|read|check|verdict|look|confirm"]},
			{function: "read of a body", has: ["\\b(body|bodies)\\b|description of (the )?pull request"]},
			{function: "read of external pages", lacks: "review",
				has: ["\\b(re-?)?read|quote|research|check the urls",
					"\\b(pages?|docs|documentation|sources?|sites?|urls?|articles?|studies|web|changelog)\\b"]},
			{function: "review of a change", has: ["review|re-?check|second pass|confirm"]}] as $table
		| first((select($what | test("^(fix(es)?|appl(y|ies)|writes?|folds?|implements?|designs?|revises?|corrects?)\\b") | not)
				| $table[]
				| select(all(.has[]; . as $pattern | $text | test($pattern)))
				| select(.lacks as $lacks | $lacks == null or ($name | test($lacks) | not))
				| .function),
			($name | gsub("[0-9]+"; "") | sub("([-_ ]*(second|third|delta))*[-_ ]*$"; "")))' "$@" 2> /dev/null
}

function=$(classify <<< "$script")
[ -n "$function" ] || exit 0
repo=$(project_repo "$top")
repo=${repo:-$top}
state=${XDG_STATE_HOME:-$HOME/.local/state}/harness/workflow-repeats
{ mkdir -p "${state%/*}" && printf '%s\t%s\n' "$repo" "$function" >> "$state"; } 2> /dev/null || exit 0
# read after the append, so the count holds this launch and those that other sessions append at once
# command awk: the awk of commands.sh refuses the call where it fails, and this hook refuses nothing
counted=$(R=$repo F=$function command awk -F '\t' '$2 == ENVIRON["F"] { if ($1 == ENVIRON["R"]) here++
		if (!seen[$1]++) { count++; repos = repos (count > 1 ? ", " : "") $1 } }
	END { print here + 0, count + 0, repos }' "$state" 2> /dev/null) || exit 0
read -r here count repos <<< "$counted"

declare -A limit=([look]=2 [issue]=3 [repos]=2 [security]=2)
read -ra words <<< "$(project_conf repeats "$top")"
for word in "${words[@]}"; do
	[[ $word =~ ^(look|issue|repos|security)=([1-9][0-9]*)$ ]] && limit[${BASH_REMATCH[1]}]=${BASH_REMATCH[2]}
done
most=${limit[issue]}
[ "$function" != "security review" ] || most=${limit[security]}
if [ "$here" -ge "$most" ] || [ "$count" -ge "${limit[repos]}" ]; then
	due="It is at the limit for an issue: open one for a saved script or workflow of this work, or comment on the one that covers it."
elif [ "$here" -ge "${limit[look]}" ]; then
	due="Before writing it again, look for a saved script, make target or CI job that does the work."
else
	exit 0
fi

saved=$(for tree in "$top" "$(project_root)"; do
	git -C "$tree" grep --recurse-submodules -lzF 'export const meta' -- '*.js' 2> /dev/null |
		while IFS= read -r -d '' file; do
			# the notice reaches the model, and the checkout may hold the branch of another person
			[[ $file != *[^[:alnum:]._/-]* ]] || continue
			[ "$(classify "$tree/$file")" != "$function" ] || printf '%s\n' "$tree/$file"
		done
done | sort -u)
saved=${saved//$'\n'/, }

jq -nc --arg text "workflow-repeats: launch $here in $repo of an inline workflow of the function \"$function\", counted on this machine in: $repos. $due${saved:+ A saved workflow does this function: $saved.} The rule: .agents/skills/implement-issue/SKILL.md, *Launching agents*." \
	'{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $text}}'

