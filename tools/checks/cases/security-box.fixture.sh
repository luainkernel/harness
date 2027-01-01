#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the directory <dir>, what security-box.cases runs security-box.sh over: main, a repository with a
# submodule, sub, another, named, whose name holds directories of a git directory, and a script for each thing the
# box keeps out, which prints what it reached; tree, a worktree of main, its submodules filled; given/, a directory beside them; and nobox/, a bwrap that makes no box. The word secret
# stands in the configuration of main, of tree and of tree's submodules, as the user of origin's URL, and in a
# credentials file of the git directory.
#
# Usage: bash tools/checks/cases/security-box.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
mkdir given nobox && echo given > given/file && printf '#!/bin/sh\nexit 1\n' > nobox/bwrap && chmod +x nobox/bwrap || exit 1
git init -q origin && git -C origin commit -q --allow-empty -m sub || exit 1
git init -q main && cd main || exit 1
echo kept > file
echo 'cat "$1" || true' > read.sh
echo 'echo written > "$1" && cat "$1" || true' > write.sh
echo 'grep -rhs secret "$(git rev-parse --git-common-dir)"; git config --get-regexp token; git -C sub config --get-regexp token; git -C named config --get-regexp token || true' > token.sh
echo '[ "$(git remote get-url origin)" = https://example.invalid/owner/repo.git ] || echo lost' > remote.sh
echo 'printf %s "${GH_TOKEN-}"' > environment.sh
echo 'sed 1,2d /proc/net/dev | grep -v "^ *lo:" || true' > network.sh
echo '[ "$(ls -d /proc/[0-9]* | wc -l)" -lt 20 ] || echo others' > processes.sh
git -c protocol.file.allow=always submodule --quiet add "$PWD/../origin" sub &&
	git -c protocol.file.allow=always submodule --quiet add --name logs/refs/sub "$PWD/../origin" named &&
	git add . && git commit -q -m start && git worktree add -q --detach ../tree &&
	git -C ../tree -c protocol.file.allow=always submodule --quiet update --init || exit 1
git config http.token secret && git config extensions.worktreeConfig true &&
	git remote add origin https://secret@example.invalid/owner/repo.git &&
	git -C ../tree config --worktree http.token secret && git -C ../tree/sub config http.token secret &&
	git -C ../tree/named config http.token secret &&
	echo secret > .git/credentials

