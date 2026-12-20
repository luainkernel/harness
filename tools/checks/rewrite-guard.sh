#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a force-push rewrites history, and every branch started
# from the one being rewritten keeps the commits it drops. They surface later as a
# duplicate of a commit that no longer exists, in a pull request nobody edited.
# AGENTS.md covers a branch checked out elsewhere and the body a rewrite invalidates;
# this covers the branches based on it, which is what `git push --force` cannot see.
# Blocks (exit 2) a forced push, --force, --force-with-lease, -f or a refspec opening with +, of a
# branch other branches descend from. What they descend from is the head the push replaces, which a
# restack has already moved the local branch away from: the head the lease names for the refspec's
# destination, else the remote-tracking ref, else the local branch of that name. A push that keeps that
# head, a fixup on it, drops nothing, and so does one whose lease expects no branch there. A forced push
# that names no refspec is blocked: what it writes, the current branch under push.default, every branch
# under --all or every ref under --mirror, which force-updates them, git resolves and its words do not
# name, as a refspec of ':' or a pattern does, and so is one that carries an option it does not know,
# which may take the next word. Reads the push as git does, its options as commands.sh push_read
# takes them and its tree as push-guard.sh does, where the command names it with a literal cd, pushd, -C,
# --git-dir or GIT_DIR; a tree a variable or ~ names, or a cd under && or || that may not run, is read as
# the directory the command runs from or not at all (luainkernel/harness#150). Reads the command field of
# the raw hook input through commands.sh, so a command that only mentions a push passes. A push is forced
# too by the configuration of the remotes it writes, remote.<name>.mirror where it names no refspec and a
# remote.<name>.push opening with +, which also maps a refspec that names a source alone onto a destination,
# as push.default=upstream does onto its upstream: for such a push it reads the configuration of the remote
# it names, each of a group it names or every one where it names none, with the command's -c, and refuses a
# forced push of a source alone that a push refspec or push.default=upstream maps, and one under a variable
# or --config-env that moves the configuration git reads
# (luainkernel/harness#192). A push with a word the shell may write over, which commands.sh marks, or one
# whose program the reader leaves unknown, is refused, forced or not, since the word may be the force or the
# branch, and no marker lifts it (luainkernel/harness#145). REWRITE_OK=1, an assignment before each push (marked, commands.sh), runs it
# once the list below is known to be stale.

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*push*) ;;
	*) exit 0 ;;
esac

cmds=$(words "$input")
if unread=$(unread_push "$input"); then
	echo "rewrite-guard: '$unread' is a push with a word the shell may write over, which this guard reads as written, so it cannot tell the force, the remote or the branch it becomes; spell the words out." >&2
	exit 2
fi
printf '%s\n' "$cmds" | grep -Eq "$GIT_COMMAND push( |\$)" || exit 0
marked REWRITE_OK "$GIT_COMMAND push( |\$)" "$input" && exit 0

cwd=$(printf '%s' "$input" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
moved=$({ printf '%s\n' "$cmds"; assignments "$input"; } |
	grep -oE '(^| )(GIT_CONFIG[A-Z0-9_]*|HOME|XDG_CONFIG_HOME|GIT_COMMON_DIR)=|(^| )--config-env' | head -1 | tr -d ' =')
while IFS= read -r run; do
	tree=${run%%$'\t'*} run=${run#*$'\t'}
	words=${run%$'\t'*} config=${run##*$'\t'}
	words=${words//$'\037'/ }
	git -C "$tree" rev-parse --git-dir > /dev/null 2>&1 || continue
	push_read "$words"
	forced=0
	refspecs=()
	for word in "${PUSH_OPTS[@]}"; do
		case "$word" in
			--force|--force-with-lease|--force-with-lease=*|--force-if-includes|--mirror) forced=1 ;;
		esac
	done
	plain=
	for word in "${PUSH_ARGS[@]}"; do
		[[ $word == +* ]] && forced=1
		# a source alone that names a branch, which git maps through the configuration: HEAD names none, and
		# set_refspecs matches a forced one with its +, which names none either
		[ ${#refspecs[@]} -eq 0 ] || [[ $word == *:* || $word == +* || $word == HEAD || $word == @ ]] || plain+=" $word"
		refspecs+=("${word#+}")
	done
	mapped=
	# git reads the remotes' configuration for a push that names no refspec, or a source alone
	if [ ${#refspecs[@]} -lt 2 ] || [ -n "$plain" ]; then
		if [ -n "$moved" ]; then
			echo "rewrite-guard: a push that names no refspec, or a source alone, under $moved, which moves the configuration git reads for it, is not read; name each refspec as <source>:<branch>, or run the push as a command of its own with REWRITE_OK=1." >&2
			exit 2
		fi
		read -ra pairs <<< "$config"
		cfg=()
		for pair in "${pairs[@]}"; do
			cfg+=(-c "${pair//$'\037'/ }")
		done
		remotes=('*')
		[ ${#refspecs[@]} -eq 0 ] ||
			read -ra remotes <<< "$(git -C "$tree" "${cfg[@]}" config --get-all "remotes.${refspecs[0]}" 2> /dev/null | tr '\n' ' ') ${refspecs[0]}"
		# the last value of a remote's mirror flag, as git takes it
		declare -A mirrors=()
		while read -r key value; do
			name=${key#remote.} name=${name%.*}
			for remote in "${remotes[@]}"; do
				# shellcheck disable=SC2053 # a remote's name, or * for any
				[[ $name == $remote ]] || continue
				case $key in
					*.mirror) mirrors[$name]=$value ;;
					*) mapped+=" $value" ;;
				esac
			done
		done < <(git -C "$tree" "${cfg[@]}" config --type=bool --get-regexp '^remote\..*\.mirror$'
			git -C "$tree" "${cfg[@]}" config --get-regexp '^remote\..*\.push$'
			# a remote $GIT_DIR/remotes/<name> defines, which git still reads
			for file in "$(git -C "$tree" rev-parse --path-format=absolute --git-path remotes)"/*; do
				[ -f "$file" ] && sed -n "s/^Push:[[:space:]]*/remote.${file##*/}.push /p" "$file"
			done)
		# push.default=upstream maps a branch named alone onto the one its branch.<name>.merge names, read
		# where that is another branch
		if [[ $(git -C "$tree" "${cfg[@]}" config push.default 2> /dev/null) =~ ^(upstream|tracking)$ ]]; then
			for word in $plain; do
				word=${word#refs/} word=${word#heads/}
				mapped+=$(git -C "$tree" "${cfg[@]}" config --get-all "branch.$word.merge" 2> /dev/null |
					grep -Fvx -e "refs/heads/$word" -e "$word" | sed 's/^/ /')
			done
		fi
		[[ $mapped == *' +'* ]] && forced=1
		[ ${#refspecs[@]} -lt 2 ] && [[ " ${mirrors[*]} " == *' true '* ]] && forced=1
	fi
	[ $forced -eq 1 ] || continue
	if [ -n "$PUSH_UNKNOWN" ]; then
		echo "rewrite-guard: a forced push that carries $PUSH_UNKNOWN, an option this guard does not know and which may take the next word, is not read; drop it or run the push as a command of its own prefixed with REWRITE_OK=1." >&2
		exit 2
	fi
	# the first word that is not an option is the remote
	if [ ${#refspecs[@]} -lt 2 ]; then
		echo "rewrite-guard: a forced push that names no refspec writes refs git resolves, which this guard cannot read; name the branch: git push --force-with-lease=<branch>:<tip> <remote> <branch>" >&2
		exit 2
	fi
	for spec in "${refspecs[@]:1}"; do
		if [[ "$plain " == *" $spec "* ]] && [ -n "$mapped" ]; then
			echo "rewrite-guard: a forced push of '$spec', which remote.<name>.push or push.default=upstream maps onto a branch this guard does not read, is not read; name the branch: git push --force-with-lease=<branch>:<tip> <remote> $spec:<branch>" >&2
			exit 2
		fi
		src=${spec%%:*}
		dst=${spec#*:}
		dst=${dst#refs/heads/}
		if [ -z "$dst" ] || [[ $dst == *'*'* ]]; then
			echo "rewrite-guard: a forced push of '$spec', which names no one branch, writes refs this guard cannot read; name the branch: git push --force-with-lease=<branch>:<tip> <remote> <branch>" >&2
			exit 2
		fi
		[ "$dst" = HEAD ] && dst=$(git -C "$tree" symbolic-ref -q --short HEAD)
		old=refs/remotes/${refspecs[0]}/$dst
		for word in "${PUSH_OPTS[@]}"; do
			case "$word" in
				--force-with-lease="$dst":*|--force-with-lease=refs/heads/"$dst":*) old=${word#*:} ;;
			esac
		done
		[ -n "$old" ] || continue
		git -C "$tree" rev-parse --verify --quiet "$old^{commit}" > /dev/null || old=refs/heads/$dst
		git -C "$tree" rev-parse --verify --quiet "$old^{commit}" > /dev/null || continue
		git -C "$tree" merge-base --is-ancestor "$old" "$src" 2> /dev/null && continue
		based=$(git -C "$tree" for-each-ref --format='%(refname:short)' --contains "$old" refs/heads | grep -vx "$dst")
		[ -n "$based" ] || continue
		{
			echo "rewrite-guard: these branches are based on '$dst' and keep what this push drops:"
			printf '  %s\n' $based
			echo "rewrite-guard: rebase them onto the rewritten branch, or re-run with REWRITE_OK=1 as a prefix of the push once that list is stale."
		} >&2
		exit 2
	done
done < <(git_words "$cmds" "$cwd" push repo config)
exit 0

