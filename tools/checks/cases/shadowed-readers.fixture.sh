#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository shadowed-readers.cases reads, each file one commit
# behind a working tree that edits it: copy.c adds the field `int saved; /* copy of kp.addr */` beside a
# function that still reads `kp.addr` and one that reads `saved`, plain.c adds a field whose comment names
# no other field, alone.c adds a copy of a field nothing else reads, and note.c adds one whose only other
# reader sits in a comment. moved.c and movedcopy.c are renamed in the index, from a file committed with such a
# field, which an edit leaves as it is, and from one without it, which the edit adds.
#
# Usage: bash tools/checks/cases/shadowed-readers.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master . || exit 1
for name in copy plain alone note; do
	printf 'struct %s {\n\tint other;\n};\n\nstatic long handler(struct %s *h)\n{\n\treturn h->kp.addr;\n}\n' "$name" "$name" > "$name.c"
done
printf 'struct alone {\n\tint other;\n};\n' > alone.c
printf '/* kp.addr is read nowhere else */\nstruct note {\n\tint other;\n};\n' > note.c
# <name>: a struct <name> with a copy of kp.addr in a field and a function that reads kp.addr
copied() {
	printf 'struct %s {\n\tint other;\n\tint saved; /* copy of kp.addr */\n};\n\nstatic long %s_handler(struct %s *h)\n{\n\treturn h->kp.addr;\n}\n' "$1" "$1" "$1"
}
copied had > had.c
copied lacked | grep -v saved > lacked.c
git add . && git commit -q -m base || exit 1
git mv had.c moved.c && sed -i 's/int other;/int another;/' moved.c || exit 1
git mv lacked.c movedcopy.c && copied lacked > movedcopy.c || exit 1
printf 'struct copy {\n\tint other;\n\tint saved; /* copy of kp.addr */\n};\n\nstatic long handler(struct copy *h)\n{\n\treturn h->kp.addr;\n}\n\nstatic long own(struct copy *h)\n{\n\treturn h->saved;\n}\n' > copy.c
printf 'struct plain {\n\tint other;\n\tint saved; /* the count */\n};\n\nstatic long handler(struct plain *h)\n{\n\treturn h->kp.addr;\n}\n' > plain.c
printf 'struct alone {\n\tint other;\n\tint saved; /* copy of kp.addr */\n};\n' > alone.c
printf '/* kp.addr is read nowhere else */\nstruct note {\n\tint other;\n\tint saved; /* copy of kp.addr */\n};\n' > note.c

