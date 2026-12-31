#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what waits.cases reads: <dir> itself, a checkout whose origin and
# repos key lines.sh writes from ORIGIN and REPOS for each case; space/, a workspace whose projects key
# names sub, a checkout of example/space-sub, which lines.sh makes the harness's superproject where SPACE
# is set; and a gh on stub/ that answers as GitHub does for the issues of issues.json, through the filter
# the command hands -q. Its search reads the qualifiers of the query, gives one issue without --paginate,
# refuses a query that names a repository or an owner it does not hold and answers example/slow with
# incomplete results. Its timeline gives the events of an issue in two pages, the second only with
# --paginate, and fails for an issue with none. lines.sh, which a case names as its BASH_ENV, so that bash
# reads it before waits.sh, sets the output aside and, as the script ends, prints the difference from the
# lines EXPECT holds, a | standing for each tab, so a case reads `silent` or `status 1` where there is none.
#
# Usage: bash tools/checks/cases/waits.fixture.sh <dir>

. "$(dirname "$0")/../project.sh"
root=$(harness_root)
cd "$1" || exit 1
git init -q .
mkdir -p .agents stub space/.agents
git init -q space
git -C space remote add origin https://github.com/example/space
echo projects=sub > space/.agents/harness.conf
git init -q space/sub
git -C space/sub remote add origin https://github.com/example/space-sub

# an issue <repo> <number> <assignees> <milestone> <body> <events>, open and with the label: the assignees
# split at blanks, an empty milestone for none, and <jq>, where given, over it
issue() {
	jq -nc --arg repo "$1" --argjson number "$2" --arg assignees "$3" --arg milestone "$4" --arg body "$5" \
		--argjson events "[$6]" '{url: "https://api.github.com/repos/\($repo)/issues/\($number)",
		repository_url: "https://api.github.com/repos/\($repo)", number: $number, state: "open",
		labels: [{name: "waits: person"}], assignees: [$assignees | split(" ")[] | {login: .}],
		milestone: (if $milestone == "" then null else {title: $milestone} end), body: $body,
		events: $events}' | jq -c "${7:-.}"
}
# the events at minute <minute>: <label> set, or taken off, and a comment of <login> with <body>
labeled() { printf '{"event": "%s", "created_at": "2026-01-01T00:%s:00Z", "label": {"name": "%s"}}' "${3:-labeled}" "$1" "${2:-waits: person}"; }
comment() {
	jq -nc --arg at "2026-01-01T00:$1:00Z" --arg login "$2" --arg body "${3-Done.}" \
		'{event: "commented", created_at: $at, user: {login: $login}, body: $body}'
}
note=$'> [!NOTE]\n> This comment was written by an LLM, not a human.\n\nThe question.'
set=$(labeled 10)
step='Action for alice: run it'
{
	issue example/waits 9 alice M1 $'The problem.\r\n\r\nAction for Alice: answer D1\r\nMore.' "$set"
	issue example/waits 10 'carol bob' M2 'Action for bob: run the step' "$set"
	issue example/waits 11 alice M1 "$step" "$set" '.labels = []'
	issue example/waits 12 alice M1 "$step" "$set" '.pull_request = {}'
	issue example/waits 13 alice M1 "$step" "$set" '.state = "closed"'
	issue example/second 1 alice M1 'Action for alice: the second repository' "$set"
	issue example-org/a 1 alice M1 'Action for alice: a repository of the owner' "$set"
	issue example/space 1 alice M1 'Action for alice: the workspace' "$set"
	issue example/space-sub 1 alice M1 'Action for alice: a project of the workspace' "$set"

	issue example/bad 1 '' M1 "$step" "$set"
	issue example/bad 2 alice '' "$step" "$set"
	issue example/bad 3 alice M1 $'Action for alice:  \nThe action for alice: none.' "$set"
	issue example/bad 4 alice M1 'Action for dave: run it' "$set"
	issue example/bad 5 '' '' 'No line.' "$set"

	issue example/over 1 alice M1 "$step" "$set, $(comment 11 alice)"
	issue example/over 2 alice M1 "$step" "$(comment 09 alice), $set"
	issue example/over 3 alice M1 "$step" "$set, $(comment 11 alice "$note")"
	issue example/over 4 alice M1 "$step" "$set, $(comment 11 bob)"
	issue example/over 5 alice M1 "$step" "$set, $(comment 11 alice), $(labeled 12 '' unlabeled), $(labeled 13)"
	issue example/over 6 alice M1 "$step" "$set, $(labeled 12 'severity: low'), $(comment 11 Alice)"
	issue example/over 7 alice M1 "$step" "$set, $(comment 11 alice "> $note")"
	issue example/over 8 alice '' "$step" "$set, $(comment 11 alice)"
	issue example/over 9 alice M1 "$step" "$set, $(comment 11 ghost)" '.events[1].user = null'
	issue example/over 10 alice M1 "$step" "$(comment 09 alice), $(labeled 10 'Waits: Person')" '.labels[0].name = "Waits: Person"'

	issue example/text 1 alice $'M\t\e[31m 100%s' $'Action for alice: a\tb\e[2J 50% %n' "$set"

	issue example/broken 1 alice M1 "$step" ''
	issue example/slow 1 alice M1 "$step" "$set"
} > issues.json

cat > stub/gh <<'STUB'
#!/bin/sh
paginate="" q="" filter="" url=""
while [ $# -gt 0 ]; do
	case $1 in
		api) ;;
		-X) shift ;;
		--paginate) paginate=1 ;;
		-q|--jq) filter=$2; shift ;;
		-f) case $2 in q=*) q=${2#q=} ;; esac; shift ;;
		*) url=$1 ;;
	esac
	shift
done
case $url in
search/issues)
	out=$(jq -sc --arg q "$q" --arg paginate "$paginate" '
		def has_word($word): $q | split(" ") | index($word);
		([$q | capture("label:\"(?<name>[^\"]*)\"").name][0]) as $label
		| ([$q | capture("(^| )repo:(?<name>[^ ]+)").name][0]) as $repo
		| ([$q | capture("(^| )user:(?<name>[^ ]+)").name][0]) as $owner
		| (map(.repository_url | sub(".*/repos/"; "")) + ["example/project"]) as $held
		| if ($repo != null and ($held | index($repo) | not))
			or ($owner != null and ($held | any(startswith($owner + "/")) | not))
		  then {message: "Validation Failed"}
		  else {incomplete_results: ($repo == "example/slow"), items: map(
			(.repository_url | sub(".*/repos/"; "")) as $of
			| select($repo == null or $of == $repo)
			| select($owner == null or ($of | startswith($owner + "/")))
			| select((has_word("is:issue") | not) or (.pull_request == null))
			| select((has_word("is:open") | not) or .state == "open")
			| select($label == null or any(.labels[]; (.name | ascii_downcase) == ($label | ascii_downcase)))
			| del(.events))}
		  | if $paginate == "" then .items |= .[:1] else . end
		  end' issues.json)
	case $out in *'"Validation Failed"'*) printf '%s\n' "$out"; exit 1 ;; esac
	# jq's message for a filter that stopped is dropped, since the real gh words that error its own way
	printf '%s\n' "$out" | jq -c "${filter:-.}" 2> /dev/null
	exit ;;
repos/*/timeline*)
	path=${url#repos/}
	path=${path%/timeline*}
	out=$(jq -sc --arg url "https://api.github.com/repos/$path" '
		.[] | select(.url == $url) | .events | select(length > 0)' issues.json)
	[ -n "$out" ] || { echo '{"message": "Server Error"}'; exit 1; }
	printf '%s\n' "$out" | jq -c '.[:1]'
	[ -z "$paginate" ] || printf '%s\n' "$out" | jq -c '.[1:]'
	exit ;;
esac
exit 1
STUB
chmod +x stub/gh

{
	printf 'fixture=%q\nroot=%q\n' "$PWD" "$root"
	cat <<'LINES'
git -C "$fixture" remote remove origin 2> /dev/null
[ -z "$ORIGIN" ] || git -C "$fixture" remote add origin "https://github.com/$ORIGIN"
printf 'repos=%s\n' "$REPOS" > "$fixture/.agents/harness.conf"
git() {
	if [ "$*" = "-C $root rev-parse --show-superproject-working-tree" ]; then
		printf '%s\n' "${SPACE:+$fixture/space}"
	else
		command git "$@"
	fi
}
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'exec >&3; diff <(printf %s "${EXPECT:+$EXPECT$'"'"'\n'"'"'}") <(tr "\t" "|" < "$printed"); rm -f "$printed"' EXIT
LINES
} > lines.sh

