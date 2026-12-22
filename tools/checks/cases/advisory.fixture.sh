#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the workspace of workspace.sh that advisory.cases runs in, whose
# .agents/harness.conf and project's name own as a check of their own advisory.sh runs: the workspace's
# own.sh prints nothing, and project-wt's prints that it ran. Beside it, adv, a checkout whose second commit
# adds an AGENTS.md with a bullet that names nothing of the project and whose keys name no check. And read,
# long, grown and noun, each a checkout whose tag <name>-base holds a file that <name>-head renames and edits:
# a rule gains a bullet that names nothing; a C file with a long function takes an edit of another one; a
# function of a C file grows; and the one typedef of a C file takes a noun.
#
# Usage: bash tools/checks/cases/advisory.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
(. "$cases/workspace.sh" "$1") || exit 1
cd "$1" || exit 1
printf 'advisory=own\n' | tee -a workspace/.agents/harness.conf >> workspace/project/.agents/harness.conf
mkdir -p workspace/tools/checks project-wt/tools/checks || exit 1
printf 'exit 0\n' > workspace/tools/checks/own.sh
printf 'echo "own: the check of the project ran"\n' > project-wt/tools/checks/own.sh

git init -q -b master adv && cd adv || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git remote add origin https://github.com/example/proj
echo base > README.md && git add README.md && git commit -q -m 'lesson: start' || exit 1
printf '* A lesson about the kernel that holds for any project.\n' > AGENTS.md
git add AGENTS.md && git commit -q -m 'lesson: add a rule' || exit 1
cd ..

# <repo> <from> <to> <edit>: <from>, holding stdin, committed as <repo>-base, renamed to <to>, edited by <edit>
# and committed as <repo>-head
renamed() {
	git init -q -b master "$1" && cd "$1" && mkdir -p "$(dirname "$2")" && cat > "$2" && git add "$2" &&
		git commit -q -m 'lesson: start' && git tag "$1-base" &&
		git mv "$2" "$3" && eval "$4" && git add "$3" && git commit -q -m 'lesson: move it' &&
		git tag "$1-head" && cd .. || exit 1
}
# a C file of the functions long, of 34 lines, and short, of 2
long=$(printf 'static int long_one(int n)\n{\n'; printf '\tn += %d;\n' {1..33}; printf '\treturn n;\n}\n')
short=$'static int short_one(int n)\n{\n\tn += 1;\n\treturn n;\n}'
renamed read .agents/rules/a.md .agents/rules/b.md 'printf "\n* Another lesson that holds anywhere.\n" >> .agents/rules/b.md' \
	<<< '* A lesson about the kernel that holds for any project.'
renamed long a.c b.c "sed -i '/short_one/,\$ s/n += 1;/n += 2;/' b.c" <<< "$long"$'\n\n'"$short"
renamed grown a.c b.c "sed -i 's/n += 1;\$/n += 1;\\n\\tn += 2;\\n\\tn += 3;\\n\\tn += 4;\\n\\tn += 5;\\n\\tn += 6;/' b.c" <<< "$short"
renamed noun a.c b.c "sed -i 's/luax_t;/luax_state_t;/' b.c" <<< $'typedef struct luax_s {\n\tint a;\n\tint b;\n\tint c;\n} luax_t;'

