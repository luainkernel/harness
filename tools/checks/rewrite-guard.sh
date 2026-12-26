#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a force-push rewrites history, and every branch started
# from the one being rewritten keeps the commits it drops. They surface later as a
# duplicate of a commit that no longer exists, in a pull request nobody edited.
# AGENTS.md covers a branch checked out elsewhere and the body a rewrite invalidates;
# this covers the branches that keep what it drops, which `git push --force` cannot see, and the commits of
# another account, which a lease taken from the head that holds them lets go.
# Blocks (exit 2) a forced push, --force, --force-with-lease, -f or a refspec opening with +, that drops
# a commit of another account, or one another local branch holds and the trunk of origin does not, the trunk
# not read where the push writes it. Both read the head
# the push replaces, which a restack has already moved the local branch away from: the head the lease
# names for the refspec's destination, else the remote-tracking ref, else the local branch of that name,
# and under -f or +, which read no lease, the head git ls-remote reads at the URL the push writes, run with
# the configuration of the checkout alone. A head the lease or the remote names that is no commit of the
# checkout, and a remote that does not answer, are refused. A push that keeps that head, a fixup on it,
# drops nothing, and so does one whose lease expects no branch there. A commit the push drops is of
# another account where its author or its committer is not git config's user.name and user.email, but one
# the trunk of origin holds, one whose author, message and patch, white space and all, the pushed head
# holds again, as a rebase leaves it, and a merge whose tree git's own merge of its first two parents
# writes. A forced push that names no refspec is blocked: what it writes, the current branch under
# push.default, every branch under --all or every ref under --mirror, which force-updates them, git resolves
# and its words do not name, as a refspec of ':' or a pattern does, so is one that carries --tags, which
# adds every tag of the repository to the refspecs named, and so is one that carries an option it does
# not know, which may take the next word. Reads the push as git does, its options as commands.sh push_read
# takes them and its tree as push-guard.sh does, where the command names it with a cd, pushd, -C, --git-dir or
# GIT_DIR, its path literal or a variable the shell surely gives a literal value and no other word names; one
# named by another variable, or with a ~, is read as the directory the command runs from or not at all. Reads
# the command field of the raw hook input through commands.sh, so a command that only mentions a push passes. A
# push is forced too by the configuration of the remotes it writes, remote.<name>.mirror where it names no
# refspec and a remote.<name>.push opening with +, which also maps a refspec that names a source alone onto a
# destination, as push.default=upstream does onto its upstream: for such a push it reads the configuration of
# the remote it names, each of a group it names or every one where it names none, with the command's -c, and
# refuses a forced push of a source alone that a push refspec or push.default=upstream maps. It refuses too,
# forced or not, a push that names no refspec, or a source alone, under a variable or --config-env that moves
# the configuration git reads. A push with a word the shell may write over, which commands.sh marks, or one
# whose program the reader leaves unknown, is refused, forced or not, since the word may be the force or the
# branch, and no marker lifts it. REWRITE_OK=1, an assignment before each push (marked, commands.sh), runs it
# once what the refusal lists is checked.
# A URL whose user part alone reads a token file, https://x-access-token:$(cat <file>)@github.com/<repo>.git,
# is not refused as a word the shell may write over: its host and repository are read as written. Under -f
# or +, git ls-remote does not answer for it, nor for a remote with several push URLs, and the push is refused:
# name the head in a lease there. A command whose verb a variable names, git $V origin, reads as no push, since
# no word of it says one.
# gh api moves a branch with no push, so it is held to the same: a DELETE of git/refs/heads/<branch>, and a PATCH
# of it that sends a force other than false, by a field or the JSON of --input, are judged as the forced push of
# the sha it sends, of none on a delete, to <branch>, over the head GitHub answers, asked in the directory the
# call runs in with the token it names. A head GitHub does not answer, or one or a sha that is no commit of that
# checkout, an --input or a method that sends no sha, and a PATCH with a query string, which GitHub may read in
# place of a field, are refused. REWRITE_OK=1 before the call lifts it. A PATCH with no force is refused by GitHub
# where it is no fast-forward, so it drops nothing. push-guard.sh refuses such a write of master or main, and
# pr-body-guard.sh the GraphQL mutations that write a ref.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# each commit git log reads in the tree from the words "$@", a line each: its hash, a tab and its author,
# message and patch, the patch with no line number and no blob name, which a rebase moves
patches() {
	git -C "$tree" log --no-show-signature --no-color --no-renames --no-textconv --binary --format='%x01%H%n%an <%ae>%n%B' -p "$@" |
		awk '/^\001/ { if (id) print id "\t" text; id = substr($0, 2); text = ""; next }
			/^index [0-9a-f]+\.\./ { next }
			/^@@ / { $0 = "@@" }
			{ text = text "\002" $0 }
			END { if (id) print id "\t" text }'
}

# whether git's merge of the first two parents of the merge <commit>, redone in an index and a work tree of
# its own, writes the tree <commit> holds: no conflict it resolved and no change of its own
clean_merge() {
	local work status
	work=$(mktemp -d) || return
	# shellcheck disable=SC2046 # each merge base is a word
	GIT_INDEX_FILE=$work/index git -C "$tree" --work-tree="$work" read-tree "$1^1" &&
		GIT_INDEX_FILE=$work/index git -C "$tree" --work-tree="$work" merge-recursive \
			$(git -C "$tree" merge-base --all "$1^1" "$1^2") -- "$1^1" "$1^2" &&
		[ "$(GIT_INDEX_FILE=$work/index git -C "$tree" write-tree)" = "$(git -C "$tree" rev-parse "$1^{tree}")" ]
	status=$?
	rm -rf "$work"
	return $status
}

# the commits of another account that the head <old> holds and the pushed <src>, empty on a delete, drops
foreign() {
	local old=$1 src=$2 commit parents plain dropped
	while IFS=$'\t' read -r commit parents; do
		if [[ $parents != *' '* ]]; then
			plain+=" $commit"
		elif ! clean_merge "$commit" > /dev/null 2>&1; then
			dropped+=" $commit"
		fi
	done < <(git -C "$tree" log --no-show-signature --ignore-missing --format='%H%x09%P%x09%an <%ae>%x09%cn <%ce>' "$old" \
		--not ${src:+"$src"} "refs/remotes/origin/$(project_trunk "$tree")" -- |
		me="$(git -C "$tree" config user.name) <$(git -C "$tree" config user.email)>" \
		awk -F '\t' '$3 != ENVIRON["me"] || $4 != ENVIRON["me"] { print $1 "\t" $2 }')
	[ -z "$plain" ] || dropped+=" $(awk '{ text = substr($0, index($0, "\t")) }
		FILENAME == ARGV[1] { kept[text] = 1; next }
		!(text in kept) { print $1 }' <(patches ${src:+"$src"} --not "$old") <(patches --no-walk $plain))"
	[ -z "${dropped// /}" ] || git -C "$tree" log --no-show-signature --no-walk --format='  %h %an, committed by %cn: %s' $dropped
}

# exits 2, listing what is lost, where the <what>, a push or a call, that moves the branch <dst> of $tree from
# the head <old> to <src>, empty on a delete, drops a commit of another account or one another local branch holds
judge() {
	local old=$1 src=$2 dst=$3 what=$4 dropped holders trunk
	git -C "$tree" merge-base --is-ancestor "$old" "$src" 2> /dev/null && return
	dropped=$(foreign "$old" "$src")
	# a branch may start below <old>, so each commit dropped is asked for; a trunk ref the checkout lacks is
	# ignored; xargs splits a long range and runs nothing on an empty one, where for-each-ref lists every branch
	trunk=$(project_trunk "$tree")
	[ "$dst" != "$trunk" ] || trunk=
	holders=$(git -C "$tree" rev-list --ignore-missing "$old" --not ${src:+"$src"} ${trunk:+"refs/remotes/origin/$trunk"} -- |
		sed 's/^/--contains=/' |
		xargs -r git -C "$tree" for-each-ref --format='%(refname:short)' refs/heads | sort -u | grep -vxF "$dst")
	[ -n "$dropped$holders" ] || return 0
	{
		if [ -n "$dropped" ]; then
			echo "rewrite-guard: this $what drops commits of '$dst' that another account wrote or committed:"
			printf '%s\n' "$dropped"
			echo "rewrite-guard: keep them in the new head, or re-run with REWRITE_OK=1 as a prefix of the $what once their owner agreed."
		fi
		if [ -n "$holders" ]; then
			echo "rewrite-guard: these branches keep commits this $what drops from '$dst':"
			printf '  %s\n' $holders
			echo "rewrite-guard: rebase them onto what replaces those commits, or re-run with REWRITE_OK=1 as a prefix of the $what once that list is stale."
		fi
	} >&2
	exit 2
}

unmarked() {
	marked REWRITE_OK '' "$1" list
}

refuse_move() {
	echo "rewrite-guard: $1, so what the call drops is not read; re-run with REWRITE_OK=1 as a prefix of the call once it is checked." >&2
	exit 2
}

# judges each branch a gh api call deletes, or moves by force
judge_moves() {
	local write endpoint query branch forced shas sha old
	while IFS= read -r write; do
		[ -n "$write" ] || continue
		read -r _ _ endpoint query _ <<< "$write"
		branch=${endpoint#repos/*/*/git/refs/heads/}
		if [ -n "$(gh_writes "$write" '' . DELETE)" ]; then
			shas=
		elif [ -n "$(gh_writes "$write" '' . PATCH)" ]; then
			[[ $query != '?'* ]] || refuse_move "a move of '$branch' has a query string, which GitHub may read in place of a field"
			forced=$(gh_values "$write" force) && shas=$(gh_values "$write" sha) ||
				refuse_move "the --input of a move of '$branch' is no file of a JSON object the guard reads"
			[ -n "$(grep -vx false <<< "$forced")" ] || continue
			[ -n "$shas" ] || refuse_move "a forced move of '$branch' sends no sha the guard reads"
		else
			continue
		fi
		tree=$(gh_cwd "$input" "$write")
		old=$(cd "$tree" 2> /dev/null &&
			GH_TOKEN=$(gh_token "$input") timeout 20 gh api "${endpoint%/refs/heads/*}/ref/heads/$branch" --jq .object.sha 2> /dev/null) ||
			refuse_move "GitHub does not answer the head of '$branch', which the call replaces"
		git -C "$tree" cat-file -e "$old^{commit}" 2> /dev/null ||
			refuse_move "'$old', the head of '$branch' the call replaces, is no commit of this checkout: fetch it"
		while IFS= read -r sha; do
			[ -z "$shas" ] || { [[ $sha =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ ]] && git -C "$tree" cat-file -e "$sha^{commit}" 2> /dev/null; } ||
				refuse_move "'$sha', which the call moves '$branch' to, is no full hash of a commit of this checkout"
			judge "$old" "$sha" "$branch" call
		done <<< "$shas"
	done <<< "$(gh_writes "$(QUERIED=1 gh_commands "$input" unmarked)" '' '^repos/[^/]*/[^/]*/git/refs/heads/.')"
}

case "$(command_words "$input")" in
	*gh*) judge_moves ;;
esac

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

cwd=$(input_cwd "$input" "")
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
				[ -f "$file" ] && at="remote.${file##*/}.push " awk 'sub(/^Push:[[:space:]]*/, "") { print ENVIRON["at"] $0 }' < "$file"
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
	if [[ " ${PUSH_OPTS[*]} " == *' --tags '* ]]; then
		echo "rewrite-guard: a forced push with --tags writes every tag of the repository, which this guard does not read; push the tags as a command of their own without a force, or run this one prefixed with REWRITE_OK=1." >&2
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
		named= # set where <old> is the head the remote holds, which the checkout then has to hold
		for word in "${PUSH_OPTS[@]}"; do
			case "$word" in
				--force-with-lease="$dst":*|--force-with-lease=refs/heads/"$dst":*|--force-with-lease=heads/"$dst":*) old=${word#*:} named=1 ;;
			esac
		done
		if [[ " ${PUSH_OPTS[*]} " == *' --force '* || " ${PUSH_ARGS[*]} " == *" +$spec "* ]]; then
			# the URL the push writes, which pushurl and pushInsteadOf may part from the one ls-remote reads;
			# several of them are no URL, so ls-remote fails
			url=$(git -C "$tree" remote get-url --push --all --end-of-options "${refspecs[0]}" 2> /dev/null) || url=${refspecs[0]}
			old=$(GIT_TERMINAL_PROMPT=0 timeout 20 git -C "$tree" ls-remote --end-of-options "$url" "refs/heads/$dst" 2> /dev/null) || {
				echo "rewrite-guard: -f and + replace what '${refspecs[0]}' holds, which git ls-remote does not read here, so what the push drops is not read; name the head in a lease, with no -f and no +: git push --force-with-lease=$dst:<tip> <remote> <branch>" >&2
				exit 2
			}
			old=${old%%$'\t'*} named=1
		fi
		[ -n "$old" ] || continue
		if ! git -C "$tree" rev-parse --verify --quiet "$old^{commit}" > /dev/null; then
			if [ -n "$named" ]; then
				echo "rewrite-guard: '$old', the head of '$dst' this push replaces, is no commit of this checkout, so what it drops is not read; fetch it, or re-run with REWRITE_OK=1 as a prefix of the push once it is checked." >&2
				exit 2
			fi
			old=refs/heads/$dst
			git -C "$tree" rev-parse --verify --quiet "$old^{commit}" > /dev/null || continue
		fi
		judge "$old" "$src" "$dst" push
	done
done < <(git_words "$cmds" "$cwd" push repo config)
exit 0

