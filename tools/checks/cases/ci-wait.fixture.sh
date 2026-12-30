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
# 6666... and the check runs of 7777... 8888...'s one workflow run is queued at its first seven polls, then
# passed, and its check run, passing, shows up after seven polls of the check runs; 9999... has neither a
# workflow run nor a check run; aaaa... has no workflow run and a check run in progress at its first seven
# polls, then passed; bbbb... has neither at its first five polls, then a passed run and check run; cccc...'s
# one workflow run waits on approval, completed with no check run. For --once, dddd...'s second workflow run is
# queued at the first poll and its check run passing, eeee...'s check run is in progress at the first poll and
# ffff... has passed workflow runs and no check run. A commit's runs of checks.yml, which --checks reads, are
# passed ones, but cccc...'s, failed, 3333...'s, queued at the first poll, those of 9999..., which has none, and
# those of 6666..., which GitHub does not answer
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
[[ $url == */actions/workflows/checks.yml/runs* ]] && kind=alone
polls=$(dirname "$0")/$sha
echo >> "$polls.$kind"
n=$(wc -l < "$polls.$kind")
first=$((n == 1))
ok='{"name": "Checks", "conclusion": "success"}'
queued='{"name": "Checks", "conclusion": null}'
workflows="$ok, $ok"
pass='{"name": "Convention checks", "conclusion": "success"}'
case $kind$sha in
	runs3333*|runsdddd*) [ $first = 1 ] && workflows="$ok, $queued" ;;
	runs8888*) [ "$n" -gt 7 ] || workflows=$queued ;;
	runscccc*) workflows='{"name": "Checks", "conclusion": "action_required"}' ;;
	runs9999*|runsaaaa*|alone9999*) workflows= ;;
	alonecccc*) workflows='{"name": "Checks", "conclusion": "failure"}' ;;
	alone3333*) [ $first = 1 ] && workflows=$queued ;;
	runsbbbb*) [ "$n" -gt 5 ] || workflows= ;;
	runs6666*|alone6666*|checks7777*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	checks1111*) runs="$pass, {\"name\": \"lint\", \"conclusion\": \"skipped\"}, {\"name\": \"docs\", \"conclusion\": \"neutral\"}" ;;
	checks2222*) runs="$pass, {\"name\": \"lint\", \"conclusion\": \"failure\"}" ;;
	checks3333*) runs=$pass
		[ "$(wc -l < "$polls.runs")" -gt 1 ] && runs="$runs, {\"name\": \"build\", \"conclusion\": \"failure\"}" ;;
	checks4444*|checkseeee*) runs='{"name": "Convention checks", "conclusion": null}'
		[ $first = 1 ] || runs=$pass ;;
	checks5555*) [ $first = 1 ] || runs=$pass ;;
	checks8888*) [ "$n" -le 7 ] || runs=$pass ;;
	checks9999*|checkscccc*|checksffff*) ;;
	checksaaaa*) runs='{"name": "Convention checks", "conclusion": null}'
		[ "$n" -le 7 ] || runs=$pass ;;
	checksbbbb*) [ "$n" -le 5 ] || runs=$pass ;;
	checks*) runs=$pass ;;
esac
case $kind in
	runs|alone) jq -r "$filter" <<< "{\"workflow_runs\": [$workflows]}" ;;
	checks) jq -r "$filter" <<< "{\"check_runs\": [$runs]}" ;;
esac
STUB
chmod +x stub/gh stub/sleep

