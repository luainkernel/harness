#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what sprint.cases reads: a git repository for each value of the key board,
# one with no board, and stub/gh, which answers as GitHub does. Its boards hold the same items: an-org/1 is
# private, an-org/2 public, an-org/3 names its iteration field Team Sprint, an-org/6 refuses a status update,
# an-org/7 is one the credential cannot read, an-org/8 has no iteration field and an-org/9 has two. The stub
# filters the items as GitHub does, gives two of them a page, and answers a status update with the body it got.
# The repository an-org/tool has the milestones v0 and v1, one a page, and v1 two pages of issues.
# It also writes <dir>/lines.sh, which a case names as its BASH_ENV: it adds ARG to the arguments of sprint.sh,
# since a case splits its arguments at blanks, holds back what sprint.sh prints and, as it ends, compares that,
# its tabs as |, with EXPECT and exits 9 where the two differ.
#
# Usage: bash tools/checks/cases/sprint.fixture.sh <dir>

cd "$1" || exit 1

# a repository <name> whose .agents/harness.conf holds the line <conf>
project() {
	git init -q "$1" && mkdir "$1/.agents" && printf '%s\n' "$2" > "$1/.agents/harness.conf"
}

project private board=an-org/1
project public board=an-org/2
project spaced board=an-org/3
project refused board=an-org/6
project unread board=an-org/7
project nofield board=an-org/8
project twofields board=an-org/9
project nonumber board=an-org
project none 'repos=an-org/another'
git -C none remote add origin https://github.com/an-org/tool.git

mkdir stub
# an item of the board: <sprint> <archived> <type> [<repository> <private> <number> <state> <label>...]
item() {
	jq -nc --arg sprint "$1" --argjson archived "$2" --arg type "$3" --arg repo "${4-}" --argjson private "${5-false}" \
		--argjson number "${6-0}" --arg state "${7-}" '{$sprint, $archived, node: {$type, content:
		(if $type == "ISSUE" then {$number, $state, repository: {nameWithOwner: $repo, isPrivate: $private},
		labels: {nodes: [$ARGS.positional[] | {name: .}]}} elif $type == "REDACTED" then null else {} end)}}' \
		--args "${@:8}"
}
{
	item 'Sprint 3' false ISSUE an-org/alpha false 1 OPEN 'severity: high' 'complexity: small' 'model: sonnet high' bug
	item 'Sprint 3' true ISSUE an-org/beta false 2 CLOSED 'severity: low' 'complexity: large'
	item 'Sprint 3' false DRAFT_ISSUE
	item 'Sprint 3' false PULL_REQUEST
	item 'Sprint 3' false ISSUE an-org/alpha false 3 OPEN
	item 'Sprint 3' false ISSUE an-org/secret true 4 OPEN 'severity: medium' 'complexity: medium'
	item 'Sprint 3' false REDACTED
	item 'Sprint 2' true ISSUE an-org/alpha false 9 CLOSED 'complexity: small'
} > stub/items.json

cat > stub/gh <<'STUB'
#!/bin/bash
here=${0%/*}
[ "$1" = api ] || exit 2
shift
filtered=. paginate= headers= endpoint=
declare -A field
while [ $# -gt 0 ]; do
	case $1 in
		--paginate) paginate=1 ;;
		-i) headers=1 ;;
		--jq) filtered=$2; shift ;;
		-f | -F) field[${2%%=*}]=${2#*=}; shift ;;
		*) endpoint=$1 ;;
	esac
	shift
done
query=${field[query]-} board=${field[owner]-}/${field[number]-}

# the answer <json>, through the jq filter of the call
answer() {
	jq -rc "$filtered" <<< "$1"
}
# the pages <json>..., of which a call with no --paginate gets the first
pages() {
	local page
	for page; do
		answer "$page"
		[ -n "$paginate" ] || return 0
	done
}

case $endpoint in
	'repos/an-org/tool/milestones?state=all&'*)
		pages '[{"number":1,"title":"v0"}]' '[{"number":2,"title":"v1"}]'
		exit ;;
	'repos/an-org/tool/issues?milestone=2&state=all&'*)
		pages '[{"number":11,"state":"open","labels":[{"name":"severity: high"}]},
			{"number":12,"state":"open","labels":[],"pull_request":{}}]' \
			'[{"number":13,"state":"closed","labels":[{"name":"complexity: medium"}]}]'
		exit ;;
	graphql) ;;
	*) exit 1 ;;
esac

# board.sh asks with -i
if [ -n "$headers" ]; then
	seen='{"title":"The sprint","viewerCanUpdate":true}'
	[ "$board" != an-org/7 ] || seen=null
	printf 'HTTP/2.0 200 OK\r\n\r\n{"data":{"repositoryOwner":{"projectV2":%s}}}' "$seen"
	exit
fi

# an iteration field <name>
iteration() {
	jq -nc --arg name "$1" '{$name, configuration: {iterations: [{title: "Sprint 3"}, {title: "Sprint 4"}],
		completedIterations: [{title: "Sprint 1"}, {title: "Sprint 2"}]}}'
}

case $query in
	*createProjectV2StatusUpdate*)
		[ "${field[project]}" != P6 ] || exit 1
		answer "$(jq -nc --arg body "${field[body]}" \
			'{data: {createProjectV2StatusUpdate: {statusUpdate: {$body}}}}')" ;;
	*ProjectV2IterationField*)
		case $board in
			an-org/7) answer '{"data":{"repositoryOwner":{"projectV2":null}}}'; exit ;;
			an-org/3) fields="{},$(iteration 'Team Sprint')" ;;
			an-org/8) fields='{}' ;;
			an-org/9) fields="$(iteration Sprint),$(iteration Release)" ;;
			*) fields="{},$(iteration Sprint)" ;;
		esac
		public=false
		[ "$board" != an-org/2 ] || public=true
		answer "$(jq -nc --arg id "P${board#*/}" --argjson public $public --argjson nodes "[$fields]" \
			'{data: {repositoryOwner: {projectV2: {$id, $public, fields: {$nodes}}}}}')" ;;
	*'items(first: 100, after: $endCursor, query: $filter'*)
		name=sprint
		[ "$board" != an-org/3 ] || name=team-sprint
		filter=${field[filter]}
		case $filter in
			"$name:@current") title='Sprint 3' ;;
			"$name:@previous") title='Sprint 2' ;;
			"$name:\""*'"') title=${filter#*:\"}; title=${title%\"} ;;
			*) title= ;;
		esac
		archived=false
		[[ $query != *'archivedStates: [ARCHIVED, NOT_ARCHIVED]'* ]] || archived=true
		mapfile -t nodes < <(jq -c --arg title "$title" --argjson archived "$archived" \
			'select(.sprint == $title and ($archived or (.archived | not))) | .node' "$here/items.json")
		sheets=()
		for ((i = 0; i == 0 || i < ${#nodes[@]}; i += 2)); do
			page=$(IFS=,; echo "${nodes[*]:i:2}")
			sheets+=("{\"data\":{\"repositoryOwner\":{\"projectV2\":{\"items\":{\"nodes\":[$page]}}}}}")
		done
		pages "${sheets[@]}" ;;
	*) exit 2 ;;
esac
STUB
chmod +x stub/gh

cat > lines.sh <<'LINES'
unset BASH_ENV
[ -z "$ARG" ] || set -- "$@" "$ARG"
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'status=$?
	exec >&3
	[ "$(tr "\t" "|" < "$printed")" = "$EXPECT" ] || status=9
	rm -f "$printed"
	exit $status' EXIT
LINES

