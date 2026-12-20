#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkout on-edit.cases edits, whose tools/checks links to the
# checks beside these cases: leak.txt names a path in a home directory, ignored.txt names one too under
# a .gitignore that keeps it out, and clean.txt names none; tracked.txt, committed with a path in a home
# directory, takes a line that names none. Under ws/, the workspace of workspace.sh, whose workspace,
# plain and project-wt carry no tools/checks, each with a leak.txt that names a path in a home directory,
# and plain a clean.txt that names none; project's .agents/harness.conf names vendor/ as vendored, and
# project-wt carries a vendor/leak.txt that names a path in a home directory too. AGENTS.md carries a
# bullet that names nothing of the project.
#
# Usage: bash tools/checks/cases/on-edit.fixture.sh <dir>

checks=$(cd "$(dirname "$0")/.." && pwd)
cases=$(cd "$(dirname "$0")" && pwd)
cd "$1" || exit 1
git init -q . && mkdir tools && ln -s "$checks" tools/checks || exit 1
# the home directory spelt with an escape, so this file carries none of its own
home=$'/\x68ome/someone/keys'
echo "the key sits in $home" > leak.txt
echo "the key sits in $home" > ignored.txt
echo ignored.txt > .gitignore
echo "the key sits where the argument names" > clean.txt
echo "the key sits in $home" > tracked.txt
git add tracked.txt && git -c user.name=cases -c user.email=cases@example.invalid commit -q -m tracked &&
	echo "and the argument names it" >> tracked.txt
printf '* A lesson about the kernel that holds for any project.\n' > AGENTS.md
mkdir ws && (. "$cases/workspace.sh" "$PWD/ws") || exit 1
for tree in ws/workspace ws/workspace/plain ws/project-wt; do
	echo "the key sits in $home" > "$tree/leak.txt"
done
echo "the key sits where the argument names" > ws/workspace/plain/clean.txt
printf 'vendored=(^|/)vendor/\n' >> ws/workspace/project/.agents/harness.conf &&
	mkdir ws/project-wt/vendor && echo "the key sits in $home" > ws/project-wt/vendor/leak.txt || exit 1

