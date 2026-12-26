#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository implement-guard.cases reads: a binding and a
# check committed, and a change to the binding staged, so a commit made over it carries code, as the
# code key of its .agents/harness.conf reads lib/ and a lunatik* file at its top.
#
# Usage: bash tools/checks/cases/implement-guard.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master . || exit 1
mkdir .agents lib tools
printf 'code=^(lib|common|tests|examples|autogen|bin)/|^lunatik[^/]*$\n' > .agents/harness.conf
printf 'static int luaset_new(lua_State *L)\n{\n\treturn 0;\n}\n' > lib/luaset.c
printf 'exit 0\n' > tools/check.sh
git add lib/luaset.c tools/check.sh && git commit -q -m base || exit 1
printf '/* a change */\n' >> lib/luaset.c
git add lib/luaset.c

# another repository, which carries no .agents/harness.conf, with a test staged: the project's code key
# is not its own
git init -q -b master other || exit 1
mkdir other/tests
printf 'return true\n' > other/tests/x.lua
git -C other add tests/x.lua

# accented/, a project whose one staged file of code git quotes in a list of a path a line
git init -q -b master accented && mkdir accented/.agents accented/lib && printf 'code=^lib/\n' > accented/.agents/harness.conf &&
	echo 'int a;' > accented/lib/é.c && git -C accented add lib/é.c || exit 1

# moved/, a project whose one staged change moves a file of code out of it
git init -q -b master moved && mkdir moved/.agents moved/lib moved/doc && printf 'code=^lib/\n' > moved/.agents/harness.conf &&
	printf 'int a;\n' > moved/lib/x.c && git -C moved add lib/x.c && git -C moved commit -q -m base &&
	git -C moved mv lib/x.c doc/x.c || exit 1

# under ws/, the workspace of workspace.sh, whose .agents/harness.conf names lib/ as its code, and
# workspace-wt, a worktree of it whose plain is a clone of its own, with a change staged to lib/a.c of
# the two plain, project and project-wt, and to src/b.c of the last two
mkdir ws && (. "$cases/workspace.sh" "$PWD/ws") || exit 1
printf 'code=^lib/\n' >> ws/workspace/.agents/harness.conf
git -C ws/workspace worktree add -q --detach "$PWD/ws/workspace-wt" HEAD &&
	git -C ws/workspace-wt -c protocol.file.allow=always submodule update -q --init plain &&
	git -C ws/workspace-wt/plain remote set-url origin https://github.com/example/plain || exit 1
for tree in ws/workspace/plain ws/workspace-wt/plain ws/workspace/project ws/project-wt; do
	printf '/* a change */\n' >> "$tree/lib/a.c"
	printf '/* a change */\n' >> "$tree/src/b.c" 2> /dev/null
	git -C "$tree" add -u || exit 1
done
# b\tc/, a project whose directory's name holds a backslash, with a file of code to add
git init -q -b master 'b\tc' && mkdir 'b\tc/.agents' 'b\tc/lib' && printf 'code=^lib/\n' > 'b\tc/.agents/harness.conf' &&
	git -C 'b\tc' commit -q --allow-empty -m base && echo 'int a;' > 'b\tc/lib/x.c' || exit 1

# spaced/, a project whose code key takes a .c of lib/ alone, with one to add whose name holds a space
git init -q -b master spaced && mkdir spaced/.agents spaced/lib && printf 'code=^lib/.*\\.c$\n' > spaced/.agents/harness.conf &&
	git -C spaced commit -q --allow-empty -m base && echo 'int a;' > 'spaced/lib/a b.c' || exit 1

# a"b\tc/, a project whose directory's name holds a double quote and a backslash, with a file of code staged; and
# under nojq/, a jq that is not there, as its status says
git init -q -b master 'a"b\tc' && mkdir 'a"b\tc/.agents' 'a"b\tc/lib' && printf 'code=^lib/\n' > 'a"b\tc/.agents/harness.conf' &&
	echo 'int a;' > 'a"b\tc/lib/x.c' && git -C 'a"b\tc' add lib/x.c || exit 1
mkdir nojq && printf '#!/bin/sh\nexit 127\n' > nojq/jq && chmod +x nojq/jq || exit 1

# run/, a project whose one commit an agent's run wrote, whose session stages a correction of 20 lines and
# leaves in the tree a file of 21 lines that no commit holds; and redesign/, the same with 21 lines staged,
# of which a file of a test holds 10
for tree in run redesign; do
	git init -q -b master $tree && mkdir $tree/.agents $tree/lib $tree/tests $tree/doc &&
		printf 'code=^(lib|tests)/\n' > $tree/.agents/harness.conf && echo 'return 1' > $tree/lib/daemon.lua &&
		git -C $tree add lib/daemon.lua && git -C $tree commit -q -m 'daemon: x' || exit 1
done
seq 20 | sed 's/^/-- /' >> run/lib/daemon.lua && git -C run add lib/daemon.lua &&
	seq 21 | sed 's/^/-- /' > run/lib/new.lua && seq 90 > run/doc/x.md || exit 1
seq 11 | sed 's/^/-- /' >> redesign/lib/daemon.lua && seq 10 | sed 's/^/-- /' > redesign/tests/daemon.lua &&
	git -C redesign add lib tests || exit 1

