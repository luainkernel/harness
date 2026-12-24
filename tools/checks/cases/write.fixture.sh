#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what write.cases reads: kept/, a checkout of a project that keeps
# every convention, and replaced/, one whose replaces key names merge; and a gh on stub/ that runs the merge
# of a pull request, printing its answer, and fails every other call but the lookup of a harness.conf, which
# for example/replaced replaces merge and for example/kept holds none, so a merge that no lookup of
# merge-guard.sh stopped is sent.
#
# Usage: bash tools/checks/cases/write.fixture.sh <dir>

cd "$1" && git init -q kept && git init -q replaced && mkdir stub replaced/.agents || exit 1
echo replaces=merge > replaced/.agents/harness.conf
cat > stub/gh <<'STUB' && chmod +x stub/gh || exit 1
#!/bin/sh
case "$*" in
	"api -X PUT repos/"*/merge" "*) echo '{"merged": true}' ;;
	*" repos/example/replaced/contents/.agents/harness.conf "*) echo replaces=merge ;;
	*" repos/example/kept/contents/.agents/harness.conf "*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	*) exit 1 ;;
esac
STUB

