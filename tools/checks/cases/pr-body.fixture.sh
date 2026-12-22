#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts pr-body.cases reads a body in: <dir>, a repository
# that carries no .agents/harness.conf, so the verdicts are the same in a project that mounts the harness
# and names conventions of its own, and footed/, formed/ and both/, whose .agents/harness.conf replaces
# footer, body and the two, each naming lib/ as what a script calls; beside them nocode.md, a body that
# shows no code and says nothing of it.
#
# Usage: bash tools/checks/cases/pr-body.fixture.sh <dir>

cd "$1" || exit 1
git init -q -b master . || exit 1

# a checkout <dir> whose replaces key is <words>
checkout() {
	git init -q -b master "$1" && mkdir "$1/.agents" && printf 'replaces=%s\napi=^lib/\n' "$2" > "$1/.agents/harness.conf"
}
checkout footed footer && checkout formed body && checkout both 'footer body' || exit 1
printf 'A script meets a refusal.\n\nThe guard now names it.\n' > nocode.md
for dir in footed formed; do cp nocode.md "$dir/"; done

