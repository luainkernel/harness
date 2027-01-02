#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Reports the state of the open pull requests, so a claim about them is read
# rather than remembered: base, mergeability, commit count and how many of those
# are unsquashed fixups, the size, the CI conclusion, the labels the review
# workflows leave behind, and the merged pull request that names it as the one
# it replaced ("Alternative to #N" in the body), which is one to close. GitHub does
# not say whether anyone read a pull request, so the review workflow labels what it
# finished workflow-reviewed, and one without that label had no second reader.
#
# A pull request based on another branch names the pull request of that base:
# after:#N while it is open, base-merged:#N once it merged, which means the
# stacked one is retargeted to the default branch and restacked before it is
# merged (the merged skill), or GitHub merges it into the stale base.
#
# With --ready, lists only what a maintainer can pick up: reviewed by a workflow,
# green on CI, a skipped or neutral job aside, no unsquashed fixup, mergeable as
# GitHub has computed it, based on the default branch, not a draft, not on hold,
# and not replaced by a merged one.
# With --json, prints each open one as a JSON object a line, its `why` what keeps it
# from being ready, a word each, for tools/prs-render.sh, and exits 1 where GitHub
# refuses one of its reads.
#
# Usage: bash tools/pr-status.sh [--ready | --json] [<number>...] <token file>

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"
[ $# -gt 0 ] || { echo "usage: $0 [--ready | --json] [<number>...] <token file>" >&2; exit 2; }
project_token "${!#}"
set -- "${@:1:$#-1}"
repo=${LUNATIK_REPO:-$(project_repo)}
fmt='%-6s %-26s %-24s %-5s %-7s %-11s %-9s %s\n'

ready=0
json=0
case $1 in
--ready) ready=1; shift ;;
--json) json=1; shift ;;
esac
numbers="$*"
# gh prints a refusal on stdout, which --json would hand on as an answer
unread() { [ "$json" = 0 ] || exit 1; }
[ -n "$numbers" ] || numbers=$(gh api "repos/$repo/pulls" --paginate -q '.[].number' | sort -n)
default=$(gh api "repos/$repo" -q .default_branch) || unread

[ "$json" = 1 ] || printf "$fmt" PR BRANCH BASE COMM FIXUPS SIZE CI LABELS
for n in $numbers; do
	pr=$(gh api "repos/$repo/pulls/$n") || { unread; continue; }
	IFS=$'\t' read -r branch base commits mergeable size sha state draft labels <<< "$(jq -r \
		'[.head.ref, .base.ref, (.commits|tostring), (.mergeable|tostring), "+\(.additions)/-\(.deletions)", .head.sha,
		(if .merged_at then "merged" else .state end), (.draft|tostring), ([.labels[].name] | join(",") // "")] | @tsv' <<< "$pr")"
	if [ "$state" != open ]; then
		[ "$ready$json" != 00 ] || printf "$fmt" "#$n" "$branch" "$base" - - - - "$state"
		continue
	fi
	fixups=$(gh api "repos/$repo/pulls/$n/commits" \
		-q '[.[] | select(.commit.message | test("^(fixup|amend|squash)! "))] | length') || unread
	ci=$(gh api "repos/$repo/commits/$sha/check-runs" \
		-q '[.check_runs[].conclusion] | if length == 0 then "none" else (unique | join(",")) end' 2>/dev/null) || unread
	superseded=$(gh api -X GET search/issues -f q="repo:$repo is:pr is:merged \"Alternative to #$n\"" \
		-q "[.items[].number | select(. != $n) | \"#\\(.)\"] | join(\",\")" 2>/dev/null) || unread

	stack=""
	[ "$base" = "$default" ] || stack=$(gh api "repos/$repo/pulls?head=${repo%%/*}:$base&state=all" \
		-q '.[0] // empty | if .merged_at then "base-merged:#\(.number)" else "after:#\(.number)" end' 2>/dev/null) || unread

	why=()
	[[ ",$labels," != *",on hold,"* ]] || why+=(hold)
	[ "$draft" != true ] || why+=(draft)
	case $mergeable in true) ;; false) why+=(conflict) ;; *) why+=(unmerged) ;; esac
	[ "$fixups" = 0 ] || why+=(fixups)
	[[ $ci =~ ^(neutral,)?(skipped,)?success$ ]] || why+=(ci)
	[ -z "$superseded" ] || why+=(superseded)
	[ "$base" = "$default" ] || why+=(base)
	case $labels in *workflow-reviewed*) ;; *) why+=(unreviewed) ;; esac
	if [ "$json" = 1 ]; then
		jq -c --arg repo "$repo" --arg ci "$ci" --arg stack "$stack" --arg superseded "$superseded" --arg why "${why[*]}" \
			'{repo: $repo, number, title, url: .html_url, head: .head.sha, base: .base.ref, additions, deletions,
			closes: [.body // "" | scan("(?i)\\b(?:closes|fixes) #([0-9]+)") | .[0]] | unique,
			labels: [.labels[].name], ci: $ci, stack: $stack, superseded: $superseded,
			why: ($why | split(" ") | map(select(. != "")))}' <<< "$pr"
		continue
	fi
	[ "$ready" = 0 ] || [ ${#why[@]} -eq 0 ] || continue
	case "$mergeable" in true) ;; null) base="$base(?)" ;; *) base="$base(!)" ;; esac
	printf "$fmt" "#$n" "$branch" "$base" "$commits" "$fixups" "$size" "$ci" "${labels:--}${superseded:+ superseded-by:$superseded}${stack:+ $stack}"
done

