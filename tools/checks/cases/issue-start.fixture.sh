#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what issue-start.cases reads: a git repository an-org/project for each
# value of the key `board`, and stub/gh, whose account is the login `me`. The stub answers the calls issue-start.sh and
# board.sh make, and writes a line for each write it takes. The login `ghost` is one GitHub drops, the item `refused`
# one whose move GitHub refuses, and the issue 15 one it refuses to add to a board. SCOPE=noscope answers the read of
# the cards INSUFFICIENT_SCOPES, and SCOPE=offline fails it with no answer.
# The issues: 1 nobody holds; 3 is held by `other` and `third`; 99 cannot be read; the rest are held by `me`.
# The boards of an-org: 1 spells the option In Progress and 2 In progress; 3 has no Status field, 4 no such option
# and 5 is closed. The directory `org` names the board an-org/1, `shut` an-org/5, `unread` an-org/7, which the
# credential cannot read, and the directory `none` names no board.
# It also writes <dir>/lines.sh, which a case names as its BASH_ENV: it holds back what the command prints, adds the
# writes the stub took, and compares the whole with EXPECT and exits 9 where the two differ, so a case reads the
# exit status, the text and the writes.
#
# Usage: bash tools/checks/cases/issue-start.fixture.sh <dir>

cd "$1" || exit 1

# a repository <name> whose .agents/harness.conf holds the line <conf>
project() {
	git init -q "$1" && git -C "$1" remote add origin https://github.com/an-org/project.git &&
		mkdir "$1/.agents" && printf '%s\n' "$2" > "$1/.agents/harness.conf"
}

project org board=an-org/1
project none 'repos=an-org/another'
project shut board=an-org/5
project unread board=an-org/7

mkdir stub
cat > stub/gh <<'STUB'
#!/bin/bash
dir=${0%/*}
wrote() { echo "wrote: $*" >> "$dir/writes"; }
refuse() { echo "gh: $1" >&2; exit 1; }

[ "$1" = api ] || exit 2
shift
case $1 in
	user) echo me; exit ;;
	repos/an-org/project/issues/*)
		case ${1##*/} in
			1) cat "$dir/assigned" 2> /dev/null ;;
			3) printf 'other\nthird\n' ;;
			99) refuse 'HTTP 502' ;;
			*) echo me ;;
		esac
		exit 0 ;;
	-X)
		[ "$2" = POST ] && [[ $3 == repos/an-org/project/issues/*/assignees && $5 == 'assignees[]='* ]] || exit 2
		login=${5#*=} number=${3%/assignees}
		wrote "assign ${number##*/} to $login"
		[ "$login" = ghost ] || echo "$login" >> "$dir/assigned"
		exit 0 ;;
esac

headers=
[ "$1" != -i ] || { headers=1; shift; }
[ "$1" = graphql ] || exit 2
shift
while [ $# -gt 1 ]; do
	case $2 in
		owner=*) owner=${2#*=} ;;
		name=*) name=${2#*=} ;;
		number=*) number=${2#*=} ;;
		issue=*) issue=${2#*=} ;;
		project=*) project=${2#*=} ;;
		content=*) content=${2#*=} ;;
		item=*) item=${2#*=} ;;
		field=*) field=${2#*=} ;;
		option=*) option=${2#*=} ;;
		query=*) query=${2#*=} ;;
		*) exit 2 ;;
	esac
	shift 2
done

# the project of the board <number> of an-org
board() {
	local closed=false name='In Progress' status
	[ "$1" != 2 ] || name='In progress'
	[ "$1" != 4 ] || name=Doing
	[ "$1" != 5 ] || closed=true
	status="{\"id\":\"F$1\",\"options\":[{\"id\":\"todo$1\",\"name\":\"Todo\"},{\"id\":\"wip$1\",\"name\":\"$name\"}]}"
	[ "$1" != 3 ] || status=null
	printf '{"id":"P%s","number":%s,"closed":%s,"owner":{"login":"an-org"},"field":%s}' "$1" "$1" $closed "$status"
}
# the card <item> on board <number>, holding the status <value>, archived where <archived> is true
card() {
	local value=null
	[ -z "$3" ] || value="{\"name\":\"$3\"}"
	printf '{"id":"%s","isArchived":%s,"fieldValueByName":%s,"project":%s}' "$1" "${4:-false}" "$value" "$(board "$2")"
}
# the issue <number> of <repo>, in <state>, with the cards <card>...
node() {
	local number=$1 repo=$2 state=$3 IFS=,
	shift 3
	printf '{"id":"I%s","number":%s,"state":"%s","repository":{"nameWithOwner":"%s"},"projectItems":{"nodes":[%s]}}' \
		"$number" "$number" "$state" "$repo" "$*"
}

case $query in
	*'viewerCanUpdate'*)
		[ -n "$headers" ] || exit 2
		printf 'HTTP/2.0 200 OK\r\n\r\n'
		if [ "$number" = 7 ]; then
			echo '{"data":{"repositoryOwner":{"projectV2":null}}}'
		else
			echo '{"data":{"repositoryOwner":{"projectV2":{"title":"The sprint","viewerCanUpdate":true}}}}'
		fi ;;
	*'repositoryOwner(login: $owner)'*'projectV2(number: $number) { id closed }'*)
		closed=false
		[ "$number" != 5 ] || closed=true
		echo "{\"data\":{\"repositoryOwner\":{\"projectV2\":{\"id\":\"P$number\",\"closed\":$closed}}}}" ;;
	*'addProjectV2ItemById'*'item { id isArchived'*)
		[ "$content" != I15 ] || refuse 'Resource not accessible by personal access token'
		wrote "add $content to $project"
		echo "{\"data\":{\"addProjectV2ItemById\":{\"item\":$(card added "${project#P}" '')}}}" ;;
	*'updateProjectV2ItemFieldValue'*'singleSelectOptionId: $option'*)
		[ "$item" != refused ] || refuse 'Resource not accessible by personal access token'
		wrote "set $item of $project, field $field, to $option"
		echo '{"data":{}}' ;;
	*'parent { ...taken }'*'projectItems(first: 100)'*'fieldValueByName(name: "Status")'*)
		case ${SCOPE-} in
			noscope) echo '{"errors":[{"type":"INSUFFICIENT_SCOPES","message":"read:project"}]}'
				refuse 'Your token has not been granted the required scopes' ;;
			offline) refuse 'error connecting to api.github.com' ;;
		esac
		[ "$owner/$name" = an-org/project ] || exit 2
		own=$owner/project parent=null state=OPEN
		todo=$(card i1 1 Todo)
		cards=("$todo")
		case $issue in
			1|15) cards=() ;;
			5) cards=("$todo" "$(card i2 2 Todo)") ;;
			6) cards=("$(card i2 2 'In progress')") ;;
			7) cards=("$(card i3 3 '')" "$(card i4 4 Todo)") ;;
			8) cards=("$(card i1 1 Todo true)" "$(card i5 5 Todo)") ;;
			9) cards=("$(card i5 5 Todo)") ;;
			13) state=CLOSED ;;
			14) cards=("$(card refused 1 Todo)" "$(card i2 2 Todo)") ;;
		esac
		case $issue in
			10|15) parent=$(node 90 "$own" OPEN "$(card i90 1 Todo)") ;;
			11) parent=$(node 91 "$own" CLOSED "$(card i91 1 Todo)") ;;
			12) parent=$(node 92 an-org/epics OPEN) ;;
			16) parent=$(node 94 an-org/epics OPEN "$(card i94 2 Todo)") ;;
		esac
		node=$(node "$issue" "$own" $state "${cards[@]}")
		echo "{\"data\":{\"repository\":{\"issue\":${node%\}},\"parent\":$parent}}}}" ;;
	*) exit 2 ;;
esac
STUB
chmod +x stub/gh

{
	printf 'stub=%q\n' "$PWD/stub"
	cat <<'LINES'
unset BASH_ENV
rm -f "$stub/writes" "$stub/assigned"
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'exec >&3
	[ ! -e "$stub/writes" ] || cat "$stub/writes" >> "$printed"
	[ "$(cat "$printed")" = "$EXPECT" ] || { rm -f "$printed"; exit 9; }
	rm -f "$printed"' EXIT
LINES
} > lines.sh

