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
# the latter unless each push runs under the PUSH_OK=1 marker, an assignment before it (marked,
# commands.sh), set once git status was read and the push is meant. It also blocks a
# --force-with-lease=<ref>:<hash> whose full hash does not name a commit the push's tree holds: git
# sends it, and the remote refuses it as stale info, "failed to push some refs", with no word of the
# lease. And it blocks a push that writes the trunk, master
# or main, which only the merge of a pull request does, with no marker that lets it through: a refspec whose
# destination, as git push maps it, is the trunk, a pattern, or ':', which pushes every branch the remote
# shares, --all, --mirror or --branches, and a push naming no refspec or HEAD where the branch of its tree
# is the trunk. A push naming no refspec, or a source with no destination, is read where its tree's
# configuration maps it: the push refspecs and the mirror flag of any remote, push.default=matching, and
# under push.default=upstream the branch's upstream. Configuration the command hands git, a -c or
# --config-env of push, remote, remotes or branch given to a push, or of alias or include or a GIT_CONFIG
# variable given to any git, which an alias makes a push, is refused, and so is an alias that runs push,
# whose words the guard does not read. The tree is read where the command names it with a cd, pushd, -C,
# --git-dir or GIT_DIR, its path literal or a variable an earlier command of the same shell surely
# gives a literal value and no other word names; one named by another variable is read as the
# directory the command runs from, or not at all (luainkernel/harness#150).
# Silent (exit 0) on everything else.
# Reads the command field of the raw hook input, which embeds it verbatim; the description
# beside it is not a command.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# a cheap bail on the command's words; the command itself decides below
case "$(command_words "$input")" in
	*git*) ;;
	*) exit 0 ;;
esac

# the destination the push of <words> from <tree> writes on the trunk, printed, if any
trunk_write() {
	local word name opts branch default
	local -a refspecs dsts=()
	push_read "$2"
	opts=" ${PUSH_OPTS[*]} "
	for word in --all --mirror --branches; do
		[[ $opts == *" $word "* ]] && { echo "$word"; return; }
	done
	branch=$(git -C "$1" symbolic-ref -q --short HEAD 2> /dev/null)
	default=$(git -C "$1" config push.default 2> /dev/null)
	refspecs=("${PUSH_ARGS[@]:1}")
	# with no refspec git pushes as a remote's mirror flag or push.default says: builtin/push.c's do_push
	# and setup_default_push_refspecs
	if [ ${#refspecs[@]} -eq 0 ] && [[ $opts != *" --tags "* ]]; then
		git -C "$1" config --type=bool --get-regexp '^remote\..*\.mirror$' 2> /dev/null | grep -q ' true$' &&
			{ echo 'remote.<name>.mirror'; return; }
		[ "$default" = matching ] && { echo push.default=matching; return; }
		# the branch, an empty word on a detached HEAD, which still pushes a remote's push refspecs, read
		# below for it
		refspecs=("$branch")
	fi
	# a source with no destination, HEAD aside, goes where any remote's push refspecs map it, or with
	# push.default=upstream its branch's upstream: refspec_append_mapped
	for word in "${refspecs[@]}"; do
		word=${word#+} name=${word#refs/}
		[[ $word == *:* || $word == HEAD || $word == @ ]] && continue
		mapfile -t -O ${#refspecs[@]} refspecs < <({
			git -C "$1" config --get-regexp '^remote\..*\.push$' | cut -d ' ' -f 2-
			[[ $default =~ ^(upstream|tracking)$ ]] && git -C "$1" config --get-all "branch.${name#heads/}.merge"
		} 2> /dev/null)
	done
	for word in "${refspecs[@]}"; do
		word=${word#+}
		[ "$word" = : ] && { echo :; return; }
		dsts+=("${word##*:}")
	done
	for word in "${dsts[@]}"; do
		[[ $word = HEAD || $word = @ ]] && word=$branch
		name=${word#refs/}
		case ${name#heads/} in
			*'*'*|master|main) echo "$word"; return ;;
		esac
	done
	return 1
}

cmds=$(words "$input")
git=$GIT_COMMAND
cwd=$(printf '%s' "$input" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)

# configuration the command hands git, which the guard reads in the tree alone: what maps a push, given to a
# push, and an alias, an include or a GIT_CONFIG variable, given to any git, which an alias makes a push
if printf '%s\n' "$cmds" | grep -Eo "$git push( |\$)" | grep -Eiq " (-c|--config-env)[ =](push|remotes?|branch)\." ||
	printf '%s\n' "$cmds" | grep -Eo "$git( |\$)" | grep -Eiq " (-c|--config-env)[ =](alias|include(if)?)\." ||
	{ printf '%s\n' "$cmds" | grep -Eq "$git( |\$)" && assignments "$input" | grep -Eq '(^| )GIT_CONFIG[A-Z_]*='; }; then
	echo "push-guard: the command hands git configuration that can map a push onto the trunk, or make one of an alias, which the guard reads in the tree alone; set it there, or run git without it." >&2
	exit 2
fi

# an alias that runs push hides the words of the push: refused, through the aliases it names, as the
# tree git runs it in defines them
while IFS=$'\t' read -r tree words; do
	verb=${words%% *} seen=" "
	while [[ $seen != *" $verb "* ]] && value=$(git -C "$tree" config "alias.$verb" 2> /dev/null); do
		if [[ $value =~ (^|[^[:alnum:]_.-])push([^[:alnum:]_.-]|$) ]]; then
			echo "push-guard: 'git ${words%% *}' runs a push through an alias, whose words the guard does not read; run git push itself." >&2
			exit 2
		fi
		seen+="$verb " verb=${value%% *}
	done
done < <(git_runs "$cmds" "$cwd" "" repo)

printf '%s\n' "$cmds" | grep -Eq "$git push( |\$)" || exit 0

if printf '%s\n' "$cmds" | grep -Eq "$git (rebase|merge|cherry-pick|am|revert|pull)( |\$)"; then
	echo "push-guard: the command runs a rebase, merge, cherry-pick, am, revert or pull and a push; one that stops on a conflict leaves HEAD on the base, and the push publishes that as the branch. Read git status, then push as a command of its own." >&2
	exit 2
fi

while IFS=$'\t' read -r tree words; do
	if dst=$(trunk_write "$tree" "$words"); then
		echo "push-guard: '$dst' writes the trunk, master or main, as the push's words or its tree's configuration map it, which the merge of a pull request does; push a branch to a destination it names and open one." >&2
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

marked PUSH_OK "$git push( |\$)" "$input" && exit 0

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

