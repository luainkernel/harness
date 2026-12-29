#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a pull request reaches the maintainer's first review squashed, so it does
# not open with a fixup!, amend! or squash! commit on its head. This blocks (exit 2) a gh write that
# creates a pull request whose head, compared on GitHub with its base, carries one, unless the
# write runs under FIXUPS_OK=1, an assignment before it (marked, commands.sh), for a pull request that is not
# the first the maintainer reads; silent (exit 0) on everything else but the limit below, and on the folds of a
# gh pr create that names no head, whose branch is the checkout's. Reads the command field of the raw hook input
# through commands.sh, as stacked-guard.sh does, the head and the base that the JSON of an --input gives among it.
#
# It blocks one over the pr_limit key of the project's .agents/harness.conf too, which size.sh holds from the base
# the write names to its head, the checkout's HEAD where it names none, and one whose head or base the checkout
# cannot read. No marker lifts the limit, and a project that sets none is asked nothing of it. A write to a
# repository that is neither the checkout's nor of its forks (gh_ours) is held by the pr_limit key that repository
# declares (gh_declared): where it has one, the write is blocked until it runs from a checkout of it, where the
# lines can be read; where GitHub does not answer for it, the write passes, and the additionalContext this prints
# says that no limit was read.

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*"gh api"*pulls*|*pulls*"gh api"*|*"gh pr "*|*"gh -"*) ;;
	*) exit 0 ;;
esac

cmds=$(gh_commands "$input" words)
creates=$(gh_writes "$cmds" 'pr (create|new)' '^repos/[^/]+/[^/]+/pulls$')
[ -n "$creates" ] || exit 0

checks=$(cd "$(dirname "$0")" && pwd)
folded= unread=
# whether the pull request the write <post> opens from <head>, the checkout's HEAD where it is empty, onto <base>
# is within the pr_limit key of its project, as size.sh reads it; what is wrong goes to stderr
within() {
	local dir repo declared tip=HEAD change
	dir=$(gh_cwd "$input" "$1")
	repo=$(gh_target "$1" "$input")
	if ! gh_ours "$1" "$(project_repo "$dir")" "$input"; then
		declared=$(GH_TOKEN=$(gh_token "$input") gh_declared "$repo") ||
			{ unread="fixup-guard: GitHub does not answer the harness.conf of $repo, so no limit of lines was read for this pull request"; return 0; }
		[ -n "$(project_value pr_limit <<< "$declared")" ] || return 0
		echo "fixup-guard: $repo limits the lines of code a pull request adds, which this checkout, of another repository, cannot read: open it from a checkout of $repo" >&2
		return 1
	fi
	[ -n "$(project_conf pr_limit "$dir")" ] || return 0
	# the head as GitHub has it, an <owner>:<branch> of a fork among them, whose name a branch here may have too,
	# compared as the base, which the answer names whole where it lists 250 commits of the other side at most
	[ -z "$3" ] || tip=$(GH_TOKEN=$(gh_token "$input") gh api "repos/$repo/compare/$3...$2" \
		--jq .base_commit.sha 2> /dev/null)
	change=$(gh_change "$input" "$1" "$2" "$tip" "$dir") || {
		echo "fixup-guard: this checkout cannot read the change from $2 to ${3:-HEAD}, whose lines the pr_limit key holds: push the head, fetch both, and re-run" >&2
		return 1
	}
	(cd "$dir" && bash "$checks/size.sh" "${change%% *}" "$tip") >&2
}

marked FIXUPS_OK '^([^ ]*/)?gh (pr (create|new)|api repos/[^/ ]+/[^/ ]+/pulls)( |$)' "$input" && folded=1

while IFS= read -r create; do
	read -r base head <<< "$(gh_named "$create" "$(gh_trunk "$input" "$create")")"
	within "$create" "$base" "$head" || exit 2
	[ -n "$head" ] && [ -z "$folded" ] || continue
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

# what a hook that passes prints to stderr reaches no one: the session reads this beside the call's result
[ -z "$unread" ] ||
	jq -n --arg context "$unread" '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext: $context}}'
exit 0

