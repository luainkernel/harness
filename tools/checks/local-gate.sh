#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The run of the machine that stands for the Checks workflow on a pull request of the harness
# (luainkernel/harness#813), from the checkout of the harness that holds the change, against the base it merges
# into. It runs what the workflow ran, over the head with the base merged in, in a worktree it makes and drops,
# in a clean environment: pre-commit over the change staged against the base, wired.sh, the cases of each file
# the change touches, commands-test.sh, usage-cases.sh, decisions-render-cases.sh, and those cases again from a
# project that mounts the harness, as many at once as the host has processors. Prints, and only on a pass,
#
#   local-gate: passed at <head>: cases <n> of <n>
#
# which merge-guard.sh reads in the proof (HARNESS_LOCAL_GATES, tools/checks.md). Exits 1 on a run that fails and
# on a tree with something uncommitted.
#
# A file that has a cases file of its name, or is one or its fixture, runs those cases where no other script
# names it, by its file name or in a for list. Every other script and file under cases/ runs every case, and a
# document or a data file beside them none.
#
# Usage: bash tools/checks/local-gate.sh <base>

die() {
	printf 'local-gate: %s\n' "$*"
	exit 1
}

[ $# -eq 1 ] || die "usage: local-gate.sh <base>"
# git rebase -x and a hook export GIT_DIR, which every git below would obey over the directory it names
unset $(git rev-parse --local-env-vars)
top=$(git rev-parse --show-toplevel) || exit 1
head=$(git -C "$top" rev-parse HEAD)
base=$(git -C "$top" rev-parse -q --verify "$1^{commit}") || die "$1 names no commit"
[ -z "$(git -C "$top" status --porcelain --untracked-files=normal)" ] || die "$top holds something uncommitted"

run=$(mktemp -d) || exit 1
stop() {
	local job tree
	cd "$top" || return
	for job in $(jobs -p); do
		kill -- "-$job" 2> /dev/null
	done
	wait 2> /dev/null
	for tree in "$run/tree" "$run/project/harness"; do
		[ ! -e "$tree" ] || git -C "$top" worktree remove --force "$tree"
	done
	rm -rf "$run"
}
trap stop EXIT
trap 'exit 130' HUP INT TERM
mkdir "$run/home" "$run/tmp" "$run/project" || exit 1
# a session exports variables the guards read, HARNESS_JUDGED among them, which a case must not inherit; the
# runs at once, on a machine other sessions load, outlast the ten seconds cases.sh gives a case
clean=(env -i "PATH=$PATH" "HOME=$run/home" "TMPDIR=$run/tmp" LANG=C.UTF-8 CASES_LIMIT=60)

quiet() {
	git -c core.hooksPath=/dev/null -c commit.gpgSign=false -c user.name=local-gate -c user.email=local-gate@localhost "$@"
}
quiet -C "$top" worktree add -q --detach "$run/tree" "$head" || die "no worktree of $head"
quiet -C "$run/tree" merge -q --no-edit "$base" || die "$1 does not merge into $head: rebase it"
merged=$(git -C "$run/tree" rev-parse HEAD)
quiet -C "$run/tree" reset -q --soft "$base" && cd "$run/tree" || die "no change staged against $1"

for gate in pre-commit wired.sh; do
	"${clean[@]}" bash "tools/checks/$gate" || die "failed at $head: $gate"
done

# the cases file of <path>, where no other script names the path, so that no other cases run it
own() {
	local path=$1 file=${1##*/} name named scripts=':!*.js'
	case $path in
	tools/checks/cases/*) name=${path#tools/checks/cases/}; name=${name%.fixture.sh}; name=${name%.cases} ;;
	*) name=${file%.sh} ;;
	esac
	# a workflow runs no shell script in a case, and names them in its prompts
	[[ $file != *.js ]] || scripts=.
	# the name on a line that is no comment, or, for a script, its stem in the list of a for
	named="^[[:space:]]*([^#/[:space:]](.*[^[:alnum:]_-])?)?${file//./\\.}([^[:alnum:]_]|\$)"
	[[ $file != *.sh ]] || named+="|(^|[^[:alnum:]_])for [[:alnum:]_]+ in (.*[^[:alnum:]_.-])?${file%.sh}([^[:alnum:]_.-]|\$)"
	[ -f "tools/checks/cases/$name.cases" ] &&
		! git grep -qE "$named" -- "$scripts" ':!*.md' ':!*.yml' ':!*.json' ':!*.cases' ':!*.tables' ':!*.txt' \
			":(exclude,literal)$path" ":(exclude,literal)tools/checks/cases/$name.fixture.sh" &&
		echo "tools/checks/cases/$name.cases"
}

declare -A picked
every=
mapfile -d '' -t changed < <(git diff --cached --name-only -z --no-renames)
for path in "${changed[@]}"; do
	case $path in
	tools/checks/cases/*) ;;
	*.md|*.yml|*.json|*.toml|*.conf|*.gitignore|LICENSE*) continue ;;
	esac
	if file=$(own "$path"); then
		picked[$file]=1
	else
		every=1
	fi
done
files=("${!picked[@]}")
[ -z "$every" ] || files=(tools/checks/cases/*.cases)

procs=$(nproc)
outputs=()
# each job in a process group of its own, which a stop kills whole
set -m
# runs bash <script> [<argument>...] once fewer than procs jobs run, its output in a file of its own
start() {
	local out=$run/out.${#outputs[@]}
	outputs+=("$out")
	while [ "$(jobs -rp | wc -l)" -ge "$procs" ]; do
		wait -n
	done
	{ "${clean[@]}" bash "$@" > "$out" 2>&1 < /dev/null || echo "${PWD#"$run"/}: $*" > "$out.failed"; } &
}

# runs the cases of files from the checkout of the current directory: a cases file of more than most cases in
# parts of at most that many, each keeping every directive, in a directory beside cases/, so that the guard and
# the fixture resolve as they do there
most=150
cases() {
	local file count parts k part
	for file in "${files[@]}"; do
		count=$(grep -cvE '^(#|[[:space:]]*$)' "$file")
		parts=$(((count + most - 1) / most))
		if [ "$parts" -le 1 ]; then
			start tools/checks/cases.sh "$file"
			continue
		fi
		for ((k = 0; k < parts; k++)); do
			part=tools/checks/cases.$k
			[ -d "$part" ] || { cp -r tools/checks/cases "$part" && rm "$part"/*.cases; } || die "no part of $file"
			awk -v k=$k -v n=$parts '/^#/ || /^[[:space:]]*$/ { print; next } i++ % n == k' "$file" > "$part/${file##*/}"
			start tools/checks/cases.sh "$part/${file##*/}"
		done
	done
}

cases
for script in commands-test usage-cases decisions-render-cases; do
	start "tools/checks/$script.sh"
done
wait

# the workflow's second job, after the first, since a fixture may write a path of the host: a guard that reads
# the checkout it runs from answers otherwise where a project mounts the harness
if [ ${#files[@]} -gt 0 ]; then
	quiet -C "$top" worktree add -q --detach "$run/project/harness" "$merged" && git init -q "$run/project" ||
		die "no project that mounts $merged"
	# git prints what it adds even under --quiet, and a run prints its line alone
	added=$(git -C "$run/project" submodule add "$(git -C "$top" remote get-url origin)" harness 2>&1) &&
		cd "$run/project/harness" || die "no project that mounts $merged: $added"
	cases
	wait
fi

failed=
for out in "${outputs[@]}"; do
	[ -f "$out.failed" ] || continue
	failed=1
	printf '== %s\n' "$(< "$out.failed")"
	cat "$out"
done
[ -z "$failed" ] || die "failed at $head"
awk -v head="$head" '/^cases: [0-9]+ of [0-9]+$/ { passed += $2; all += $4 }
	END { printf "local-gate: passed at %s: cases %d of %d\n", head, passed, all }' /dev/null "${outputs[@]}"

