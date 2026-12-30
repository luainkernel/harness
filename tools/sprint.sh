#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints the issues of a sprint, one line each: <owner>/<repo>#<N>, state, severity, complexity and model, tabs
# between, the last three from the severity:, complexity: and model: labels, a dash where the issue has none.
# The sprint is an iteration of the board that the key board of .agents/harness.conf names (checks/project.sh),
# named by its title or by @current, @previous or @next, the current one by default. With no board the sprint is
# a milestone of the repository of the checkout, named by its title.
# --close records the end of a sprint, named by its title, as a status update of the board: the issues planned,
# closed and to move, which are the open ones. Run it before those move to the next iteration, since the sprint
# being closed then no longer holds them.
# The update of a public board counts an issue of a private repository and does not name it.
# It exits 1 and names the cause when GitHub does not give the sprint or refuses the update, or when --close finds
# no issue in the sprint, 2 for a wrong call, and 3 for --close with no board.
#
# Usage: GH_TOKEN=... bash tools/sprint.sh [<sprint>]
#        GH_TOKEN=... bash tools/sprint.sh --close <sprint>

set -o pipefail
dir=$(dirname "$(readlink -f "$0")")
. "$dir/checks/project.sh"

close=
[ "${1-}" != --close ] || { close=1; shift; }
[[ $# -le 1 && ${1-} != -* && ( -z $close || -n ${1-} ) ]] ||
	{ echo "usage: sprint.sh [<sprint>], or sprint.sh --close <sprint>" >&2; exit 2; }
sprint=${1-}

# prints the line of each issue object on its input
rows() {
	jq -r 'def of(k): [.labels[] | select(startswith(k + ": ")) | ltrimstr(k + ": ")] | join(",") |
			if . == "" then "-" else . end;
		["\(.repo)#\(.number)", (.state | ascii_downcase), of("severity"), of("complexity"), of("model")] | @tsv'
}

board=$(project_conf board)
if [ -z "$board" ]; then
	repo=$(project_repo)
	[ -z "$close" ] ||
		{ echo "no board is configured to record on: the milestone $sprint of $repo keeps its issues" >&2; exit 3; }
	[ -n "$sprint" ] ||
		{ echo "no board is configured, so name a milestone of $repo: sprint.sh <milestone>" >&2; exit 2; }
	milestones=$(gh api --paginate "repos/$repo/milestones?state=all&per_page=100") || exit 1
	number=$(jq --arg title "$sprint" '.[] | select(.title == $title).number' <<< "$milestones")
	[ -n "$number" ] || { echo "$repo has no milestone $sprint" >&2; exit 1; }
	issues=$(gh api --paginate "repos/$repo/issues?milestone=$number&state=all&per_page=100") || exit 1
	jq --arg repo "$repo" '.[] | select(has("pull_request") | not) |
		{$repo, number, state, labels: [.labels[].name]}' <<< "$issues" | rows
	exit
fi

# board.sh names why a board gives nothing
unread() {
	bash "$dir/board.sh" >&2 && echo "board $board: GitHub gave no answer about its sprints" >&2
	exit 1
}
# gh takes a -F value that opens with @ as a file to read, so the form of the value is checked before gh runs
[[ $board =~ ^[A-Za-z0-9_-]+/[1-9][0-9]*$ ]] || unread
owner=${board%/*} number=${board#*/}

answer=$(gh api graphql -f owner="$owner" -F number="$number" -f query='query($owner: String!, $number: Int!) {
	repositoryOwner(login: $owner) { ... on ProjectV2Owner { projectV2(number: $number) { id public
		fields(first: 50) { nodes { ... on ProjectV2IterationField { name
			configuration { iterations { title } completedIterations { title } } } } } } } } }' \
	--jq '.data.repositoryOwner.projectV2 // empty') && [ -n "$answer" ] || unread

fields=$(jq '[.fields.nodes[] | select(.name)]' <<< "$answer")
count=$(jq length <<< "$fields")
[ "$count" = 1 ] ||
	{ echo "board $board: it has $count iteration fields, and a sprint is an iteration of one" >&2; exit 1; }
titles=$(jq '.[0].configuration | [.iterations[], .completedIterations[] | .title]' <<< "$fields")

[ -n "$sprint" ] || sprint=@current
# --close takes a title alone: @current names the next sprint once the dates of this one pass
case $close:$sprint in
	:@current | :@previous | :@next) value=$sprint ;;
	*)
		jq -e --arg title "$sprint" 'index([$title])' <<< "$titles" > /dev/null ||
			{ echo "board $board: no sprint $sprint; its sprints: $(jq -r 'join(", ")' <<< "$titles")" >&2; exit 1; }
		value="\"$sprint\""
		;;
esac
# GitHub's filter names a field in lower case with hyphens for spaces, and a name no field has matches no item
filter="$(jq -r '.[0].name | ascii_downcase | gsub(" "; "-")' <<< "$fields"):$value"

items=$(gh api graphql --paginate -f owner="$owner" -F number="$number" -f filter="$filter" -f query='
query($owner: String!, $number: Int!, $filter: String!, $endCursor: String) {
	repositoryOwner(login: $owner) { ... on ProjectV2Owner { projectV2(number: $number) {
		items(first: 100, after: $endCursor, query: $filter, archivedStates: [ARCHIVED, NOT_ARCHIVED]) {
			pageInfo { hasNextPage endCursor }
			nodes { type content { ... on Issue { number state repository { nameWithOwner isPrivate }
				labels(first: 100) { nodes { name } } } } } } } } } }' \
	--jq '.data.repositoryOwner.projectV2.items.nodes[]') || unread
issues=$(jq 'select(.type == "ISSUE") | .content | {repo: .repository.nameWithOwner,
	private: .repository.isPrivate, number, state, labels: [.labels.nodes[].name]}' <<< "$items")
# an item the credential cannot read comes with no content
hidden=$(jq -s 'map(select(.type == "REDACTED")) | length' <<< "$items")

if [ -z "$close" ]; then
	[ -n "$issues" ] || echo "board $board: no issue matches $filter" >&2
	rows <<< "$issues"
	[ "$hidden" = 0 ] || echo "board $board: not listed, since the credential cannot read them: $hidden" >&2
	exit
fi

[ -n "$issues" ] || { echo "board $board: no issue matches $filter, and nothing is recorded" >&2; exit 1; }
body=$(jq -rs --arg title "$sprint" --argjson public "$(jq .public <<< "$answer")" --argjson hidden "$hidden" '
	def row(word): "- \(word) (\(length))" +
		if . == [] then "" else ": " + (map("\(.repo)#\(.number)") | join(", ")) end;
	map(select($public and .private | not)) as $named | (length - ($named | length) + $hidden) as $unnamed |
	$title, "",
	($named | row("planned")),
	($named | map(select(.state == "CLOSED")) | row("closed")),
	($named | map(select(.state == "OPEN")) | row("to move")),
	if $unnamed > 0 then "", "Items not named here: \($unnamed)." else empty end' <<< "$issues")

recorded=$(gh api graphql -f project="$(jq -r .id <<< "$answer")" -f body="$body" -f query='
mutation($project: ID!, $body: String!) {
	createProjectV2StatusUpdate(input: {projectId: $project, body: $body}) { statusUpdate { body } } }' \
	--jq '.data.createProjectV2StatusUpdate.statusUpdate.body // empty') && [ -n "$recorded" ] ||
	{ echo "board $board: GitHub refused the status update" >&2; exit 1; }
printf '%s\n' "$recorded" "board $board: status update recorded"

