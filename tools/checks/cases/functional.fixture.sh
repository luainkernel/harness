#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository functional.cases runs the check in: the tag base holds
# lib/x.sh, lib/x.js, lib/x.lua and README.md, each under a copyright header, and each other tag one commit over
# it: moved, lib/x.sh moved under tools/; changed, another line in lib/x.sh; doc, another line in README.md;
# docmoved, README.md moved under tools/; accented, lib/é.sh added; header, the year of every header extended;
# remarked, another comment in lib/x.js and in lib/x.sh, and spacing in README.md; coded, another value in
# lib/x.js; luaremarked, another comment in lib/x.lua; and luacoded, another value in it. Beside them bin/luac
# stands for the compiler of a host that holds it under that name: it lists a file less its -- comments.
#
# Usage: bash tools/checks/cases/functional.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
mkdir bin && printf '%s\n' '#!/bin/sh' 'if [ "$1" = -p ]; then cat; else sed "/^[[:space:]]*--/d" "$4"; fi' > bin/luac &&
	chmod +x bin/luac || exit 1

# the header of a file, in the comment its kind takes
header() { printf '%s SPDX-FileCopyrightText: (c) %s Ring Zero Desenvolvimento de Software LTDA%s\n' "$1" "$2" "$3"; }
git init -q -b master && mkdir lib &&
	{ header '#' 2026; echo 'echo one'; } > lib/x.sh && { header '//' 2026; echo 'const x = 1'; } > lib/x.js &&
	{ header -- 2026; echo 'return 1'; } > lib/x.lua && { header '<!--' 2026 ' -->'; echo 'a document'; } > README.md &&
	git add lib README.md && git commit -q -m base && git tag base || exit 1

# the tag <name>, over base, of what <change> makes of it
tagged() {
	git checkout -q base && mkdir -p tools && eval "$2" && git commit -q -a -m "$1" && git tag "$1" || exit 1
}
tagged moved 'git mv lib/x.sh tools/x.sh'
tagged changed 'echo "echo two" > lib/x.sh'
tagged doc 'echo "another line" >> README.md'
tagged docmoved 'git mv README.md tools/notes'
tagged accented 'echo "echo one" > lib/é.sh && git add lib/é.sh'
tagged header 'sed -i "s/(c) 2026 /(c) 2026-2027 /" lib/x.sh lib/x.js lib/x.lua README.md'
tagged remarked 'echo "// why" >> lib/x.js && echo "# why" >> lib/x.sh && sed -i "s/document\$/document  /" README.md && echo >> README.md'
tagged coded 'sed -i "s/x = 1/x = 2/" lib/x.js'
tagged luaremarked 'echo "-- why" >> lib/x.lua'
tagged luacoded 'sed -i "s/return 1/return 2/" lib/x.lua'

