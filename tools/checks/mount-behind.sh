#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# SessionStart hook: a session works to the rules and the guards of the release its project mounts, and
# checkout-behind.sh holds the checkout to its own trunk alone, so a trunk that pins an old release
# passes it in silence. Takes the checkout, default the current directory, and
# prints one line when the commit origin's trunk (project_trunk) pins the mount at lacks commits of the
# newest release of the repository mounted there, the layer's where the project mounts the harness
# through one: the two versions and what moves the mount, from which the session takes no other step.
# Silent when the pin is at that release or past it. It is a script of its own, since checkout-behind.sh
# reads the disk alone and its --level runs as a change lands. It fetches nothing and reads the pin from
# the remote-tracking ref, not from the files of the checkout. It asks GitHub for the release, each call
# bounded by a timeout, and where one is not answered, with no gh, credential or network, the line says
# the release was not read.
#
# Usage: bash tools/checks/mount-behind.sh [<checkout>]

. "$(dirname "$(readlink -f "$0")")/project.sh"

top=$(git -C "${1:-.}" rev-parse --show-toplevel 2>/dev/null) || exit 0
mount=$(project_mount)
[ -n "$mount" ] || exit 0
trunk=$(project_trunk "$top")
# a trunk that carries the harness as a directory, as before the project mounted it, pins no commit
pin=$(git -C "$top" ls-tree "refs/remotes/origin/$trunk" "$mount" 2>/dev/null | awk '$2 == "commit" { print $3 }')
[ -n "$pin" ] || exit 0

submodule=$(project_root)/$mount
repo=$(project_repo "$submodule")
version=$(git -C "$submodule" describe --tags --match 'v*' "$pin" 2>/dev/null) || version=${pin:0:9}

# a session's start waits on each call
github() { timeout 3 gh api "$@" 2>/dev/null; }

if ! { release=$(github "repos/$repo/releases/latest" --jq .tag_name) &&
	status=$(github "repos/$repo/compare/$pin...$release" --jq .status); }; then
	echo "mount-behind: the newest release of $repo was not read from GitHub; origin/$trunk pins $mount at $version"
	exit 0
fi

# the status is that of the release against the pin: ahead or diverged, it holds commits the pin lacks
case $status in
ahead | diverged)
	echo "mount-behind: origin/$trunk pins $mount at $version, and the newest release of $repo is $release; the propagate skill moves the mount" ;;
esac
exit 0

