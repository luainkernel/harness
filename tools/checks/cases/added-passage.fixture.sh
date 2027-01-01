#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts added-passage.cases runs the check in, each but the
# last of example/proj, with an AGENTS.md of a table and a paragraph committed, and the change of its case in
# its working tree unless it says staged or committed:
#   crater     a row added to the table, and the usage of a makefile added below the paragraph
#   row        the same row alone
#   files      a passage in each kind of instruction file, and in files that are none, and a link to one of the rules
#   cut        a line of the paragraph gone and a sentence of it cut short
#   wrapped    a sentence of the paragraph on two lines
#   moved      the paragraph moved to the end of the file, and movedadded, the same with a sentence added
#   split      the paragraph out of AGENTS.md and into a skill git does not track
#   table      a second table, added at the end
#   import     an import of a file, and a copyright line
#   staged     a passage staged and the working tree without it, and unstaged, one in the working tree alone
#   branch     a passage committed past the tag base
#   renamed    a rule renamed and staged as it was
#   first      a passage staged in a project with no commit
# and beside them lines.sh, which a case names as its BASH_ENV: as the check ends, it prints the diff between the
# lines of EXPECT and what the check printed, which is nothing where they are the same, and keeps the check's
# exit status. So a case whose check prints exactly EXPECT and fails prints nothing and exits 1.
#
# Usage: bash tools/checks/cases/added-passage.fixture.sh <dir>

dir=$1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

# the checkout <name> with its AGENTS.md committed, which it leaves as the directory
project() {
	git init -q -b master "$dir/$1" && cd "$dir/$1" && git remote add origin https://github.com/example/proj || exit 1
	cat > AGENTS.md <<'AGENTS'
# Project

| Path | What it holds |
|---|---|
| `tests/doc/` | the test of the sites |
| `harness/` | the harness, mounted as a submodule |

The build needs the two forks.
The test of the sites needs LDoc, and the workflow runs it.

    bash tests/doc/site.sh

### Checks
AGENTS
	git add AGENTS.md && git commit -q -m base || exit 1
}
# the files <path>..., each of a line, committed
held() {
	local file
	for file; do
		mkdir -p "$(dirname "$file")" && echo 'A line of the base.' > "$file" || exit 1
	done
	git add . && git commit -q -m files || exit 1
}
row() { sed -i '/^| `tests\/doc\/`/a\| `lunatic/` | the rule `lunatic`, the compiler of kernel Lua bytecode, is built with |' AGENTS.md; }

project crater
row
usage=$(cat <<'USAGE'
A project that mounts crater builds `lunatic` over its own mounts of luainkernel/lua and luainkernel/luac:

    LUNATIC := bin/lunatic
    LUNATIC_LUA := lua
    LUNATIC_LUAC := luac
    include crater/lunatic/Makefile

* `LUNATIC` is the path of the binary, which the rule of `lunatic/Makefile` writes, its directory made where it is
  missing. `LUNATIC_LUA` and `LUNATIC_LUAC` are the directories of the two forks. A relative path is read from
  where the project's make runs.
* The three are set before the `include` of `lunatic/Makefile`, which comes after the project's first target: before
  it, a plain `make` builds `lunatic` alone.
* `LUNATIC_CFLAGS`, which `lunatic/Makefile` sets, holds the flags of `lunatic`, `_KERNEL` among them, under which the
  fork's `luaconf.h` makes a number an integer. C that has to read `lua/` as the kernel's Lua is built, as luaebpf's
  `bytecode.c` does, is compiled with it.
* `HOSTCC` is the host's C compiler, which `lunatic/Makefile` sets to `cc` unless it is already set.

`.github/workflows/lunatic.yml` builds `lunatic` this way over the default branch of the two forks, and compiles a
chunk with it. It compares nothing with the `lunatic` of Lunatik, since no step may read Lunatik.
USAGE
)
usage=$usage awk '$0 == "### Checks" { print ENVIRON["usage"] "\n" } { print }' AGENTS.md > new && mv new AGENTS.md

project row
row

project files
instructions="AGENTS.md CLAUDE.md CONVENTIONS.md sub/AGENTS.md .agents/rules/a.md .claude/rules/a.md .agents/skills/s/SKILL.md .claude/skills/s/more.md .agents/agents/a.md"
others="README.md doc/design.md .agents/agents/cases/a.md .agents/rules/a.txt tools/a.sh"
mkdir -p .claude/rules && ln -s ../../.agents/rules/a.md .claude/rules/linked.md
held CLAUDE.md CONVENTIONS.md sub/AGENTS.md .agents/rules/a.md .claude/rules/a.md .agents/skills/s/SKILL.md \
	.claude/skills/s/more.md .agents/agents/a.md $others
for file in $instructions $others; do
	echo 'A passage that the change adds.' >> "$file"
done
mkdir -p .agents/rules && echo 'A rule git does not track yet.' > .agents/rules/new.md

project cut
sed -i -e '/^The build needs/d' -e 's/, and the workflow runs it\././' AGENTS.md

project wrapped
sed -i 's/needs LDoc, and /needs LDoc,\nand /' AGENTS.md

paragraph='The build needs the two forks.
The test of the sites needs LDoc, and the workflow runs it.'
move() { sed -i '/^The build needs/,+1d' AGENTS.md && printf '%s\n' "$paragraph" >> AGENTS.md; }
project moved
move
project movedadded
move
echo 'A sentence the change adds beside the move.' >> AGENTS.md

project split
sed -i '/^The build needs/,+1d' AGENTS.md
mkdir -p .agents/skills/s && printf '%s\n' "$paragraph" > .agents/skills/s/SKILL.md

project table
printf '\n| Step | What it does |\n|---|---|\n| build | makes the binary from the two forks |\n' >> AGENTS.md

project import
printf '<!-- SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA -->\n@harness/AGENTS.md\n' >> AGENTS.md

project staged
echo 'A passage that the change adds.' >> AGENTS.md && git add AGENTS.md && git show HEAD:AGENTS.md > AGENTS.md
project unstaged
echo 'A passage that the change adds.' >> AGENTS.md

project branch
git tag base && echo 'A passage that the change adds.' >> AGENTS.md && git commit -q -am passage

project renamed
held .agents/rules/a.md
git mv .agents/rules/a.md .agents/rules/b.md

git init -q -b master "$dir/first" && cd "$dir/first" && echo 'A passage of the first commit.' > AGENTS.md &&
	git add AGENTS.md || exit 1

cat > "$dir/lines.sh" <<'LINES'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") "$printed"; rm -f "$printed"' EXIT
LINES

