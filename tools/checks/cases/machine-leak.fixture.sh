#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Makes the empty directory <dir> the checkout of a project whose .agents/harness.conf names deps/ as
# the code another project wrote, which machine-leak.cases reads its files from. The cases hand the
# check a path under a scratch directory, so the key matches the directory anywhere in the path. It holds
# too clean.txt, a file the check reads and finds nothing in, and the directory deps, which it does not
# read, clonex/é.txt, staged, under a directory named as a consumer is, -leak.txt, which names a home
# directory, long.lua, a comment longer than mawk's sprintf takes before a line of code, -built.o, staged
# though .gitignore names it, stderr.sh, which a case names as its BASH_ENV so that the check's stderr is
# read beside its stdout, and awkless.sh, which one names so that awk fails.
#
# Usage: bash tools/checks/cases/machine-leak.fixture.sh <dir>

cd "$1" || exit 1
git init -q . && mkdir .agents && echo 'vendored=(^|/)deps/' > .agents/harness.conf
mkdir deps && echo 'nothing of a machine' > clean.txt
mkdir clonex && echo 'nothing of a machine' > clonex/é.txt && git add clonex
printf 'see /%s/someone/notes\n' home > ./-leak.txt
{ printf -- '--%09000d\n' 0; printf 'local pa%sword = secret\n' ss; } > long.lua
echo '*.o' > .gitignore && echo built > ./-built.o && git add -f ./-built.o || exit 1
cat > stderr.sh <<'STDERR'
exec 2>&1
unset BASH_ENV
STDERR
echo 'awk() { return 2; }' > awkless.sh

