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
#            extra.md, expected.md and a line of the project's own, and rewrite.md, a copy of extra.md;
#            commented.md, a comment and expected.md with a blank line between its lines, and its copy
#            untouched.md, hidden.md, expected.md and a line of text between two comments, and
#            reopened.md, the comment and extra.md, which opened.md, the comment, a blank line and
#            expected.md, is written over
#   own      a git repository whose .agents/harness.conf says replaces=conventions, with expected.md, the
#            imports without the mount's CONVENTIONS.md, and kept.md, the imports with it
#   bare     a git repository whose .agents/harness.conf says replaces=conventions and omits=AGENTS.md, with
#            expected.md, the import of the project's own AGENTS.md alone, and kept.md, the mount's beside it
#   hooked/  the checkouts of hook.sh, and beside them layered.md, the imports of a project behind a layer,
#            and layered-stale.md, which imports the layer's own AGENTS.md
# and copy.sh, which a case names as its BASH_ENV to run the copy of the writer that COPY names, and then to
# compare the file SHOW names with the one EXPECT names
#
# Usage: bash tools/checks/cases/claude-md.fixture.sh <dir>

dir=$1
mkdir -p "$dir/project" "$dir/own/.agents" "$dir/bare/.agents" || exit 1
bash "$(dirname "$0")/hook.sh" "$dir" || exit 1
printf '@layer/harness/AGENTS.md\n@layer/harness/CONVENTIONS.md\n@AGENTS.md\n' > "$dir/hooked/layered.md"
printf '@layer/AGENTS.md\n@AGENTS.md\n' > "$dir/hooked/layered-stale.md"
cat > "$dir/copy.sh" <<'COPY'
unset BASH_ENV
bash "$COPY" "$@" || exit
[ -z "${SHOW:-}" ] || diff "$EXPECT" "$SHOW"
exit 0
COPY

cd "$dir/project" || exit 1
printf '@mount/AGENTS.md\n@mount/CONVENTIONS.md\n@AGENTS.md\n' > expected.md
{ cat expected.md; echo; } > blank.md
printf '@mount/AGENTS.md\n@AGENTS.md\n' > stale.md
{ cat expected.md; echo '@NOTES.md'; } > extra.md
cp extra.md rewrite.md
comment='<!-- SPDX-FileCopyrightText: (c) 2026 A Project -->'
{ echo "$comment"; echo; sed G expected.md; } > commented.md
cp commented.md untouched.md
{ cat expected.md; echo '<!-- one --> a rule <!-- two -->'; } > hidden.md
{ echo "$comment"; echo; cat extra.md; } > reopened.md
{ echo "$comment"; echo; cat expected.md; } > opened.md

cd "$dir/own" || exit 1
git init -q . || exit 1
printf 'replaces=conventions\n' > .agents/harness.conf
printf '@mount/AGENTS.md\n@AGENTS.md\n' > expected.md
printf '@mount/AGENTS.md\n@mount/CONVENTIONS.md\n@AGENTS.md\n' > kept.md

cd "$dir/bare" || exit 1
git init -q . || exit 1
printf 'replaces=conventions\nomits=c.md AGENTS.md\n' > .agents/harness.conf
printf '@AGENTS.md\n' > expected.md
printf '@mount/AGENTS.md\n@AGENTS.md\n' > kept.md

cat > "$dir/show.sh" <<'SHOW'
trap 'diff "$EXPECT" "$SHOW"' EXIT
SHOW

