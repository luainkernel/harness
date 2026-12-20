#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts unlinked.cases hands the check, each a project
# whose mount is a directory of its own, mount/, with the rules a.md and b.md and the skills s and t,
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
#   none       no .claude
#   self       a checkout of the harness: its own .agents/rules link nothing, and the case hands it as the harness
# and beside them lines.sh, which a case names as its BASH_ENV: what the check prints is set aside and, as it
# ends, the difference from the lines EXPECT holds is printed, so a case reads the text of each line, as its
# verdict `status 1` where there is none.
#
# Usage: bash tools/checks/cases/unlinked.fixture.sh <dir>

dir=$1
rule() { ln -s "../../mount/.agents/rules/$1.md" ".claude/rules/$1.md"; }
skill() { ln -s "../../mount/.agents/skills/$1" ".claude/skills/$1"; }
for name in linked rule skill own ownomits omits dirs untracked rulesonly none self; do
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
	self) mkdir -p .agents/rules; : > .agents/rules/c.md; ln -s ../../.agents/rules/c.md .claude/rules/a.md ;;
	esac
	[ $name != ownomits ] || { mkdir .agents; printf 'omits=b.md\n' > .agents/harness.conf; }
	git add -A .
	[ $name != untracked ] || { rule b; }
done
cat > "$dir/lines.sh" <<'LINES'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") "$printed"; rm -f "$printed"' EXIT
LINES

