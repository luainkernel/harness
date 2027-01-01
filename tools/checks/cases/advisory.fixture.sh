#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the workspace of workspace.sh that advisory.cases runs in, whose
# .agents/harness.conf and project's name own as a check of their own advisory.sh runs: the workspace's
# own.sh prints nothing, and project-wt's prints that it ran. Beside it, adv, a checkout whose second commit
# adds an AGENTS.md with a bullet that names nothing of the project and whose keys name no check. And read,
# long, grown and noun, each a checkout whose tag <name>-base holds a file that <name>-head renames and edits:
# a rule gains a bullet that names nothing; a C file with a long function takes an edit of another one; a
# function of a C file grows; and the one typedef of a C file takes a noun. Last, typed, a link replaced by a
# C file with the long function, and linkadd, links to such a file added and put in place of another; and blank,
# accented, bracketed and dashed, each an ab.c joined by a C file with the long function, named with a space, with
# a byte past ASCII, with a glob that matches ab.c and with a hyphen that opens it; and
# dashedshort, dashed with a short one. And keyless, whose change adds a short C file, and neither, whose change
# adds a text, neither with a conf; the checkouts of C the cases expect silent name a code key. And proofs, whose
# conf has a code and a tests key and whose two commits each add code and a test, so one-mechanism.sh alone reports.
# And passage and cutpassage, checkouts of luainkernel/harness: a rule gains a line in the first, which
# added-passage.sh alone reports, and loses one in the second, which no check reports.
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

# typed, a link to nothing committed as typed-base and a C file with the long function in its place as typed-head
git init -q -b master typed && cd typed && ln -s t a.c && git add a.c && git commit -q -m 'lesson: start' &&
	git tag typed-base && rm a.c && echo "$long" > a.c && git add a.c && git commit -q -m 'lesson: write it' &&
	git tag typed-head && cd .. || exit 1
# linkadd, a C file with the long function and one with the short, committed as linkadd-base, and as
# linkadd-head a link added to the first and one in place of the second
git init -q -b master linkadd && cd linkadd && echo "$long" > a.c && echo "$short" > c.c && git add a.c c.c &&
	git commit -q -m 'lesson: start' && git tag linkadd-base && ln -s a.c b.c && ln -sf a.c c.c && git add b.c c.c &&
	git commit -q -m 'lesson: link them' && git tag linkadd-head && cd .. || exit 1
# <repo> <path>: ab.c committed as <repo>-base, and <path> with the long function as <repo>-head
odd() {
	git init -q -b master "$1" && cd "$1" && echo "$short" > ab.c && git add ab.c && git commit -q -m 'lesson: start' &&
		git tag "$1-base" && echo "$long" > "$2" && git add . && git commit -q -m 'lesson: write it' &&
		git tag "$1-head" && cd .. || exit 1
}
odd blank 'a b.c'
odd accented 'é.c'
odd bracketed 'a[b].c'
odd dashed ./-d.c
long=$short odd dashedshort ./-d.c

# escaped, a C file with the long function renamed to a name git quotes even under core.quotePath=false, taking an edit of another one
renamed escaped a.c 'b".c' "sed -i '/short_one/,\$ s/n += 1;/n += 2;/' 'b\".c'" <<< "$long"$'\n\n'"$short"
# pattern, a[b].sh, whose third line runs inline code, edited further down, and ab.sh, edited at its third line
git init -q -b master pattern && cd pattern && printf '%s\n' 'a=1' 'b=2' 'python3 -c 1' 'c=3' > 'a[b].sh' &&
	printf '%s\n' 'd=1' 'e=2' 'f=3' > ab.sh && git add . && git commit -q -m 'lesson: start' &&
	git tag pattern-base && sed -i 's/c=3/c=4/' 'a[b].sh' && sed -i 's/f=3/f=4/' ab.sh &&
	git commit -q -am 'lesson: edit both' && git tag pattern-head && cd .. || exit 1

# <repo> <file>: a file of text committed as <repo>-base, and <file>, holding stdin, added as <repo>-head
adds() {
	git init -q -b master "$1" && cd "$1" && echo base > README && git add README && git commit -q -m 'lesson: start' &&
		git tag "$1-base" && cat > "$2" && git add "$2" && git commit -q -m 'lesson: add it' &&
		git tag "$1-head" && cd .. || exit 1
}
adds keyless a.c <<< "$short"
adds neither notes.txt <<< 'a note'
git init -q -b master proofs && cd proofs && mkdir lib tests .agents &&
	printf 'code=^lib/\ntests=^tests/\n' > .agents/harness.conf && echo base > README && git add README &&
	git commit -q -m 'lesson: start' && git tag proofs-base || exit 1
for fix in one two; do
	echo "$fix" > lib/$fix.txt && echo "$fix" > tests/$fix.txt && git add lib tests && git commit -q -m "lesson: fix $fix" || exit 1
done
git tag proofs-head && cd .. || exit 1
for repo in passage cutpassage; do
	git init -q -b master $repo && cd $repo && git remote add origin https://github.com/luainkernel/harness &&
		mkdir -p .agents/rules && printf '* A lesson of the base.\n* Another one.\n' > .agents/rules/a.md && git add . &&
		git commit -q -m 'lesson: start' && git tag $repo-base || exit 1
	case $repo in
	passage) echo '* A lesson that the change adds.' >> .agents/rules/a.md ;;
	cutpassage) sed -i '/Another one/d' .agents/rules/a.md ;;
	esac && git commit -q -am 'lesson: edit it' && git tag $repo-head && cd .. || exit 1
done
for repo in long linkadd dashedshort escaped; do
	mkdir -p "$repo/.agents" && printf 'code=.\n' > "$repo/.agents/harness.conf" || exit 1
done

