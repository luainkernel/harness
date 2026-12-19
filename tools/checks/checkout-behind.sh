#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# SessionStart hook: the checkout a session starts in is where that session and every agent it
# launches read AGENTS.md, the skills and the guards, so one left behind its trunk works to rules
# the trunk has changed. Takes the checkout, default the current directory, and prints one line when
# its HEAD is behind origin's trunk (project_trunk): how far, and the fast-forward that brings it
# level, which is run only on a checkout with no commit of its own and nothing tracked changed. A
# fast-forward moves the commit the harness's mount points at and not the files under it, so it prints
# one line too when the mount holds another commit than HEAD points at, and the update that checks it
# out, and one where a layer the project mounts the harness through holds the harness at another commit
# than the layer points at. Silent otherwise. It fetches nothing: the remote-tracking ref is shared by
# every worktree, and any session's fetch moves it.
#
# With --level, which a caller that lands a change opts into, the script runs what it prints: a
# checkout on its trunk branch with no commit of its own and nothing tracked changed is fast-forwarded
# to origin's trunk, and then the mount, and the harness in the layer, are checked out at the commit
# HEAD points at, which the update of a mount fetches where the mount lacks it. A mount that holds
# work of its own, a commit that neither the commit HEAD points at nor a remote-tracking branch of
# its own holds, or a tracked file changed, stays where it is, and its line says what holds it.
#
# Usage: bash tools/checks/checkout-behind.sh [--level] [<checkout>]

. "$(dirname "$(readlink -f "$0")")/project.sh"

asked=
[ "${1:-}" = --level ] && { asked=1; shift; }
top=$(git -C "${1:-.}" rev-parse --show-toplevel 2>/dev/null) || exit 0
trunk=$(project_trunk "$top")
upstream=refs/remotes/origin/$trunk
mount=$(project_mount)
update=${mount:+ && git -C $top submodule update --init --recursive $mount}
leveling=

count() {
	[ "$1" -eq 1 ] && echo "1 $2" || echo "$1 $3"
}

# what the checkout <dir> holds of its own, <own> commits and the tracked files git status names under
# the arguments after them, which keep a fast-forward or an update from it; nothing where it holds neither
holds() {
	local changed held=""
	# a status that refreshes the index takes the lock another session's git in this checkout needs
	changed=$(GIT_OPTIONAL_LOCKS=0 git -C "$1" status --porcelain --untracked-files=no "${@:3}" | wc -l)
	[ "$2" -gt 0 ] && held="$(count "$2" commit commits) of its own"
	[ "$changed" -gt 0 ] && held="${held:+$held and }$(count "$changed" "tracked file" "tracked files") changed"
	printf '%s' "$held"
}

# a line when the checkout <super> holds its mount <path> at another commit than its HEAD points at, which
# --level checks out first, unless the mount holds work of its own
stale() {
	local pinned checked short own known="" held="" out
	pinned=$(git -C "$1" rev-parse -q --verify "HEAD:$2" 2>/dev/null)
	checked=
	[ -e "$1/$2/.git" ] && checked=$(git -C "$1/$2" rev-parse -q --verify HEAD 2>/dev/null)
	short=${checked:0:9}
	if [ -z "$pinned" ] || [ "$pinned" = "$checked" ]; then
		return
	fi
	if [ -n "$leveling" ]; then
		if [ -n "$checked" ]; then
			git -C "$1/$2" cat-file -e "$pinned^{commit}" 2>/dev/null && known=$pinned
			# shellcheck disable=SC2086 # nothing, or the commit the mount does not hold yet
			own=$(git -C "$1/$2" rev-list --count HEAD --not --remotes $known)
			held=$(holds "$1/$2" "$own" --ignore-submodules=all)
		fi
		if [ -z "$held" ]; then
			out=$(git -C "$1" submodule update --init -- "$2" 2>&1) &&
				{ echo "checkout-behind: $1/$2 was at ${short:-no checkout}; checked out ${pinned:0:9}, the commit HEAD points the mount at"; return; }
			echo "checkout-behind: $1/$2 holds ${short:-no checkout}, and HEAD points the mount at ${pinned:0:9}; the update failed: $(printf '%s' "$out" | head -n 1)"
			return
		fi
		echo "checkout-behind: $1/$2 holds $short and has $held, and HEAD points the mount at ${pinned:0:9}; left in place, git -C $top submodule update --init --recursive $mount checks it out once it has neither"
		return
	fi
	echo "checkout-behind: $1/$2 holds ${short:-no checkout}, and HEAD points the mount at ${pinned:0:9}; git -C $top submodule update --init --recursive $mount checks it out"
}

# what the checkout holds of its own past origin's trunk, outside its mount
own_work() {
	holds "$top" "$(git -C "$top" rev-list --count "$upstream..HEAD")" -- . ${mount:+":!$mount"}
}

have=
git -C "$top" rev-parse -q --verify "$upstream^{commit}" >/dev/null && have=1

if [ -n "$asked" ] && [ -n "$have" ] && [ "$(git -C "$top" symbolic-ref -q HEAD)" = "refs/heads/$trunk" ] &&
	[ -z "$(own_work)" ]; then
	leveling=1
	behind=$(git -C "$top" rev-list --count "HEAD..$upstream")
	if [ "$behind" -gt 0 ]; then
		if out=$(git -C "$top" merge -q --ff-only "$upstream" 2>&1); then
			echo "checkout-behind: $top was $(count "$behind" commit commits) behind origin/$trunk; fast-forwarded to it: reread what this session read from it before this line"
		else
			echo "checkout-behind: git -C $top merge --ff-only origin/$trunk failed: $(printf '%s' "$out" | head -n 1)"
		fi
	fi
fi

if [ -n "$mount" ]; then
	stale "$top" "$mount"
	harness=$(harness_root)
	layered=${harness#"$(project_root)/$mount"/}
	[ "$layered" = "$harness" ] || stale "$top/$mount" "$layered"
fi

[ -n "$have" ] || exit 0

behind=$(git -C "$top" rev-list --count "HEAD..$upstream" 2>/dev/null)
[ "${behind:-0}" -gt 0 ] || exit 0

held=$(own_work)

level="git -C $top merge --ff-only origin/$trunk$update"
if [ -z "$held" ]; then
	echo "checkout-behind: $top is $(count "$behind" commit commits) behind origin/$trunk; $level brings it level"
else
	echo "checkout-behind: $top is $(count "$behind" commit commits) behind origin/$trunk and has $held; $level brings it level once it has neither"
fi

