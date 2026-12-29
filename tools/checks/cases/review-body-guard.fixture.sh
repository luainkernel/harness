#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository review-body-guard.cases reads: master, and the
# branches harness, which changes a file of tools, and code, which changes one of src, moved, which
# moves one of src into tools, and accented, which changes one of tools whose name git quotes, and in
# the repository sub, the project the cases name, a harness branch that changes a file of src,
# formed, a checkout whose .agents/harness.conf replaces body, and typed, one whose lists types, with a
# branch one of one commit, feat: a ring wakes.
#
# The cases of a launch over the harness read two more branches over master: proved, which adds a guard with its
# cases, and mixed, which adds tools/write.sh beside them.
#
# Usage: bash tools/checks/cases/review-body-guard.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# a repository on master with a branch harness that changes <path>, and code that changes src/a.c
build() {
	git init -q -b master . || return 1
	mkdir -p src tools
	printf 'int a;\n' > src/a.c
	printf 'exit 0\n' > tools/x.sh
	printf 'exit 0\n' > tools/é.sh
	git add src tools && git commit -q -m base || return 1
	git checkout -q -b harness && printf '# edit\n' >> "$1" && git commit -qam harness || return 1
	git checkout -q master -b code && printf '/* edit */\n' >> src/a.c && git commit -qam code || return 1
	git checkout -q master -b moved && git mv src/a.c tools/a.c && git commit -qm moved || return 1
	git checkout -q master -b accented && printf '# edit\n' >> tools/é.sh && git commit -qam accented || return 1
	git checkout -q master
}

# the branch <name> over master that adds each <path>
branch() {
	local name=$1 path
	shift
	git checkout -q master -b "$name" || return 1
	for path; do
		mkdir -p "$(dirname "$path")" && printf '# edit\n' >> "$path" && git add "$path" || return 1
	done
	git commit -q -m "$name" && git checkout -q master
}

build tools/x.sh || exit 1
branch proved tools/checks/leak-guard.sh tools/checks/cases/leak-guard.cases || exit 1
branch mixed tools/write.sh tools/checks/leak-guard.sh tools/checks/cases/leak-guard.cases || exit 1
git init -q -b master formed && mkdir formed/.agents && printf 'replaces=body\n' > formed/.agents/harness.conf || exit 1
git init -q -b master typed && mkdir typed/.agents && printf 'types=feat fix\n' > typed/.agents/harness.conf &&
	git -C typed add .agents && git -C typed commit -q -m base && git -C typed checkout -q -b one &&
	git -C typed commit -q --allow-empty -m 'feat: a ring wakes' || exit 1
mkdir sub && cd sub && build src/a.c || exit 1

