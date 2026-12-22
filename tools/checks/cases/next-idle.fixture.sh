#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args case of next-idle.cases reads: a=b, a reply that names
# the session's next item as ready.
# Beside them named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/next-idle.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" || exit 1
printf 'O pr\303\263ximo trabalho \303\251 a atualiza\303\247\303\243o dos guias.\n' > a=b

