#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, under the directory <dir>, the checkouts local-gate.cases runs local-gate.sh in: a small harness, its
# cases.sh and project.sh those of this checkout and its gates and test scripts stubs that fail where the tree
# holds nogate.md, nowired.md or noextra.md. Each worktree of <dir> is a branch of one change over master:
# master's cases all pass but those of c.sh, whose one case is wrong, so a run of every case fails and one that
# leaves c.sh out does not. b.sh sources lib.sh, loop.sh runs d.sh, both with cases of their own, lone.sh and
# table.txt have none, and c.cases names the one and its fixture the other, m.sh refuses where a project mounts the harness and e.sh where
# HARNESS_JUDGED is set or CASES_LIMIT is not the gate's.
#
# Usage: bash tools/checks/cases/local-gate.fixture.sh <dir>

checks=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$1" && cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

git init -q -b master main && cd main || exit 1
git remote add origin https://github.com/luainkernel/harness
mkdir -p tools/checks/cases || exit 1
cp "$checks/cases.sh" "$checks/project.sh" tools/checks/ || exit 1

stub() {
	printf '#!/bin/bash\n%s\n' "$2" > "tools/checks/$1"
}
stub pre-commit '[ ! -e nogate.md ]'
stub wired.sh '[ ! -e nowired.md ]'
stub commands-test.sh '[ ! -e noextra.md ]'
stub gh-auth-test.sh true
stub secret-read-guard-test.sh true
stub usage-cases.sh true
stub decisions-render-cases.sh true
for guard in a b c d lib; do
	stub "$guard.sh" true
	printf 'pass\techo %s\n' "$guard" > "tools/checks/cases/$guard.cases"
done
printf '# reads lone.sh\nblock\techo c\n' > tools/checks/cases/c.cases
printf '#!/bin/bash\nmkdir -p "$1" # reads table.txt\n' > tools/checks/cases/c.fixture.sh
stub b.sh '. "$(dirname "$0")/lib.sh"'
stub lib.sh true
stub loop.sh 'for check in d; do bash "$(dirname "$0")/$check.sh"; done'
stub lone.sh true
stub m.sh '[ -z "$(git -C "$(dirname "$0")" rev-parse --show-superproject-working-tree)" ] || exit 2'
stub e.sh '[ -z "${HARNESS_JUDGED-}" ] && [ "${CASES_LIMIT-}" = 60 ] || exit 2'
printf 'pass\techo m\n' > tools/checks/cases/m.cases
printf 'pass\techo e\n' > tools/checks/cases/e.cases
printf 'a table\n' > tools/checks/cases/table.txt
echo readme > README.md
git add -A && git commit -q -m 'checks: start' || exit 1

# <name> <edit>: the worktree <dir>/<name>, on a branch of that name from master, holding what <edit> leaves
branch() {
	git worktree add -q -b "$1" "../$1" master && (cd "../$1" && eval "$2" && git add -A && git commit -q -m "checks: $1") ||
		exit 1
}
# a line added to the file <path>, so that the change touches it
touched() {
	echo '# changed' >> "$1"
}
branch doc 'echo more >> README.md && mkdir .github && echo on: > .github/x.yml'
branch own 'touched tools/checks/a.sh'
branch ownfail 'stub a.sh "exit 2"'
branch casesfile 'touched tools/checks/cases/c.cases'
branch lib 'touched tools/checks/lib.sh'
branch stem 'touched tools/checks/d.sh'
branch lone 'touched tools/checks/lone.sh'
branch table 'touched tools/checks/cases/table.txt'
branch data 'mkdir tools/checks/cases/c && echo x > tools/checks/cases/c/one.json'
branch removed 'git rm -q tools/checks/a.sh tools/checks/cases/a.cases'
branch mounted 'touched tools/checks/m.sh'
branch session 'touched tools/checks/e.sh'
branch gate 'echo x > nogate.md'
branch wiring 'echo x > nowired.md'
branch extra 'echo x > noextra.md'
# a cases file past the size a part takes, each case a run of big.sh with a word, which refuses poison, and the
# wrong one in its second part or in its first
big() {
	stub big.sh '[ "$1" != poison ]'
	{ echo '# args'; for i in {1..151}; do printf 'silent\t%s\n' "$([ "$i" = "$1" ] && echo poison || echo "$i")"; done; } \
		> tools/checks/cases/big.cases
}
branch big 'big 0'
branch bigodd 'big 2'
branch bigeven 'big 151'
# a base that moved past a's branch: a wrong case of a.sh, which only a run over the two merged reads
git branch -q moved master && git worktree add -q ../moved-tree moved &&
	(cd ../moved-tree && printf 'block\techo moved\n' >> tools/checks/cases/a.cases && git commit -qam 'checks: moved') || exit 1
git branch -q clash master && git worktree add -q ../clash-tree clash &&
	(cd ../clash-tree && echo '# the other side' >> tools/checks/a.sh && git commit -qam 'checks: clash') || exit 1
git worktree add -q -b dirty ../dirty own && touch ../dirty/uncommitted

