#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts context-budget.cases hands the check:
#   at, past  a CLAUDE.md of 23 bytes that imports mount/AGENTS.md, of 400, and a.md, of 100, which
#             imports mount/AGENTS.md again and b.md, of 200, and in .claude/rules a link to
#             mount/rules/free.md, of 300, which names no paths, and one to mount/rules/scoped.md, of
#             1000, which does; mount is a repository of its own, as a project's mount is; the two load
#             1023 bytes, at's budget key, and past's is 1022
#   none, over  a CLAUDE.md of 24576 bytes, and of 24577, and no .agents/harness.conf
#   agents    no CLAUDE.md and an AGENTS.md of 24577 bytes
#   hooked/   the checkouts of hook.sh, which commit through their hook
#   accented  a rule of 24577 bytes, .claude/rules/é.md, which git quotes in a list of a path a line
# and beside them lines.sh, which a case names as its BASH_ENV, so that bash reads it before the check:
# what the check prints is set aside and, as it ends, the difference from the lines EXPECT holds is
# printed, so the case reads the text of each line, as its verdict `status 1` where there is none.
#
# Usage: bash tools/checks/cases/context-budget.fixture.sh <dir>

dir=$1
bash "$(dirname "$0")/hook.sh" "$dir" || exit 1
# <size> bytes that open with <text>
padded() {
	printf '%s' "$2"
	head -c $(($1 - ${#2})) /dev/zero | tr '\0' x
}
checkout() {
	git init -q "$dir/$1" && cd "$dir/$1" || exit 1
}
for name in at past; do
	checkout $name
	git init -q mount && mkdir -p mount/rules .claude/rules .agents || exit 1
	padded 400 '' > mount/AGENTS.md
	padded 300 '' > mount/rules/free.md
	padded 1000 $'---\npaths:\n  - "**/*.c"\n---\n' > mount/rules/scoped.md
	git -C mount add AGENTS.md rules
	printf '@mount/AGENTS.md\n@a.md\n' > CLAUDE.md
	padded 100 $'@mount/AGENTS.md\n@b.md\n' > a.md
	padded 200 '' > b.md
	ln -s ../../mount/rules/free.md .claude/rules/free.md
	ln -s ../../mount/rules/scoped.md .claude/rules/scoped.md
	git add CLAUDE.md a.md b.md .claude
done
echo budget=1023 > "$dir/at/.agents/harness.conf"
echo budget=1022 > "$dir/past/.agents/harness.conf"
for name in none:CLAUDE.md:24576 over:CLAUDE.md:24577 agents:AGENTS.md:24577; do
	IFS=: read -r name file size <<< "$name"
	checkout "$name"
	padded "$size" '' > "$file"
	git add "$file"
done
checkout accented
mkdir -p .claude/rules && padded 10 '' > CLAUDE.md && padded 24577 '' > .claude/rules/é.md && git add CLAUDE.md .claude
cat > "$dir/lines.sh" <<'LINES'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") "$printed"; rm -f "$printed"' EXIT
LINES

