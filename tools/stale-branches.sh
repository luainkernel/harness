#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints, for each repository, the branches a merge left on GitHub. A branch
# that `tools/write.sh delete-branch` would take is named with the pull request the route takes it on,
# merged or closed: its tip is that pull request's head, and the pull request merged, or the account gh
# is authenticated as opened it. After them, as kept, a branch pushed past the head of its last pull
# request, one with no pull request, with the date of its last commit, one whose closed pull request
# another account opened, and one whose name the route does not take. The default branch and the head
# or base of an open pull request are left unnamed; a fork's pull request names no branch here. It reads
# only, a request a page. A repository GitHub does not answer for is named, the next is read, and the
# script exits 1. Where several closed pull requests had the tip as their head, the newest one the route takes
# is named, even where a later one does not qualify.
#
# Usage: bash tools/stale-branches.sh <owner>/<repo>... <token file>

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"

usage() {
	echo "usage: $0 <owner>/<repo>... <token file>" >&2
	exit 2
}

[ $# -gt 1 ] || usage
project_token "${!#}"
set -- "${@:1:$#-1}"
for repo; do
	[[ $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || usage
done

me=$(gh api user --jq .login) || { echo "stale-branches: GitHub did not answer for the posting account"; exit 1; }

# the branches of <repo> with its name and default branch as GitHub spells them, then its pull requests
listing() {
	gh api graphql --paginate -f owner="${1%/*}" -f name="${1#*/}" -f query='
		query($owner: String!, $name: String!, $endCursor: String) {
			repository(owner: $owner, name: $name) {
				nameWithOwner
				defaultBranchRef { name }
				refs(refPrefix: "refs/heads/", first: 100, after: $endCursor) {
					pageInfo { hasNextPage endCursor }
					nodes { name target { oid ... on Commit { committedDate } } }
				}
			}
		}' --jq '.data.repository | "R\t\(.nameWithOwner)\t\(.defaultBranchRef.name)",
			(.refs.nodes[] | "B\t\(.name)\t\(.target.oid)\t\(.target.committedDate)")' &&
	gh api --paginate "repos/$1/pulls?state=all&per_page=100" \
		--jq '.[] | "P\t\(.number)\t\(.state)\t\(.merged_at != null)\t\(.head.repo.full_name)\t\(.head.ref)\t\(.head.sha)\t\(.base.ref)\t\(.user.login)"'
}

# a line for each branch of the listing the route takes, then one for each it keeps; the route takes a
# branch on any closed pull request of it that qualifies, not the last alone
verdicts() {
	awk -F '\t' -v me="$me" '
	$1 == "R" { repo = $2; trunk = $3 }
	$1 == "B" { order[++n] = $2; tip[$2] = $3; date[$2] = $4 }
	$1 == "P" && $3 == "open" {
		held[$8] = 1
		if ($5 == repo) held[$6] = 1
	}
	$1 == "P" && $3 != "open" && $5 == repo {
		if ($2 + 0 > last[$6]) { last[$6] = $2 + 0; head[$6] = $7 }
		if ($7 == tip[$6] && ($4 == "true" || $9 == me) && $2 + 0 > taken[$6]) {
			taken[$6] = $2 + 0; how[$6] = $4 == "true" ? "merged" : "closed"
		}
	}
	END {
		for (i = 1; i <= n; i++) {
			b = order[i]
			if (b == trunk || b in held) continue
			# the names write/delete-branch.sh takes
			if (b in taken && b ~ /^[A-Za-z0-9_.+\/-]+$/) { print repo " " b ": #" taken[b] " " how[b]; continue }
			if (b in taken) why = "a name delete-branch does not take, #" taken[b] " " how[b]
			else if (!(b in last)) why = "no pull request, last commit " date[b]
			else if (head[b] != tip[b]) why = "pushed past the head of #" last[b]
			else why = "another account opened #" last[b]
			kept[++k] = repo " " b ": kept, " why
		}
		for (i = 1; i <= k; i++) print kept[i]
	}'
}

status=0
for repo; do
	# the whole listing first, so a page that fails midway is no shorter list
	found=$(listing "$repo") || { echo "stale-branches: $repo: GitHub did not answer"; status=1; continue; }
	verdicts <<< "$found"
done
exit $status

