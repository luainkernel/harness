#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories push-guard.cases pushes from: <dir> holds one
# commit, written with a fixed author, committer and date so that its hash, which the cases name as a
# lease, is the same on every run, <dir>/other is a repository of its own that does not hold it, and
# <dir>/stopped one with a rebase in progress, which <dir>/'stopped too' links to under a name that
# holds a space, and <dir>/feature one on a branch that is not the trunk, <dir>/detached one on no branch,
# whose push refspec maps a branch onto the trunk.
# <dir>/mapped, upstream, tracking, matching, mirror and patterned are on a branch b whose configuration
# maps a push onto the trunk. <dir>/aliased is on a branch b too, and its configuration defines aliases: p, q
# and s run push, s in a shell, ci and cm run commit, co and trunk run checkout, home runs it in a shell, st
# runs status, lg runs log in a shell, and loop1 and loop2 name each other. Its configuration also holds aliases
# as the command key of a subsection: sp and 'Sub Name' run push, sci and c+ commit, sco checkout and sst status.
# via runs sp, e runs push under an empty subsection, and ps and sc are each written in both forms, push in one
# and status in the other. <dir>/commented, clean and pending are on a branch b one commit past origin's master:
# commented adds a Lua comment of two lines, clean one of one line, and pending one of one line, with a two-line
# one in its working tree that no commit holds. foreign adds what commented does, and holds no harness.conf.
# fresh is as clean, with a new.lua git does not track that holds a two-line comment. pending has a branch other
# at b's commit's parent. harnessed adds what commented does, and its origin is the harness's.
#
# Usage: bash tools/checks/cases/push-guard.fixture.sh <dir>

cases=$(dirname "$(readlink -f "$0")")
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid GIT_AUTHOR_DATE='2026-01-01T00:00:00Z'
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid GIT_COMMITTER_DATE='2026-01-01T00:00:00Z'
git init -q -b master . && git commit -q --allow-empty -m root || exit 1
git init -q -b master other && git -C other commit -q --allow-empty -m other
git init -q -b master stopped && mkdir stopped/.git/rebase-merge && ln -s stopped 'stopped too'
git init -q -b feature feature
git init -q -b master detached && git -C detached commit -q --allow-empty -m d && git -C detached checkout -q --detach &&
	git -C detached config remote.origin.push refs/heads/x:refs/heads/master
git init -q -b b mapped && git -C mapped config remote.origin.push refs/heads/b:refs/heads/master
git init -q -b b upstream && git -C upstream config push.default upstream &&
	git -C upstream config branch.b.merge refs/heads/master && git -C upstream config branch.c.merge refs/heads/c
git init -q -b b tracking && git -C tracking config push.default tracking && git -C tracking config branch.b.merge master
git init -q -b b matching && git -C matching config push.default matching
git init -q -b b mirror && git -C mirror config remote.backup.mirror true
git init -q -b b patterned && git -C patterned config remote.origin.push 'refs/heads/*:refs/heads/*'
git init -q -b b aliased && git -C aliased config alias.p push && git -C aliased config alias.q 'p origin' &&
	git -C aliased config alias.s '!git push origin HEAD:master' && git -C aliased config alias.st status &&
	git -C aliased config alias.loop1 loop2 && git -C aliased config alias.loop2 loop1 &&
	git -C aliased config alias.ci commit && git -C aliased config alias.cm 'ci -a' &&
	git -C aliased config alias.co checkout && git -C aliased config alias.trunk 'co master' &&
	git -C aliased config alias.home '!git checkout master' && git -C aliased config alias.lg '!git log'
cat >> aliased/.git/config <<'CONFIG' || exit 1
[alias "sp"]
	command = push
[alias "Sub Name"]
	command = push
[alias "sci"]
	command = commit
[alias "c+"]
	command = commit
[alias "sco"]
	command = checkout
[alias "sst"]
	command = status
[alias ""]
	e = push
[alias]
	via = sp origin
	ps = push
	sc = status
[alias "ps"]
	command = status
[alias "sc"]
	command = push
CONFIG

# <dir>/a"b\tc, on a branch that is not the trunk with a rebase in progress, under a name that holds a double
# quote and a backslash
git init -q -b feature 'a"b\tc' && mkdir 'a"b\tc/.git/rebase-merge' || exit 1

# <dir>/<name> on a branch b whose commit adds <lua> to origin's master
branched() {
	git init -q -b master "$1" && : > "$1/x.lua" && git -C "$1" add x.lua && git -C "$1" commit -q -m base &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD && git -C "$1" checkout -q -b b &&
		printf "$2" > "$1/x.lua" && git -C "$1" commit -q -a -m b || exit 1
}
branched commented 'local x\n\n-- one\n-- two\nlocal y\n'
branched clean 'local x\n\n-- one\nlocal y\n'
branched pending 'local x\n\n-- one\nlocal y\n'
branched foreign 'local x\n\n-- one\n-- two\nlocal y\n'
branched fresh 'local x\n\n-- one\nlocal y\n'
for name in commented clean pending fresh; do mkdir "$name/.agents" && : > "$name/.agents/harness.conf" || exit 1; done
printf 'local x\n\n-- one\n-- two\nlocal y\n' > pending/x.lua
cp pending/x.lua fresh/new.lua
# served by its origin, the harness's own, with no harness.conf
branched harnessed 'local x\n\n-- one\n-- two\nlocal y\n'
git -C harnessed remote add origin "$(git -C "$cases" remote get-url origin)" || exit 1
git -C pending branch other origin/master

