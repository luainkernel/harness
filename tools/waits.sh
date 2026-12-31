#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Lists the open issues that wait for an action of one person, of <login> alone where one is given. Such an
# issue carries the label `waits: person`, is assigned to that person, has the milestone the action is
# needed in and holds in its body a line `Action for <login>: <question or step>` (the pr-prep skill's
# issues.md). It reads the checkout's repository, each one the repos key of its .agents/harness.conf
# names, an owner alone standing for every repository of it, and a workspace's projects, and it writes
# nothing. It prints a line an issue, tabs between: owner/repo#N, the person, the milestone, the action.
# After those, a line that opens with `flag:` names each issue that lacks an assignee, a milestone or the
# action line, or whose action line names no assignee, and each whose wait is over: its person commented
# after the label was last set. A comment that opens with a `> [!NOTE]` block saying an LLM wrote it does not
# count as the person's. An issue that cannot be given to a person is flagged whatever <login> is. Exits 1
# where it flags an issue or GitHub does not answer.
#
# Usage: GH_TOKEN=... bash tools/waits.sh [<login>]

[ $# -le 1 ] || { echo "usage: $0 [<login>]" >&2; exit 2; }
. "$(dirname "$(readlink -f "$0")")/checks/project.sh"
label='waits: person'
status=0
unread() { echo "waits: $1 cannot be read" >&2; status=1; }

repo=$(project_repo)
[ -n "$repo" ] || { echo "waits: no origin names the repository of this checkout" >&2; exit 1; }
found=
# one search an entry: GitHub drops a repository it cannot search from a search that names another
for entry in $({ echo "$repo"; project_conf repos | tr ' ' '\n'; project_family; } | awk 'NF && !seen[tolower($0)]++'); do
	case $entry in */*) scope=repo ;; *) scope=user ;; esac
	page=$(gh api --paginate -X GET search/issues -f per_page=100 \
		-f q="is:issue is:open archived:false label:\"$label\" $scope:$entry" \
		-q 'if .incomplete_results then error("incomplete results") else .items[] end') ||
		{ unread "the waits of $entry"; continue; }
	found+=$page$'\n'
done
# a line an issue, once where an owner and a name both give it: its repository, its number and its JSON
issues=$(jq -rs 'unique_by(.url) | sort_by(.repository_url, .number)[] |
	"\(.repository_url | sub(".*/repos/"; "")) \(.number) \(tojson)"' <<< "$found") || exit 1

flags=
while read -r repo number issue; do
	[ -n "$issue" ] || continue
	events=$(gh api --paginate "repos/$repo/issues/$number/timeline?per_page=100") ||
		{ unread "the timeline of $repo#$number"; continue; }
	line=$(printf '%s\n' "$issue" "$events" | jq -rs --arg ref "$repo#$number" --arg label "$label" --arg login "${1-}" '
		(.[1:] | add) as $events | .[0]
		| ([(.body // "") | capture("(^|\n)Action for (?<login>[^ @:\r\n]+): *(?<action>[^\n]*[^ \t\r\n])")][0] // {}) as $line
		| [.assignees[].login | ascii_downcase] as $assigned
		| ($line.login // "" | ascii_downcase) as $named
		| (if $assigned | index($named) then $named else null end) as $person
		| select($login == "" or $person == null or $person == ($login | ascii_downcase))
		| ([$events[] | select(.event == "labeled" and (.label.name | ascii_downcase) == $label) | .created_at] | max) as $set
		| if $person != null and any($events[]; .event == "commented" and .created_at > $set
				and (.user.login // "" | ascii_downcase) == $person
				and (.body | test("^> \\[!NOTE\\]\r?\n> This [a-z]+ was written by an LLM") | not))
			then "flag: \($ref): the wait is over, \($line.login) commented: remove the label and the line"
			else ([
				if $assigned == [] then "no assignee"
				elif $named != "" and $person == null then "\($line.login) of the action line is no assignee"
				else empty end,
				if .milestone == null then "no milestone" else empty end,
				if $named == "" then "no action line" else empty end]) as $lacks
			| if $lacks == [] then [$ref, $line.login, .milestone.title, $line.action]
				else "flag: \($ref): \($lacks | join(", "))" end
			end
		# a milestone or an action may hold control characters: a space replaces each run of them, so that
		# none breaks the line or reaches the terminal
		| [if type == "array" then .[] else . end | gsub("[[:cntrl:]]+"; " ")] | join("\t")') ||
		{ unread "$repo#$number"; continue; }
	case $line in
	flag:*) flags+=$line$'\n' status=1 ;;
	?*) printf '%s\n' "$line" ;;
	esac
done <<< "$issues"
printf '%s' "$flags"
exit $status

