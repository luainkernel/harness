#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what release-packet.cases reads: a checkout of three commits, the same on
# every run, the first tagged v0.1.0, the token cases in key and another in wrong, the notes file notes,
# lines.sh, which a case names as its BASH_ENV, and a gh on stub/ that answers a GET, only with the token in
# key, through the filter the command hands --jq, and says on stderr that any other call is a write. Of a
# repository of example/, first has no release; stale's latest release is a tag the checkout lacks; norefs,
# noci and nopulls are not answered for the tags, the workflow runs and the pull requests of a commit; red's
# check run fails; each other one has v0.1.0, an older release listed ahead of it, a later prerelease, a later
# draft v0.1.1 and a ref v0.9.0. The first commit has no workflow run and two pull requests, the second a
# workflow run queued, a check run in progress and pull request 7, the third a passed CI and no pull request.
# lines.sh sets aside what the script prints, on either stream, and as it ends prints the difference from the
# lines EXPECT holds, tabs read as spaces, the JSON of the file JSON names among them, so a case reads each.
#
# Usage: bash tools/checks/cases/release-packet.fixture.sh <dir>

cd "$1" || exit 1
printf cases > key
printf other > wrong
printf 'Fixes.' > notes
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_COMMITTER_NAME=Cases GIT_COMMITTER_EMAIL=cases@example.invalid
export GIT_AUTHOR_DATE='2026-01-01T00:00:00Z' GIT_COMMITTER_DATE='2026-01-01T00:00:00Z'
commit() {
	GIT_AUTHOR_NAME=$1 GIT_AUTHOR_EMAIL=$1@example.invalid git commit -q --allow-empty -m "$2"
}
git init -q -b master . && commit Ada 'tools: add a' && git tag v0.1.0 &&
	commit Ada 'checks: name b' && commit Bo 'rules: say c' || exit 1
first=$(git rev-parse HEAD~2) second=$(git rev-parse HEAD~1)

cat > lines.sh <<'LINES'
unset BASH_ENV
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") <(tr "\t" " " < "$printed"; [ -z "$JSON" ] || jq -c . "$JSON"); rm -f "$printed"' EXIT
LINES

mkdir -p stub
cat > stub/gh <<STUB
#!/bin/bash
first=$first second=$second
STUB
cat >> stub/gh <<'STUB'
[ "$GH_TOKEN" = cases ] || exit 1
for arg; do
	case $arg in
	-X|--method|-f|-F|--field|--raw-field|--input) echo "stub: a write: $*" >&2; exit 1 ;;
	esac
	[ "$prev" = --jq ] && filter=$arg
	[[ $arg == repos/* ]] && url=$arg
	prev=$arg
done
# the release <tag> created at <date>, a prerelease or a draft where the third word says so
release() {
	printf '{"tag_name": "%s", "created_at": "%s", "prerelease": %s, "draft": %s}' "$1" "$2" \
		"$([ "$3" = prerelease ] && echo true || echo false)" "$([ "$3" = draft ] && echo true || echo false)"
}
ok='{"name": "Checks", "conclusion": "success"}'
case $url in
	repos/example/first/releases\?*) json='[]' ;;
	repos/example/stale/releases\?*) json="[$(release v0.9.9 2026-01-02T00:00:00Z)]" ;;
	repos/*/releases\?*)
		json="[$(release v0.0.1 2025-12-01T00:00:00Z), $(release v0.1.0 2026-01-01T00:00:00Z),
			$(release v0.2.0-rc1 2026-02-01T00:00:00Z prerelease), $(release v0.1.1 2026-02-02T00:00:00Z draft)]" ;;
	repos/example/norefs/git/*|repos/example/noci/actions/*|repos/example/nopulls/commits/*/pulls) exit 1 ;;
	repos/*/git/matching-refs/tags/v0.9*) json='[{"ref": "refs/tags/v0.9.0"}]' ;;
	repos/*/git/matching-refs/tags/*) json='[]' ;;
	repos/*/actions/runs\?head_sha=$first*) json='{"workflow_runs": []}' ;;
	repos/*/actions/runs\?head_sha=$second*) json='{"workflow_runs": [{"name": "Checks", "conclusion": null}]}' ;;
	repos/*/actions/runs\?*) json="{\"workflow_runs\": [$ok]}" ;;
	repos/*/commits/$first/check-runs*) json='{"check_runs": []}' ;;
	repos/*/commits/$second/check-runs*) json='{"check_runs": [{"name": "Convention checks", "conclusion": null}]}' ;;
	repos/example/red/commits/*/check-runs*) json='{"check_runs": [{"name": "lint", "conclusion": "failure"}]}' ;;
	repos/*/commits/*/check-runs*) json="{\"check_runs\": [$ok]}" ;;
	repos/*/commits/$first/pulls) json='[{"number": 1}, {"number": 2}]' ;;
	repos/*/commits/$second/pulls) json='[{"number": 7}]' ;;
	repos/*/commits/*/pulls) json='[]' ;;
	*) exit 1 ;;
esac
jq -r "$filter" <<< "$json"
STUB
chmod +x stub/gh

