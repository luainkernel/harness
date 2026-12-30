#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Takes an issue of the checkout's repository as a session starts work on it, and prints a line for each thing it
# did or left.
#
# It assigns an issue nobody holds to <login>, by default the account of gh, and reads the assignees back, since
# GitHub drops with no error a login that cannot be assigned. An issue somebody holds gets no assignee, and one only
# others hold, neither that account nor <login> among them, gets no write at all: it is the maintainer's to give,
# and a <login> that names a holder lets it pass.
#
# It moves the card of the issue, and that of its parent, in whatever repository, to the option In Progress, of any
# letter case, on each open board that holds them. Where no open board holds the issue, it adds the issue to the board
# that the key `board` of .agents/harness.conf names, which board.sh checks, and moves it there; it adds no parent. It
# leaves the card of a closed issue, an archived card, one already In Progress, a closed board, and a board with no
# Status field or no such option. GitHub lists no card of a board that the credential cannot read, so a board may hold
# an issue that the script says no open board holds.
#
# It exits 0 where it did or left each step; 1 where the issue is not taken, so no work starts on it; 2 on a wrong
# call; and 4 where the issue is taken and a read or a write of a board failed, which stderr names: the work may start.
#
# Usage: GH_TOKEN=... bash tools/issue-start.sh <issue> [<login>]

tools=$(dirname "$(readlink -f "$0")")
. "$tools/checks/project.sh"
repo=$(project_repo)

die() { echo "issue-start: $*" >&2; exit 1; }
status=0
failed() { echo "issue-start: $*" >&2; status=4; }

[[ $# -le 2 && ${1-} =~ ^[1-9][0-9]*$ ]] || { echo "usage: bash tools/issue-start.sh <issue> [<login>]" >&2; exit 2; }
issue=$1

holders() { gh api "repos/$repo/issues/$issue" --jq '.assignees[].login'; }
account=$(gh api user --jq .login) && held=$(holders) ||
	die "GitHub did not answer who holds $repo#$issue, so nothing was written"
login=${2:-$account}
if [ -z "$held" ]; then
	gh api -X POST "repos/$repo/issues/$issue/assignees" -f "assignees[]=$login" > /dev/null &&
		held=$(holders) && grep -qxiF -e "$login" <<< "$held" ||
		die "$repo#$issue did not read back as assigned to $login: GitHub refuses, or drops with no error," \
			"a login that cannot be assigned"
	echo "#$issue: assigned to $login"
else
	grep -qxiF -e "$account" -e "$login" <<< "$held" ||
		die "$repo#$issue is held by ${held//$'\n'/ }, so nothing was written: bring it to the maintainer, and on" \
			"his order name the holder, bash tools/issue-start.sh $issue <holder>"
	echo "#$issue: held by ${held//$'\n'/ }, so nobody is assigned"
fi

# what is read of a card, of the issue, of its parent or one just added
card='id isArchived fieldValueByName(name: "Status") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
	project { id number closed owner { ... on Organization { login } ... on User { login } }
		field(name: "Status") { ... on ProjectV2SingleSelectField { id options { id name } } } }'

# moves each card of the array <cards>, of the issue <name>, and says of each it leaves why
move() {
	local name=$1 board why project item field option
	while IFS=$'\t' read -r board why project item field option; do
		if [ "$why" != - ]; then
			echo "$name: left on board $board: $why"
		elif gh api graphql -f project="$project" -f item="$item" -f field="$field" -f option="$option" -f query='
			mutation($project: ID!, $item: ID!, $field: ID!, $option: String!) { updateProjectV2ItemFieldValue(input:
				{projectId: $project, itemId: $item, fieldId: $field, value: {singleSelectOptionId: $option}})
				{ projectV2Item { id } } }' > /dev/null; then
			echo "$name: In Progress on board $board"
		else
			failed "GitHub refused to move $name on board $board"
		fi
	done < <(jq -r '.[] | .project as $board | $board.field as $field
		| ([$field.options[]? | select(.name | ascii_downcase == "in progress") | .id][0]) as $option
		| ["\($board.owner.login)/\($board.number)",
			(if $board.closed then "the board is closed"
			elif .isArchived then "the card is archived"
			elif $field.id == null then "it has no Status field"
			elif $option == null then "it has no option In Progress"
			elif (.fieldValueByName.name // "" | ascii_downcase) == "in progress" then "already In Progress"
			else "-" end),
			$board.id, .id, $field.id, $option] | @tsv' <<< "$2")
}

# moves the cards of the issue <name>, read as <json>, and fails where it is open and no open board holds it
take() {
	[ "$(jq -r .state <<< "$2")" = OPEN ] || { echo "$1: closed, so its cards stay"; return 0; }
	move "$1" "$(jq -c .projectItems.nodes <<< "$2")"
	jq -e 'any(.projectItems.nodes[]; .project.closed | not)' <<< "$2" > /dev/null && return
	echo "$1: no open board that this credential reads holds it"
	return 1
}

# adds the issue to the board of the key board, and moves it there
add() {
	local line board answer project closed
	line=$(bash "$tools/board.sh")
	case $? in
		0) ;;
		3) echo "#$issue: $line"; return ;;
		*) failed "$line"; return ;;
	esac
	board=$(project_conf board)
	answer=$(gh api graphql -f owner="${board%/*}" -F number="${board#*/}" -f query='
		query($owner: String!, $number: Int!) { repositoryOwner(login: $owner) {
			... on ProjectV2Owner { projectV2(number: $number) { id closed } } } }') ||
		{ failed "board $board: GitHub did not answer its id"; return; }
	read -r project closed <<< "$(jq -r '.data.repositoryOwner.projectV2 | "\(.id) \(.closed)"' <<< "$answer")"
	[ "$closed" != true ] || { echo "#$issue: board $board is closed, so it is not added"; return; }
	answer=$(gh api graphql -f project="$project" -f content="$(jq -r .id <<< "$node")" -f query="
		mutation(\$project: ID!, \$content: ID!) { addProjectV2ItemById(input:
			{projectId: \$project, contentId: \$content}) { item { $card } } }") ||
		{ failed "GitHub refused to add #$issue to board $board"; return; }
	echo "#$issue: added to board $board"
	move "#$issue" "$(jq -c '[.data.addProjectV2ItemById.item]' <<< "$answer")"
}

answer=$(gh api graphql -f owner="${repo%/*}" -f name="${repo#*/}" -F issue="$issue" -f query="
	query(\$owner: String!, \$name: String!, \$issue: Int!) { repository(owner: \$owner, name: \$name) {
		issue(number: \$issue) { ...taken parent { ...taken } } } }
	fragment taken on Issue { id number state repository { nameWithOwner }
		projectItems(first: 100) { nodes { $card } } }") || {
	# a classic token with no project scope reads no board, and a project that names none needs none
	if [ -z "$(project_conf board)" ] && grep -q INSUFFICIENT_SCOPES <<< "$answer"; then
		echo "#$issue: no board is configured, and this credential reads none"
		exit 0
	fi
	failed "GitHub did not answer the boards of $repo#$issue"
	exit $status
}
node=$(jq -c .data.repository.issue <<< "$answer")
take "#$issue" "$node" || add

parent=$(jq -c '.parent // empty' <<< "$node")
if [ -n "$parent" ]; then
	name=$(jq -r --arg repo "$repo" '(.repository.nameWithOwner
		| if ascii_downcase == ($repo | ascii_downcase) then "" else . end) + "#\(.number)"' <<< "$parent")
	take "$name" "$parent"
fi
exit $status

