#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each file of a project that is a copy of one of the harness. It reads each file the index of the
# checkout <dir> adds or changes, and each one a line `<blob><TAB><path>` of
# its stdin gives, and names one whose content is that of a file the harness held under tools/, .agents/ or
# .claude/hooks/, or as its AGENTS.md or CONVENTIONS.md, at a commit of its history up to the mount's
# HEAD or its trunk, as `<path> = <the harness's path>`, and exits 1 when it names one: the harness
# reaches a project through its mount alone (AGENTS.md, "The harness in a project"). The mount it reads
# is the one the checkout <dir> holds, a worktree's own (project_harness), and where that holds no checkout
# of the harness it compares nothing, says so on stderr and passes. A licence text or
# an ignore list that a project shares with the harness is no copy of it, and a mount and a link are no
# file. The content decides, whatever path the copy sits at and whichever commit it was taken from, so a check of
# the project's own that shares a name with one of the harness's is no copy, and no marker lifts a finding: the
# project runs from the mount what it needs. A checkout of the harness's own repository names nothing.
# copy-guard.sh hands it what a commit takes past the index, and pre-commit runs it over the index, which the
# Checks run stages a pull request's diff into, so a copy a merge, a cherry-pick or a subtree brought is named
# there too.
#
# Usage: bash tools/checks/copies.sh <dir> < <blobs>

. "$(dirname "$(readlink -f "$0")")/project.sh"

harness=$(harness_root)
repo=$(project_repo "$harness" | tr '[:upper:]' '[:lower:]')
[ -n "$repo" ] && [ "$(project_repo "$1" | tr '[:upper:]' '[:lower:]')" = "$repo" ] && exit 0
harness=$(project_harness "$1")
if [ ! -e "$harness/.git" ]; then
	echo "copies: ${harness#"$(git -C "$1" rev-parse --show-toplevel)"/} holds no checkout of the harness, so nothing was compared" >&2
	exit 0
fi

# the blob of each file the harness held where a project runs or reads it as the harness, a space and
# its path, over the history of the mount's HEAD and of its trunk
held() {
	local trunk
	trunk=$(git -C "$harness" rev-parse -q --verify "refs/remotes/origin/$(project_trunk "$harness")")
	git -C "$harness" rev-list --objects HEAD ${trunk:+"$trunk"} 2> /dev/null |
		awk 'NF == 2 && $2 ~ /^(tools|\.agents|\.claude\/hooks)\/|^(AGENTS|CONVENTIONS)\.md$/'
}

copies=$({
	git -C "$1" -c core.quotePath=false diff --cached --no-renames --no-abbrev --raw --diff-filter=AMT 2> /dev/null |
		awk -F'\t' '{ split($1, f, " "); if (f[2] != "160000" && f[2] != "120000") print f[4] "\t" $2 }'
	cat
} | awk -F'\t' 'NR == FNR { split($0, blob, " "); path[blob[1]] = blob[2]; next }
	$1 in path && !seen[$2]++ { print $2 " = " path[$1] }' <(held) -)
[ -n "$copies" ] || exit 0
printf '%s\n' "$copies"
exit 1

