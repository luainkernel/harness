#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Waits until the CI of the commit <sha> of <owner>/<repo> ends, every workflow run GitHub started for it
# and every check run it has, at least one, completed, prints each check run with its conclusion, and
# exits 0 when each passed as merge-guard.sh reads a pass, success, skipped or neutral, and 1 otherwise,
# a request GitHub does not answer among them, whose error gh prints.
# A workflow run that ends with no job, as a startup failure or one that waits on approval, creates no check
# run: where the commit has none, the lines of the runs that did not pass stand for them, exit 1.
# A commit with neither a workflow run nor a check run at six polls, 20 seconds apart, is one no workflow
# runs on: it says so and exits 3, and the merge is left to merge-guard.sh's reading of that head.
# The session runs it in the background and takes the merge as the next call once it exits 0 or 3.
# Usage: bash tools/ci-wait.sh <owner>/<repo> <sha> <file that holds the token>

repo=$1 sha=$2
[[ $# -eq 3 && $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $sha =~ ^[0-9a-f]{40}$ && -r $3 ]] ||
	{ echo "usage: $0 <owner>/<repo> <full sha> <token file>" >&2; exit 2; }

# whether every workflow run of the commit and every check run, at least one, completed, leaving a
# "<conclusion> <name>" line for each workflow run in $workflows and for each check run in $runs
ended() {
	workflows=$(gh api --paginate "repos/$repo/actions/runs?head_sha=$sha&per_page=100" \
		--jq '.workflow_runs[] | "\(.conclusion // "pending") \(.name)"') || exit 1
	! grep -q '^pending ' <<< "$workflows" || return 1
	runs=$(gh api --paginate "repos/$repo/commits/$sha/check-runs?per_page=100" \
		--jq '.check_runs[] | "\(.conclusion // "pending") \(.name)"') || exit 1
	# with no check run, the workflow runs that ended without passing, which started no job, are the verdict
	[ -n "$runs" ] || runs=$(grep -vE '^(success|skipped|neutral) |^$' <<< "$workflows")
	[ -n "$runs" ] && ! grep -q '^pending ' <<< "$runs"
}

GH_TOKEN=$(cat "$3" 2> /dev/null)
export GH_TOKEN
# GitHub starts a head's workflow runs within seconds of the push, so six polls outlast that start
bare=0
until ended; do
	if [ -z "$workflows$runs" ] && [ $((++bare)) -ge 6 ]; then
		echo "no workflow run and no check run on $sha"
		exit 3
	fi
	sleep 20
done
printf '%s\n' "$runs"
! cut -d' ' -f1 <<< "$runs" | grep -vqxE 'success|skipped|neutral'

