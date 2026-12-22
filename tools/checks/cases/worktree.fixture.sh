#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Makes <dir> the main checkout the cases of tools/worktree.sh run it in (luainkernel/harness#771): a
# repository with a submodule, sub, whose configuration hides untracked files and submodules from git
# status; a branch, broken, whose submodule commit no repository holds; an empty directory, empty, and
# one, plain, that is no worktree; under scratch/wt, the worktrees clean, untracked, staged, modified,
# insub and locked, and stale, one removed by hand. Beside them lines.sh, which a case names as its
# BASH_ENV: it puts <dir> in place of HERE in the arguments, and as the script ends evaluates AFTER in
# <dir>, which reads what the script printed in $printed and what it said in the file $err, and where
# that is false prints both and exits 3.
#
# Usage: bash tools/checks/cases/worktree.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
g() { git -c protocol.file.allow=always "$@"; }

git init -q .origin && echo file > .origin/file && git -C .origin add file && git -C .origin commit -q -m base || exit 1
git init -q -b master . && printf '/.origin/\n/empty/\n/lines.sh\n/plain/\n/scratch/\n/w/\n' > .gitignore &&
	echo tracked > tracked && g submodule add -q ./.origin sub && git add .gitignore tracked &&
	git commit -q -m base || exit 1
git switch -q -c broken && git update-index --cacheinfo 160000,1234567890123456789012345678901234567890,sub &&
	git commit -q -m broken && git switch -q master && git submodule update -q || exit 1
git config status.showUntrackedFiles no && git config diff.ignoreSubmodules all || exit 1
mkdir empty plain && echo kept > plain/kept || exit 1
for name in clean untracked staged modified insub locked stale; do
	git worktree add -q --detach "scratch/wt/$name" && g -C "scratch/wt/$name" submodule update -q --init || exit 1
done
echo new > scratch/wt/untracked/new
echo new > scratch/wt/staged/new && git -C scratch/wt/staged add new || exit 1
echo changed > scratch/wt/modified/tracked
echo new > scratch/wt/insub/sub/new
git worktree lock scratch/wt/locked && rm -rf scratch/wt/stale || exit 1

cat > lines.sh <<'LINES'
unset BASH_ENV
root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
set -- "${@//HERE/$root}"
out=$(mktemp) err=$(mktemp)
exec 3>&1 4>&2 > "$out" 2> "$err"
trap 'status=$?; exec >&3 2>&4; printed=$(cat "$out"); cd "$root"
	eval "$AFTER" || { echo "after: $AFTER"; cat "$out" "$err"; status=3; }
	rm -f "$out" "$err"; exit $status' EXIT
LINES

