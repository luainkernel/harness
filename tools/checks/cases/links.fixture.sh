#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts links.cases hands the check, each a project whose
# mount is a directory of its own with a rule, rules/live.md, and a skill, skills/live:
#   live       .claude/rules/live.md and .claude/skills/live, links to them
#   mixed      the two of live and .claude/rules/gone.md, a link to a rule the mount does not hold
#   skill      the two of live and .claude/skills/gone, a link to a skill the mount does not hold
#   moved      the two of live, committed, and then the mount drops rules/live.md: the index and the
#              commit are as they were, and the mount is not
#   untracked  the two of live, and .claude/rules/gone.md, a link no index tracks
#   absolute   a link to rules/live.md of its mount, by an absolute path
#   none       no .claude
# and beside them lines.sh, which a case names as its BASH_ENV, so that bash reads it before the check:
# what the check prints is set aside and, as it ends, the difference from the lines EXPECT holds is
# printed, so the case reads the text of each line, as its verdict `status 1` where there is none.
#
# Usage: bash tools/checks/cases/links.fixture.sh <dir>

dir=$1
for name in live mixed skill moved untracked absolute none; do
	git init -q "$dir/$name" && cd "$dir/$name" || exit 1
	mkdir -p mount/rules mount/skills/live
	: > mount/rules/live.md
	: > mount/skills/live/SKILL.md
	[ $name = none ] && continue
	mkdir -p .claude/rules .claude/skills
	if [ $name = absolute ]; then
		ln -s "$PWD/mount/rules/live.md" .claude/rules/live.md
	else
		ln -s ../../mount/rules/live.md .claude/rules/live.md
		ln -s ../../mount/skills/live .claude/skills/live
	fi
	[ $name != mixed ] || ln -s ../../mount/rules/gone.md .claude/rules/gone.md
	[ $name != skill ] || ln -s ../../mount/skills/gone .claude/skills/gone
	git add .claude
	[ $name != untracked ] || ln -s ../../mount/rules/gone.md .claude/rules/gone.md
done
cd "$dir/moved" && git -c user.name=cases -c user.email=cases@example.com commit -q -m links && rm mount/rules/live.md
cat > "$dir/lines.sh" <<'LINES'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") "$printed"; rm -f "$printed"' EXIT
LINES

