#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a push publishes whatever HEAD is when it runs. A rebase, a
# merge, a cherry-pick, an am, a revert or a pull that stops on a conflict leaves HEAD on
# the base with the branch's commits still to apply, and a push chained after it in the same
# command publishes that base as the branch. This blocks (exit 2) a git push in a command
# that also runs one of those, and a git push from a tree with one in progress, the
# session's cwd, any directory the command changes into or the one git -C gives the push,
# the latter unless the command carries the PUSH_OK=1 marker, set once git status was read
# and the push is meant. It also blocks a --force-with-lease=<ref>:<hash> whose full hash does not
# name a commit the push's tree holds: git sends it, and the remote refuses it as stale info,
# "failed to push some refs", with no word of the lease. And it blocks a push that writes the trunk, master
# or main, which only the merge of a pull request does, with no marker that lets it through: a refspec whose
# destination, as git push maps it, is the trunk, a pattern, or ':', which pushes every branch the remote
# shares, --all, --mirror or --branches, and a push naming no refspec or HEAD where the branch of its tree
# is the trunk. The tree is read where the command names it with a literal cd, pushd, -C, --git-dir or
# GIT_DIR; one named by a variable is read as the directory the command runs from, or not at all
# (luainkernel/harness#150), and a push mapped by remote.<name>.push or push.default=upstream is read
# as git's default.
# Silent (exit 0) on everything else.
# Reads the command field of the raw hook input, which embeds it verbatim; the description
# beside it is not a command.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# a cheap bail on the command's words; the command itself decides below
case "$(command_words "$input")" in
	*push*) ;;
	*) exit 0 ;;
esac

# the destination the push of <words> from <tree> writes on the trunk, printed, if any
trunk_write() {
	local word opt name skip=0 opts=1 args=0 tags=0
	local -a words dsts=()
	read -ra words <<< "$2"
	for word in "${words[@]}"; do
		if [ $skip -eq 1 ]; then
			skip=0
		elif [ $opts -eq 1 ] && [[ $word == -?* ]]; then
			case $word in
				--|--end-of-options) opts=0 ;;
				--tags) tags=1 ;;
				--*) for opt in --all:4 --mirror:3 --branches:3 --push-option:4 --receive-pack:6 --exec:3 \
						--repo:5 --recurse-submodules:6; do
					[[ ${#word} -ge ${opt#*:} && ${opt%:*} == "$word"* ]] || continue
					[[ $opt == --[amb]* ]] && { echo "$word"; return; }
					skip=1
				done ;;
				-*o) [[ $word =~ ^-[46dfnqukv]*o$ ]] && skip=1 ;;
			esac
		elif [ $((args++)) -gt 0 ]; then
			word=${word#+}
			[ "$word" = : ] && { echo :; return; }
			dsts+=("${word##*:}")
		fi
	done
	[ ${#dsts[@]} -gt 0 ] || [ $tags -eq 1 ] || dsts=(HEAD)
	for word in "${dsts[@]}"; do
		[[ $word = HEAD || $word = @ ]] && word=$(git -C "$1" symbolic-ref -q --short HEAD 2> /dev/null)
		name=${word#refs/}
		case ${name#heads/} in
			*'*'*|master|main) echo "$word"; return ;;
		esac
	done
	return 1
}

cmds=$(words "$input")
git=$GIT_COMMAND
printf '%s\n' "$cmds" | grep -Eq "$git push( |\$)" || exit 0

if printf '%s\n' "$cmds" | grep -Eq "$git (rebase|merge|cherry-pick|am|revert|pull)( |\$)"; then
	echo "push-guard: the command runs a rebase, merge, cherry-pick, am, revert or pull and a push; one that stops on a conflict leaves HEAD on the base, and the push publishes that as the branch. Read git status, then push as a command of its own." >&2
	exit 2
fi

cwd=$(printf '%s' "$input" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
while IFS=$'\t' read -r tree words; do
	if dst=$(trunk_write "$tree" "$words"); then
		echo "push-guard: '$dst' writes the trunk, master or main, which the merge of a pull request does; push a branch and open one." >&2
		exit 2
	fi
	git -C "$tree" rev-parse --git-dir > /dev/null 2>&1 || continue
	# shellcheck disable=SC2086 # the words of the push, as commands.sh split them
	for word in $words; do
		# a ref or an abbreviated hash git resolves before it sends, and refuses there when it cannot
		[[ $word =~ ^--force-with-lease=(refs/heads/)?([^:]*):([0-9a-f]{40})$ ]] || continue
		branch=${BASH_REMATCH[2]} sha=${BASH_REMATCH[3]}
		git -C "$tree" rev-parse --verify --quiet "$sha^{commit}" > /dev/null && continue
		echo "push-guard: the lease expects $sha, a commit $tree does not hold, and the remote refuses it as stale info; take the value from the checkout: --force-with-lease=$branch:\$(git rev-parse origin/$branch)" >&2
		exit 2
	done
done < <(git_runs "$cmds" "$cwd" push repo)

case "$(command_text "$input")" in
	*PUSH_OK=1*) exit 0 ;;
esac

# each directory resolved against the one the command is in when it gets there, and each push's own
trees=$(printf '%s\n' "$cmds" | awk -v dir="$cwd" "$FOLLOW_CD"'
	BEGIN {
		print dir
	}
	$1 ~ /^(cd|pushd)$/ && NF > 1 {
		print dir
	}'; git_runs "$cmds" "$cwd" push repo | cut -f 1)
while read -r tree; do
	[ -d "$tree" ] || continue
	gitdir=$(git -C "$tree" rev-parse --absolute-git-dir 2>/dev/null) || continue
	for state in rebase-merge:rebase rebase-apply:rebase MERGE_HEAD:merge CHERRY_PICK_HEAD:cherry-pick REVERT_HEAD:revert; do
		[ -e "$gitdir/${state%:*}" ] || continue
		echo "push-guard: $tree has a ${state#*:} in progress; finish or abort it, read git status, then push." >&2
		exit 2
	done
done <<< "$trees"
exit 0

