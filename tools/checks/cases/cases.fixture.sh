#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what cases.cases reads: under tools/checks, three scripts
# that read their stdin and ignore their arguments, and a cases file of each beside them, run under a
# `# file:` line, under an `# args` line, and under an `# args` line again with every verdict right.
# The first two hold the same three cases, whose second one is wrong, so a script that read the cases
# after its own would leave the run counting one case and no wrong verdict. And slow.sh, whose one case
# returns after two seconds.
#
# Usage: bash tools/checks/cases/cases.fixture.sh <dir>

cd "$1" || exit 1
mkdir -p tools/checks/cases
for name in stdin-file stdin-args stdin-ok; do
	printf '#!/bin/bash\ncat > /dev/null\n' > "tools/checks/$name.sh"
done
printf '# file: x\nsilent\tone\nnamed\ttwo\nsilent\tthree\n' > tools/checks/cases/stdin-file.cases
printf '# args\nsilent\tone\nnamed\ttwo\nsilent\tthree\n' > tools/checks/cases/stdin-args.cases
printf '# args\nsilent\tone\nsilent\ttwo\nsilent\tthree\n' > tools/checks/cases/stdin-ok.cases
printf '#!/bin/bash\nsleep 2\n' > tools/checks/slow.sh
printf '# args\nsilent\tone\n' > tools/checks/cases/slow.cases

