#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a pull request reaches the maintainer's first review squashed, so it does
# not open with a fixup!, amend! or squash! commit on its head. This blocks (exit 2) a gh write that
# creates a pull request whose head, compared on GitHub with its base, carries one, unless the
# write runs under FIXUPS_OK=1, an assignment before it (marked, commands.sh), for a pull request that is not
# the first the maintainer reads; silent (exit 0) on everything else, and on a gh pr create that names no head,
# whose branch is the checkout's. Reads the command field of the raw hook input through commands.sh, as
# stacked-guard.sh does, the head and the base that the JSON of an --input gives among it.
#
# On failure: block

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*"gh api"*pulls*|*pulls*"gh api"*|*"gh pr "*|*"gh -"*) ;;
	*) exit 0 ;;
esac

marked FIXUPS_OK '^([^ ]*/)?gh (pr (create|new)|api repos/[^/ ]+/[^/ ]+/pulls)( |$)' "$input" && exit 0

cmds=$(gh_commands "$input" words)
creates=$(gh_writes "$cmds" 'pr (create|new)' '^repos/[^/]+/[^/]+/pulls$')
[ -n "$creates" ] || exit 0

while IFS= read -r create; do
	read -r base head <<< "$(gh_named "$create" "$(gh_trunk "$input" "$create")")"
	[ -n "$head" ] || continue
	repo=$(gh_repo "$create")
	subjects=$(GH_TOKEN=$(gh_token "$input") gh api "repos/${repo:-{owner\}/{repo\}}/compare/$base...${head#*:}" \
		--jq '.commits[].commit.message | split("\n")[0]' 2>/dev/null)
	folds=$(printf '%s\n' "$subjects" | grep -E '^(fixup|amend|squash)! ')
	[ -n "$folds" ] || continue
	{
		echo "fixup-guard: $head reaches the maintainer's first review squashed, and it carries:"
		printf '%s\n' "$folds" | sed 's/^/  /'
		echo "fold them first (git rebase -i --autosquash, then git push --force-with-lease), or prefix the write with FIXUPS_OK=1 for a pull request that is not the first he reads"
	} >&2
	exit 2
done <<< "$creates"

exit 0

