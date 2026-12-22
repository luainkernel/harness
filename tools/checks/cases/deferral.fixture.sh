#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees deferral.cases reads: tree/, whose .agents/harness.conf
# names lib/ and tests/ as its code, lib/linux/ as generated, lib/vendor/ as vendored and tests/ as its tests,
# and mylib_defer and mylib_initdefer as its deferral calls, with a file of lib/ that defers nothing and
# lib/old.c, which defers a work, committed, and uncommitted beside them a work, a tasklet and a call of the
# project's own in lib/, a work again under tests/, lib/vendor/, lib/linux/ and, outside the code key, src/, lines
# that only name a deferral, in a comment, a macro and a longer name, and an edit of lib/old.c that adds a
# line that defers nothing and one of lib/edited.c that adds a deferral; and bare/, whose conf names no
# deferral call, holding a call of the project's own and a work.
#
# Usage: bash tools/checks/cases/deferral.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

for tree in tree bare; do
	git init -q -b master "$tree" && mkdir -p "$tree/.agents" "$tree/lib/linux" "$tree/tests" "$tree/lib/vendor" "$tree/src" || exit 1
	printf 'static int idle(int x)\n{\n\treturn x + 1;\n}\n' > "$tree/lib/idle.c"
done
printf 'code=^(lib|tests)/\ngenerated=^lib/linux/\nvendored=^lib/vendor/\ntests=^tests/\ndeferral=mylib_defer|mylib_initdefer\n' > tree/.agents/harness.conf
printf 'code=^(lib|tests)/\n' > bare/.agents/harness.conf
printf 'static void old(struct work_struct *w)\n{\n\tqueue_work(wq, w);\n}\n' > tree/lib/old.c
printf 'static void edited(void)\n{\n}\n' > tree/lib/edited.c
for tree in tree bare; do
	git -C "$tree" add . && git -C "$tree" commit -q -m base || exit 1
done

# a function of <name> that calls <call> with a work
defer() { printf 'static void %s(struct work_struct *w)\n{\n\t%s(wq, w);\n}\n' "$1" "$2"; }
defer work queue_work > tree/lib/work.c
defer tasklet tasklet_setup > tree/lib/tasklet.c
defer own mylib_defer > tree/lib/own.c
defer work queue_work > tree/tests/work.c
defer work queue_work > tree/lib/vendor/work.c
defer work queue_work > tree/lib/linux/work.c
defer work queue_work > tree/src/work.c
printf '/*\n * queue_work(wq, w) runs it\n */\n' > tree/lib/comment.c
printf '#define LATER(w) queue_work(wq, w)\n' > tree/lib/macro.c
defer longer my_queue_work > tree/lib/longer.c
printf '\tint more = 1;\n' >> tree/lib/old.c
printf '\tmylib_initdefer(wq, w);\n' >> tree/lib/edited.c
defer own mylib_defer > bare/lib/own.c
defer work queue_work > bare/lib/work.c
defer work queue_work > tree/lib/a=b.c

