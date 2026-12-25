#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts design-version.cases runs the check in, each with
# doc/design/v0.1/spec.md committed, but first, which has no commit, and the paths of its line below staged:
# a file at each, and for moved the directory v0.1 renamed to v0.2.
#
# Usage: bash tools/checks/cases/design-version.fixture.sh <dir>

dir=$1
stage() {
	local name=$1 path
	shift
	git init -q "$dir/$name" && cd "$dir/$name" && mkdir -p doc/design/v0.1 && echo spec > doc/design/v0.1/spec.md || exit 1
	[ "$name" = first ] || { git add . && git -c user.name=cases -c user.email=cases@example.invalid commit -q -m base; } || exit 1
	for path; do
		mkdir -p "$(dirname "$path")" && echo text > "$path"
	done
	git add .
}
stage version doc/design/v0.2/spec.md
stage plural docs/design/v0.2/spec.md
stage bare doc/design/1.2/spec.md
stage major doc/design/v2/spec.md
stage suffix doc/design/v0.2-rc1/spec.md
stage below doc/design/proposals/v0.2/README.md
stage first
stage moved
git mv doc/design/v0.1 doc/design/v0.2
stage old doc/design/v0.1/notes.md
echo more >> doc/design/v0.1/spec.md
git add .
stage layout doc/design/set.md doc/design/tls/README.md doc/design/testing.md doc/design/decisions/12-name.md \
	doc/design/proposals/1023-name.md doc/design/proposals/1024-name/README.md
stage file doc/design/v0.2.md
stage elsewhere doc/guide/v0.2/index.md
stage none

