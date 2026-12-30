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
# runs on: it says so and exits 3, and the merge is left to merge-guard.sh. GitHub creates the first run of a
# head seconds after its push, which the six polls outlast, and merge-guard.sh reads one created later.
# The session runs it in the background and takes the merge as the next call once it exits 0 or 3.
# Under --once it reads the CI once and waits for nothing, as tools/release-packet.sh takes it: a run not ended
# prints as pending and exits 1, as does a commit whose workflow runs have no check run yet, and one with
# neither run exits 3 at once.
# Under --checks it reads the runs of .github/workflows/checks.yml alone, a line for each, which merge-guard.sh
# merges a move of the harness on where the move changes nothing else the host reads.
# Usage: bash tools/ci-wait.sh [--once] [--checks] <owner>/<repo> <sha> <file that holds the token>

once= workflow=
[ "$1" != --once ] || { once=1; shift; }
[ "$1" != --checks ] || { workflow=workflows/checks.yml/; shift; }
repo=$1 sha=$2
[[ $# -eq 3 && $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $sha =~ ^[0-9a-f]{40}$ && -r $3 ]] ||
	{ echo "usage: $0 [--once] [--checks] <owner>/<repo> <full sha> <token file>" >&2; exit 2; }

# whether every workflow run of the commit and every check run, at least one, completed, leaving a
# "<conclusion> <name>" line for each workflow run in $workflows and for each check run in $runs
ended() {
	workflows=$(gh api --paginate "repos/$repo/actions/${workflow}runs?head_sha=$sha&per_page=100" \
		--jq '.workflow_runs[] | "\(.conclusion // "pending") \(.name)"') || exit 1
	[ -n "$once" ] || ! grep -q '^pending ' <<< "$workflows" || return 1
	# no check run names its workflow, so under --checks the workflow's own runs are the verdict
	if [ -n "$workflow" ]; then
		runs=$workflows
		[ -n "$runs" ] && ! grep -q '^pending ' <<< "$runs"
		return
	fi
	runs=$(gh api --paginate "repos/$repo/commits/$sha/check-runs?per_page=100" \
		--jq '.check_runs[] | "\(.conclusion // "pending") \(.name)"') || exit 1
	# with no check run, the workflow runs that ended without passing, which started no job, are the verdict
	if [ -z "$runs" ]; then
		runs=$(grep -vE '^(success|skipped|neutral) |^$' <<< "$workflows")
	elif grep -q '^pending ' <<< "$workflows"; then
		# only --once reads past a workflow run not ended, whose jobs may have no check run yet
		runs+=$'\n'$(grep '^pending ' <<< "$workflows")
	fi
	[ -n "$runs" ] && ! grep -q '^pending ' <<< "$runs"
}

GH_TOKEN=$(cat "$3" 2> /dev/null)
export GH_TOKEN
# GitHub starts a head's workflow runs within seconds of the push, so six polls outlast that start
bare=0
until ended; do
	if [ -z "$workflows$runs" ] && { [ -n "$once" ] || [ $((++bare)) -ge 6 ]; }; then
		echo "no workflow run and no check run on $sha"
		exit 3
	fi
	[ -z "$once" ] || break
	sleep 20
done
printf '%s\n' "${runs:-pending check runs}"
! cut -d' ' -f1 <<< "$runs" | grep -vqxE 'success|skipped|neutral'

