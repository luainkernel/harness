#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories contract.cases reads: keyed/, whose
# .agents/harness.conf names a stimulus, and bare/, whose names none.
# Beside them named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/contract.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" || exit 1
for tree in keyed bare; do
	git init -q -b master "$tree" && mkdir "$tree/.agents" || exit 1
done
printf 'stimulus=debug\\.getregistry\\b|[:.]__gc\\(\n' > keyed/.agents/harness.conf
printf '# no stimulus\n' > bare/.agents/harness.conf

