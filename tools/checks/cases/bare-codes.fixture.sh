#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args case of bare-codes.cases reads: a=b, a reply that
# names a number alone.
# Beside them named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/bare-codes.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" || exit 1
printf 'A #103 mergeou.\n' > a=b

