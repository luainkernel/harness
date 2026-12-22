#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args case of no-decision-claim.cases reads: a=b, a reply
# that says no decision is open beside an item that waits on one.
# Beside them named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/no-decision-claim.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" || exit 1
printf 'N\303\243o h\303\241 decis\303\243o nova para voc\303\252.\n- O PR que pesa o parsing (#187) espera sua concord\303\242ncia.\n' > a=b

