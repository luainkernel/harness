#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts unlinked.cases hands the check. Each of the first is a
# project whose mount is a directory of its own, mount/, with the rules a.md and b.md and the skills s and t,
# which the cases hand the check as its harness:
#   linked     .claude/rules/a.md and b.md and .claude/skills/s and t, links to them
#   rule       the two skills and a.md of the rules, b.md missing
#   skill      the two rules and s, t missing
#   own        a.md a link and b.md a file of the project's own, and the two skills, and ownomits, which names b.md
#              under omits
#   omits      a.md and s, whose .agents/harness.conf names b.md and t under omits
#   dirs       the two rules and the skills as directories of files, as a project that copies them has
#   untracked  the two skills and a.md of the rules, and b.md a link no index tracks
#   rulesonly  the two rules and no skill
#   agentsonly an agent of its own under .claude/agents and no rule or skill, its mount's agent x.md unlinked
#   agent      the four of them, and x.md of the agents x.md and y.md its mount holds: agentlinked links both,
#              agentomits names y.md under omits, and agentdir links .claude/agents to its own .agents/agents,
#              which links both
#   none       no .claude
#   self       a checkout of the harness: its own .agents/rules link nothing, and the case hands it as the harness
#   layer, layerbare  a layer, whose rule own.md is linked from its own tree beside a.md and the two skills, b.md
#              missing: layer's .agents/harness.conf names b.md under omits, layerbare's none
#   ws/        the workspace of workspace.sh and its mount/, which project and project-wt link a.md of alone,
#              project's .agents/harness.conf naming b.md and s under omits, and plain the three of them from
#              the workspace's .agents/projects/plain, a.md and both skills linked each in its own index
# The others mount a harness, src/harness, which holds a copy of the check under test, and are handed to
# that copy with no harness argument: proj/ mounts it at harness/ and links every rule and skill, and
# its worktrees are
#   wt         every link into its own mount
#   wtrule     the link to b.md removed
#   wtbumped   its mount at a commit that adds the rule c.md, which it does not link
#   wtbare     its mount not checked out
#   wtold      a branch from before proj/ mounted the harness, with a rule of its own
# layered/ mounts at layer/ a layer that mounts the harness, has a rule of its own, own.md, and a copy of the
# harness's a.md, and links a rule of the project's own, mine.md; super/proj/ is proj's repository as a
# submodule of another, and harness-wt is a worktree of src/harness, which links a rule of its own; wtlayer and
# wtsub are worktrees of the first two. other/ is a repository of its own that links nothing of proj's mount.
# The worktrees the cases of --write change are wtadds, a proj that has never linked b.md, wtfresh, a layered
# that tracks nothing under .claude, and wtmixed, a layered whose link to a.md reaches the harness's, whose
# link to own.md is dangling and whose mine.md is a copy of the rule, and wtdir, a layered whose
# .claude/rules is a link to its own .agents/rules, and wtrenamed, one that links its own rule under another
# name, and wtagents, one that links none of the agents mine.md, its own, l.md, its layer's, and h.md, the harness's.
# Beside them write.sh, which a case names as its BASH_ENV to run the copy in the mount that COPY names and
# compare with EXPECT what it prints and then each link of the checkout it names, a line "<link> <target>", and
# what git status reports changed, and copy.sh, which a case names as its BASH_ENV to run the copy in the mount that COPY names,
# and lines.sh, which a case names as its BASH_ENV: what the check prints is set aside and, as it
# ends, the difference from the lines EXPECT holds is printed, so a case reads the text of each line, as its
# verdict `status 1` where there is none. copy.sh does the same with what the copy prints on either stream.
#
# Usage: bash tools/checks/cases/unlinked.fixture.sh <dir>

dir=$1
checks=$(cd "$(dirname "$0")/.." && pwd)
cases=$checks/cases
rule() { ln -s "../../mount/.agents/rules/$1.md" ".claude/rules/$1.md"; }
agent() { ln -s "../../mount/.agents/agents/$1.md" "${2:-.claude/agents}/$1.md"; }
skill() { ln -s "../../mount/.agents/skills/$1" ".claude/skills/$1"; }
for name in linked rule skill own ownomits omits dirs untracked rulesonly agentsonly agent agentlinked agentomits agentdir none self; do
	git init -q "$dir/$name" && cd "$dir/$name" || exit 1
	mkdir -p mount/.agents/rules mount/.agents/skills/s mount/.agents/skills/t .claude/rules .claude/skills
	: > mount/.agents/rules/a.md
	: > mount/.agents/rules/b.md
	: > mount/.agents/skills/s/SKILL.md
	: > mount/.agents/skills/t/SKILL.md
	case $name in
	linked) rule a; rule b; skill s; skill t ;;
	rule) rule a; skill s; skill t ;;
	skill) rule a; rule b; skill s ;;
	own|ownomits) rule a; : > .claude/rules/b.md; skill s; skill t ;;
	omits) rule a; skill s; mkdir .agents; printf 'omits=b.md t\n' > .agents/harness.conf ;;
	dirs) rule a; rule b; mkdir .claude/skills/s .claude/skills/t; : > .claude/skills/s/SKILL.md; : > .claude/skills/t/SKILL.md ;;
	untracked) rule a; skill s; skill t ;;
	rulesonly) rule a; rule b ;;
	agentsonly) mkdir -p mount/.agents/agents .claude/agents; : > mount/.agents/agents/x.md; : > .claude/agents/mine.md ;;
	agent*)
		rule a; rule b; skill s; skill t
		mkdir -p mount/.agents/agents .agents/agents
		: > mount/.agents/agents/x.md
		: > mount/.agents/agents/y.md
		if [ $name = agentdir ]; then
			ln -s ../.agents/agents .claude/agents
			agent x .agents/agents; agent y .agents/agents
		else
			mkdir .claude/agents
			agent x
		fi
		[ $name != agentlinked ] || agent y
		[ $name != agentomits ] || printf 'omits=y.md\n' > .agents/harness.conf
		;;
	self) mkdir -p .agents/rules; : > .agents/rules/c.md; ln -s ../../.agents/rules/c.md .claude/rules/a.md ;;
	esac
	[ $name != ownomits ] || { mkdir .agents; printf 'omits=b.md\n' > .agents/harness.conf; }
	git add -A .
	[ $name != untracked ] || { rule b; }
done
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
g() { git -c protocol.file.allow=always "$@"; }
# the links of a project to the rules and skills of the harness it mounts at <mount>
links() {
	mkdir -p .claude/rules .claude/skills &&
		ln -s "../../$1/.agents/rules/a.md" .claude/rules/a.md && ln -s "../../$1/.agents/rules/b.md" .claude/rules/b.md &&
		ln -s "../../$1/.agents/skills/s" .claude/skills/s && ln -s "../../$1/.agents/skills/t" .claude/skills/t
}
# the worktree <name> of the checkout <project> at <rev>, its mounts checked out
worktree() { git -C "$1" worktree add -q "$dir/$2" -b "$2" "${3:-HEAD}" && g -C "$dir/$2" submodule update -q --init --recursive; }

cd "$dir" && git init -q src/harness && mkdir -p src/harness/tools/checks src/harness/.agents/rules src/harness/.agents/skills/s src/harness/.agents/skills/t &&
	cp "$checks/unlinked.sh" "$checks/project.sh" src/harness/tools/checks/ &&
	touch src/harness/.agents/rules/a.md src/harness/.agents/rules/b.md src/harness/.agents/skills/s/SKILL.md src/harness/.agents/skills/t/SKILL.md &&
	mkdir src/harness/.claude src/harness/.claude/rules && ln -s ../../.agents/rules/a.md src/harness/.claude/rules/own.md &&
	git -C src/harness add . && git -C src/harness commit -q -m harness || exit 1
git init -q src/layer && mkdir -p src/layer/.agents/rules && printf 'layer=yes\nconverging=.agents/rules/a.md\n' > src/layer/.agents/harness.conf &&
	touch src/layer/.agents/rules/own.md src/layer/.agents/rules/a.md &&
	git -C src/layer add . &&
	g -C src/layer submodule add -q "$dir/src/harness" harness && git -C src/layer commit -q -m layer || exit 1

git init -q proj && cd proj && mkdir -p .claude/rules && echo 'a rule of the project' > .claude/rules/own.md &&
	git add . && git commit -q -m own && rm -r .claude &&
	g submodule add -q "$dir/src/harness" harness && links harness && git add -A . && git commit -q -m mount && cd "$dir" || exit 1
worktree proj wt && worktree proj wtrule && git -C wtrule rm -q .claude/rules/b.md && worktree proj wtbumped &&
	touch wtbumped/harness/.agents/rules/c.md && git -C wtbumped/harness add . && git -C wtbumped/harness commit -q -m c &&
	git -C proj worktree add -q "$dir/wtbare" -b wtbare && worktree proj wtold HEAD~1 || exit 1

git init -q layered && g -C layered submodule add -q "$dir/src/layer" layer &&
	g -C layered submodule update -q --init --recursive && (cd layered && links layer/harness && ln -sfn ../../layer/.agents/rules/a.md .claude/rules/a.md &&
		ln -s ../../layer/.agents/rules/own.md .claude/rules/own.md && mkdir .agents .agents/rules && echo 'a rule' > .agents/rules/mine.md &&
		ln -s ../../.agents/rules/mine.md .claude/rules/mine.md && git add -A . && git commit -q -m mount) &&
	worktree layered wtlayer && worktree layered wtfresh && git -C wtfresh rm -qr .claude && git -C wtfresh commit -q -m unwired &&
	worktree layered wtmixed && (cd wtmixed && ln -sfn ../../layer/harness/.agents/rules/a.md .claude/rules/a.md &&
		ln -sfn ../../nowhere .claude/rules/own.md && rm .claude/rules/mine.md && cp .agents/rules/mine.md .claude/rules/mine.md &&
		git add -A . && git commit -q -m mixed) &&
	worktree layered wtdir && (cd wtdir && rm -r .claude/rules && ln -s ../.agents/rules .claude/rules &&
		git add -A . && git commit -q -m dir) &&
	worktree layered wtrenamed && git -C wtrenamed mv .claude/rules/mine.md .claude/rules/renamed.md &&
	git -C wtrenamed commit -q -m renamed &&
	worktree layered wtagents && mkdir -p wtagents/.agents/agents wtagents/layer/.agents/agents wtagents/layer/harness/.agents/agents &&
	touch wtagents/.agents/agents/mine.md wtagents/layer/.agents/agents/l.md wtagents/layer/harness/.agents/agents/h.md || exit 1
for tree in wtagents/layer/harness wtagents/layer wtagents; do
	git -C "$tree" add -A . && git -C "$tree" commit -q -m agents || exit 1
done
worktree proj wtadds && git -C wtadds rm -q .claude/rules/b.md && git -C wtadds commit -q -m unlinked || exit 1
git init -q super && g -C super submodule add -q "$dir/proj" proj && g -C super submodule update -q --init --recursive &&
	worktree super/proj wtsub || exit 1
git -C src/harness worktree add -q "$dir/harness-wt" -b harness-wt || exit 1
git init -q other && (cd other && mkdir -p .claude/rules && echo 'a rule of its own' > .claude/rules/own.md && git add .) || exit 1

cat > "$dir/copy.sh" <<'COPY'
unset BASH_ENV
# a hook's GIT_DIR is absolute, and a case can only spell it relative
[ -z "$GIT_DIR" ] || export GIT_DIR=$(cd "$GIT_DIR" && pwd)
printed=$(bash "$COPY" "$@" 2>&1)
status=$?
diff <(printf '%s\n' "$EXPECT") <(printf '%s\n' "$printed")
exit $status
COPY

cat > "$dir/write.sh" <<'WRITE'
unset BASH_ENV
printed=$(bash "$COPY" "$@" 2>&1)
status=$?
# the checkout follows --write
cd "$2" || exit 1
got=$({ [ -z "$printed" ] || printf '%s\n' "$printed"; find .claude -type l -printf '%p %l\n' | LC_ALL=C sort
	git status --porcelain --untracked-files=all | grep -v "^[A-Z] "; })
[ "$got" = "${EXPECT:-}" ] || diff <(printf '%s\n' "${EXPECT:-}") <(printf '%s\n' "$got")
exit $status
WRITE

cat > "$dir/lines.sh" <<'LINES'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") "$printed"; rm -f "$printed"' EXIT
LINES

for name in layer layerbare; do
	git init -q "$dir/$name" && cd "$dir/$name" || exit 1
	mkdir -p mount/.agents/rules mount/.agents/skills/s mount/.agents/skills/t .claude/rules .claude/skills .agents/rules
	: > mount/.agents/rules/a.md
	: > mount/.agents/rules/b.md
	: > mount/.agents/skills/s/SKILL.md
	: > mount/.agents/skills/t/SKILL.md
	: > .agents/rules/own.md
	rule a; skill s; skill t
	ln -s ../../.agents/rules/own.md .claude/rules/own.md
	printf 'layer=yes\n' > .agents/harness.conf
	[ $name != layer ] || printf 'omits=b.md\n' >> .agents/harness.conf
	git add -A .
done

mkdir "$dir/ws" && (. "$cases/workspace.sh" "$dir/ws") || exit 1
cd "$dir/ws" || exit 1
mkdir -p mount/.agents/rules mount/.agents/skills/s mount/.agents/skills/t
: > mount/.agents/rules/a.md
: > mount/.agents/rules/b.md
: > mount/.agents/skills/s/SKILL.md
: > mount/.agents/skills/t/SKILL.md
printf 'omits=b.md s\n' >> workspace/project/.agents/harness.conf
mkdir -p workspace/.agents/projects/plain && printf 'omits=b.md s t\n' > workspace/.agents/projects/plain/harness.conf
for tree in workspace/project workspace/plain project-wt; do
	mkdir -p "$tree/.claude/rules" "$tree/.claude/skills" || exit 1
	ln -s "$PWD/mount/.agents/rules/a.md" "$tree/.claude/rules/a.md"
	git -C "$tree" add .claude || exit 1
done
cat super.sh "$dir/lines.sh" > lines.sh

