#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The triage round of the open issues of the repositories given, by default the one of the checkout, as the
# triage skill runs it. An issue is triaged when it holds a milestone, a parent, a label `severity: *`, a label
# `complexity: *` and the label `triaged`. An epic needs no parent: an issue with the label epic, a sub-issue or
# a title that opens with "Epic:". Anyone writes a title on a public repository, so the title counts only where
# the author is an owner, a member or a collaborator of the repository. The exempt key of the .agents/harness.conf
# of the repository whose issues are read, an extended regex over label names, gives the issues that need no
# milestone and no parent.
#
# With no option it prints `<owner>/<repo>#N misses <fields>: <title>` for each open issue that is not triaged,
# then `untriaged: <count>`. It exits 0 at a count of zero and 1 above it. Each form exits 2 on a usage error
# and where a read of GitHub fails, so that a partial read is never a count.
#
# --packet writes under <dir> what the agents of the round read, a JSON file for each 25 issues that are not
# triaged, with the open milestones and epics of the repositories of the call. It prints the paths.
#
# --set writes the placements of <file>, the record of a triage run or a JSON object with the same
# `placements`, into the fields that an issue misses, and replaces none. It refuses a milestone that is not
# open in the repository of the issue, a parent that is not an open epic of a repository of the call, a
# severity other than high, medium or low, a complexity other than small, medium or large, and an issue that
# is triaged, not open or placed twice. It adds `triaged` last, where the issue then misses nothing else. It
# prints a line an issue, and exits 1 where it refused a value or a write failed.
#
# --estimates reads on stdin the lines that `tools/usage.sh --issues` prints, from one directory or several. It
# prints the complexity and the cost of each closed issue of the repositories, then for each class the count
# and the lowest, median and highest cost.
#
# Usage: bash tools/triage.sh [<owner>/<repo>...]
#        bash tools/triage.sh --packet <dir> [<owner>/<repo>...]
#        bash tools/triage.sh --set <file> [<owner>/<repo>...]
#        bash tools/triage.sh --estimates [<owner>/<repo>...] < <lines of usage.sh --issues>

. "$(dirname "$(readlink -f "$0")")/checks/commands.sh"
die() { echo "triage.sh: $1" >&2; exit 2; }

form=gate
case ${1-} in
	--packet|--set)
		[ -n "${2-}" ] || die "$1 takes a path"
		form=${1#--} path=$2; shift 2 ;;
	--estimates) form=estimates; shift ;;
esac
here=$(project_repo)
repos=("$@")
[ $# -gt 0 ] || repos=("$here")
for repo in "${repos[@]}"; do
	[[ $repo =~ ^[A-Za-z0-9_.][A-Za-z0-9_.-]*/[A-Za-z0-9_.-]+$ ]] || die "not an <owner>/<repo>: '$repo'"
done

if [ "$form" = estimates ]; then
	costs=$(jq -Rsc '($ARGS.positional | map(ascii_downcase)) as $repos
		| [split("\n")[] | split("\t") | select(length == 4 and (.[0] | test("#[0-9]+$")))
		   | {ref: .[0], runs: (.[1] | tonumber), tokens: (.[2] | tonumber), usd: (.[3] | tonumber)}
		   | select((.ref | sub("#[0-9]+$"; "") | ascii_downcase) as $repo | $repos | index($repo) != null)]
		| group_by(.ref | ascii_downcase)[]
		| {ref: .[0].ref, runs: (map(.runs) | add), tokens: (map(.tokens) | add), usd: (map(.usd) | add)}' \
		--args "${repos[@]}") || die "stdin holds no lines of usage.sh --issues"
	closed=
	while IFS= read -r cost; do
		[ -n "$cost" ] || continue
		ref=$(jq -r .ref <<< "$cost")
		class=$(gh api "repos/${ref%#*}/issues/${ref##*#}" --jq 'select(.state == "closed")
			| [.labels[].name | select(startswith("complexity: ")) | ltrimstr("complexity: ")][0] // "none"') ||
			die "$ref cannot be read"
		[ -z "$class" ] || closed+=$(jq -c --arg class "$class" '. + {class: $class}' <<< "$cost")$'\n'
	done <<< "$costs"
	jq -rs 'def money: . * 100 | round / 100;
		def median: sort | (length / 2 | floor) as $half
			| if length % 2 == 1 then .[$half] else (.[$half - 1] + .[$half]) / 2 end;
		def spread: [min, median, max];
		"issue\tclass\truns\ttokens\tUS$",
		(.[] | "\(.ref)\t\(.class)\t\(.runs)\t\(.tokens)\t\(.usd | money)"),
		"",
		"class\tissues\tUS$ lowest\tmedian\thighest\ttokens lowest\tmedian\thighest",
		(group_by(.class) | sort_by(.[0].class as $class | [{small: 0, medium: 1, large: 2}[$class] // 3, $class])[]
		 | "\(.[0].class)\t\(length)\t\(map(.usd) | spread | map(money) | @tsv)\t\(map(.tokens) | spread | @tsv)")' \
		<<< "$closed"
	exit
fi

query='query($owner: String!, $name: String!, $endCursor: String) {
  repository(owner: $owner, name: $name) {
    nameWithOwner
    milestones(states: OPEN, first: 100) { nodes { number title description } }
    issues(states: OPEN, first: 100, after: $endCursor) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number
        title
        body
        authorAssociation
        milestone { title }
        parent { number repository { nameWithOwner } }
        subIssuesSummary { total }
        labels(first: 100) { nodes { name } } } } } }'

# prints a JSON object with the open milestones of the repository <owner>/<repo>, its open issues and what
# each one misses
read_repo() {
	local pages conf regex names exempt=
	pages=$(gh api graphql --paginate -f owner="${1%/*}" -f name="${1#*/}" -f query="$query") || return
	if [ "${1,,}" = "${here,,}" ]; then
		regex=$(project_conf exempt)
	else
		conf=$(gh_declared "$1") || return
		regex=$(project_value exempt <<< "$conf")
	fi
	if [ -n "$regex" ]; then
		names=$(jq -r '.data.repository.issues.nodes[].labels.nodes[].name' <<< "$pages") || return
		exempt=$(grep -E -- "$regex" <<< "$names")
		[ $? -le 1 ] || die "the exempt key of $1 is no extended regex"
	fi
	jq -s --arg exempt "$exempt" 'def clean: gsub("[[:cntrl:]]+"; " ");
		if length == 0 or any(.[]; .errors or .data.repository == null) then error("no repository") else . end
		| .[0].data.repository.nameWithOwner as $repo
		| ($exempt | split("\n")) as $exempt
		| {$repo,
		   milestones: [.[0].data.repository.milestones.nodes[] | .title |= clean],
		   issues: ([.[].data.repository.issues.nodes[]
		     | [.labels.nodes[].name] as $labels
		     | (.authorAssociation | IN("OWNER", "MEMBER", "COLLABORATOR")) as $trusted
		     | (any($labels[]; . == "epic") or .subIssuesSummary.total > 0
		        or ($trusted and (.title | startswith("Epic:")))) as $epic
		     | any($labels[]; . as $label | any($exempt[]; . == $label)) as $exempted
		     | {$repo, ref: "\($repo)#\(.number)", number, title: (.title | clean), body, labels: $labels, epic: $epic,
		        milestone: (.milestone | if . then .title | clean else null end),
		        parent: (.parent | if . then "\(.repository.nameWithOwner)#\(.number)" else null end),
		        misses: [(if .milestone or $exempted then empty else "milestone" end),
		          (if .parent or $epic or $exempted then empty else "parent" end),
		          (("severity", "complexity") as $kind
		           | if any($labels[]; startswith($kind + ": ")) then empty else $kind end),
		          (if any($labels[]; . == "triaged") then empty else "triaged" end)]}]
		     | sort_by(.number))}' <<< "$pages"
}

reads=
for repo in "${repos[@]}"; do
	one=$(read_repo "$repo") || die "$repo cannot be read"
	reads+=$one$'\n'
done
all=$(jq -cs . <<< "$reads") || die "the read cannot be joined"

# writes the field <field> of the issue <owner>/<repo> <number> as <value>
put() {
	local id
	case $3 in
		milestone) gh api -X PATCH "repos/$1/issues/$2" -F milestone="$4" ;;
		parent) id=$(gh api "repos/$1/issues/$2" --jq .id) &&
			gh api -X POST "repos/${4%#*}/issues/${4##*#}/sub_issues" -F sub_issue_id="$id" ;;
		triaged) gh api -X POST "repos/$1/issues/$2/labels" -f "labels[]=triaged" ;;
		*) gh api -X POST "repos/$1/issues/$2/labels" -f "labels[]=$3: $4" ;;
	esac > /dev/null
}

case $form in
gate)
	jq -r '[.[].issues[] | select(.misses != [])]
		| (.[] | "\(.ref) misses \(.misses | join(", ")): \(.title)"), "untriaged: \(length)"' <<< "$all" ||
		die "the gate cannot be printed"
	jq -e 'all(.[].issues[]; .misses == [])' <<< "$all" > /dev/null
	;;
packet)
	mkdir -p "$path" && dir=$(cd "$path" && pwd) || die "$path is no directory"
	count=$(jq '[.[].issues[] | select(.misses != [])] | length' <<< "$all")
	for ((i = 0; i * 25 < count; i++)); do
		file=$dir/triage-$((i + 1)).json
		jq --argjson i "$i" 'def cut($most): (. // "") | gsub("\r"; "")
				| if length > $most then .[:$most] + "\n[the text is cut here]" else . end | split("\n");
			. as $read
			| {issues: [[.[].issues[] | select(.misses != [])][$i * 25:($i + 1) * 25][]
			     | {issue: .ref, title, labels, milestone, parent, misses, body: (.body | cut(2000))}],
			   repositories: [$read[] | {repository: .repo,
			        milestones: [.milestones[] | {title, description: (.description | cut(500))}],
			        epics: [.issues[] | select(.epic) | {epic: .ref, title, milestone, body: (.body | cut(300))}]}]}' \
			<<< "$all" > "$file" || die "$file cannot be written"
		echo "$file"
	done
	;;
set)
	placed=$(jq -ce 'if type == "object" and has("result") then .result | if type == "string" then fromjson else . end
		else . end | .placements | arrays' "$path") || die "$path holds no placements"
	plan=$(jq -nc 'def scale: {severity: ["high", "medium", "low"],
				complexity: ["small", "medium", "large"]};
		input as $read
		| [$read[].issues[] | select(.misses != [])] as $named
		| [$read[].issues[] | select(.epic) | .ref] as $epics
		| input | group_by(.issue)[]
		| .[0] as $placement | length as $times
		| (first($named[] | select(.ref == $placement.issue)) // null) as $issue
		| if $issue == null then
		    {ref: ($placement.issue | tostring | gsub("[[:cntrl:]]+"; " ")),
		     refused: ["the issue, which the gate does not name"], writes: []}
		  elif $times > 1 then {ref: $issue.ref, refused: ["the issue, placed \($times) times"], writes: []}
		  else
		    first($read[] | select(.repo == $issue.repo)).milestones as $milestones
		    | [$issue.misses[] | select(. != "triaged") | . as $field | $placement[$field] | select(. != null) | . as $value
		       | (if $field == "milestone" then first($milestones[] | select(.title == $value) | .number) // null
		          elif $field == "parent" then first($epics[] | select(. == $value)) // null
		          else first(scale[$field][] | select(. == $value)) // null end) as $write
		       | {$field, $write, shown: ($value | tojson)}] as $values
		    | {ref: $issue.ref, writes: [$values[] | select(.write != null) | [.field, .write]],
		       refused: [$values[] | select(.write == null) | "\(.field) \(.shown)"],
		       triage: any($issue.misses[]; . == "triaged"), left: ($issue.misses - ["triaged"] | length)}
		  end' <<< "$all"$'\n'"$placed") || die "$path holds a placement that cannot be read"
	status=0
	while IFS= read -r entry; do
		[ -n "$entry" ] || continue
		ref=$(jq -r .ref <<< "$entry")
		wrote=() failed=()
		while IFS=$'\t' read -r field value; do
			if put "${ref%#*}" "${ref##*#}" "$field" "$value"; then wrote+=("$field"); else failed+=("$field"); fi
		done < <(jq -r '.writes[] | @tsv' <<< "$entry")
		if [ "$(jq .triage <<< "$entry")" = true ] && [ ${#wrote[@]} -eq "$(jq .left <<< "$entry")" ]; then
			if put "${ref%#*}" "${ref##*#}" triaged; then wrote+=(triaged); else failed+=(triaged); fi
		fi
		jq -r --arg wrote "${wrote[*]}" --arg failed "${failed[*]}" '"\(.ref): " + ([
				($wrote | select(. != "") | "wrote \(gsub(" "; ", "))"), (.refused[] | "refused \(.)"),
				($failed | select(. != "") | "failed to write \(gsub(" "; ", "))")]
			| if . == [] then "nothing written" else join("; ") end)' <<< "$entry"
		[ ${#failed[@]} -eq 0 ] && [ "$(jq '.refused | length' <<< "$entry")" -eq 0 ] || status=1
	done <<< "$plan"
	exit "$status"
	;;
esac

