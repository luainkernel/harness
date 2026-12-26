#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a push publishes the commit messages and the branch name along with the
# tree, and machine-leak.sh, which the commit gate runs over the files, reads neither. This blocks
# (exit 2) a git push whose commits past origin's trunk (project_trunk) carry in their messages, or whose refspec
# carries in its names, what machine-leak.sh reads as the machine or a private repository; silent
# (exit 0) on everything else. A leak takes no marker: what is pushed is read by everyone who
# clones. Reads the command field of the raw hook input through commands.sh, as push-guard.sh does.
# gh api makes a commit, and the objects of one, with no push, so no message and no content of them is read:
# this refuses, with no marker, a write of git/commits, git/blobs, git/trees, git/tags, contents, a PUT or
# a DELETE of which commits to a branch, and the commit of a code scanning autofix, and a write of merges
# that gives the commit a message, in commit_message, a query string or an --input it cannot read. The GraphQL
# mutations that commit, createCommitOnBranch among them, pr-body-guard.sh refuses.
# A script file the command runs that holds a write to GitHub, a push among them, which no guard
# would read there, is refused too (script_guard of commands.sh).

input=$(cat)

. "$(dirname "$0")/commands.sh"

script_guard "$input" leak-guard

# the endpoints whose write makes a commit, or an object a commit or a tag is made of
made='^repos/[^/]*/[^/]*/(git/(commits|blobs|trees|tags)|contents(/.*)?|code-scanning/alerts/[^/]*/autofix/commits)$'
# the endpoint that merges a branch into another, in a commit with the message commit_message gives
merged='^repos/[^/]*/[^/]*/merges$'
case "$(command_words "$input")" in
	*gh*)
		if [ -n "$(gh_writes "$(gh_commands "$input" words)" '' "$made")" ]; then
			echo "leak-guard: gh api would publish a commit, or an object of one, whose message and content no check reads: commit with git and push the branch, which is read as it is pushed." >&2
			exit 2
		fi
		while IFS= read -r write; do
			[ -n "$write" ] || continue
			read -r _ _ _ query _ <<< "$write"
			message=$(gh_values "$write" commit_message) && [ -z "$message" ] &&
				[[ $query != '?'* ]] && continue
			echo "leak-guard: gh api would publish a merge commit with a message no check reads, in a commit_message, a query string or an --input it cannot read: merge with no commit_message, or merge with git and push the branch." >&2
			exit 2
		done <<< "$(gh_writes "$(QUERIED=1 gh_commands "$input" words)" '' "$merged")" ;;
esac

case "$(command_words "$input")" in
	*push*) ;;
	*) exit 0 ;;
esac

cmds=$(words "$input")
printf '%s\n' "$cmds" | grep -Eq "$GIT_COMMAND push( |\$)" || exit 0

cwd=$(input_cwd "$input" "")
checks=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git_pushes "$cmds" "$cwd" > "$tmp/pushes"

scan=$tmp/scan
mkdir "$scan"
found=""
while IFS=$'\t' read -r tree words; do
	root=$(git -C "$tree" rev-parse --show-toplevel 2>/dev/null) || continue
	rm -f "$scan"/*
	# the refspec is the last word that is not an option; its source is what the push publishes
	spec=$(printf '%s\n' $words | grep -v '^-' | tail -n 1)
	src=${spec%%:*}
	src=${src#+}
	git -C "$root" rev-parse --verify --quiet "${src:-HEAD}^{commit}" > /dev/null || src=HEAD
	# a branch name joins its words with _, - and /, which the rules read as part of a word
	printf '%s\n' "$spec" | tr ':_/-' '\n' > "$scan/refspec"
	for commit in $(git -C "$root" rev-list "origin/$(project_trunk "$root")..${src:-HEAD}" 2>/dev/null); do
		git -C "$root" log -1 --format=%B "$commit" > "$scan/$commit"
	done
	found=$found$(cd "$root" && bash "$checks/machine-leak.sh" "$scan"/* 2>/dev/null |
		sed "s|^$scan/refspec|the refspec|; s|^$scan/\([0-9a-f]\{9\}\)[0-9a-f]*|commit \1|")
done < "$tmp/pushes"
[ -n "$found" ] || exit 0

{
	echo "leak-guard: the push publishes what belongs to the machine or a private repository:"
	printf '%s\n' "$found" | sed 's/^/  /'
	echo "reword the message (git rebase -i, reword) or rename the branch, then push"
} >&2
exit 2

