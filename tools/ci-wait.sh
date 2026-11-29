#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Waits until the CI of the commit <sha> of <owner>/<repo> ends, every workflow run GitHub started for it
# and every check run it has, at least one, completed, prints each check run with its conclusion, and
# exits 0 when each passed as merge-guard.sh reads a pass, success, skipped or neutral, and 1 otherwise,
# a request GitHub does not answer among them, whose error gh prints.
# The session runs it in the background and takes the merge as the next call once it exits 0. A
# repository whose CI runs no job never gets a check run, so a caller that may meet one bounds the wait
# with timeout.
# Usage: bash tools/ci-wait.sh <owner>/<repo> <sha> <file that holds the token>

repo=$1 sha=$2
[[ $# -eq 3 && $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $sha =~ ^[0-9a-f]{40}$ && -r $3 ]] ||
	{ echo "usage: $0 <owner>/<repo> <full sha> <token file>" >&2; exit 2; }

# whether every workflow run of the commit and every check run, at least one, completed, leaving the check
# runs, a "<conclusion> <name>" line each, in $runs
ended() {
	local pending
	pending=$(gh api --paginate "repos/$repo/actions/runs?head_sha=$sha&per_page=100" \
		--jq '.workflow_runs[] | select(.status != "completed") | .id') || exit 1
	[ -z "$pending" ] || return 1
	runs=$(gh api --paginate "repos/$repo/commits/$sha/check-runs?per_page=100" \
		--jq '.check_runs[] | "\(.conclusion // "pending") \(.name)"') || exit 1
	[ -n "$runs" ] && ! grep -q '^pending ' <<< "$runs"
}

GH_TOKEN=$(cat "$3" 2> /dev/null)
export GH_TOKEN
until ended; do
	sleep 20
done
printf '%s\n' "$runs"
! cut -d' ' -f1 <<< "$runs" | grep -vqxE 'success|skipped|neutral'

