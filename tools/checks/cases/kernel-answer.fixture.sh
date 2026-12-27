#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories kernel-answer.cases reads, each of one commit over
# a base and named for that commit: rcu adds a function that takes the RCU read lock, its body saying
# nothing of the kernel's answer; cited adds the same under a body that names Documentation/RCU/whatisRCU.rst;
# call adds the lock call alone to a function the base has, which is no mechanism; locking adds a function
# that takes a spinlock, under a body that says nothing; refcount adds one that takes a kref, under a body
# that names the kref page; and field adds a bool beside an embedded hlist_node, under a body that
# names the page of the lists. undiffed, coloured are field in a repository whose attributes mark a C file -diff
# and in one that sets color.ui to always.
#
# Usage: bash tools/checks/cases/kernel-answer.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# a repository <name> whose commit <message> adds the C <code> to a file whose base is a struct and a function
repository() {
	git init -q -b master "$1" && cd "$1" || exit 1
	printf 'struct item {\n\tstruct hlist_node node;\n};\n\nstatic void walk(void)\n{\n}\n' > file.c
	git add file.c && git commit -q -m base || exit 1
	printf '%b' "$3" >> file.c
	git commit -q -a -m "$2" -m "$4" || exit 1
	cd ..
}

repository rcu 'walk: read under RCU' 'static void reader(void)\n{\n\trcu_read_lock();\n}\n' 'A reader of the table.'
repository cited 'walk: read under RCU' 'static void reader(void)\n{\n\trcu_read_lock();\n}\n' 'Documentation/RCU/whatisRCU.rst says a reader that blocks needs SRCU, and this one does not.'
repository locking 'walk: serialise the table' 'static void writer(void)\n{\n\tspin_lock(&lock);\n}\n' 'A writer of the table.'
repository refcount 'walk: hold the item' 'static void hold(struct kref *k)\n{\n\tkref_get(k);\n}\n' 'Documentation/core-api/kref.rst is the page for the count.'
repository field 'item: remember the unlink' '\nstruct flag {\n\tstruct hlist_node node;\n\tbool unlinked;\n};\n' 'Documentation/RCU/listRCU.rst, for the walk.'
cp -r field undiffed && echo '*.c -diff' > undiffed/.git/info/attributes || exit 1
cp -r field coloured && git -C coloured config color.ui always || exit 1

git init -q -b master call && cd call || exit 1
printf 'static void walk(void)\n{\n}\n' > file.c
git add file.c && git commit -q -m base && printf 'static void walk(void)\n{\n\trcu_read_lock();\n}\n' > file.c &&
	git commit -q -a -m 'walk: take the read lock' -m 'A reader of the table.'

