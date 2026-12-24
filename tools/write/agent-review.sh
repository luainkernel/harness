#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sets the agent-review status, which merge-guard.sh reads, on the commit <sha> of the repository
# <owner>/<repo>, and only on the record of an agent's review that passed it. A head passes when the
# newest reviewer at high effort or above, the agent a workflow labels review:<pr or branch> as review.js
# labels its Review phase, alone or nested in implement-issue, of a tip whose tree is the head's returned
# ready, with one shape holding the rule its fit names and no mechanism kept without a source unless
# its run's replaces names smallest (review.js). A run is of the repository its record names in args.github.
# Where no such reviewer read the head's tree, the head of a pull request passes on the newest such reviewer
# of that pull request the ceiling did not stop, whatever it returned, when the head changes at most 20 lines
# of its tip and a comment of the posting account on it names the head: the fix of what that review found,
# which the session proves, merges without a second review.
# Its answer is read in its run's journal, before a reader of the body sets the run's ready to false,
# since the body is held to its reader as it opens, and its effort in its transcript, both under Claude
# Code's projects directory. The commit a rebase merge put
# on the trunk passes when a reviewer so returned the head of the pull request it merged, or that pull
# request merged on its proof (the merged skill, sections 0 and 5). The session runs it through
# tools/write.sh: the auto mode classifier refuses the session's own write of the status where
# no order of the maintainer's is in the conversation, as after a /clear.
#
# Usage: bash tools/write.sh agent-review <owner>/<repo> <sha> <file that holds the token>

[ $# -eq 3 ] || { echo "usage: bash tools/write.sh agent-review <owner>/<repo> <sha> <token file>" >&2; exit 2; }
. "$(dirname "$(readlink -f "$0")")/../checks/commands.sh"

repo=$1
GH_TOKEN=$(cat "$3" 2> /dev/null)
export GH_TOKEN
projects=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects

refuse() {
	echo "agent-review: $*, so no status is set" >&2
	exit 1
}

# the tree of the commit <sha>, read in the checkout <dir> when it holds the commit, else on GitHub
tree() {
	git -C "${2:-.}" rev-parse -q --verify "$1^{tree}" 2> /dev/null ||
		gh api "repos/$repo/git/commits/$1" --jq .tree.sha
}

# each reviewer of the repository's runs, newest first, a line each: when its run ended, whether it
# returned ready with one shape for its fit and no mechanism kept without a source, or the ceiling stopped
# it, its tip, its transcript, the checkout its run worked in and its label
reviewers() {
	local journal run meta stamp replaced checkout
	grep -l '"label":"review:' "$projects"/*/*/subagents/workflows/*/journal.jsonl 2> /dev/null | while IFS= read -r journal; do
		run=$(dirname "$journal")
		# a run a /clear crossed has its journal in the session that launched it, its record in the next
		meta=$(jq -er --arg repo "$repo" 'select((.args.github? // "" | ascii_downcase) == ($repo | ascii_downcase)) |
			[.timestamp, ([.args.replaces // "" | splits("\\s+")] | any(. == "smallest")), .args.repo // ""] | @tsv' \
			"${run%/*/subagents/workflows/*}"/*/workflows/"${run##*/}".json 2> /dev/null) || continue
		read -r stamp replaced checkout <<< "$meta"
		jq -rs --arg stamp "$stamp" --arg run "$run" --arg checkout "$checkout" --arg replaced "$replaced" '
			([.[] | select(.type == "started" and (.label // "" | startswith("review:"))) | {key: .agentId, value: .label}] | from_entries) as $reviewers
			| [.[] | select(.type == "result" and $reviewers[.agentId] != null and (.result.tip // "") != "")] | reverse[]
			| (.result.ready == true and .result.fit.whole != false and ($replaced == "true" or
				([.result.smallest.beyond[]? | select(.verdict == "kept" and ((.source // "") | test("^\\s*$")))] | length == 0))) as $ready
			| [$stamp, (if .result.ceiling == true then "stopped" elif $ready then "ready" else "not ready" end), .result.tip, "\($run)/agent-\(.agentId).jsonl", $checkout, $reviewers[.agentId]]
			| @tsv' "$journal" 2> /dev/null
	done | sort -s -r -t $'\t' -k 1,1
}

# the lines the commit <sha> changes of the tip <tip>, read in the checkout <dir>, else in this script's,
# which shares the objects of a worktree removed since; a rename counts the file it moves, and a binary
# file or a submodule's pointer, whose lines numstat does not show, counts past any bound
changed() {
	local numstat
	numstat=$(git -C "${3:-.}" diff --no-renames --raw --numstat "$2" "$1" 2> /dev/null) ||
		numstat=$(git -C "$(dirname "$(readlink -f "$0")")" diff --no-renames --raw --numstat "$2" "$1" 2> /dev/null) || return 1
	printf '%s\n' "$numstat" | awk '/^:/ { n += $1 == ":160000" || $2 == "160000" ? 1000 : 0; next }
		{ n += $1 == "-" ? 1000 : $1 + $2 } END { print n + 0 }'
}

# whether the label <label> is a reviewer's of the pull request <number> or of its branch <branch>, a
# relaunch's :<n> after it
reviewing() {
	[ -n "$2" ] && case $1 in
	"review:$2"|"review:$2":[0-9]*|"review:$3"|"review:$3":[0-9]*) ;;
	*) false ;;
	esac
}

# the status's description when the newest review, at high effort or above, of the commit <sha> or of one
# of the tree <tree> returned it ready, or, with none, when the newest the ceiling did not stop of the pull
# request <number>, its branch <branch>, reviewed a tip <sha> changes in 20 lines at most and a proof
# names <sha>; nothing, and a failure, otherwise
recorded() {
	local stamp verdict tip transcript checkout label effort lines same fixed at what
	while IFS=$'\t' read -r stamp verdict tip transcript checkout label; do
		same=
		# a tip GitHub never received, of a checkout removed since, fails its lookup unprinted: another tree
		{ [ "$tip" = "$1" ] || [ "$(tree "$tip" "$checkout" 2> /dev/null)" = "$2" ]; } && same=1
		[ -n "$same" ] || { [ -z "$fixed" ] && [ "$verdict" != stopped ] && reviewing "$label" "$3" "$4"; } || continue
		# an agent a run started after a /clear keeps its transcript in the session the clear started
		[ -f "$transcript" ] || transcript=$(printf '%s\n' "${transcript%/*/subagents/workflows/*}"/*/subagents/workflows/"${transcript#*/subagents/workflows/}" | head -n 1)
		effort=$(jq -r 'select(.type == "assistant") | .effort // empty' "$transcript" 2> /dev/null | tail -n 1)
		case $effort in
		high|xhigh|max) ;;
		*) continue ;;
		esac
		if [ -n "$same" ]; then
			[ "$verdict" = ready ] || return 1
			echo "review.js: ready, $(basename "$(dirname "$transcript")") at $effort"
			return
		fi
		fixed=$tip at=$checkout what="review.js: $verdict at ${tip:0:9}, $(basename "$(dirname "$transcript")") at $effort"
	done < <(reviewers)
	[ -n "$fixed" ] || return 1
	lines=$(changed "$1" "$fixed" "$at") && [ "$lines" -le 20 ] &&
		gh_proof "$repo" "$3" "$login" "$1" || return 1
	echo "$what, $lines lines since, proved"
}

# gh prints the body of an error where the answer would be, so each lookup is read by its exit status,
# and the error it prints on stderr says why one failed
commit=$(gh api "repos/$repo/commits/$2" --jq '[.sha, .commit.tree.sha] | @tsv') ||
	refuse "the lookup of $2 in $repo failed"
read -r sha tree <<< "$commit"
pulls=$(gh api "repos/$repo/commits/$sha/pulls" --jq '.[] | [.number, .head.ref, .head.sha, .merged_at, .merge_commit_sha] | @tsv') ||
	refuse "the lookup of the pull requests of ${sha:0:9} failed"
login=$(gh api user --jq .login) || refuse "the lookup of the account of the token failed"
read -r open branch <<< "$(printf '%s\n' "$pulls" | awk -F '\t' -v sha="$sha" '$3 == sha && $4 == "" { print $1, $2; exit }')"

if ! description=$(recorded "$sha" "$tree" "$open" "$branch"); then
	read -r number branch head <<< "$(printf '%s\n' "$pulls" | awk -F '\t' -v sha="$sha" '$4 != "" && $5 == sha { print $1, $2, $3; exit }')"
	if [ -z "$number" ]; then
		refuse "the newest review at high effort of ${sha:0:9}, or of a commit of its tree, is not ready or none ran," \
			"no fix of at most 20 lines after it is proved, and no pull request merged as it"
	# a base that moved before the merge gives the trunk commit a tree no reviewer returned
	elif ! tree=$(tree "$head"); then
		refuse "the lookup of the tree of ${head:0:9} failed"
	elif reviewed=$(recorded "$head" "$tree" "$number" "$branch"); then
		description="merged from #$number, $reviewed"
	elif gh_proved "$repo" "$number" "$login" "$head"; then
		description="merged from #$number on its proof"
	else
		refuse "the newest review at high effort of ${head:0:9}, the head of #$number, is not ready or none ran," \
			"nor is it proved"
	fi
fi

gh api -X POST "repos/$repo/statuses/$sha" -f state=success -f context=agent-review -f description="$description" \
	--jq .state > /dev/null || refuse "GitHub refused the status on ${sha:0:9}"
echo "agent-review: ${sha:0:9}: $description"

