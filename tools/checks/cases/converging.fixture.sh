#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts converging.cases hands the check, each a project
# that mounts a copy of the harness at harness/, whose origin is the harness's, which tracks two skills, an
# agent, a rule, a check, its cases, a hook, the pre-commit of tools/checks and tools/checks/é.sh, whose
# name git quotes in a list of a path a line, three lines each. A checkout's base is its commit, and its
# change what its index holds over it:
#   plain, notlayer, unmounted  carry a skill, a rule and a check of the mount's name, or none: plain
#              carries only files of its own, notlayer's conf says no layer and unmounted's says layer
#              with no mount checked out
#   skill, name, agent, rule, check, cases, hook  each carry one such file of the mount's, review-pr's
#              SKILL.md, a notes.md in that skill's directory, and the other five by their paths
#   accented   carries é.sh
#   listed     carries all of them, the skill by its directory, and lists each; own keeps pre-commit its
#              own; link links a rule to the mount
#   grows, grows-new, shrinks, removes  list review-pr: the change appends a line to its SKILL.md, adds a
#              file to its directory, drops a line from SKILL.md, deletes SKILL.md
#   undiffed-grows, undiffed-shrinks  grows and shrinks, whose attributes mark a Markdown file -diff
#   key-added, key-both, key-first, key-shrunk  the change adds a name to the key that the layer does not
#              carry, adds a file with its name, introduces the key over what the layer carries at HEAD,
#              and drops a file with its name
#   own-wide, own-skill, own-both, own-first, own-shrunk  the change widens the own key from pre-commit to
#              all of tools/, adds it as a regex over a skill with a copy of the skill, adds it with the
#              pre-commit it names, introduces it over the pre-commit the layer carries at HEAD, and
#              narrows it with the copy it dropped
#   own-accented  the change introduces the own key over é.sh, which it adds
#
# Beside them, unless a second argument is layers, the checkouts of hook.sh, whose layer commits through
# its hook.
#
# Usage: bash tools/checks/cases/converging.fixture.sh <dir> [layers]

harness=$(cd "$(dirname "$0")/../../.." && pwd)
cases=$harness/tools/checks/cases
origin=$(git -C "$harness" remote get-url origin) || exit 1
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

files=(
	tools/checks/foo.sh
	tools/checks/é.sh
	tools/checks/cases/foo.cases
	tools/checks/pre-commit
	.claude/hooks/on-edit.sh
	.agents/skills/review-pr/SKILL.md
	.agents/skills/implement-issue/SKILL.md
	.agents/agents/bar.md
	.agents/rules/code.md
)

# the file <path> under <dir>, of three lines
write() {
	mkdir -p "$1/$(dirname "$2")" && printf 'one\ntwo\nthree\n' > "$1/$2"
}

# a layer <name> whose conf is <conf>, with the files <path>... committed, and, unless <mounted> is no, the mount
layer() {
	local name=$1 conf=$2 mounted=$3 path
	shift 3
	git init -q -b master "$name/harness" && git -C "$name/harness" remote add origin "$origin" || return
	for path in "${files[@]}"; do
		write "$name/harness" "$path" || return
	done
	git -C "$name/harness" add . && git -C "$name/harness" commit -q -m files || return
	git init -q -b master "$name" && git -C "$name" remote add origin https://github.com/example/layer.git || return
	mkdir -p "$name/.agents" && printf '%s\n' "$conf" > "$name/.agents/harness.conf" || return
	for path; do
		if [ "${path%%:*}" = link ]; then
			mkdir -p "$name/$(dirname "${path#link:}")" && ln -s ../../harness/${path#link:} "$name/${path#link:}" || return
		else
			write "$name" "$path" || return
		fi
	done
	git -C "$name" add -A -- . ':(exclude)harness' || return
	[ "$mounted" = no ] || {
		printf '[submodule "harness"]\n\tpath = harness\n\turl = %s\n' "$origin" > "$name/.gitmodules" &&
			git -C "$name" add .gitmodules &&
			git -C "$name" update-index --add --cacheinfo "160000,$(git -C "$name/harness" rev-parse HEAD),harness" &&
			git -C "$name" config submodule.harness.url "$origin"
	} || return
	git -C "$name" commit -q -m base
}

all=(
	tools/checks/foo.sh tools/checks/cases/foo.cases .claude/hooks/on-edit.sh
	.agents/skills/review-pr/SKILL.md .agents/skills/review-pr/notes.md .agents/agents/bar.md .agents/rules/code.md
)
key='.agents/skills/review-pr tools/checks/foo.sh tools/checks/cases/foo.cases .claude/hooks/on-edit.sh .agents/agents/bar.md .agents/rules/code.md'

layer plain layer=yes yes tools/checks/mine.sh .agents/skills/mine/SKILL.md .agents/rules/mine.md || exit 1
layer notlayer 'own=x' yes .agents/skills/review-pr/SKILL.md tools/checks/foo.sh || exit 1
layer unmounted layer=yes no .agents/skills/review-pr/SKILL.md tools/checks/foo.sh || exit 1
layer skill layer=yes yes .agents/skills/review-pr/SKILL.md || exit 1
layer name layer=yes yes .agents/skills/review-pr/notes.md || exit 1
layer agent layer=yes yes .agents/agents/bar.md || exit 1
layer rule layer=yes yes .agents/rules/code.md || exit 1
layer check layer=yes yes tools/checks/foo.sh || exit 1
layer cases layer=yes yes tools/checks/cases/foo.cases || exit 1
layer accented layer=yes yes tools/checks/é.sh || exit 1
layer hook layer=yes yes .claude/hooks/on-edit.sh || exit 1
layer listed $'layer=yes\nconverging='"$key" yes "${all[@]}" || exit 1
layer own $'layer=yes\nown=^tools/checks/pre-commit$' yes tools/checks/pre-commit || exit 1
layer link layer=yes yes link:.agents/rules/code.md || exit 1

for name in grows grows-new shrinks removes key-added key-both key-shrunk; do
	layer "$name" $'layer=yes\nconverging=.agents/skills/review-pr tools/checks/foo.sh' yes \
		.agents/skills/review-pr/SKILL.md tools/checks/foo.sh || exit 1
done
printf 'four\n' >> grows/.agents/skills/review-pr/SKILL.md
write grows-new .agents/skills/review-pr/notes.md
printf 'one\ntwo\n' > shrinks/.agents/skills/review-pr/SKILL.md
git -C removes rm -q .agents/skills/review-pr/SKILL.md
printf 'layer=yes\nconverging=.agents/skills/review-pr tools/checks/foo.sh .agents/rules/code.md\n' > key-added/.agents/harness.conf
write key-both .agents/rules/code.md
printf 'layer=yes\nconverging=.agents/skills/review-pr tools/checks/foo.sh .agents/rules/code.md\n' > key-both/.agents/harness.conf
git -C key-shrunk rm -q tools/checks/foo.sh
printf 'layer=yes\nconverging=.agents/skills/review-pr\n' > key-shrunk/.agents/harness.conf

layer key-first layer=yes yes .agents/skills/review-pr/SKILL.md tools/checks/foo.sh || exit 1
printf 'layer=yes\nconverging=.agents/skills/review-pr tools/checks/foo.sh\n' > key-first/.agents/harness.conf
for name in grows grows-new shrinks removes key-added key-both key-shrunk key-first; do
	git -C "$name" add -A -- . ':(exclude)harness' || exit 1
done
for name in grows shrinks; do
	cp -r "$name" "undiffed-$name" && echo '*.md -diff' > "undiffed-$name/.git/info/attributes" || exit 1
done


# the own key, which exempts what its regex matches among the paths the mount holds
own=^tools/checks/pre-commit\$
layer own-wide $'layer=yes\nown='"$own" yes tools/checks/pre-commit || exit 1
printf 'layer=yes\nown=^tools/\n' > own-wide/.agents/harness.conf
layer own-skill layer=yes yes || exit 1
printf 'layer=yes\nown=^\\.agents/skills/review-pr/\n' > own-skill/.agents/harness.conf
write own-skill .agents/skills/review-pr/SKILL.md
layer own-both layer=yes yes || exit 1
printf 'layer=yes\nown=%s\n' "$own" > own-both/.agents/harness.conf
write own-both tools/checks/pre-commit
layer own-first layer=yes yes tools/checks/pre-commit || exit 1
printf 'layer=yes\nown=%s\n' "$own" > own-first/.agents/harness.conf
layer own-shrunk $'layer=yes\nown=^tools/checks/(pre-commit|foo\\.sh)$' yes tools/checks/pre-commit tools/checks/foo.sh || exit 1
printf 'layer=yes\nown=%s\n' "$own" > own-shrunk/.agents/harness.conf
git -C own-shrunk rm -q tools/checks/foo.sh
layer own-accented layer=yes yes || exit 1
printf 'layer=yes\nown=^tools/checks/é\n' > own-accented/.agents/harness.conf
write own-accented tools/checks/é.sh
for name in own-wide own-skill own-both own-first own-shrunk own-accented; do
	git -C "$name" add -A -- . ':(exclude)harness' || exit 1
done


[ "${2:-}" = layers ] || bash "$cases/hook.sh" "$PWD" || exit 1

