#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts placement-guard.cases edits: proj, a project that
# mounts a harness at harness/, whose origin is the harness's, which tracks a check, its cases, a hook,
# a document of tools/, two skills, an agent and three rules, each also a file of the project's at the
# same path but one rule, a link into the mount, with a conf that keeps one of them its own; lay, a
# layer, which mounts one the same way and lists the skill review-pr, a check and a hook as converging;
# clone, a checkout of the harness itself; and other, which mounts none and tracks a check and a skill
# of those names.
#
# Usage: bash tools/checks/cases/placement-guard.fixture.sh <dir>

harness=$(cd "$(dirname "$0")/../../.." && pwd)
origin=$(git -C "$harness" remote get-url origin) || exit 1
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# a repository at <dir> whose origin is <url>, with the files <path>... of the harness, each a line of text
tracked() {
	local dir=$1 url=$2 path
	shift 2
	git init -q -b master "$dir" && git -C "$dir" remote add origin "$url" || return
	for path; do
		mkdir -p "$dir/$(dirname "$path")" && printf 'text\n' > "$dir/$path" || return
	done
	git -C "$dir" add . && git -C "$dir" commit -q -m files
}

files=(
	tools/checks/foo.sh
	tools/checks/cases/foo.cases
	tools/Readme.md
	.claude/hooks/on-edit.sh
	.agents/skills/review-pr/SKILL.md
	.agents/skills/implement-issue/SKILL.md
	.agents/skills/implement-issue/process.md
	.agents/agents/bar.md
	.agents/rules/code.md
	.agents/rules/placement.md
	.agents/rules/shape.md
)

# a project <dir> that mounts a copy of the harness at harness/, with the conf <conf>
mounted() {
	local dir=$1 conf=$2
	tracked "$dir/harness" "$origin" "${files[@]}" || return
	git init -q -b master "$dir" && git -C "$dir" remote add origin https://github.com/example/project.git || return
	printf 'text\n' > "$dir/AGENTS.md"
	mkdir -p "$dir/.agents" && printf '%s\n' "$conf" > "$dir/.agents/harness.conf" || return
	printf '[submodule "harness"]\n\tpath = harness\n\turl = %s\n' "$origin" > "$dir/.gitmodules"
	mkdir -p "$dir/.agents/rules" && ln -s ../../harness/.agents/rules/shape.md "$dir/.agents/rules/shape.md" || return
	for path in "${files[@]}"; do
		[ -e "$dir/$path" ] || { mkdir -p "$dir/$(dirname "$path")" && printf 'text\n' > "$dir/$path"; } || return
	done
	git -C "$dir" add AGENTS.md .agents .gitmodules &&
		git -C "$dir" update-index --add --cacheinfo "160000,$(git -C "$dir/harness" rev-parse HEAD),harness" &&
		git -C "$dir" config submodule.harness.url "$origin" &&
		git -C "$dir" commit -q -m project
}

mounted proj 'own=^tools/Readme\.md$' || exit 1
mounted lay $'layer=yes\nconverging=.agents/skills/review-pr tools/checks/foo.sh .claude/hooks/on-edit.sh' || exit 1
tracked clone "$origin" "${files[@]}" || exit 1
tracked other https://github.com/example/other.git tools/checks/foo.sh .agents/skills/review-pr/SKILL.md || exit 1

