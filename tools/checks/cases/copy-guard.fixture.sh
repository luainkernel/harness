#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories copy-guard.cases reads, each from a commit of its
# own: copied stages a guard of the harness under deps/, older one of its files as an earlier commit of
# the harness held it, loose holds a guard untracked under vendor/ and a file of its own, shared stages
# the harness's licence and ignore list, a file of its own and the harness as a mount, removed stages the
# removal of a copy, refreshed holds unstaged over a file it tracks a guard of the harness, linked stages
# a guard in place of the link it tracks to one, and clone, whose origin is the harness's, stages a guard
# as the harness's own checkout does.
#
# Usage: bash tools/checks/cases/copy-guard.fixture.sh <dir>

harness=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# a repository at <dir> with one commit of its own
repository() {
	git init -q -b master "$1" && printf 'own\n' > "$1/README" && git -C "$1" add README &&
		git -C "$1" commit -q -m base
}

# the file <path> of the harness at <rev> into <file>
held() {
	mkdir -p "$(dirname "$3")" && git -C "$harness" show "$1:$2" > "$3"
}

repository copied || exit 1
held HEAD tools/checks/stage-guard.sh copied/deps/harness/tools/checks/stage-guard.sh || exit 1
git -C copied add deps

repository older || exit 1
held "$(git -C "$harness" log --format=%H --diff-filter=A -- tools/checks/commands.sh | tail -n 1)" \
	tools/checks/commands.sh older/deps/commands.sh || exit 1
git -C older add deps

repository loose || exit 1
held HEAD tools/checks/agent-guard.sh loose/vendor/agent-guard.sh || exit 1
printf 'own\n' > loose/NOTES

repository shared || exit 1
held HEAD LICENSE-MIT shared/LICENSE-MIT || exit 1
held HEAD .claude/.gitignore shared/.claude/.gitignore || exit 1
printf 'exit 0\n' > shared/check.sh
git -C shared add LICENSE-MIT .claude/.gitignore check.sh || exit 1
git -C shared update-index --add --cacheinfo "160000,$(git -C "$harness" rev-parse HEAD),harness"

repository removed || exit 1
held HEAD tools/checks/stage-guard.sh removed/stage-guard.sh || exit 1
git -C removed add stage-guard.sh && git -C removed commit -q -m copy && git -C removed rm -q stage-guard.sh || exit 1

repository refreshed || exit 1
printf 'old\n' > refreshed/NOTES && git -C refreshed add NOTES && git -C refreshed commit -q -m notes || exit 1
held HEAD tools/checks/stage-guard.sh refreshed/NOTES || exit 1

repository linked || exit 1
ln -s harness/tools/checks/stage-guard.sh linked/stage-guard.sh && git -C linked add stage-guard.sh &&
	git -C linked commit -q -m link && rm linked/stage-guard.sh || exit 1
held HEAD tools/checks/stage-guard.sh linked/stage-guard.sh && git -C linked add stage-guard.sh || exit 1

repository clone || exit 1
git -C clone remote add origin "$(git -C "$harness" remote get-url origin)" || exit 1
held HEAD tools/checks/stage-guard.sh clone/tools/checks/stage-guard.sh || exit 1
git -C clone add tools
# spaced/, as loose and as refreshed, under names that hold a space
repository spaced && printf 'old\n' > 'spaced/NOTES of ours' && git -C spaced add . && git -C spaced commit -q -m notes || exit 1
held HEAD tools/checks/agent-guard.sh 'spaced/vendor/a guard.sh' || exit 1
held HEAD tools/checks/stage-guard.sh 'spaced/NOTES of ours' || exit 1
# lo\tse/, as loose, under a directory whose name holds a backslash
repository 'lo\tse' || exit 1
held HEAD tools/checks/agent-guard.sh 'lo\tse/vendor/agent-guard.sh' || exit 1

