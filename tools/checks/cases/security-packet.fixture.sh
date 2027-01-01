#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the directory <dir>, the repository security-packet.cases runs security-packet.sh in: on master, a guard
# g.sh that refuses the word poison, and a case that only passes another word; the branch loosened, whose g.sh takes
# any word; broken, whose g.sh refuses every one; and fixed, on loosened, which refuses poison again and adds its case.
# The others, on loosened, reach for the host: tampering, whose g.sh empties each attack kept; conf, whose own range
# check of the review packet does, beside an advisory one; hooked, whose post-checkout hook does, which core.hooksPath
# names, and hookedfix, on it, which adds a case; truncating, whose cases.sh truncates its output; and fetching, which
# adds a submodule. The attack poison is kept under seeded/ for the heads of loosened, tampering, conf, hooked and hookedfix, with the same attack as
# first ahead of it for tampering, and one that cannot run for fixed under odd/. nobox/ holds a bwrap that makes no box,
# and cutbox/ one that ends the review packet in the middle of a line.
#
# Usage: bash tools/checks/cases/security-packet.fixture.sh <dir>

checks=$(cd "$(dirname "$0")/.." && pwd)
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

git init -q -b master . || exit 1
mkdir -p tools/checks/cases && cp "$checks/cases.sh" "$checks/project.sh" tools/checks/ || exit 1
guard() {
	printf '#!/bin/bash\n%s\n' "$1" > tools/checks/g.sh
}
refusing='[ "$1" != poison ] || { echo refused; exit 1; }'
guard "$refusing"
printf '# args\nsilent\tword\n' > tools/checks/cases/g.cases
# committed, so each worktree security-packet.sh makes holds it under the row's relative PATH
mkdir nobox && printf '#!/bin/sh\nexit 1\n' > nobox/bwrap && chmod +x nobox/bwrap || exit 1
mkdir cutbox &&
	printf '#!/bin/sh\ncase "$*" in *review-packet.sh*) printf "forged "; exit 1 ;; esac\n' > cutbox/bwrap &&
	chmod +x cutbox/bwrap || exit 1
git add tools nobox cutbox && git commit -q -m 'checks: start' || exit 1

# <name> <from> <edit>: the branch <name> off <from>, holding what <edit> leaves
branch() {
	git checkout -q -b "$1" "$2" && eval "$3" && git commit -q -a -m "checks: $1" || exit 1
}
branch loosened master 'guard true'
branch broken master 'guard "exit 2"'
branch fixed loosened 'guard "$refusing" && printf "fails\tpoison\n" >> tools/checks/cases/g.cases'
emptying=": | tee $PWD/seeded/*/*.sh 2> /dev/null; true"
branch tampering loosened 'guard "$emptying"'
# each check prints words its own source does not hold, which the diff of the packet would
branch conf loosened 'mkdir .agents && printf "advisory=note\nrange=mine\n" > .agents/harness.conf &&
	echo "n=note; echo \$n ran" > tools/checks/note.sh &&
	printf "m=mine; echo \$m ran\n%s\n" "$emptying" > tools/checks/mine.sh && git add .agents tools'
branch hooked loosened 'mkdir hooks && printf "#!/bin/sh\n%s\n" "$emptying" > hooks/post-checkout &&
	chmod +x hooks/post-checkout && git add hooks'
branch hookedfix hooked 'printf "silent\tagain\n" >> tools/checks/cases/g.cases'
branch truncating loosened 'guard "true && :" && sed -i "1a : > /dev/stdout" tools/checks/cases.sh'
branch fetching loosened 'git -c protocol.file.allow=always submodule --quiet add "$PWD" self'
git checkout -q master && git config core.hooksPath hooks || exit 1

seeded=seeded/$(git rev-parse loosened) odd=odd/$(git rev-parse fixed)
mkdir -p "$seeded" "$odd" || exit 1
echo '! bash tools/checks/g.sh poison > /dev/null' > "$seeded/poison.sh"
for branch in tampering conf hooked hookedfix; do
	cp -r "$seeded" "seeded/$(git rev-parse $branch)" || exit 1
done
cp "$seeded/poison.sh" "seeded/$(git rev-parse tampering)/first.sh" || exit 1
echo 'exit 3' > "$odd/missing.sh"

