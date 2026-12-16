#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, under the directory <dir>, the workspace the fixtures of the cases of a workspace's projects
# share: workspace/, a checkout of example/workspace whose .agents/harness.conf names under projects its
# submodules absent, project and plain, which mount no harness. absent is left empty, as a submodule no
# update checked out is; project, of example/project, holds lib/a.c and src/b.c, and its second commit,
# its HEAD there, adds the .agents/harness.conf that names src/ as its code; plain, of example/plain,
# holds lib/a.c and no .agents/harness.conf. Beside it, project-wt, a worktree of project at its first
# commit, whose tree carries no .agents/harness.conf, and super.sh, which a case names as its BASH_ENV,
# so that bash reads it before the guard: git answers the workspace as the superproject of the
# harness's checkout, which no case can mount the harness in, as the harness a workspace mounts is. A
# fixture appends the keys its cases read of the workspace to its .agents/harness.conf and stages what
# they commit.
#
# Usage: . tools/checks/cases/workspace.sh <dir>   (from a fixture, which sources it)

. "$(dirname "${BASH_SOURCE[0]}")/../project.sh"
root=$(harness_root)
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
mkdir -p origins/project/lib origins/project/src origins/plain/lib || exit 1
for name in project plain; do
	git init -q -b master "origins/$name" || exit 1
	printf 'int a;\n' > "origins/$name/lib/a.c"
done
printf 'int b;\n' > origins/project/src/b.c
git -C origins/project add lib src && git -C origins/project commit -q -m base || exit 1
mkdir origins/project/.agents && printf 'code=^src/\n' > origins/project/.agents/harness.conf
git -C origins/project add .agents && git -C origins/project commit -q -m conf || exit 1
git -C origins/plain add lib && git -C origins/plain commit -q -m base || exit 1

git init -q -b master workspace || exit 1
git -C workspace remote add origin https://github.com/example/workspace
for name in project plain; do
	git -C workspace -c protocol.file.allow=always submodule add -q "$PWD/origins/$name" "$name" || exit 1
	git -C "workspace/$name" remote set-url origin "https://github.com/example/$name"
done
git -C workspace -c protocol.file.allow=always submodule add -q "$PWD/origins/plain" absent || exit 1
mkdir workspace/.agents && printf 'projects=absent project plain\n' > workspace/.agents/harness.conf
git -C workspace add .gitmodules .agents && git -C workspace commit -q -m workspace || exit 1
git -C workspace submodule deinit -q -f absent || exit 1
git -C workspace/project worktree add -q --detach "$PWD/project-wt" HEAD~1 || exit 1

{
	# names no script's local shadows, since bash scopes a local over the functions its function calls
	printf 'cases_harness=%s\ncases_workspace=%s\n' "$root" "$PWD/workspace"
	cat <<'SUPER'
git() {
	if [ "$*" = "-C $cases_harness rev-parse --show-superproject-working-tree" ]; then
		printf '%s\n' "$cases_workspace"
	else
		command git "$@"
	fi
}
SUPER
} > super.sh

