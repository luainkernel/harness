#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Checks the board that the key board of the project's .agents/harness.conf names (checks/project.sh), and
# prints it when the board is open and the credential can add an issue to it. It reads the board and writes
# nothing. It exits 1 and names the cause when the value is not <owner>/<number>, the owner does not exist, the
# board does not exist, the credential cannot read it, the board is closed, the credential cannot add an issue
# to it, or GitHub gives no answer about it, whose error gh prints. A closed board fails, since its team ended
# its work there. With no key it says so in one line and exits 3, which a caller tells from a failure.
# The credential can add an issue where GitHub answers viewerCanUpdate and, for a classic token, which names
# its scopes in the X-OAuth-Scopes header, where they hold project. A fine-grained token sends no such header:
# the check does not see whether one that may only read can add an issue.
#
# Usage: GH_TOKEN=... bash tools/board.sh

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"

[ $# -eq 0 ] || { echo "usage: $0" >&2; exit 2; }

board=$(project_conf board)
[ -n "$board" ] ||
	{ echo "no board is configured: the key board of .agents/harness.conf names one, as <owner>/<number>"; exit 3; }
# gh reads a -F value that opens with @ from a file, so the value is read before any request
[[ $board =~ ^([A-Za-z0-9_-]+)/([1-9][0-9]*)$ ]] ||
	{ echo "board=$board: not <owner>/<number>, in the key board of .agents/harness.conf"; exit 1; }
owner=${BASH_REMATCH[1]} number=${BASH_REMATCH[2]}

query='query($owner: String!, $number: Int!) { repositoryOwner(login: $owner) {
	... on ProjectV2Owner { projectV2(number: $number) { title closed viewerCanUpdate } } } }'
# -i puts the headers, one of which names a classic token's scopes, before the first empty line
answer=$(gh api -i graphql -f owner="$owner" -F number="$number" -f query="$query" | tr -d '\r')

# a board that the credential cannot read answers null with no error, one that no number has with NOT_FOUND
read -r outcome title <<< "$(sed '1,/^$/d' <<< "$answer" | jq -r '
	if .data.repositoryOwner.projectV2 then .data.repositoryOwner.projectV2 |
		"\(if .closed then "closed" elif .viewerCanUpdate then "writable" else "readonly" end) \(.title)"
	elif any(.errors[]?; .type == "NOT_FOUND") then "absent"
	elif any(.errors[]?; .type == "INSUFFICIENT_SCOPES" or .type == "FORBIDDEN") then "unread"
	elif .errors or (.data | has("repositoryOwner") | not) then "unanswered"
	elif .data.repositoryOwner then "unread"
	else "ownerless" end' 2> /dev/null)"

# read:project alone reads the board and adds nothing to it
scopes=$(sed '/^$/q' <<< "$answer" | grep -i '^x-oauth-scopes:')
[ "$outcome" != writable ] || [ -z "$scopes" ] ||
	grep -qiE '^x-oauth-scopes:(.*,)? *project *(,|$)' <<< "$scopes" || outcome='readonly'

case $outcome in
	writable) echo "board $board: $title"; exit 0 ;;
	closed) cause="it is closed, and a sprint runs on an open board" ;;
	readonly) cause="the credential cannot add an issue to it; a classic token needs the project scope" ;;
	absent) cause="it does not exist" ;;
	unread) cause="the credential cannot read it; a classic token needs the project scope" ;;
	ownerless) cause="the owner $owner does not exist" ;;
	*) cause="GitHub gave no answer about it" ;;
esac
echo "board $board: $cause"
exit 1

