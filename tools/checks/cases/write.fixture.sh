#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what write.cases reads: kept/, a checkout of a project that keeps
# every convention, and replaced/, one whose replaces key names merge; and a gh on stub/ that runs the merge
# of a pull request and fails every other call, so a merge that no lookup of merge-guard.sh stopped exits 0.
#
# Usage: bash tools/checks/cases/write.fixture.sh <dir>

cd "$1" && git init -q kept && git init -q replaced && mkdir stub replaced/.agents || exit 1
echo replaces=merge > replaced/.agents/harness.conf
printf '#!/bin/bash\n[[ "$1 $2 $3 $4" == "api -X PUT repos/"*/merge ]]\n' > stub/gh && chmod +x stub/gh || exit 1

