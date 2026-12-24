#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Makes a worktree of the repository it runs in, its submodules filled, or removes one, each in one
# call. A name with no slash is scratch/wt/<name> of the main checkout; a path is
# absolute.
#   add  detached at <ref>, or on <new branch> created there; prints the path alone
#   rm   refuses one that holds a modified, staged or untracked file, unless --force
# add refuses a path that exists and a new branch that a worktree has checked out, which it names, and leaves the
# worktree there where a submodule does not fill. rm reads the files of a submodule too, whatever the
# configuration hides from git status, and --force lifts that alone: git refuses the main checkout, a
# directory that is no worktree and a locked one. A commit made in a worktree's submodule and pushed nowhere
# goes with the worktree, whose git directory holds it.
# Exits 1 where it refuses or a step fails.
# Usage: bash tools/worktree.sh add <path or name> <ref> [<new branch>]
#        bash tools/worktree.sh rm <path or name> [--force]

die() { echo "worktree: $*" >&2; exit 1; }

case $1:$# in
add:[34] | rm:2) ;;
rm:3) [ "$3" = --force ] ;;
*) false ;;
esac || die "usage: $0 add <path or name> <ref> [<new branch>] | rm <path or name> [--force]"

case $2 in
/*) path=$2 ;;
*/*) die "$2 is relative: give an absolute path, or a name with no slash" ;;
*)
	main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')
	# in a mount the first entry is the repository's git directory
	[ -e "$main/.git" ] || die "no main checkout here: give an absolute path"
	path=$main/scratch/wt/$2 ;;
esac

if [ "$1" = add ]; then
	[ ! -e "$path" ] || die "$path exists"
	on=(--detach)
	if [ -n "$4" ]; then
		held=$(git for-each-ref --format='%(worktreepath)' "refs/heads/$4")
		[ -z "$held" ] || die "branch $4 is checked out at $held"
		on=(-b "$4")
	fi
	git worktree add "${on[@]}" "$path" "$3" >&2 || exit 1
	git -C "$path" -c protocol.file.allow=always submodule update --init >&2 ||
		die "a submodule of $path did not fill; the worktree is left there"
	echo "$path"
else
	# git worktree remove --force, which drops a tree with submodules, asks nothing of its files
	if [ -z "$3" ] && [ -f "$path/.git" ]; then
		status=$(git -C "$path" status --porcelain --untracked-files=normal --ignore-submodules=none) || exit 1
		[ -z "$status" ] || die "$path holds uncommitted work, which --force removes:"$'\n'"$status"
	fi
	# the caller may sit in the worktree that goes, where the prune cannot run
	cd "$(git rev-parse --git-common-dir)" && git worktree remove --force "$path" && git worktree prune || exit 1
fi

