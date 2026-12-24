#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what write.cases reads: kept/, a checkout of a project that keeps
# every convention, and replaced/, one whose replaces key names merge; and a gh on stub/ that runs the merge
# of a pull request, printing its answer, and fails every other call but the lookup of a harness.conf, which
# for example/replaced replaces merge and for example/kept holds none, so a merge that no lookup of
# merge-guard.sh stopped is sent. It answers too the gate release-tag runs over a repository of example/,
# named by GH_REPO, which the commits 4444 and 6666 alone pass, shows the Release workflow at every commit but
# 6666, and creates the tag v0.2.0 on any.
#
# Usage: bash tools/checks/cases/write.fixture.sh <dir>

cd "$1" && git init -q kept && git init -q replaced && mkdir stub replaced/.agents || exit 1
echo replaces=merge > replaced/.agents/harness.conf
cat > stub/gh <<'STUB' && chmod +x stub/gh || exit 1
#!/bin/sh
case "${GH_REPO-} $*" in
	"example/"*" api repos/{owner}/{repo}/compare/master...5555"*) echo ahead; exit ;;
	"example/"*" api repos/{owner}/{repo}/compare/master..."*) echo behind; exit ;;
	"example/"*" api --paginate repos/{owner}/{repo}/releases?per_page=100 "*) echo v0.1.9; exit ;;
	"example/"*" api repos/{owner}/{repo}/compare/v0.1.9..."*) echo ahead; exit ;;
	"example/"*" api repos/{owner}/{repo}/actions/workflows/checks.yml/runs?head_sha="*) echo 'completed success'; exit ;;
	"example/"*" api repos/{owner}/{repo}/commits/"*"/status?per_page=100 "*) echo success; exit ;;
esac
case "$*" in
	"api repos/example/"*"/contents/.github/workflows/release.yml?ref=6666"*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	"api repos/example/"*"/contents/.github/workflows/release.yml?ref="*) ;;
	"api -X POST repos/example/"*"/git/refs -f ref=refs/tags/v0.2.0 -f sha="*) echo refs/tags/v0.2.0 ;;
	"api -X PUT repos/"*/merge" "*) echo '{"merged": true}' ;;
	*" repos/example/replaced/contents/.agents/harness.conf "*) echo replaces=merge ;;
	*" repos/example/kept/contents/.agents/harness.conf "*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	*) exit 1 ;;
esac
STUB

