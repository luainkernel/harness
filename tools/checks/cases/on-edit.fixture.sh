#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkout on-edit.cases edits, whose tools/checks links to the
# checks beside these cases: leak.txt names a path in a home directory, ignored.txt names one too under
# a .gitignore that keeps it out, and clean.txt names none; tracked.txt, committed with a path in a home
# directory, takes a line that names none; moved.txt and movedleak.txt are renamed in the index from files
# committed, the first with such a path, taking a line that names none, the second without it, taking the path.
# *.txt, untracked, names a path in a home directory beside ab.txt, committed, which its name matches as a
# pattern; k[e]y:s.txt is tracked.txt under a name that holds a colon and what a regex reads.
# Under ws/, the workspace of workspace.sh, whose workspace,
# plain and project-wt carry no tools/checks, each with a leak.txt that names a path in a home directory,
# and plain a clean.txt that names none; project's .agents/harness.conf names vendor/ as vendored, and
# project-wt carries a vendor/leak.txt that names a path in a home directory too. AGENTS.md carries a
# bullet that names nothing of the project. own/ is a checkout of luainkernel/harness whose rules each hold a
# committed line that names an issue and one that names none: kept.md has the second cut short, taught.md takes a
# line that names another, and grown.md one that names none.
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
# and so do q"u.txt and a\tb.txt, each a name a double quote or a backslash is part of
echo "the key sits in $home" > 'q"u.txt' && echo "the key sits in $home" > 'a\tb.txt' || exit 1
echo ignored.txt > .gitignore
echo "the key sits where the argument names" > clean.txt
echo "the key sits in $home" > tracked.txt
printf '%s\n' one two three four "the key sits in $home" > keys.txt
printf 'the %s line of a file that is long enough to stay a rename\n' first second third fourth fifth > plain.txt
git add tracked.txt keys.txt plain.txt && git -c user.name=cases -c user.email=cases@example.invalid commit -q -m tracked &&
	echo "and the argument names it" >> tracked.txt
git mv keys.txt moved.txt && echo "and the argument names it" >> moved.txt || exit 1
git mv plain.txt movedleak.txt && echo "the key sits in $home" >> movedleak.txt || exit 1
printf '* A lesson about the kernel that holds for any project.\n' > AGENTS.md
echo "nothing here" > ab.txt && git add ab.txt && git -c user.name=cases -c user.email=cases@example.invalid commit -q -m beside ab.txt &&
	echo "the key sits in $home" > '*.txt' || exit 1
echo "the key sits in $home" > 'k[e]y:s.txt' && git add ':(literal)k[e]y:s.txt' &&
	git -c user.name=cases -c user.email=cases@example.invalid commit -q -m colon && echo "and the argument names it" >> 'k[e]y:s.txt' || exit 1
mkdir ws && (. "$cases/workspace.sh" "$PWD/ws") || exit 1
for tree in ws/workspace ws/workspace/plain ws/project-wt; do
	echo "the key sits in $home" > "$tree/leak.txt"
done
echo "the key sits where the argument names" > ws/workspace/plain/clean.txt
printf 'vendored=(^|/)vendor/\n' >> ws/workspace/project/.agents/harness.conf &&
	mkdir ws/project-wt/vendor && echo "the key sits in $home" > ws/project-wt/vendor/leak.txt || exit 1
git init -q own && cd own && git remote add origin https://github.com/luainkernel/harness || exit 1
mkdir -p tools .agents/rules && ln -s "$checks" tools/checks || exit 1
for rule in kept taught grown; do printf '* A lesson #12 taught.\n* A lesson that names nothing at all.\n' > .agents/rules/$rule.md; done
git add .agents && git -c user.name=cases -c user.email=cases@example.invalid commit -q -m rules || exit 1
sed -i 's/ at all\.$/./' .agents/rules/kept.md && echo '* A lesson #13 taught.' >> .agents/rules/taught.md &&
	echo '* A lesson that names nothing.' >> .agents/rules/grown.md

