#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the projects claude-md.cases writes the CLAUDE.md of, and beside them
# show.sh, which a case names as its BASH_ENV: as the script ends, it prints the difference between the
# file the case's SHOW names and the one its EXPECT names:
#   project  expected.md, the imports of the mount's AGENTS.md and CONVENTIONS.md and the project's AGENTS.md,
#            blank.md, expected.md and a blank line, stale.md, which leaves out the mount's CONVENTIONS.md,
#            extra.md, expected.md and a line of the project's own, and rewrite.md, a copy of extra.md
#   own      a git repository whose .agents/harness.conf says replaces=conventions, with expected.md, the
#            imports without the mount's CONVENTIONS.md, and kept.md, the imports with it
#   layer    the mount of a layer, whose .agents/harness.conf says layer=yes
#
# Usage: bash tools/checks/cases/claude-md.fixture.sh <dir>

dir=$1
mkdir -p "$dir/project" "$dir/own/.agents" "$dir/layer/mount/.agents" || exit 1

cd "$dir/project" || exit 1
printf '@mount/AGENTS.md\n@mount/CONVENTIONS.md\n@AGENTS.md\n' > expected.md
{ cat expected.md; echo; } > blank.md
printf '@mount/AGENTS.md\n@AGENTS.md\n' > stale.md
{ cat expected.md; echo '@NOTES.md'; } > extra.md
cp extra.md rewrite.md

cd "$dir/own" || exit 1
git init -q . || exit 1
printf 'replaces=conventions\n' > .agents/harness.conf
printf '@mount/AGENTS.md\n@AGENTS.md\n' > expected.md
printf '@mount/AGENTS.md\n@mount/CONVENTIONS.md\n@AGENTS.md\n' > kept.md

printf 'layer=yes\n' > "$dir/layer/mount/.agents/harness.conf"
cp "$dir/project/stale.md" "$dir/layer/stale.md"
cat > "$dir/show.sh" <<'SHOW'
trap 'diff "$EXPECT" "$SHOW"' EXIT
SHOW

