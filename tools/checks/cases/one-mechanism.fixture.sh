#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories one-mechanism.cases reads: proj, whose
# .agents/harness.conf has a code and a tests key, each change of it a range between the tag base and a tag of
# its name, and keyless, a clone of proj whose conf has no tests key.
#
# Usage: bash tools/checks/cases/one-mechanism.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master proj && cd proj && mkdir .agents &&
	printf 'code=^(lib|tests)/|^lunatik[^/]*$\ntests=^tests/.*[.](sh|lua)$\n' > .agents/harness.conf &&
	echo base > README.md && git add .agents README.md && git commit -q -m base && git tag base || exit 1

# commit <subject> <file>...: a line added to each <file>, committed under <subject>
commit() {
	local subject=$1 file
	shift
	for file; do
		mkdir -p "$(dirname "$file")" && echo "$subject" >> "$file" && git add "$file" || exit 1
	done
	git commit -q -m "$subject" || exit 1
}
# change <tag>: the commits that follow are the change <tag>, from base
change() {
	git checkout -q -B "change-$1" base
}

# two fixes, the core's and netfilter's, each with its test, that both edit lib/luanetfilter.c
change two
commit 'core: a deferred release leaves the state alone' lib/luanetfilter.c lunatik.h lunatik_core.c \
	tests/hid/refused.sh tests/README.md
commit 'netfilter: a register that raises leaves no hook' lib/luanetfilter.c tests/netfilter/refused.sh tests/README.md
git tag two

# a change and its fixups, which count with it, the one whose subject opens with amend! fixup! too
change fixups
commit 'netfilter: a register that raises leaves no hook' lib/luanetfilter.c tests/netfilter/refused.sh
commit 'fixup! netfilter: a register that raises leaves no hook' lib/luanetfilter.c tests/netfilter/refused.sh
commit 'amend! fixup! netfilter: a register that raises leaves no hook' lib/luanetfilter.c
git tag fixups

# a refactor and the fix that needs it
change refactor
commit 'netfilter: free the hook in one place' lib/luanetfilter.c
commit 'netfilter: a register that raises leaves no hook' lib/luanetfilter.c tests/netfilter/refused.sh
git tag refactor

# a commit of the tests alone, their document among them, is not a second fix
change suite
commit 'tests/netfilter: name the hook' tests/netfilter/hooks.sh tests/README.md
commit 'netfilter: a register that raises leaves no hook' lib/luanetfilter.c tests/netfilter/refused.sh
git tag suite

# a test a fixup adds counts with the commit the fixup names, which has none of its own
change late
commit 'core: a deferred release leaves the state alone' lunatik_core.c
commit 'netfilter: a register that raises leaves no hook' lib/luanetfilter.c tests/netfilter/refused.sh
commit 'fixup! core: a deferred release leaves the state alone' tests/hid/refused.sh
git tag late

cd .. && git clone -q proj keyless && mkdir keyless/.agents -p &&
	echo 'code=^(lib|tests)/' > keyless/.agents/harness.conf || exit 1

