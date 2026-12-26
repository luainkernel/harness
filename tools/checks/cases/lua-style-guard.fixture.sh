#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories lua-style-guard.cases pushes from, each with the trunk
# its origin/master names. tree/ is a project whose key names the checker own.sh, which reports each line that
# holds BANNED and, by its count of lines, a file longer than five; its trunk carries both and a lua-style.sh
# finding in lib/a.lua, and tree/ itself is on a branch that adds one. Each wt_<branch>/ is a worktree of it one
# commit past the trunk. planted/, a worktree whose working tree holds an own.sh that reports every file, and
# other/, another repository with that checker, its key and a branch that adds a finding, are trees whose checker
# must not run. only/ sets the key to yes, plain/ sets none and missing/ names a checker that it does not hold.
# shared/ holds two scripts that share a block, each a finding that names the other, and moves their directory.
# mapped/ configures what a push with no refspec publishes, and untrunked/ holds no trunk of origin.
# fsmonitor/ and hooks/ configure a core.fsmonitor and a core.hooksPath whose program leaves a mark, and their
# own.sh runs git status there, which refreshes the index, and reports a file where the mark is there.
#
# Usage: bash tools/checks/cases/lua-style-guard.fixture.sh <dir>

cd "$1" || exit 1
dir=$PWD
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

append='t[#t + 1] = value'

# <repo> whose key lines are <conf>..., empty, on the branch work
project() {
	local repo=$1
	shift
	git init -q -b work "$repo" && mkdir -p "$repo/.agents" "$repo/tools/checks" &&
		printf '%s\n' "$@" > "$repo/.agents/harness.conf"
}

# the tree of <repo> committed and named its trunk
trunk() {
	git -C "$1" add . && git -C "$1" commit -q -m root && git -C "$1" update-ref refs/remotes/origin/master HEAD
}

# the branch of <repo> committed, past its trunk
commit() {
	git -C "$1" add -A . && git -C "$1" commit -q -m "a: grow"
}

# a worktree of tree/ on the new branch <branch> off its trunk
branch() {
	git -C tree worktree add -q -b "$1" "../wt_$1" origin/master
}

checker() {
	cat <<'CHECK'
awk '/BANNED/ { printf "%s:%d: a banned word\n", FILENAME, FNR; found = 1 }
	END { if (NR > 5) { printf "%s:1: a file of %d lines is long\n", FILENAME, NR; found = 1 } exit found }' "$1"
CHECK
}

# a checker that reports every file
planted() {
	echo 'echo "$1:1: planted"; exit 1'
}

project tree luastyle=own 'vendored=^vendor/' && checker > tree/tools/checks/own.sh || exit 1
mkdir tree/lib tree/bin tree/vendor || exit 1
printf '%s\n' 'local value = 1' 'local t = {}' "$append" '-- BANNED' 'local function add(number)' \
	'	return number + value' 'end' 'return add' > tree/lib/a.lua
printf '%s\n' 'local function drain(queue, limit)' '	for index = 1, limit do' \
	'		queue:remove(index, "the oldest entry")' '	end' '	return queue' 'end' > tree/lib/b.lua
echo 'return 1' > tree/vendor/v.lua
printf '%s\n' '#!/usr/bin/env lua' 'return 1' > tree/bin/run
echo 'int x;' > tree/c.c
trunk tree || exit 1

git -C tree checkout -q -b dirty && echo "$append" > tree/lib/n.lua && commit tree || exit 1
branch adds && echo "$append" > wt_adds/lib/n.lua && commit wt_adds || exit 1
branch own && echo '-- BANNED' > wt_own/lib/n.lua && commit wt_own || exit 1
# the file the trunk holds grows, and each finding it carries moves or changes its count with it
branch clean && sed -i '1i -- a counter' wt_clean/lib/a.lua && commit wt_clean || exit 1
branch touched && sed -i "s/^t\[.*/&  -- appended/" wt_touched/lib/a.lua && commit wt_touched || exit 1
branch second && echo "$append" >> wt_second/lib/a.lua && commit wt_second || exit 1
branch renamed && git -C wt_renamed mv lib/a.lua lib/moved.lua && echo '-- moved' >> wt_renamed/lib/moved.lua &&
	commit wt_renamed || exit 1
branch renamedadds && git -C wt_renamedadds mv lib/a.lua lib/moved.lua && echo "$append" >> wt_renamedadds/lib/moved.lua &&
	commit wt_renamedadds || exit 1
branch copied && head -n 4 wt_copied/lib/b.lua > wt_copied/lib/c.lua && echo 'end' >> wt_copied/lib/c.lua &&
	commit wt_copied || exit 1
branch vendored && echo "$append" >> wt_vendored/vendor/v.lua && commit wt_vendored || exit 1
branch script && echo "$append" >> wt_script/bin/run && commit wt_script || exit 1
branch source && echo "$append" >> wt_source/c.c && commit wt_source || exit 1

git -C tree worktree add -q -b planted ../planted origin/master && echo 'return 2' > planted/lib/n.lua &&
	commit planted && planted > planted/tools/checks/own.sh || exit 1
project other luastyle=own && planted > other/tools/checks/own.sh && trunk other && echo "$append" > other/n.lua &&
	commit other || exit 1

project only luastyle=yes && trunk only && echo "$append" > only/n.lua && commit only || exit 1
git -C only worktree add -q -b banned ../only_banned origin/master && echo '-- BANNED' > only_banned/n.lua &&
	commit only_banned || exit 1
project shared luastyle=yes && mkdir shared/lib && cp tree/lib/b.lua shared/lib/b.lua &&
	cp tree/lib/b.lua shared/lib/c.lua && trunk shared && git -C shared mv lib moved && commit shared || exit 1
project plain && trunk plain && echo "$append" > plain/n.lua && commit plain || exit 1
project missing luastyle=nosuch && trunk missing && echo 'return 1' > missing/n.lua && commit missing || exit 1

project untrunked luastyle=yes && commit untrunked || exit 1
project mapped luastyle=yes && trunk mapped && git -C mapped config remote.origin.push refs/heads/other || exit 1

# <repo> whose own.sh runs git status in it and reports a file where <mark> is there, and whose commit adds a file
# that the trunk lacks
marked() {
	project "$1" luastyle=own &&
		printf 'git -C "%s" status > /dev/null\n[ ! -e "%s" ] || { echo "$1:1: a configured program ran"; exit 1; }\n' \
			"$dir/$1" "$2" > "$1/tools/checks/own.sh" &&
		echo 'return 1' > "$1/a.lua" && trunk "$1" && echo 'return 2' > "$1/n.lua" && commit "$1" &&
		touch -d '2000-01-01' "$1/a.lua"
}
# <path> a program that leaves <mark>
program() {
	printf '#!/bin/sh\necho ran >> "%s"\n' "$2" > "$1" && chmod +x "$1"
}
marked fsmonitor "$dir/fsmonitor.ran" && program "$dir/fsmonitor.sh" "$dir/fsmonitor.ran" &&
	git -C fsmonitor config core.fsmonitor "$dir/fsmonitor.sh" || exit 1
marked hooks "$dir/hooks.ran" && mkdir hooks.d && program "$dir/hooks.d/post-index-change" "$dir/hooks.ran" &&
	git -C hooks config core.hooksPath "$dir/hooks.d" || exit 1

