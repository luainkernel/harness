#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the scripts under /tmp that handoff.cases has a reply hand over, since handoff.sh opens a script
# by the absolute path the reply names: handoff-cases-route.sh, which runs a route of tools/write.sh as
# the incident of luainkernel/harness#367 did, through the mount, handoff-cases-reboot.sh, which runs what
# only the maintainer can, and handoff-cases-sudo-route.sh, which runs both.
# Beside them named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/handoff.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" || exit 1
printf '#!/bin/bash\nbash /work/checkout/harness/tools/write.sh merge luainkernel/harness 366 0123abc /work/gh-token\n' > /tmp/handoff-cases-route.sh
printf '#!/bin/bash\nsudo systemctl reboot\n' > /tmp/handoff-cases-reboot.sh
printf '#!/bin/bash\nsudo systemctl restart lunatik\nbash tools/write.sh delete-branch luainkernel/harness claude_x\n' > /tmp/handoff-cases-sudo-route.sh
printf '! echo %s\n' "$(printf 'a%.0s' {1..70})" > a=b.md

