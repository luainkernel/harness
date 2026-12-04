#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what ci-wait.cases reads: the token cases in key and another in
# wrong, a sleep on stub/ that returns at once, and a gh beside it that answers, only with the token in
# key, through the filter the command hands --jq, for a commit of luainkernel/harness: 1111... completed
# its runs, passing, skipped and neutral; 2222... completed them, one failing; 3333...'s second workflow
# run is queued at the first poll, and its check run, failing, shows up once a poll found the run
# completed; 4444...'s check run is in progress at the first poll and passed at the next; 5555... has no
# check run at the first poll and a passing one at the next; GitHub does not answer the workflow runs of
# 6666... and the check runs of 7777...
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
	[[ $arg =~ /([0-9a-f]{40})/check-runs|head_sha=([0-9a-f]{40}) ]] && sha=${BASH_REMATCH[1]}${BASH_REMATCH[2]} url=$arg
	prev=$arg
done
# each poll of a commit's runs and of its check runs, a line in a file of its own
kind=checks
[[ $url == */actions/runs* ]] && kind=runs
polls=$(dirname "$0")/$sha
echo >> "$polls.$kind"
first=$(($(wc -l < "$polls.$kind") == 1))
pass='{"name": "Convention checks", "conclusion": "success"}'
case $kind$sha in
	runs3333*) [ $first = 1 ] && status=queued ;;
	runs6666*|checks7777*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	checks1111*) runs="$pass, {\"name\": \"lint\", \"conclusion\": \"skipped\"}, {\"name\": \"docs\", \"conclusion\": \"neutral\"}" ;;
	checks2222*) runs="$pass, {\"name\": \"lint\", \"conclusion\": \"failure\"}" ;;
	checks3333*) runs=$pass
		[ "$(wc -l < "$polls.runs")" -gt 1 ] && runs="$runs, {\"name\": \"build\", \"conclusion\": \"failure\"}" ;;
	checks4444*) runs='{"name": "Convention checks", "conclusion": null}'
		[ $first = 1 ] || runs=$pass ;;
	checks5555*) [ $first = 1 ] || runs=$pass ;;
	checks*) runs=$pass ;;
esac
case $kind in
	runs) jq -r "$filter" <<< "{\"workflow_runs\": [{\"id\": 1, \"status\": \"completed\"}, {\"id\": 2, \"status\": \"${status:-completed}\"}]}" ;;
	checks) jq -r "$filter" <<< "{\"check_runs\": [$runs]}" ;;
esac
STUB
chmod +x stub/gh stub/sleep

