#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what write-guard.cases reads: co/, a checkout whose mount harness/
# holds the checks of this one, and mounted.sh, which a case names as its BASH_ENV to run the guard of that
# mount, so the route a case spells is /proc/self/cwd/co/harness/tools/write.sh wherever this checkout is, and
# which fails a case whose refusal does not hold the text EXPECT names.
#
# Usage: bash tools/checks/cases/write-guard.fixture.sh <dir>

checks=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
cd "$1" && mkdir -p co/harness/tools && ln -s "$checks" co/harness/tools/checks || exit 1
cat > mounted.sh <<'RUN'
unset BASH_ENV
said=$(bash /proc/self/cwd/co/harness/tools/checks/write-guard.sh 2>&1)
status=$?
[[ $said == *"${EXPECT-}"* ]] || status=1
exit $status
RUN

