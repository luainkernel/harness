#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# What the reader of a decision reads, gathered once by the machine, so its search costs it no token and
# misses nothing a script can list. For each decision <ID> of the items of
# <directory>, the session's, it writes <directory>/read/<ID>-<sum>.md, the sum the one of the item as it
# stands (tools/checks/decision-read.sh), which holds the item, the checkout and the answers the session
# has, decisions-respondidas.txt, and <ID>-<sum>.github.md beside it, which holds, of the repositories of
# the checkouts and of those the item names: each issue and pull request it names, with its comments and,
# of a pull request, its diff; the issues and pull requests that name one of the first files it names, with
# the answers their bodies hold; the open pull requests with the files each changes; and each comment that
# holds an answer of the maintainer's, "D<n> answered" or an `Update:`. Then prints the call that launches
# the reader over them. Exits 1, writing nothing of a decision, where GitHub does not answer: what was not
# searched is not said to be; and where no read of it is due (decision-read.sh).
#
# Usage: bash tools/decision-packet.sh <directory> <ID>[,<ID>...] [<checkout>...] <token file>   (default checkout: this one)

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"
. "$(dirname "$(readlink -f "$0")")/checks/reader-runs.sh"

usage() {
	echo "usage: $0 <directory of the session, which holds decisions-items.txt> <ID>[,<ID>...] [<checkout>...] <token file>" >&2
	exit 2
}
[ $# -ge 3 ] || usage
project_token "${!#}"
set -- "${@:1:$#-1}"
tools=$(dirname "$(readlink -f "$0")")
dir=${1%/}
ids=${2//,/ }
[ -n "$ids" ] && [ -f "$dir/decisions-items.txt" ] || usage
shift 2
[ $# -gt 0 ] || set -- .

checkouts=()
repos=()
for checkout; do
	checkouts+=("$(git -C "$checkout" rev-parse --show-toplevel)") || exit 1
	repos+=("$(project_repo "$checkout")")
done

# how much of a comment, an answer and a diff the reader is handed, in characters; a body is handed whole,
# since its `Update:` lines end it
COMMENT=4000
ANSWER=1000
DIFF=40000
# the files of an item searched for: GitHub's search answers 30 calls a minute
FILES=5
# a line or a text that holds an answer, as jq's test reads one
ANSWERED='D[0-9]+ answered|answered by the maintainer|(^|\\n)Update:'

# the issue or pull request <number> of <repo>: its title, state, body, comments and, of a pull request, its diff
thread() {
	local head diff
	echo "## $1#$2"
	if ! head=$(gh api "repos/$1/issues/$2" \
		-q "\"\(if .pull_request then \"pull request\" else \"issue\" end), \(.state): \(.title)\n\n\(.body // \"\")\n\"" 2>&1); then
		# a number that is no issue of the repository is no failure of the search
		grep -q 'HTTP 404' <<< "$head" || return 1
		echo "no such issue or pull request"
		return 0
	fi
	echo "$head"
	gh api --paginate "repos/$1/issues/$2/comments?per_page=100" -q ".[] | \"### comment, \(.created_at)\n\n\(.body[0:$COMMENT])\n\"" ||
		return 1
	[ "$(gh api "repos/$1/issues/$2" -q '.pull_request != null')" = true ] || return 0
	# read whole before it is cut, since gh fails where its reader stops early
	if ! diff=$(gh api "repos/$1/pulls/$2" -H 'Accept: application/vnd.github.diff' 2>&1); then
		grep -q 'HTTP 406' <<< "$diff" || return 1
		diff="past the size GitHub gives a diff at"
	fi
	printf '### diff\n%s\n' "${diff:0:$DIFF}"
}

# the open pull requests of <repo>, each with the files it changes
pulls() {
	local listed
	echo "## Open pull requests of $1"
	listed=$(gh api --paginate "repos/$1/pulls?state=open&per_page=100" -q '.[] | "\(.number) \(.title)"') || return 1
	[ -z "$listed" ] || cut -d' ' -f1 <<< "$listed" |
		REPO=$1 xargs -P 8 -I {} bash -c 'files=$(gh api --paginate "repos/$REPO/pulls/{}/files?per_page=100" -q ".[].filename") || exit 255
			echo "#{}: ${files//$'\''\n'\''/ }"' | sort -t'#' -k2 -n |
		LISTED=$listed awk -F': ' 'BEGIN { n = split(ENVIRON["LISTED"], l, "\n"); for (i = 1; i <= n; i++) { split(l[i], w, " "); title["#" w[1]] = substr(l[i], length(w[1]) + 2) } }
			{ print $1 " " title[$1] "\n  " $2 }'
}

# what GitHub says of <item>
github() {
	local text=$1 named repo ref file
	named=$(grep -oE '([[:alnum:]_.-]+/[[:alnum:]_.-]+)?#[0-9]+' <<< "$text" | sed "s|^#|${repos[0]}#|" | sort -u)
	for ref in $named; do
		thread "${ref%#*}" "${ref#*#}" || return 1
	done
	for repo in $(printf '%s\n' "${repos[@]}" $named | sed 's/#.*//' | sort -u); do
		for file in $(grep -oE '[[:alnum:]_.-]+(/[[:alnum:]_.-]+)+|[[:alnum:]_-]+\.(sh|js|lua|c|h|md)' <<< "$text" | sort -u | head -n $FILES); do
			echo "## Issues and pull requests of $repo that name $file"
			gh api "search/issues?q=repo:$repo+%22$file%22&per_page=20" \
				-q ".items[] | \"#\(.number) \(.state): \(.title)\", (.body // \"\" | split(\"\n\")[] | select(test(\"$ANSWERED\")) | \"  \(.[0:$ANSWER])\")" || return 1
		done
		pulls "$repo" || return 1
		echo "## Answers given on $repo"
		gh api --paginate "repos/$repo/issues/comments?per_page=100" \
			-q ".[] | select(.body | test(\"$ANSWERED\")) | \"### #\(.issue_url | split(\"/\") | last), \(.created_at)\n\n\(.body[0:$ANSWER])\n\"" || return 1
	done
}

mkdir -p "$dir/read" || exit 1
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
packets=()
for id in $ids; do
	text=$(bash "$tools/checks/decision-read.sh" --item "$dir/decisions-items.txt" "$id")
	[ -n "$text" ] || { echo "decision-packet: no item $id in $dir/decisions-items.txt" >&2; exit 1; }
	why=$(bash "$tools/checks/decision-read.sh" --due "$dir/decisions-items.txt" "$(session_transcript)" "$id") ||
		{ echo "decision-packet: $why" >&2; exit 1; }
	packet=$dir/read/$id-$(bash "$tools/checks/decision-read.sh" --sum "$dir/decisions-items.txt" "$id")
	github "$text" > "$tmp/github" ||
		{ echo "decision-packet: GitHub did not answer, so $id has no packet: run it again when it does" >&2; exit 1; }
	mv "$tmp/github" "$packet.github.md"
	{
		echo "# The decision to read"
		echo
		printf '%s\n' "$text"
		echo
		echo "# Where to search"
		echo
		printf 'The checkout: %s\n' "${checkouts[@]}"
		[ -f "$dir/decisions-respondidas.txt" ] && echo "The answers the session has: $dir/decisions-respondidas.txt"
		echo "What GitHub says: $packet.github.md"
	} > "$packet.md"
	packets+=("\"$packet.md\"")
done
printf 'Workflow({scriptPath: "%s/decision-read.js", args: {packets: [%s]}})\n' "$tools" "$(IFS=,; echo "${packets[*]}")"

