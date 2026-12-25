#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints, for each repository that mounts the harness or a layer of it, the commit its mount points at on
# its default branch and how many commits of the latest release of what it mounts that commit lacks, and
# names one that carries no mount of the harness there: each one behind takes a bump to that release (the
# merged skill, section 5), and a repository that carries the harness otherwise holds a copy, which no
# bump moves. The repositories are the one whose checkout mounts the harness, a layer's where the project
# mounts the harness through one, those the repos key of its .agents/harness.conf names and those a line
# of HARNESS_MOUNTS in the machine's environment names, the private ones the public tree cannot name. An
# entry of the key or of HARNESS_MOUNTS is <owner>/<name>, one repository, or <owner> alone, each
# repository of that owner that the token reads, is not archived and whose .gitmodules on its default
# branch mounts the harness or a layer; one that mounts neither is not named for it. A layer is a
# repository an owner lists that mounts the harness and whose .agents/harness.conf there says layer=yes:
# a mount of it is compared with its own latest release, and not with the harness's. Exits 1 when the
# harness has no release, an owner's repositories are not listed whole, or a repository is behind,
# carries no mount or mounts a layer whose release is not read, 0 when each points at the latest release.
# It counts, beside them, the commits of the harness's trunk past its release, which the next one
# carries.
#
# Usage: bash tools/mounts.sh <file that holds the token>

set -o pipefail

[ $# -eq 1 ] || { echo "usage: $0 <token file>" >&2; exit 2; }

GH_TOKEN=$(cat "$1" 2> /dev/null)
export GH_TOKEN

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"

harness=$(project_repo "$(harness_root)")
super=$(git -C "$(harness_root)" rev-parse --show-superproject-working-tree 2> /dev/null)
trunk=$(gh api "repos/$harness" --jq .default_branch) || exit 1
release=$(gh api "repos/$harness/releases/latest" --jq .tag_name 2> /dev/null) || release=
[ -n "$release" ] || { echo "mounts: $harness has no release, which a mount pins"; exit 1; }
tip=$(gh api "repos/$harness/commits/$release" --jq .sha) || exit 1
past=$(gh api "repos/$harness/compare/$tip...$trunk" --jq .ahead_by) || exit 1
[ "$past" -eq 0 ] || echo "mounts: $harness's $trunk is ahead of $release by $past, which the next release carries"

# a line for each repository of <owner> that is not archived and has a .gitmodules on its default branch,
# its name, that file and its .agents/harness.conf, the files in base64; fails where GitHub does not answer
# the list whole
owned() {
	gh api graphql --paginate -f owner="$1" -f query='query($owner: String!, $endCursor: String) {
		repositoryOwner(login: $owner) {
			repositories(first: 100, after: $endCursor, isArchived: false, ownerAffiliations: OWNER, orderBy: {field: NAME, direction: ASC}) {
				nodes {
					nameWithOwner
					modules: object(expression: "HEAD:.gitmodules") { ... on Blob { text } }
					conf: object(expression: "HEAD:.agents/harness.conf") { ... on Blob { text } }
				}
				pageInfo { hasNextPage endCursor }
			}
		}
	}' --jq '.data.repositoryOwner.repositories.nodes[] |
		select((.modules.text // "") != "") |
		"\(.nameWithOwner) \(.modules.text | @base64) \(.conf.text // "" | @base64)"'
}

# the name and the harness.conf of each line of owned on stdin whose .gitmodules mounts one of the
# repositories <upstream>...
mounting() {
	local repo text conf upstream
	while read -r repo text conf; do
		base64 -d <<< "$text" > "$modules"
		for upstream; do
			! gitmodules_path "$upstream" -f "$modules" > /dev/null || { echo "$repo $conf"; break; }
		done
	done
}

status=0
modules=$(mktemp)
entries=$({ [ -z "$super" ] || { project_repo "$super"; project_conf repos "$super" | tr ' ' '\n'; }
	printf '%s\n' "$HARNESS_MOUNTS"; } | awk 'NF { print $1 }')

declare -A lists
for owner in $(awk '!/\// && !seen[tolower($0)]++' <<< "$entries"); do
	lists[${owner,,}]=$(owned "$owner") || { echo "mounts: the repositories of $owner are not listed whole"; status=1; }
done

# the latest release of each repository a mount is of, its tag and its commit
declare -A latest=([$harness]="$release $tip")
layers=()
while read -r repo conf; do
	[ "$(base64 -d <<< "$conf" | project_value layer)" = yes ] || continue
	layers+=("$repo")
	release=$(gh api "repos/$repo/releases/latest" --jq .tag_name 2> /dev/null) &&
		tip=$(gh api "repos/$repo/commits/$release" --jq .sha) && latest[$repo]="$release $tip"
done < <(printf '%s\n' "${lists[@]}" | mounting "$harness")

for repo in $(for entry in $entries; do
		[[ $entry == */* ]] && { echo "$entry"; continue; }
		mounting "$harness" "${layers[@]}" <<< "${lists[${entry,,}]}"
	done | awk '!seen[tolower($1)]++ { print $1 }'); do
	branch=$(gh api "repos/$repo" --jq .default_branch) || { echo "mounts: $repo cannot be read"; status=1; continue; }
	gh api "repos/$repo/contents/.gitmodules?ref=$branch" --jq .content 2> /dev/null | base64 -d > "$modules" 2> /dev/null
	for upstream in "$harness" "${layers[@]}"; do
		path=$(gitmodules_path "$upstream" -f "$modules") && break
	done
	pin=
	[ -z "$path" ] || pin=$(gh api "repos/$repo/contents/$path?ref=$branch" --jq 'select(.type == "submodule") | .sha' 2> /dev/null)
	read -r release tip <<< "${latest[$upstream]}"
	if [ -z "$pin" ]; then
		echo "mounts: $repo carries no mount of $harness on $branch"
		status=1
	elif [ -z "$tip" ]; then
		echo "mounts: $repo $path at ${pin:0:7}, and the latest release of $upstream is not read"
		status=1
	elif [ "$pin" = "$tip" ]; then
		echo "mounts: $repo $path at ${pin:0:7}, $upstream's release $release"
	else
		read -r how lacks < <(gh api "repos/$upstream/compare/$pin...$tip" --jq '"\(.status) \(.ahead_by)"' 2> /dev/null)
		if [ "$how" = ahead ]; then
			echo "mounts: $repo $path at ${pin:0:7}, behind $upstream's release $release by $lacks"
		else
			echo "mounts: $repo $path at ${pin:0:7}, which $upstream's release $release does not hold"
		fi
		status=1
	fi
done
rm -f "$modules"
exit $status

