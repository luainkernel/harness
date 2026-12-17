#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts pre-commit.cases runs the hook in, each with its
# index staged and nothing committed:
#   gitlink  only the gitlink of a mount, as a commit that moves a pin stages it
#   clean    a text file that carries nothing of its machine
#   leaky    a text file that names a home directory
#   none     nothing
# and beside them stderr.sh, which a case names as its BASH_ENV, so that bash reads it before the
# hook: what the hook prints on stderr is then part of what the case reads, and its children, which
# bash starts with no BASH_ENV, are left as they were.
#
# Usage: bash tools/checks/cases/pre-commit.fixture.sh <dir>

dir=$1
for name in gitlink clean leaky none; do
	git init -q "$dir/$name" && cd "$dir/$name" || exit 1
done
cd "$dir/gitlink" && git update-index --add --cacheinfo 160000,1111111111111111111111111111111111111111,mount
cd "$dir/clean" && echo 'nothing of a machine' > notes.txt && git add notes.txt
cd "$dir/leaky" && printf "see /%s/someone/work\n" home > notes.txt && git add notes.txt
cat > "$dir/stderr.sh" <<'STDERR'
exec 2>&1
unset BASH_ENV
STDERR

