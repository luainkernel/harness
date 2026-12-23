#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints, for each repository that mounts the harness, the commit its mount points at on its default
# branch and how many commits of the harness's latest release that commit lacks, and names one that
# carries no mount of the harness there: each one behind takes a bump to that release (the merged skill,
# section 5), and a
# repository that carries the harness otherwise holds a copy, which no bump moves. The repositories
# are the one whose checkout mounts the harness, a layer's where the project mounts the harness through
# one, those the repos key of its .agents/harness.conf names and those a line <owner>/<name> of
# HARNESS_MOUNTS in the machine's environment names, the private ones the public tree cannot name. Exits 1 when the
# harness has no release, or one is behind or carries no mount, 0 when each points at the latest release.
# It counts, beside them, the commits of the trunk past that release, which the next one carries.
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

# the path at which the .gitmodules of <repo> at <branch> mounts the harness, by the URL it names
mounted() {
	local modules name
	modules=$(mktemp)
	gh api "repos/$1/contents/.gitmodules?ref=$2" --jq .content 2> /dev/null | base64 -d > "$modules" 2> /dev/null
	name=$(git config -f "$modules" --get-regexp '^submodule\..*\.url$' 2> /dev/null |
		awk -v harness="$harness" '{ url = tolower($2); sub(/\.git$/, "", url) }
		url ~ "[/:]" tolower(harness) "$" { sub(/^submodule\./, "", $1); sub(/\.url$/, "", $1); print $1; exit }')
	[ -n "$name" ] && git config -f "$modules" "submodule.$name.path"
	rm -f "$modules"
}

status=0
for repo in $({ [ -z "$super" ] || { project_repo "$super"; project_conf repos "$super" | tr ' ' '\n'; }
		printf '%s\n' "$HARNESS_MOUNTS"; } | awk 'NF && !seen[tolower($1)]++ { print $1 }'); do
	branch=$(gh api "repos/$repo" --jq .default_branch) || { echo "mounts: $repo cannot be read"; status=1; continue; }
	path=$(mounted "$repo" "$branch")
	pin=
	[ -z "$path" ] || pin=$(gh api "repos/$repo/contents/$path?ref=$branch" --jq 'select(.type == "submodule") | .sha' 2> /dev/null)
	if [ -z "$pin" ]; then
		echo "mounts: $repo carries no mount of $harness on $branch"
		status=1
	elif [ "$pin" = "$tip" ]; then
		echo "mounts: $repo $path at ${pin:0:7}, $harness's release $release"
	else
		read -r how lacks < <(gh api "repos/$harness/compare/$pin...$tip" --jq '"\(.status) \(.ahead_by)"' 2> /dev/null)
		if [ "$how" = ahead ]; then
			echo "mounts: $repo $path at ${pin:0:7}, behind $harness's release $release by $lacks"
		else
			echo "mounts: $repo $path at ${pin:0:7}, which $harness's release $release does not hold"
		fi
		status=1
	fi
done
exit $status

