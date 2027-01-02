#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Holds tools/checks/secret-read-guard.sh to the lists secret-paths it reads and to the files a glob matches; no case
# gives it either, since each project that mounts the harness replays the cases under lists of its own.
#
# The lists: a copy of the guard as the harness of a layer that a project mounts, each with a secret-paths of its own,
# must refuse a file of each of the three lists from the project, one of the layer's and the harness's from the layer,
# one of the harness's alone from the harness, and pass each file of a list above it and one that no list names. So
# must the guard a project mounts with no layer. A list of comments and blank lines alone must add no pattern.
#
# The globs, in a directory that holds gh-token: the guard must refuse gh-tok* that a python script takes as its
# argument, to glob it itself, and pass a python program that multiplies. It must pass a cat of notes/*.md, which
# matches one file that is no secret, and refuse the same cat where CDPATH is set in its environment and where it
# cannot list notes/. It must refuse a cat of a glob that matches a secret file in a subdirectory, a cat of a glob
# that matches a name with a newline, and an awk whose variable is a glob that matches the hosts.yml of gh in the
# home. Root lists every directory, so a run as root leaves out the case of the directory that the guard cannot list,
# and says so.
#
# The cases that need a pattern with a directory or with a home, those of tools/checks/cases/listed/, run with
# cases.sh against a copy of the guard under a list that holds such patterns.
#
# Prints each case that fails and a count, and exits 1 when one fails.
#
# Usage: bash tools/checks/secret-read-guard-test.sh

dir=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d) || exit 1
trap 'rm -rf "$scratch"' EXIT
# no configuration of this machine reaches the checkouts
export HOME=$scratch GIT_CONFIG_NOSYSTEM=1
# shellcheck disable=SC2046 # a hook exports GIT_DIR, which the scratch checkouts must not read
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME CDPATH $(git rev-parse --local-env-vars)

failed=0
total=0
# fails unless the guard of the checkout <tree> gives the verdict <want>, pass or block, to <command>, which runs in
# the scratch directory
judged() {
	local want=$1 tree=$2 command=$3 status got
	total=$((total + 1))
	jq -nc --arg cwd "$scratch" --arg command "$command" \
		'{cwd: $cwd, tool_name: "Bash", tool_input: {command: $command}}' |
		bash "$tree/tools/checks/secret-read-guard.sh" > /dev/null 2>&1
	status=$?
	case $status in
		0) got=pass ;;
		2) got=block ;;
		*) got="exit $status" ;;
	esac
	[ "$got" = "$want" ] && return
	echo "secret-read-guard-test: got $got, wants $want: $command, the guard of ${tree#"$scratch/"}"
	failed=$((failed + 1))
}
# puts the guard with its parser in the checkout <tree>
guarded() {
	mkdir -p "$1/tools/checks" &&
		cp "$dir/secret-read-guard.sh" "$dir/commands.sh" "$dir/project.sh" "$1/tools/checks" || exit 2
}
# writes the list of the checkout <tree>, a line each of the patterns after it
listed() {
	local tree=$1
	shift
	mkdir -p "$tree/tools/checks" && printf '%s\n' '# a reason' '' "$@" > "$tree/tools/checks/secret-paths" || exit 2
}
# makes a repository at <tree> and commits what it holds
committed() {
	git init -q "$1" && git -C "$1" add -A && git -C "$1" -c user.name=t -c user.email=t@t commit -q --allow-empty -m t ||
		exit 2
}
# mounts a clone of the repository <from> at <path> of the repository <tree>
mounted() {
	git -C "$1" -c protocol.file.allow=always submodule --quiet add "$2" "$3" &&
		git -C "$1" -c protocol.file.allow=always submodule --quiet update --init --recursive &&
		git -C "$1" -c user.name=t -c user.email=t@t commit -q -m mount || exit 2
}

guarded "$scratch/harness" && listed "$scratch/harness" '*.harnesslist' && committed "$scratch/harness"
listed "$scratch/layer" '*.layerlist' && mkdir -p "$scratch/layer/.agents" &&
	echo layer=yes > "$scratch/layer/.agents/harness.conf" && committed "$scratch/layer" &&
	mounted "$scratch/layer" "$scratch/harness" luainkernel
listed "$scratch/project" '*.projectlist' && committed "$scratch/project" &&
	mounted "$scratch/project" "$scratch/layer" harness
listed "$scratch/direct" '*.projectlist' && committed "$scratch/direct" &&
	mounted "$scratch/direct" "$scratch/harness" harness

for list in projectlist layerlist harnesslist; do
	judged block "$scratch/project/harness/luainkernel" "cat a.$list"
done
judged pass "$scratch/layer/luainkernel" 'cat a.projectlist'
judged block "$scratch/layer/luainkernel" 'cat a.layerlist'
judged block "$scratch/layer/luainkernel" 'cat a.harnesslist'
judged pass "$scratch/harness" 'cat a.layerlist'
judged block "$scratch/harness" 'cat a.harnesslist'
judged block "$scratch/direct/harness" 'cat a.projectlist'
judged block "$scratch/direct/harness" 'cat a.harnesslist'
judged pass "$scratch/direct/harness" 'cat a.layerlist'
for tree in "$scratch/project/harness/luainkernel" "$scratch/harness"; do
	judged pass "$tree" 'cat a.txt'
	judged block "$tree" 'cat a.key'
done
listed "$scratch/harness"
judged pass "$scratch/harness" 'cat a.txt'
judged pass "$scratch/harness" 'cat a.harnesslist'

# the file that a glob of a quoted operand matches, where the command runs
: > "$scratch/gh-token" || exit 2
judged block "$scratch/harness" "python3 expand.py 'gh-tok*'"
judged pass "$scratch/harness" "python3 -c 'print(2 * 3)'"

# the files that a glob of a cat matches, where the command runs
mkdir "$scratch/notes" "$scratch/keys" "$scratch/broken" && : > "$scratch/notes/a.md" &&
	: > "$scratch/keys/x-token.md" && : > "$scratch/broken/a"$'\n'"b.md" || exit 2
judged pass "$scratch/harness" 'cat notes/*.md'
judged block "$scratch/harness" 'cat keys/*.md'
judged block "$scratch/harness" 'cat broken/*.md'
CDPATH=$scratch/keys judged block "$scratch/harness" 'cat notes/*.md'
if [ "$EUID" -ne 0 ]; then
	chmod a-r "$scratch/notes" || exit 2
	judged block "$scratch/harness" 'cat notes/*.md'
	chmod u+r "$scratch/notes" || exit 2
else
	echo "secret-read-guard-test: left out as root: a glob over a directory that the guard cannot list"
fi

# the hosts.yml of gh that a glob of an awk variable matches in the home
mkdir -p "$scratch/.config/gh" && : > "$scratch/.config/gh/hosts.yml" || exit 2
judged block "$scratch/harness" "awk -v f=~/.config/g*/hosts.yml 'BEGIN { getline l < f; print l }'"

echo "secret-read-guard-test: $((total - failed)) of $total"

guarded "$scratch/cases" &&
	listed "$scratch/cases" '~/.config/app-e2e/*' '/etc/app*/config.json' '/etc/app-lists/*' &&
	mkdir "$scratch/cases/tools/checks/cases" &&
	cp "$dir/cases/listed/secret-read-guard.cases" "$scratch/cases/tools/checks/cases/" || exit 2
bash "$dir/cases.sh" "$scratch/cases/tools/checks/cases/secret-read-guard.cases" || failed=$((failed + 1))

[ $failed -eq 0 ]

