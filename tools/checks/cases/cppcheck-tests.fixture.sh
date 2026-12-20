#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what cppcheck-tests.cases reads: a cppcheck on stub/ that prints
# a finding for every file it is handed, so the cases do not depend on the one the host has, and a C file
# under tests/, one under lib/, a bpf object source under tests/ and a header, and bare/, whose PATH holds a
# bash and timeout and no cppcheck.
#
# Usage: bash tools/checks/cases/cppcheck-tests.fixture.sh <dir>

cd "$1" || exit 1
mkdir -p stub bare tests/net lib
for tool in bash timeout; do ln -s "$(command -v $tool)" "bare/$tool"; done
printf '#!/bin/sh\nfor f; do case $f in -*) ;; *) echo "$f:3:5: warning: stub finding" ;; esac; done\n' > stub/cppcheck
chmod +x stub/cppcheck
for f in tests/net/helper.c tests/probe.bpf.c tests/net/helper.h lib/module.c; do
	printf 'int main(void)\n{\n\treturn 0;\n}\n' > "$f"
done

