#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what ci-wait.cases reads: the token cases in key and another in
# wrong, a sleep on stub/ that returns at once, and a gh beside it that answers, only with the token in
# key, a fine-grained one, through the filter the command hands --jq, for a commit of luainkernel/harness:
# 1111... completed its workflow runs, passing, skipped and neutral; 2222... completed them, one failing;
# 3333...'s second run is queued at the first poll and passed at the next; 4444...'s is in progress at the
# first poll and passed at the next; 5555... has no workflow run at the first poll and a passing one at
# the next; GitHub does not answer the workflow runs of 6666..., nor the check runs of any commit, as it
# answers a fine-grained token
#
# Usage: bash tools/checks/cases/ci-wait.fixture.sh <dir>

cd "$1" || exit 1
printf cases > key
printf other > wrong
mkdir -p stub
printf '#!/bin/sh\n' > stub/sleep
cat > stub/gh <<'STUB'
#!/bin/bash
[ "$GH_TOKEN" = cases ] || exit 1
for arg; do
	[ "$prev" = --jq ] && filter=$arg
	[[ $arg =~ /check-runs ]] && { echo 'gh: Resource not accessible by personal access token (HTTP 403)' >&2; exit 1; }
	[[ $arg =~ head_sha=([0-9a-f]{40}) ]] && sha=${BASH_REMATCH[1]}
	prev=$arg
done
# each poll of a commit's workflow runs, a line in a file of its own
polls=$(dirname "$0")/$sha
echo >> "$polls"
first=$(($(wc -l < "$polls") == 1))
pass='{"name": "Checks", "status": "completed", "conclusion": "success"}'
case $sha in
	1111*) runs="$pass, {\"name\": \"lint\", \"status\": \"completed\", \"conclusion\": \"skipped\"}, {\"name\": \"docs\", \"status\": \"completed\", \"conclusion\": \"neutral\"}" ;;
	2222*) runs="$pass, {\"name\": \"lint\", \"status\": \"completed\", \"conclusion\": \"failure\"}" ;;
	3333*) runs="$pass, {\"name\": \"build\", \"status\": \"completed\", \"conclusion\": \"success\"}"
		[ $first = 1 ] && runs="$pass, {\"name\": \"build\", \"status\": \"queued\", \"conclusion\": null}" ;;
	4444*) runs='{"name": "Checks", "status": "in_progress", "conclusion": null}'
		[ $first = 1 ] || runs=$pass ;;
	5555*) [ $first = 1 ] || runs=$pass ;;
	6666*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	*) runs=$pass ;;
esac
jq -r "$filter" <<< "{\"workflow_runs\": [$runs]}"
STUB
chmod +x stub/gh stub/sleep

