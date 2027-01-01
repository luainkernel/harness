#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, under <dir>/hooked, the checkouts whose cases make real commits through a linked pre-commit, so that
# each gate runs under the environment git hands a hook, and hooked/commit.sh, which a case names as its
# BASH_ENV. The fixtures of the gates share it (luainkernel/harness#623), and mount-behind.fixture.sh, for
# whom the harness's base is its release v0.1.0 and the layer's its release v0.2.0:
#   harness   a harness of its own, a copy of the tools/ of this checkout with an AGENTS.md of 1000 bytes,
#             its hook linked, and harness-wt, a worktree of it
#   project   mounts it at harness/, links its rule and skill and a rule of its own, and wt, a worktree of it
#   bumped    a worktree of project whose mount is a commit ahead, which holds tools/new.sh and tools/own.sh
#   bare      a worktree of project, with nothing under .claude/, whose mount is not checked out
#   older, newer  worktrees of project whose settings hold no hook, and whose mounts are a commit ahead: the
#             first's commit gate does not read the settings, as that of a release before settings.sh, and
#             the second's refuses each commit in a line of its own
#   layer     a layer over it, which mounts dep/, another repository, before it, lists .agents/rules/a.md as
#             converging, layer-wt, a worktree of it, and
#             layer-bare, one whose mount is not checked out
#   layered   a project that mounts the layer at layer/, with a hook of its own, its .claude/settings.json,
#             CLAUDE.md and links what the commands of the harness under the layer write, and layered-wt, a
#             worktree of it
#   ws        a workspace of the projects first, which replaces the blank convention, and second, its hook
#             linked, and second-wt, a worktree of second
# A case hands commit.sh a checkout, the form of the commit, plain, all for git commit -a, path for git
# commit <path>, amend or dir for git --git-dir --work-tree commit, and the change, one of the arms below. The change is made over the checkout's
# base and committed through its hook; the lines the gates named are read against EXPECT, a line each,
# and the case prints where they differ and exits as git commit did: silent for a commit that passed and
# named EXPECT, status 1 for one that was refused and named it. It commits under PASSAGE_OK=1
# where the case sets no PASSAGE_OK.
#
# Usage: bash tools/checks/cases/hook.sh <dir>

checkout=$(cd "$(dirname "$0")/../../.." && pwd)
mkdir "$1/hooked" && cd "$1/hooked" || exit 1
hook=$PWD
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
g() { git -c protocol.file.allow=always "$@"; }

# <size> bytes, the last one a newline
padded() { head -c $(($1 - 1)) /dev/zero | tr '\0' x; echo; }
# the file <path> of the text <text>, its directory made
file() { mkdir -p "$(dirname "$1")" && printf "$2" > "$1"; }
# the script <path>, with the header and the trailing blank line pre-commit asks of one
script() { file "$1" '#!/bin/sh\n# SPDX-FileCopyrightText: (c) 2026 cases\n# SPDX-License-Identifier: MIT\n'"$2"'\n\n'; }
# commits the tree of <dir>, tags it as its base and links the hook at <gate>, relative to .git/hooks
base() {
	git -C "$1" add -A && git -C "$1" commit -q -m base && git -C "$1" tag "base/$1" &&
		ln -s "$2" "$1/.git/hooks/pre-commit"
}
# the worktree <name> of <project>, its mounts checked out and its base tagged
worktree() {
	git -C "$1" worktree add -q "$hook/$2" -b "$2" && g -C "$2" submodule update -q --init --recursive &&
		git -C "$2" tag "base/$2"
}
# the repository <name> of the origin <origin>, which mounts <url> at <mount>
mounting() {
	git init -q -b master "$1" && git -C "$1" remote add origin "$2" && g -C "$1" submodule add -q "$3" "$4" &&
		g -C "$1" submodule update -q --init --recursive
}
# the links of the project <name> to the rule and the skill of the harness it mounts at <mount>
links() {
	mkdir -p "$1/.claude/rules" "$1/.claude/skills" && ln -s "../../$2/.agents/rules/a.md" "$1/.claude/rules/a.md" &&
		ln -s "../../$2/.agents/skills/s" "$1/.claude/skills/s"
}

git init -q -b master harness && cp -r "$checkout/tools" harness/ && git -C harness remote add origin "$hook/harness" || exit 1
padded 1000 > harness/AGENTS.md
padded 100 > harness/CONVENTIONS.md
file harness/.agents/rules/a.md 'one rule\n'
file harness/.agents/skills/s/SKILL.md 'one skill\n'
base harness ../../tools/checks/pre-commit && git -C harness tag v0.1.0 || exit 1
git -C harness worktree add -q "$hook/harness-wt" -b harness-wt && git -C harness-wt tag base/harness-wt || exit 1

mounting project https://github.com/example/project "$hook/harness" harness && links project harness || exit 1
file project/AGENTS.md '# Project\n\nThe notes of the tree.\n'
file project/CLAUDE.md '@harness/AGENTS.md\n@harness/CONVENTIONS.md\n@AGENTS.md\n'
file project/notes.md 'notes\n'
file project/.agents/harness.conf 'budget=24576\n'
file project/.agents/rules/own.md '* Read notes.md.\n'
ln -s ../../.agents/rules/own.md project/.claude/rules/own.md
script project/tools/own.sh 'exit 0'
base project ../../harness/tools/checks/pre-commit || exit 1
worktree project wt && worktree project bumped || exit 1
script bumped/harness/tools/new.sh 'exit 2'
script bumped/harness/tools/own.sh 'exit 3'
git -C bumped/harness add tools && git -C bumped/harness commit -q -m ahead || exit 1
git -C project worktree add -q "$hook/bare" -b bare && git -C bare rm -qr .claude &&
	git -C bare commit -q --no-verify -m 'no links' && git -C bare tag base/bare || exit 1

for name in older newer; do
	worktree project $name && file $name/.claude/settings.json '{"hooks":{}}\n' || exit 1
done
sed -i '/settings\.sh" --check/d' older/harness/tools/checks/pre-commit
sed -i '2i echo "settings: a gate of the newer release"; exit 1' newer/harness/tools/checks/pre-commit
for name in older newer; do
	git -C $name/harness commit -q -a -m 'another release' && git -C $name add -A &&
		git -C $name commit -q --no-verify -m 'another release' && git -C $name tag -f base/$name > /dev/null || exit 1
done

# a repository <name> with the file <path> of the text <text>, to mount beside the harness
origin() { git init -q -b master "$1" && file "$1/$2" "$3" && git -C "$1" add -A && git -C "$1" commit -q -m base; }

origin dep README 'dep\n' && mounting layer https://github.com/example/layer "$hook/harness" harness &&
	g -C layer submodule add -q "$hook/dep" dep || exit 1
file layer/AGENTS.md '# Layer\n\nThe notes of the tree.\n'
file layer/notes.md 'notes\n'
file layer/.agents/harness.conf 'layer=yes\nconverging=.agents/rules/a.md tools/checks/push-guard.sh\nbudget=24576\n'
file layer/.agents/rules/a.md 'one\ntwo\n'
file layer/.agents/rules/layer.md '* A rule of the layer, read with notes.md.\n'
script layer/tools/checks/layer-own.sh 'exit 0'
# a hook of the layer's own, its copy of a hook of the harness, which converging lists, and one no header
# declares, which takes an argument
script layer/tools/checks/layer-guard.sh '# PreToolUse (Bash) hook: a guard of the layer.\nexit 0'
script layer/tools/checks/push-guard.sh '# PreToolUse (Bash) hook: the guard of the push the layer keeps.\nexit 0'
script layer/tools/live.sh 'exit 0'
# the layer's list: a hook at tools/live.sh, and a check of the layer's own mount, beside it, alone in a
# group of an event the layer's scripts declare too, and alone at an event
own='{"type":"command","command":"cd \\"$CLAUDE_PROJECT_DIR\\" && [ -d harness/tools ]"}'
file layer/.agents/hooks.json '{"UserPromptSubmit":[{"hooks":[{"type":"command","command":"bash \\"$CLAUDE_PROJECT_DIR\\"/tools/live.sh hook"},'"$own"']}],
"PreToolUse":[{"hooks":['"$own"']}],"SessionEnd":[{"hooks":['"$own"']}]}\n'
base layer ../../harness/tools/checks/pre-commit && git -C layer tag v0.2.0 || exit 1
worktree layer layer-wt || exit 1
git -C layer worktree add -q "$hook/layer-bare" -b layer-bare && git -C layer-bare tag base/layer-bare || exit 1

mounting layered https://github.com/example/layered "$hook/layer" layer || exit 1
file layered/AGENTS.md '# Layered\n\nThe notes of the tree.\n'
file layered/notes.md 'notes\n'
file layered/.agents/harness.conf 'budget=24576\nconverging=tools/checks/rewrite-guard.sh\n'
script layered/tools/checks/layered-guard.sh '# Stop hook: a guard of the project.\nexit 0'
# a hook of the project's own at a path its harness holds, which its converging key, a layer's alone, names
script layered/tools/checks/rewrite-guard.sh '# PreToolUse (Bash) hook: a guard of the project.\nexit 0'
# its wiring is what the commands of the harness under the layer write
(cd layered && bash layer/harness/tools/settings.sh && bash layer/harness/tools/claude-md.sh &&
	bash layer/harness/tools/checks/unlinked.sh --write) || exit 1
base layered ../../layer/harness/tools/checks/pre-commit || exit 1
worktree layered layered-wt || exit 1

origin first .agents/harness.conf 'replaces=blank\n' && origin second lib/c.c '// a file of second\n' &&
	mounting ws https://github.com/example/ws "$hook/harness" harness &&
	g -C ws submodule add -q "$hook/first" first && g -C ws submodule add -q "$hook/second" second || exit 1
git -C ws/first remote set-url origin https://github.com/example/first &&
	git -C ws/second remote set-url origin https://github.com/example/second &&
	file ws/.agents/harness.conf 'projects=first second\n' && git -C ws add -A && git -C ws commit -q -m base &&
	ln -s "$hook/ws/harness/tools/checks/pre-commit" "$(git -C ws/second rev-parse --path-format=absolute --git-path hooks)/pre-commit" &&
	git -C ws/second worktree add -q "$hook/second-wt" -b second-wt && git -C second-wt tag base/second-wt || exit 1

cat > commit.sh <<'COMMIT'
unset BASH_ENV
# PASSAGE_OK=1 lifts the gate of added-passage.sh, which would refuse the lines that changes below add to
# instruction files; a case that sets PASSAGE_OK empty keeps the gate
export PASSAGE_OK=${PASSAGE_OK-1}
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
cd "$(dirname "${BASH_SOURCE[0]}")/$1" && git reset -q --hard "base/$1" || exit 2
harness=harness
[ ! -d layer ] || harness=layer/harness
bare='\n* Read AGENTS.md before the commit.\n'
filled=$harness
# a mount left empty holds no rule to copy, so the copy is of the main checkout's
[ -e "$harness/.git" ] || filled=../project/harness
case $3 in
copy) file=notes.md; cp "$filled/.agents/rules/a.md" $file ;;
copynew) file=notes.md; cp "$harness/tools/new.sh" $file ;;
passage) file=AGENTS.md; printf "$bare" >> $file ;;
rule) file=.agents/rules/own.md; printf "$bare" >> $file ;;
shared) file=AGENTS.md; printf '\n* Read tools/own.sh before the commit.\n' >> $file ;;
clean) file=AGENTS.md; printf '\n* Read notes.md before the commit.\n' >> $file ;;
budget) file=.agents/harness.conf; sed -i 's/^budget=.*/budget=500/' $file ;;
grow) file=AGENTS.md; head -c 20000 /dev/zero | tr '\0' x >> $file; echo >> $file ;;
listed) file=.agents/rules/a.md; echo three >> $file ;;
# a file of the layer's own at a path its mount holds
shadow) file=tools/checks/added.sh; mkdir -p tools/checks; printf '#!/bin/sh\n# SPDX-FileCopyrightText: (c) 2026 cases\n# SPDX-License-Identifier: MIT\nexit 0\n\n' > $file ;;
# a hook of the layer's, and then a link to its rule, left out of what the commands write, and a line added
# to CLAUDE.md
unwired) file=.claude/settings.json; jq 'del(.hooks.UserPromptSubmit)' $file > $file.new && mv $file.new $file ;;
dropped) file=.claude/rules/layer.md; rm $file ;;
extra) file=CLAUDE.md; echo '@notes.md' >> $file ;;
noblank) file=lib/c.c; printf '// SPDX-FileCopyrightText: (c) 2026 cases\n// SPDX-License-Identifier: MIT\nint c;\n' > $file ;;
*) echo "no change $3"; exit 2 ;;
esac
case $2 in
plain) out=$({ git add -- "$file" && git commit -q -m change; } 2>&1) ;;
all) out=$(git commit -q -a -m change 2>&1) ;;
path) out=$(git commit -q -m change -- "$file" 2>&1) ;;
amend) out=$({ git add -- "$file" && git commit -q --amend --no-edit; } 2>&1) ;;
dir) out=$({ git add -- "$file" && git --git-dir="$(git rev-parse --absolute-git-dir)" --work-tree=. commit -q -m change; } 2>&1) ;;
*) echo "no form $2"; exit 2 ;;
esac
status=$?
named=$(sed -nE 's/^(  [^ :]+:[0-9]+: (unmarked|added-passage)).*/\1/p
	/^(context-budget|converging|copies|unmarked|unlinked|links|claude-md|settings):/p; /^  [^ ].* = /p
	/^ERROR: Files missing a trailing blank line:/p' <<< "$out")
diff <(printf '%s' "$EXPECT") <(printf '%s' "$named")
exit $status
COMMIT

