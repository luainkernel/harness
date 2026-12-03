#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories leak-guard.cases pushes from, each one commit
# past the trunk its origin/master names: leak/, whose commit message names a path in a home directory,
# and clean/, whose message names none; beside them vault/, a clone the cases list in LUNATIK_CONSUMERS.
#
# Usage: bash tools/checks/cases/leak-guard.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
# <repo> with a root on its trunk and a commit past it under the message <message>
repo() {
	git init -q -b work "$1" && git -C "$1" remote add origin https://github.com/o/r.git &&
		git -C "$1" commit -q --allow-empty -m root &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD &&
		git -C "$1" commit -q --allow-empty -m "$2"
}
# the home directory spelt with an escape, so this file carries none of its own
repo leak $'x: read the key\n\nIt sits in /\x68ome/someone/keys.' || exit 1
repo clean $'x: read the key\n\nIt sits where the argument names.' || exit 1
git init -q vault

