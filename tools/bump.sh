#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Moves the mount of the checkout it runs in, the harness's or, for a project behind a layer, the layer's, to the
# latest release of what is mounted there, as far as a commit on a new branch that the session pushes: it writes
# nothing to GitHub and no release, and it changes nothing in the checkout it runs in, where it works in a
# worktree of the branch bump_<mount>_<tag>, cut from the trunk GitHub names, removed as the run ends. The
# commit carries the mount at the release, a layer's harness with it, and what settings.sh, claude-md.sh and
# unlinked.sh --write write from it. A run over a project behind a layer says which release of the harness the
# layer's release holds.
# Nothing starts where the trunk pins the release or past it, or where an open pull request, a local branch or
# a branch on origin of that name is there already. It refuses a release whose commit lacks the agent-review
# status merge-guard.sh asks of a pin, which gh_reviewed of commands.sh reads for both, and a pin that the
# release does not hold.
# A move fails where a step does: a hook of .claude/settings.json, or a tool of its matcher, that the one written
# at the release lacks, whose script stands there or whose command is no script's, which the run names, since
# settings.sh drops with no word a hook no header and no .agents/hooks.json declares; a commit the project's
# hooks refuse; and the project's gate of a move, the command the movegate key of its .agents/harness.conf names, run at the root of
# the worktree over the commit (project.sh), where it names none the gate being the checks of the pull request.
# A failure keeps its log under bump/ of the repository's git directory, removes the worktree and its branch,
# so that a next run starts over, and prints the write of the project's issue of the move, or, where one of its
# title is open, of a comment on it, with the log. --keep leaves the worktree and the branch of a failure, for
# the session that makes the move by hand from the issue.
# The files the harness writes, the commit and the gate run without the token in their environment, since they run
# what the move fetched: a gate that reads GitHub does so with a login of its own.
# A run whose branch is ready names each workflow but checks.yml that ran on the last move of the mount on the
# trunk, on its pull request or on its push, and that did not change since: it does not ignore a move yet. It
# names none where that move changed a file the host reads, one that functional.sh names, and says so where
# GitHub does not answer.
# It reads GitHub with the token alone, over HTTPS where a remote is spelled for SSH, so a host with no SSH key
# runs it too.
# Prints each write as a command of its own for the session to run: the push of the branch, or the issue.
# Exits 0 where the branch is ready or nothing had to start, 1 on a refusal or a failed step.
#
# Usage: bash <mount>/tools/bump.sh [--keep] <file that holds the token>

die() { echo "bump: $*" >&2; exit 1; }

keep=
[ "${1:-}" = --keep ] && { keep=1; shift; }
[ $# -eq 1 ] || die "usage: $0 [--keep] <file that holds the token>"
GH_TOKEN=$(cat "$1") || die "cannot read the token file $1"
export GH_TOKEN

dir=$(dirname "$(readlink -f "$0")")
. "$dir/checks/project.sh"

top=$(git rev-parse --show-toplevel) || die "run it in a checkout of the project"
harness=$(project_mounted "$top")
[ -n "$harness" ] || die "$top mounts no harness"
mount=$harness
super=$(git -C "$top/$harness" rev-parse --show-superproject-working-tree)
[ "$super" -ef "$top" ] || mount=${super#"$top"/}

# runs <command>, whose git reads GitHub with the token, the submodules' among them
github() {
	GIT_TERMINAL_PROMPT=0 GIT_CONFIG_COUNT=4 \
		GIT_CONFIG_KEY_0=url.https://github.com/.insteadOf GIT_CONFIG_VALUE_0=git@github.com: \
		GIT_CONFIG_KEY_1=url.https://github.com/.insteadOf GIT_CONFIG_VALUE_1=ssh://git@github.com/ \
		GIT_CONFIG_KEY_2=credential.https://github.com.helper GIT_CONFIG_VALUE_2= \
		GIT_CONFIG_KEY_3=credential.https://github.com.helper GIT_CONFIG_VALUE_3='!gh auth git-credential' "$@"
}

repo=$(project_repo "$top")
upstream=$(project_repo "$top/$mount")
trunk=$(gh api "repos/$repo" --jq .default_branch) || die "GitHub did not answer for $repo"
tag=$(gh api "repos/$upstream/releases/latest" --jq .tag_name) || die "$upstream has no release to move to"
commit=$(gh api "repos/$upstream/commits/$tag" --jq .sha) || die "GitHub did not answer for $tag of $upstream"
github git -C "$top" fetch -q origin "+refs/heads/$trunk:refs/remotes/origin/$trunk" || die "cannot fetch $trunk"
pin=$(git -C "$top" ls-tree "origin/$trunk" "$mount" | awk '$2 == "commit" { print $3 }')
[ -n "$pin" ] || die "origin/$trunk mounts nothing at $mount"
how=$(gh api "repos/$upstream/compare/$pin...$commit" --jq .status) || die "GitHub did not compare $pin with $tag"
case $how in
ahead) ;;
identical|behind) echo "bump: origin/$trunk pins $mount at $tag or past it, so nothing moves"; exit 0 ;;
*) die "$tag of $upstream does not hold ${pin:0:9}, which origin/$trunk pins at $mount" ;;
esac
# in a subshell: commands.sh, which holds the reading merge-guard.sh does, sets awk and a trap for a guard
( . "$dir/checks/commands.sh"; gh_reviewed "$upstream" "$commit" )
case $? in
0) ;;
1) die "${commit:0:9}, which $tag of $upstream names, carries no agent-review status" ;;
*) die "GitHub did not answer for the statuses of ${commit:0:9}" ;;
esac

branch=bump_${mount##*/}_$tag
url=$(gh api "repos/$repo/pulls?head=${repo%/*}:$branch&state=open" --jq '.[0].html_url // empty') ||
	die "GitHub did not answer for the pull requests of $branch"
[ -z "$url" ] || { echo "bump: $url is open from $branch, so nothing starts"; exit 0; }
found=$(git -C "$top" for-each-ref \
	--format='%(refname:short)%(if)%(worktreepath)%(then) in %(worktreepath)%(end)' "refs/heads/$branch")
[ -z "$found" ] || { echo "bump: the branch $found is here already, so nothing starts"; exit 0; }
github git -C "$top" ls-remote --exit-code --heads origin "$branch" > /dev/null
case $? in
0) echo "bump: the branch $branch is on origin already, so nothing starts"; exit 0 ;;
2) ;;
*) die "cannot read the branches of origin" ;;
esac

logs=$(git -C "$top" rev-parse --path-format=absolute --git-common-dir)/bump
mkdir -p "$logs" || die "cannot make $logs"
log=$logs/$branch.log

# the worktree that holds the branch, nothing where none does
tree_of() { git -C "$top" for-each-ref --format='%(worktreepath)' "refs/heads/$branch"; }

remove_tree() {
	local path
	path=$(tree_of)
	[ -z "$path" ] || (cd "$top" && bash "$dir/worktree.sh" rm "$path" --force)
}

# a line for each tool of a matcher, so that a tool added to one by hand is a hook of its own
hooks() {
	jq -c '.hooks // {} | to_entries[] | .key as $event | .value[] |
		(.matcher // "" | split("|") | if . == [] then [""] else . end)[] as $tool |
		.hooks[] | [$event, $tool, .command // tojson]' | LC_ALL=C sort -u
}

# fails at a hook of <before> that the tree's settings lack, naming it, one of a script the release removed aside
dropped() {
	local hook command script lost=0
	while IFS= read -r hook; do
		command=$(jq -r '.[2]' <<< "$hook")
		script=$(sed -E "s/[\"']//g; s#\\\$\\{?CLAUDE_PROJECT_DIR\\}?/##g" <<< "$command" |
			grep -oE '[^[:space:];&|()=]+\.(sh|js|py)\b' | head -n 1)
		# a path the shell writes, or outside the tree, says nothing of what the release removed
		[[ -n $script && $script != /* && $script != *[\$~]* && ! -e $script ]] && continue
		echo "bump: the hook of $(jq -r '.[0] + (.[1] | if . == "" then . else " on " + . end)' <<< "$hook")" \
			"that the settings at $tag drop: $command"
		lost=1
	done < <(LC_ALL=C comm -23 <(hooks <<< "$1") <(hooks < .claude/settings.json))
	return $lost
}

step() { echo "bump: step $*"; }

# a line for each workflow but checks.yml that ran on the last move of the mount on the trunk, the head of its pull
# request or its push, where functional.sh names no file of that move and the workflow is the same since; fails where
# GitHub does not answer
idle_runs() {
	local last head sha run runs= path event
	last=$(git -C "$top" log -1 --format=%H "origin/$trunk" -- "$mount")
	# the functional.sh of the harness the project mounts, not the one beside this script: it never names the mount it
	# is run from, so a move that changed nothing else the host reads names no file
	(cd "$top" && bash "$harness/tools/checks/functional.sh" "$last^" "$last") > /dev/null 2>&1 || return 0
	head=$(gh api "repos/$repo/commits/$last/pulls" --jq '.[0].head.sha // empty') || return 1
	for sha in $head $last; do
		run=$(gh api "repos/$repo/actions/runs?head_sha=$sha&per_page=100" --jq '.workflow_runs[] |
			select((.event == "pull_request" or .event == "push") and .path != ".github/workflows/checks.yml") |
			"\(.path) \(.event)"') || return 1
		runs+=$run$'\n'
	done
	while read -r path event; do
		# one changed since that move may ignore the next
		[ -n "$path" ] && git -C "$top" diff --quiet "$last" "origin/$trunk" -- "$path" || continue
		echo "bump: the last move of $mount, ${last:0:9}, which changed nothing the host reads, ran $path on $event"
	done < <(sort -u <<< "$runs")
}

move() {
	local tree before gate
	step "the worktree"
	tree=$(cd "$top" && github bash "$dir/worktree.sh" add "$branch" "origin/$trunk" "$branch")
	cd "$tree"
	before=$(cat .claude/settings.json 2> /dev/null || :)

	step "the mount"
	github git -C "$mount" fetch -q --tags origin
	git -C "$mount" checkout -q "$commit"
	github git -C "$mount" -c protocol.file.allow=always submodule update -q --init --recursive
	git add -- "$mount"
	harness=$(project_mounted "$tree" || :)
	[ -n "$harness" ]
	if [ "$harness" != "$mount" ]; then
		github git -C "$harness" fetch -q --tags origin
		echo "bump: $upstream's release $tag holds $(project_repo "$harness") at" \
			"$(git -C "$harness" describe --tags --exact-match 2> /dev/null || git -C "$harness" rev-parse --short HEAD)"
	fi

	# nothing past here reads GitHub, and the release's scripts, the commit hooks and the gate run code the move
	# fetched; the failure's write, past this subshell, still has the token
	unset GH_TOKEN
	step "the files the harness writes"
	bash "$harness/tools/settings.sh"
	# a tree with no CLAUDE.md, as a layer, has none written
	[ ! -f CLAUDE.md ] || bash "$harness/tools/claude-md.sh"
	bash "$harness/tools/checks/unlinked.sh" --write

	step "the hooks"
	dropped "$before"

	step "the commit"
	git add -- .claude
	[ ! -f CLAUDE.md ] || git add -- CLAUDE.md
	git commit -q -m "${mount##*/}: the mount pins the release $tag"

	gate=$(project_conf movegate "$tree")
	step "the gate${gate:+, $gate}"
	if [ -n "$gate" ]; then
		bash -c "$gate"
		echo "bump: the gate of a move passed: $gate"
	else
		echo "bump: the project names no gate of a move, so it is the checks of the pull request"
	fi
}

( set -e; move ) > "$log" 2>&1
status=$?

if [ $status -eq 0 ]; then
	remove_tree
	grep '^bump: ' "$log" | grep -v '^bump: step '
	idle_runs || echo "bump: GitHub did not answer for the workflow runs of the last move of $mount"
	echo "bump: $repo moves $mount from ${pin:0:9} to $tag on $branch; push it, as a command of its own:"
	echo "git -C $top push origin $branch"
	exit 0
fi

cat "$log"
path=$(tree_of)
failed=$(sed -n 's/^bump: step //p' "$log" | tail -n 1)
title="bump: $mount to $tag fails"
number=$(gh api "repos/$repo/issues?state=open&per_page=100" --paginate \
	--jq ".[] | select(.pull_request == null and .title == \"$title\") | .number" | head -n 1)
kind=issue
[ -z "$number" ] || kind=comment
body=$logs/$branch.md
{
	printf '> [!NOTE]\n> This %s was written by an LLM, not a human.\n\n' "$kind"
	echo "The move of the mount at \`$mount\` to the release $tag failed at $failed."
	echo
	# indented, which no line of the log can close; no path of the machine nor credential of a URL reaches it
	tail -n 200 "$log" | sed -e "s#${path:-<worktree>}#<worktree>#g" -e "s#$top#<checkout>#g" -e "s#$HOME#~#g" \
		-e 's#//[^/@[:space:]]*@#//#g' -e 's/^/    /'
} > "$body"

if [ -z "$keep" ]; then
	remove_tree
	git -C "$top" branch -qD "$branch" 2> /dev/null
else
	echo "bump: the worktree of $branch is kept at $path; remove it and the branch to run the move again"
fi
echo "bump: the move of $mount to $tag failed at $failed; its log is $log"
echo "bump: put it on the project, as a command of its own:"
if [ -z "$number" ]; then
	echo "LAYER_OK=1 gh api repos/$repo/issues -f title='$title' -f 'labels[]=severity: medium' -F body=@$body"
else
	echo "gh api repos/$repo/issues/$number/comments -F body=@$body"
fi
exit 1

