#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what triage.cases reads: a checkout of example/project, the open
# issues of repositories of example, a page a file under pages/, the harness.conf of some of them under
# conf/, the placements of triage runs under set/, the cost lines of usage.sh in costs, and a gh on stub/
# that answers for them as GitHub does and names each write in the file writes. It answers the pages past
# the first only to a query that asks for them. It fails the second page of example/half, every read of
# example/down, the harness.conf of example/noconf and a severity label of example/deny. It writes beside
# them lines.sh, which a case names as its BASH_ENV, so that bash reads it before triage.sh: costs is the
# script's stdin, what it prints is set aside and, as it ends, the difference of it, of the writes and of
# a line for each file of a packet from the lines EXPECT holds is printed, so a case reads `silent` or
# `status <n>` where there is none. A `\t` in
# EXPECT is a tab, which a line of a cases file cannot hold.
#
# Usage: bash tools/checks/cases/triage.fixture.sh <dir>

cd "$1" || exit 1
git init -q .
git remote add origin https://github.com/example/project.git
mkdir -p .agents set stub conf/example
echo 'exempt=^idea$' > .agents/harness.conf
echo 'exempt=^question$' > conf/example/own
echo 'exempt=(' > conf/example/badkey
touch conf/example/noconf.fails

# issue <number> <title> <milestone> <parent> <sub-issues> [<label>...], its parent a number in
# example/project and its authorAssociation $author, MEMBER by default
issue() {
	jq -nc --argjson number "$1" --arg title "$2" --arg milestone "$3" --arg parent "$4" --argjson total "$5" \
		--arg author "${author:-MEMBER}" '{$number, $title, body: "what it asks", authorAssociation: $author,
		  milestone: (if $milestone == "" then null else {title: $milestone} end),
		  parent: (if $parent == "" then null else
		    {number: ($parent | tonumber), repository: {nameWithOwner: "example/project"}} end),
		  subIssuesSummary: {$total}, labels: {nodes: [$ARGS.positional[] | {name: .}]}}' --args "${@:6}"
}
# page <owner>/<repo> <page> <issue>...
page() {
	mkdir -p "pages/$1"
	printf '%s\n' "${@:3}" | jq -sc --arg repo "$1" '{data: {repository: {nameWithOwner: $repo,
		milestones: {nodes: [{number: 3, title: "v1", description: "the first"}]},
		issues: {pageInfo: {hasNextPage: false, endCursor: null}, nodes: .}}}}' > "pages/$1/$2"
}
full=("severity: low" "complexity: small" triaged)

page example/project 1 "$(issue 1 placed v1 7 0 "${full[@]}")" "$(issue 2 exempt "" "" 0 idea "${full[@]}")" \
	"$(issue 3 unweighed "" "" 0 idea "complexity: small" triaged)" "$(issue 4 asked "" "" 0 question "${full[@]}")"
page example/placed 1 "$(issue 1 placed v1 7 0 "severity: xhigh" "complexity: large" triaged)"
page example/fields 1 "$(issue 1 "no milestone" "" 7 0 "${full[@]}")" "$(issue 2 "no parent" v1 "" 0 "${full[@]}")" \
	"$(issue 3 "no severity" v1 7 0 "complexity: small" triaged)" \
	"$(issue 4 "no complexity" v1 7 0 "severity: low" triaged)" \
	"$(issue 5 "no triage" v1 7 0 "severity: low" "complexity: small")"
page example/epic-label 1 "$(issue 1 sprint v1 "" 0 epic "${full[@]}")"
page example/epic-title 1 "$(issue 1 "Epic: sprint" v1 "" 0 "${full[@]}")"
page example/epic-sub 1 "$(issue 1 sprint v1 "" 2 "${full[@]}")"
page example/stranger 1 "$(author=NONE issue 1 "Epic: mine" v1 "" 0 "${full[@]}")" \
	"$(issue 2 "no parent" v1 "" 0 "${full[@]}")"
page example/nokey 1 "$(issue 2 exempt "" "" 0 idea "${full[@]}")"
page example/own 1 "$(issue 1 idea "" "" 0 idea "${full[@]}")" "$(issue 2 asked "" "" 0 question "${full[@]}")"
page example/badkey 1 "$(issue 1 placed v1 7 0 "${full[@]}")"
page example/noconf 1 "$(issue 1 placed v1 7 0 "${full[@]}")"
page example/pages 1 "$(issue 1 placed v1 7 0 "${full[@]}")"
page example/pages 2 "$(issue 101 "on the second page" v1 "" 0 "${full[@]}")"
page example/half 1 "$(issue 1 placed v1 7 0 "${full[@]}")"
touch pages/example/half/fail
page example/text 1 "$(issue 1 $'100% %s\e[31mred\t\nend' v1 "" 0 "${full[@]}")"
many=()
for number in {1..26}; do
	many+=("$(issue "$number" "one of many" v1 "" 0 "${full[@]}")")
done
many[0]=$(jq -c '.body = "x" * 2100' <<< "${many[0]}")
page example/many 1 "${many[@]}"
for repo in set deny; do
	page "example/$repo" 1 "$(issue 1 new "" "" 0)" "$(issue 2 half v1 9 0 "complexity: small")" \
		"$(issue 3 placed v1 9 0 "${full[@]}")" "$(issue 9 "Epic: sprint" v1 "" 0 "${full[@]}")"
	mkdir -p "issues/example/$repo/issues"
	echo '{"id": 101}' > "issues/example/$repo/issues/1.json"
done

# closed <number> <state> [<label>...]
closed() {
	jq -nc --arg state "$2" '{$state, labels: [$ARGS.positional[] | {name: .}]}' --args "${@:3}" \
		> "issues/example/project/issues/$1.json"
}
mkdir -p issues/example/project/issues
closed 1 closed bug "complexity: small"
closed 2 closed "complexity: medium"
closed 3 open "complexity: small"
closed 4 closed bug
closed 5 closed "complexity: small"
closed 6 closed "complexity: small"
printf '%s\t%s\t%s\t%s\n' example/project#1 2 1000 0.50 example/project#2 1 3000 1.25 example/project#3 1 10 0.01 \
	example/project#4 1 20 0.02 example/project#5 1 500 0.10 Example/Project#1 1 1000 0.25 \
	example/project#6 1 900 0.20 example/unrelated#1 9 9 9.00 > costs
echo 'unpriced, weighed as nothing: a-model' >> costs

# placement <issue> <milestone> <parent> <severity> <complexity>, a field empty where the agent told none
placement() {
	jq -nc '$ARGS.positional as [$issue, $milestone, $parent, $severity, $complexity]
		| {$issue, $milestone, $parent, $severity, $complexity, question: null}
		| map_values(if . == "" then null else . end)' --args "$@"
}
# placed <file> <placement>...
placed() {
	printf '%s\n' "${@:2}" | jq -s '{placements: .}' > "set/$1.json"
}
placed two "$(placement example/set#2 v1 example/set#9 high large)"
placed all "$(placement example/set#1 v1 example/set#9 high large)"
jq '{workflowName: "triage", result: .}' set/all.json > set/record.json
jq '{result: tojson}' set/all.json > set/string.json
placed null "$(placement example/set#1 v1 example/set#9 high "")"
placed milestone "$(placement example/set#1 v9 example/set#9 high large)"
placed parent "$(placement example/set#1 v1 example/set#3 high large)"
placed severity "$(placement example/set#1 v1 example/set#9 xhigh large)"
placed complexity "$(placement example/set#1 v1 example/set#9 high huge)"
placed stranger "$(placement example/stranger#2 "" example/stranger#1 "" "")"
placed outside "$(placement example/set#3 v1 example/set#9 high large)"
placed twice "$(placement example/set#1 v1 "" high "")" "$(placement example/set#1 v1 "" low "")"
placed deny "$(placement example/deny#1 v1 example/deny#9 high large)"
placed across "$(placement example/set#1 "" example/epic-title#1 "" "")"
echo 'not a record' > set/broken.json

cat > stub/gh <<'STUB'
#!/bin/sh
method=GET paginate= cursor=
while [ $# -gt 0 ]; do
	case $1 in
		api) ;;
		--paginate) paginate=1 ;;
		-X) method=$2; shift ;;
		-H) shift ;;
		--jq) filter=$2; shift ;;
		-f|-F) case $2 in
				owner=*) owner=${2#owner=} ;;
				name=*) name=${2#name=} ;;
				query=*) case $2 in *'after: $endCursor'*) cursor=1 ;; esac ;;
				*) field=$2 ;;
			esac
			shift ;;
		*) url=$1 ;;
	esac
	shift
done
if [ "$url" = graphql ]; then
	[ -d "pages/$owner/$name" ] || { echo 'gh: Could not resolve to a Repository' >&2; exit 1; }
	for page in "pages/$owner/$name"/*; do
		[ "${page##*/}" != fail ] || exit 1
		cat "$page"
		[ -n "$paginate" ] && [ -n "$cursor" ] || break
	done
	exit 0
fi
case $method:$url in
	GET:*/contents/*) repo=${url#repos/}
		repo=${repo%%/contents/*}
		[ ! -f "conf/$repo.fails" ] || { echo 'gh: Server Error (HTTP 500)' >&2; exit 1; }
		cat "conf/$repo" 2> /dev/null || { echo 'gh: Not Found (HTTP 404)' >&2; exit 1; } ;;
	GET:*) jq -r "$filter" "issues/${url#repos/}.json" 2> /dev/null || exit 1 ;;
	*) echo "$method $url $field" >> writes
		case "$url $field" in repos/example/deny/*severity*) exit 1 ;; esac ;;
esac
STUB
chmod +x stub/gh
cat > lines.sh <<'LINES'
rm -rf out
: > writes
exec < costs
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
lines_tab=$'\t'
trap 'exec >&3
	for file in out/*.json; do
		[ ! -f "$file" ] || jq -c "{count: (.issues | length), first: (.issues[0] | .body |= map(.[0:40])), repositories}" "$file"
	done >> writes
	diff <(printf "%s\n" "${EXPECT//\\t/$lines_tab}") <(sed "s|$PWD|.|g" "$printed" writes); rm -f "$printed"' EXIT
LINES

