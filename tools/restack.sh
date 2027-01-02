#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Moves the open pull request <N> onto the present head of its base, and with it each open pull request
# stacked on it, in that order, the chain read from the bases GitHub holds.
# Each branch keeps the commits above the old head of its base: the highest commit it holds of a head
# that its base, or a base the pull request had before, the default branch aside, had: the present one
# and those its pull requests merged with or had before a force push. A pull request on the default
# branch that had no other base, or holds the commit the merge of one put there, keeps those above its
# merge base with it. Where a branch holds no such head the run stops before it moves anything, and takes
# <pr>=<old head> in its place. It rebases in the worktree restack-<N>, which a conflict leaves for the
# resolution and a next run goes on from, and says of each branch whether its patch is the same. It pushes
# nothing and writes nothing to GitHub: it moves each local branch of the chain that holds nothing past its
# old head and that no worktree has checked out, and prints the pushes, each to run as a command of its own.
# It names each other local branch that keeps a commit a push drops, since rewrite-guard.sh refuses that push,
# a pull request from a fork, which is left to its author, and one whose patch its base took whole, which gets
# no push, since that would leave it empty.
#
# Usage: bash tools/restack.sh <owner>/<repo> <N> [<pr>=<old head>]... <token file>

die() { echo "restack: $*"; exit 1; }
usage() {
	echo "usage: $0 <owner>/<repo> <N> [<pr>=<old head>]... <token file>" >&2
	exit 2
}

[[ $# -gt 2 && $1 =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $2 =~ ^[0-9]+$ ]] || usage
token=${!#}
set -- "${@:1:$#-1}"
repo=$1 N=$2
shift 2
declare -A given
for arg; do
	[[ $arg =~ ^([0-9]+)=([0-9a-f]{7,40})$ ]] || usage
	given[${BASH_REMATCH[1]}]=${BASH_REMATCH[2]}
done

dir=$(dirname "$(readlink -f "$0")")
. "$dir/checks/project.sh"
project_token "$token"
origin=$(project_repo .)
[ "${origin,,}" = "${repo,,}" ] || die "origin of this checkout is not $repo"

# the default branch, then each open pull request with the bases it had before
listing=$(gh api graphql --paginate -f owner="${repo%/*}" -f name="${repo#*/}" -f query='
	query($owner: String!, $name: String!, $endCursor: String) {
		repository(owner: $owner, name: $name) {
			defaultBranchRef { name }
			pullRequests(states: OPEN, first: 100, after: $endCursor) {
				pageInfo { hasNextPage endCursor }
				nodes {
					number headRefName headRefOid baseRefName isCrossRepository
					timelineItems(last: 20, itemTypes: [BASE_REF_CHANGED_EVENT, AUTOMATIC_BASE_CHANGE_SUCCEEDED_EVENT]) {
						nodes {
							... on BaseRefChangedEvent { previousRefName }
							... on AutomaticBaseChangeSucceededEvent { oldBase }
						}
					}
				}
			}
		}
	}' --jq '.data.repository | "T\t\(.defaultBranchRef.name)", (.pullRequests.nodes[] |
		"P\t\(.number)\t\(.headRefName)\t\(.headRefOid)\t\(.baseRefName)\t\(.isCrossRepository)\t" +
		([.timelineItems.nodes[] | .previousRefName // .oldBase // empty] | join(" ")))') ||
	die "GitHub did not answer for the open pull requests of $repo"

declare -A branch head base fork before
open=()
while IFS=$'\t' read -r kind n b h onto cross prev; do
	[ "$kind" = T ] && { trunk=$n; continue; }
	open+=("$n")
	branch[$n]=$b head[$n]=$h base[$n]=$onto fork[$n]=$cross before[$n]=$prev
done <<< "$listing"
[ -n "${head[$N]}" ] || die "#$N is no open pull request of $repo"
[ "${fork[$N]}" = false ] || die "#$N comes from a fork, whose author moves it"

declare -A parent
chain=("$N")
for ((i = 0; i < ${#chain[@]}; i++)); do
	p=${chain[i]}
	for k in "${open[@]}"; do
		[[ ${base[$k]} = "${branch[$p]}" && " ${chain[*]} " != *" $k "* ]] || continue
		[ "${fork[$k]}" = false ] || { echo "restack: #$k ${branch[$k]} comes from a fork, whose author moves it"; continue; }
		chain+=("$k")
		parent[$k]=$p
	done
done

main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')
tree=$main/scratch/wt/restack-$N
trunk_ref=refs/remotes/origin/$trunk
git fetch -q origin "+refs/heads/$trunk:$trunk_ref" || die "cannot fetch $trunk"

# the commit <sha>, fetched where the checkout lacks it
have() {
	git cat-file -e "$1^{commit}" 2> /dev/null || git fetch -q origin "$1" || die "cannot fetch $1"
}

# a line for each head the pull requests of the branch <ref> had, and one for each commit a merge of one put
heads() {
	gh api graphql -f owner="${repo%/*}" -f name="${repo#*/}" -f ref="$1" -f query='
		query($owner: String!, $name: String!, $ref: String!) {
			repository(owner: $owner, name: $name) {
				pullRequests(headRefName: $ref, last: 100) {
					nodes {
						headRefOid isCrossRepository merged mergeCommit { oid }
						timelineItems(last: 100, itemTypes: [HEAD_REF_FORCE_PUSHED_EVENT]) {
							nodes { ... on HeadRefForcePushedEvent { beforeCommit { oid } } }
						}
					}
				}
			}
		}' --jq '.data.repository.pullRequests.nodes[] | select(.isCrossRepository | not) |
			"head \(.headRefOid)", (.timelineItems.nodes[] | "head \(.beforeCommit.oid // empty)"),
			(select(.merged) | "merge \(.mergeCommit.oid // empty)")'
}

# sets old[<pr>], the commit the pull request's own commits start above; <now> is its base's present head
old_base() {
	local p=$1 now=$2 h=${head[$1]} ref found kind sha m c n least= merged= past= refs=() tips=() candidates=()
	if [ -n "${given[$p]}" ]; then
		have "${given[$p]}"
		git merge-base --is-ancestor "${given[$p]}" "$h" || die "#$p does not hold ${given[$p]}"
		old[$p]=$(git rev-parse "${given[$p]}^{commit}")
		return
	fi
	for ref in ${before[$p]} "${base[$p]}"; do
		[ "$ref" = "$trunk" ] || refs+=("$ref")
	done
	[ "${base[$p]}" = "$trunk" ] || tips=("$now")
	for ref in "${refs[@]}"; do
		found=$(heads "$ref") || die "GitHub did not answer for the pull requests of $ref"
		while read -r kind sha; do
			case $kind in
			head) [ -z "$sha" ] || tips+=("$sha") ;;
			merge) merged+=" $sha" ;;
			esac
		done <<< "$found"
	done
	# a merge base on the default branch is no commit of the base's own, unless the base held it as a head
	for sha in "${tips[@]}"; do
		have "$sha"
		m=$(git merge-base "$h" "$sha") || continue
		if [ "$m" = "$sha" ] || ! git merge-base --is-ancestor "$m" "$trunk_ref"; then
			candidates+=("$m")
		fi
	done
	for c in $merged; do
		git merge-base --is-ancestor "$c" "$h" 2> /dev/null && past=1
	done
	if [ "${base[$p]}" = "$trunk" ] && { [ ${#refs[@]} -eq 0 ] || [ -n "$past" ]; }; then
		candidates+=("$(git merge-base "$h" "$trunk_ref")")
	fi
	old[$p]=
	for c in "${candidates[@]}"; do
		n=$(git rev-list --count "$c..$h")
		[ -n "$least" ] && [ "$n" -ge "$least" ] || { old[$p]=$c least=$n; }
	done
	[ -n "${old[$p]}" ] || die "the old head of the base of #$p ${branch[$p]} cannot be read, so nothing moved:" \
		"run it again with $p=<old head>, the commit its own commits start above"
}

# the state a run that stopped left: the head its chain's base had, then a line of pr, head and, once
# rebased, new head, the last line of a pr holding
state=
[ ! -d "$tree" ] || state=$(git -C "$tree" rev-parse --absolute-git-dir)/restack
declare -A was new_of
now=
if [ -f "$state" ]; then
	while read -r p h n; do
		[ "$p" = now ] && { now=$h; continue; }
		was[$p]=$h new_of[$p]=$n
	done < "$state"
fi

# a run that goes on keeps the base head the stopped one started on, so no branch is rebased twice
if [ -z "$now" ] && [ "${base[$N]}" = "$trunk" ]; then
	now=$(git rev-parse "$trunk_ref")
elif [ -z "$now" ]; then
	git fetch -q origin "refs/heads/${base[$N]}" 2> /dev/null || die "#$N is based on ${base[$N]}, which is no branch: retarget it first"
	now=$(git rev-parse FETCH_HEAD)
fi
declare -A old new
for p in "${chain[@]}"; do
	have "${head[$p]}"
	old_base "$p" "$([ "$p" = "$N" ] && echo "$now" || echo "${head[${parent[$p]}]}")"
done

echo "restack: the chain of #$N, each branch at its head, with the commit its own commits start above"
for p in "${chain[@]}"; do
	echo "  #$p ${branch[$p]} ${head[$p]} above ${old[$p]}, on ${base[$p]}"
done

rebasing() { [ -d "$(git -C "$tree" rev-parse --path-format=absolute --git-path rebase-merge)" ]; }

conflict() {
	echo "restack: conflict on #$1 ${branch[$1]} at $(git -C "$tree" log -1 --format='%H %s' REBASE_HEAD):"
	git -C "$tree" diff --name-only --diff-filter=U | sed 's/^/  /'
	echo "resolve it in $tree, git add each file, git rebase --continue, and run this again"
	exit 1
}

declare -A onto_of
for p in "${chain[@]}"; do
	[ "$p" = "$N" ] && onto=$now || onto=${new[${parent[$p]}]}
	onto_of[$p]=$onto
	if [ -n "${was[$p]}" ]; then
		[ "${was[$p]}" = "${head[$p]}" ] ||
			die "#$p moved on GitHub since the run that stopped: remove $tree and run this again"
		new[$p]=${new_of[$p]}
		if [ -z "${new[$p]}" ]; then
			rebasing && conflict "$p"
			# an aborted rebase leaves the old head, and is made again
			at=$(git -C "$tree" rev-parse HEAD)
			if [ "$at" != "${head[$p]}" ] && git -C "$tree" merge-base --is-ancestor "$onto" "$at"; then
				new[$p]=$at
				echo "$p ${head[$p]} $at" >> "$state"
			fi
		fi
	elif [ "$onto" = "${old[$p]}" ]; then
		new[$p]=${head[$p]}
	fi
	[ -z "${new[$p]}" ] || continue
	if [ ! -f "$state" ]; then
		out=$(bash "$dir/worktree.sh" add "$tree" "$onto" 2>&1) || die "$out"
		state=$(git -C "$tree" rev-parse --absolute-git-dir)/restack
		echo "now $now" > "$state"
	fi
	# at the old head before the state names the branch, so a rebase git refuses to start is made again too
	out=$(git -C "$tree" checkout -q --detach "${head[$p]}" 2>&1) || die "git checkout of #$p failed: $out"
	echo "$p ${head[$p]}" >> "$state"
	if ! out=$(git -C "$tree" -c rebase.updateRefs=false rebase --onto "$onto" "${old[$p]}" 2>&1); then
		rebasing && conflict "$p"
		die "git rebase of #$p failed: $out"
	fi
	new[$p]=$(git -C "$tree" rev-parse HEAD)
	echo "$p ${head[$p]} ${new[$p]}" >> "$state"
done

# the comparison of the merged skill, section 3
patch_of() { git diff --no-ext-diff --no-textconv --no-color "$1..$2" | git patch-id; }

pushes=()
for p in "${chain[@]}"; do
	b=${branch[$p]}
	if [ "${new[$p]}" = "${head[$p]}" ]; then
		echo "#$p $b: on its base already, nothing to push"
		continue
	fi
	if [ "${new[$p]}" = "${onto_of[$p]}" ]; then
		echo "#$p $b: its base holds all of its patch, so a push would leave it no commit: close it"
		continue
	fi
	pushes+=("$p")
	if [ "$(patch_of "${old[$p]}" "${head[$p]}")" = "$(patch_of "${onto_of[$p]}" "${new[$p]}")" ]; then
		echo "#$p $b: the same patch"
	else
		echo "#$p $b: the patch differs:"
		git range-diff --no-color --creation-factor=100 "${old[$p]}..${head[$p]}" "${onto_of[$p]}..${new[$p]}"
	fi
	# a local copy that holds nothing of its own, which rewrite-guard.sh would read; git refuses to move
	# one a worktree holds
	if git merge-base --is-ancestor "refs/heads/$b" "${head[$p]}" 2> /dev/null &&
		[ -z "$(git for-each-ref --format='%(worktreepath)' "refs/heads/$b")" ] &&
		git branch -qf "$b" "${new[$p]}" 2> /dev/null; then
		echo "moved the local branch $b to ${new[$p]}"
	fi
done

# the local branches rewrite-guard.sh will name, each with the pushes that drop what it keeps
declare -A keeps
for p in "${pushes[@]}"; do
	for b in $(git rev-list "${head[$p]}" --not "${new[$p]}" "$trunk_ref" -- | sed 's/^/--contains=/' |
		xargs -r git for-each-ref --format='%(refname:short)' refs/heads); do
		[ "$b" = "${branch[$p]}" ] || [[ "${keeps[$b]} " == *" ${branch[$p]} "* ]] || keeps[$b]+=" ${branch[$p]}"
	done
done
for b in "${!keeps[@]}"; do
	at=$(git for-each-ref --format='%(worktreepath)' "refs/heads/$b")
	echo "kept: the local branch $b${at:+, checked out at $at,} holds commits dropped by the push of${keeps[$b]}"
done | sort

[ ${#pushes[@]} -eq 0 ] || echo "push, each as a command of its own:"
for p in "${pushes[@]}"; do
	b=${branch[$p]}
	echo "git push origin ${new[$p]}:refs/heads/$b --force-with-lease=refs/heads/$b:${head[$p]}"
done

# the worktree a run made; a submodule the rebases moved past is filled again, or rm reads it as a change
[ ! -f "$state" ] || { git -C "$tree" -c protocol.file.allow=always submodule --quiet update &&
	bash "$dir/worktree.sh" rm "$tree"; }

