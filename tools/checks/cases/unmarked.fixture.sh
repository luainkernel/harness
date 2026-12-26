#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the projects unmarked.cases runs the check in, each of
# example/proj, whose .agents/harness.conf names lib/ as its api and ownck as a check of its own, with
# lib/a.c, tools/checks/ownck.sh and an AGENTS.md of one bullet that names proj, committed, and the
# change the case reads in its working tree:
#   added      a bullet that names nothing
#   marked     a bullet each that names the project, a file of its tree, lib/, a path its api key matches,
#              a check its keys name and a file of its tools
#   shared     a bullet that names AGENTS.md and tools/checks/pre-commit alone, which the harness holds too
#   legacy     a bullet of the commit that names nothing, and one the change adds that names the project
#   partial    a line that continues the bullet of the commit, naming nothing
#   touched    the bullet of the commit that names nothing, reworded shorter, longer, reworded longer, and
#              touchedmarked, which names lib/
#   cut        the bullet of the commit that names proj, without the name, stagedcut, the same staged, and
#              cutadded, the same and a bullet that names nothing
#   script     a script of the commit whose comment names proj, without the name
#   files      new files of .agents/rules, .agents/skills, tools/checks, its list of the files left out of the
#              copyright header among them, and others
#   headed, headedbare  the copyright line of a holder above the bullet of the commit, under the copyright key
#              and under none
#   staged     a bullet that names nothing, staged, and the working tree without it
#   stagedmark a bullet of the commit that names nothing and a bullet that names proj, staged
#   unstaged   a bullet that names nothing, in the working tree alone
#   accented   a bullet that names a directory whose one file git quotes in a list of a path a line
#   pattern    a new rule of a bullet that names nothing, whose name is a pattern a committed rule matches
#   harness    the bullet that names nothing, in a checkout of luainkernel/harness
#   first, firstmarked  a project with no commit, whose first commit stages an AGENTS.md of a bullet that
#              names nothing, and of one that names the project
#   layer      a layer, whose layer key says so and whose own key names the pre-commit of tools/checks, a name
#              the harness holds: its rules, bare.md of a bullet that names nothing and owned.md of one that
#              names that file
#   ws/        the workspace of workspace.sh, whose project and project-wt keep a generated key in the
#              project's .agents/harness.conf and plain in the workspace's .agents/projects/plain, each with the
#              rules bare.md and keyed.md, the bullet of the second naming gen/out
#   hooked/    the checkouts of hook.sh, which commit through their hook
# and beside them lines.sh, which a case names as its BASH_ENV: what the check prints is set aside and,
# as it ends, the difference from the lines EXPECT holds is printed, so a case reads the text of each
# line, as its verdict `status 1` where there is none.
#
# Usage: bash tools/checks/cases/unmarked.fixture.sh <dir>

dir=$1
cases=$(cd "$(dirname "$0")" && pwd)
bash "$cases/hook.sh" "$dir" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
project() {	# the committed project of <dir>/<name>, its origin <owner>/<repo> of GitHub
	git init -q -b master "$dir/$1" && cd "$dir/$1" || exit 1
	git remote add origin "https://github.com/$2"
	mkdir -p .agents lib tools/checks
	printf 'api=^lib/\nedit=ownck\n' > .agents/harness.conf
	printf 'int a;\n' > lib/a.c
	printf 'exit 0\n' > tools/checks/ownck.sh
	printf '# Project\n\n* The proj build lives in lib/.\n' > AGENTS.md
	git add . && git commit -q -m base || exit 1
}
bare='* A lesson about the kernel that holds for any project.'
for name in added marked shared legacy partial touched longer touchedmarked cut stagedcut cutadded script files staged stagedmark unstaged; do
	project $name example/proj
done
project harness luainkernel/harness

cd "$dir/added" && printf '\n%s\n' "$bare" >> AGENTS.md
cd "$dir/marked" && cat >> AGENTS.md <<'MARKED'

* The proj registry keeps one entry a module.

* Read lib/a.c before the change.

* Everything under lib/ is the API.

* A script at lib/new.c is the API too.

* The ownck check names it.

* Run ownck.sh over the change.
MARKED
cd "$dir/shared" && printf '\n* Read AGENTS.md and tools/checks/pre-commit before the commit.\n' >> AGENTS.md
cd "$dir/legacy" && printf '\n%s\n' "$bare" >> AGENTS.md && git commit -q -am legacy && printf '\n* The proj registry keeps one entry a module.\n' >> AGENTS.md
cd "$dir/partial" && printf '  and a sentence about the kernel that holds for any project.\n' >> AGENTS.md
cd "$dir/touched" && printf '\n%s\n' "$bare" >> AGENTS.md && git commit -q -am legacy && sed -i 's/lesson/rule/' AGENTS.md
cd "$dir/longer" && printf '\n%s\n' "$bare" >> AGENTS.md && git commit -q -am legacy && sed -i 's/lesson/longer lesson/' AGENTS.md
for name in cut stagedcut cutadded; do
	cd "$dir/$name" && printf '\n%s\n' "$bare (example/proj)" >> AGENTS.md && git commit -q -am legacy && sed -i 's/ (example.*//' AGENTS.md
done
cd "$dir/stagedcut" && git add AGENTS.md
cd "$dir/cutadded" && printf '\n%s\n' "$bare" >> AGENTS.md
cd "$dir/script" && printf '#!/bin/bash\n# %s\nexit 0\n' "$bare (example/proj)" > tools/checks/own.sh && git add . &&
	git commit -q -m script && sed -i 's/ (example.*//' tools/checks/own.sh
cd "$dir/touchedmarked" && printf '\n%s\n' "$bare" >> AGENTS.md && git commit -q -am legacy && sed -i 's/for any project/for any project, as lib\/ does/' AGENTS.md
cd "$dir/files" || exit 1
mkdir -p .agents/rules .agents/skills/t tools/checks/cases
printf '%s\n' "$bare" > .agents/rules/bare.md
printf 'A rule for the proj tree.\n' > .agents/rules/marked.md
printf -- '---\npaths:\n  - "**/*.c"\n---\n\n# Title\n' > .agents/rules/front.md
printf -- '---\nname: t\n---\n\n%s\n' "$bare" > .agents/skills/t/SKILL.md
printf '#!/bin/bash\n# %s\nexit 0\n' "$bare" > tools/checks/bare.sh
printf '#!/bin/bash\n# %s\nexit 0\n' "$bare" > tools/checks/cases/bare.cases
printf '#!/bin/bash\n# Reads lib/ alone.\nexit 0\n' > tools/checks/named.sh
printf '%s\n' "$bare" > lib/b.c
printf '# images take no comment\n*.png\n' > tools/checks/copyright-exempt
printf '%s\n' "$bare" > README.md
cd "$dir/staged" && printf '\n%s\n' "$bare" >> AGENTS.md && git add AGENTS.md && git show HEAD:AGENTS.md > AGENTS.md
cd "$dir/stagedmark" && printf '\n%s\n' "$bare" >> AGENTS.md && git commit -q -am legacy && printf '\n* The proj registry keeps one entry a module.\n' >> AGENTS.md && git add AGENTS.md
cd "$dir/unstaged" && printf '\n%s\n' "$bare" >> AGENTS.md
cd "$dir/harness" && printf '\n%s\n' "$bare" >> AGENTS.md
cat > "$dir/lines.sh" <<'LINES'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") "$printed"; rm -f "$printed"' EXIT
LINES

for name in headed headedbare; do
	project $name example/proj
	line='<!-- SPDX-FileCopyrightText: (c) 2026 Example Company Ltd -->'
	printf '%s\n\n%s\n' "$line" "$(cat AGENTS.md)" > AGENTS.md
done
printf 'copyright=Example Company Ltd\n' >> "$dir/headed/.agents/harness.conf"

project pattern example/proj
cd "$dir/pattern" && mkdir -p .agents/rules && echo '* The proj build lives in lib/.' > .agents/rules/ab.md && git add . &&
	git commit -q -m rule && printf '%s\n' "$bare" > '.agents/rules/a[b].md'

project accented example/proj
cd "$dir/accented" && mkdir docs && echo notes > docs/é.txt && git add docs && git commit -q -m docs &&
	printf '\n* Keep the notes under docs/.\n' >> AGENTS.md

for name in first firstmarked; do
	git init -q -b master "$dir/$name" && cd "$dir/$name" || exit 1
	git remote add origin https://github.com/example/proj
done
cd "$dir/first" && printf '%s\n' "$bare" > AGENTS.md && git add AGENTS.md
cd "$dir/firstmarked" && printf '* The proj registry keeps one entry a module.\n' > AGENTS.md && git add AGENTS.md

project layer example/layer
cd "$dir/layer" && printf 'layer=yes\nown=^tools/checks/pre-commit$\n' > .agents/harness.conf && printf 'exit 0\n' > tools/checks/pre-commit &&
	git add . && git commit -q -m layer && mkdir -p .agents/rules || exit 1
printf '%s\n' "$bare" > .agents/rules/bare.md
printf '* Read tools/checks/pre-commit before the commit.\n' > .agents/rules/owned.md

mkdir "$dir/ws" && (. "$cases/workspace.sh" "$dir/ws") || exit 1
cd "$dir/ws" || exit 1
printf 'generated=^gen/\n' >> workspace/project/.agents/harness.conf
mkdir -p workspace/.agents/projects/plain && printf 'generated=^gen/\n' > workspace/.agents/projects/plain/harness.conf
for tree in workspace/project workspace/plain project-wt; do
	mkdir -p "$tree/.agents/rules" || exit 1
	printf '* A lesson about the kernel that holds everywhere.\n' > "$tree/.agents/rules/bare.md"
	printf '* Output lands in gen/out.\n' > "$tree/.agents/rules/keyed.md"
done
# a=b/, whose AGENTS.md a case names from above it, a name awk reads as an assignment, and p\tq/, a
# directory whose name holds a backslash
for name in a=b 'p\tq'; do project "$name" example/proj; done
cd "$dir/a=b" && printf '\n%s\n' "$bare" >> AGENTS.md
cd "$dir/p\tq" && printf '\n* The proj registry keeps one entry a module.\n' >> AGENTS.md

