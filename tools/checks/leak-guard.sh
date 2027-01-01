#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a push publishes the commit messages and the branch name along with the
# tree, and machine-leak.sh, which the commit gate runs over the files, reads neither. This blocks
# (exit 2) a git push whose commits past origin's trunk (project_trunk) carry in their messages, or whose refspec
# carries in its names, what machine-leak.sh reads as the machine or a private repository; silent
# (exit 0) on everything else. A leak takes no marker: what is pushed is read by everyone who
# clones. Reads the command field of the raw hook input through commands.sh, as push-guard.sh does.
# A script file the command runs that holds a write to GitHub, a push among them, which no guard
# would read there, is refused too (script_guard of commands.sh).
# It blocks too a git command that writes into a repository's configuration a URL whose user part holds a
# credential: a password, a token by its shape (shapes.sh) or, over http, a value the shell fills. Any git
# command that names such a URL is one, but a push, a fetch, a pull or an ls-remote, which record none unless
# they set an upstream, as a push that names the repository alone does under push.autoSetupRemote, or, as a fetch
# or a pull, name a filter.

input=$(cat)

. "$(dirname "$0")/commands.sh"
. "$(dirname "$0")/shapes.sh"

script_guard "$input" leak-guard

case "$(command_words "$input")" in
	*://*@*)
		url=$'://([^/@ \t]*:([$`][^ \t]*|[^/@ \t]+)|'"$url_token"$')@|https?://[$`][^ \t]*@'
		transfer=$'\t(push|fetch|pull|ls-remote)[ \t]'
		records=$'\t(push ([^\t]* )?(-[[:alnum:]]*u[[:alnum:]]*|--set[^ \t]*)|(fetch|pull) ([^\t]* )?--(set|fil)[^ \t]*)[ \t]'
		# a push that names the repository alone, whose upstream push.autoSetupRemote has it set
		bare=$'\tpush( -[^ \t]*)* [^- \t][^ \t]*\t'
		found=$(git_words "$(words "$input")" "$(input_cwd "$input" "")" "" "" 1 | grep -E "$url")
		tree=$(grep -E "$bare" <<< "$found" | head -n 1 | cut -f 1)
		if [ -n "$found" ] && { grep -Evq "$transfer" <<< "$found" || grep -Eq "$records" <<< "$found" ||
			[[ -n $tree && $(git -C "$tree" config --type=bool push.autoSetupRemote) = true ]]; }; then
			{
				echo "leak-guard: git writes this URL into the repository's configuration, where its credential stays in clear. Name the URL without it, and hand git the token for each command that needs it, which stores nothing:"
				echo "  git -c credential.helper= -c 'credential.helper=!gh auth git-credential' <command> https://github.com/<owner>/<repo>"
				echo "A push or a fetch by the URL that carries the token records none, but with -u, --set-upstream or --filter, or as a push with no refspec under push.autoSetupRemote."
			} >&2
			exit 2
		fi ;;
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

