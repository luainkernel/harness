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
# commands.sh), set once git status was read and the push is meant. It blocks a push that follows a
# commit in the command unless && joins every command between them, a pipe whose left side is no commit aside
# (joined, commands.sh), as a commit the pre-commit gate refuses leaves HEAD where it was and a push after it
# publishes the branch without it, with no marker that lets it through; an alias that runs commit is a commit.
# It also blocks a --force-with-lease=<ref>:<hash> whose full hash does not name a commit the push's tree
# holds: git sends it, and the remote refuses it as stale info, "failed to push some refs", with no word of the
# lease. A lease with no value, or one spelled as a ref or an abbreviated hash, git resolves before it sends,
# refusing it there when it cannot, so the guard leaves it to git; PUSH_OK=1 passes no lease the guard refuses.
# And it blocks a push that writes the trunk, master or main, which only the merge of a pull request does, with
# no marker that lets it through: a refspec whose destination, as git push maps it, is the trunk, a pattern,
# or ':', which pushes every branch the remote shares, --all, --mirror or --branches, and a push naming no
# refspec or HEAD where the branch of its tree is the trunk; a destination under refs/tags/, tag <name> among
# them, is no branch. A push naming no refspec, or a source with no destination, HEAD and @ aside, is read
# where its tree's configuration maps it: the push refspecs and the mirror flag of any remote,
# push.default=matching, and under push.default=upstream or tracking the branch's upstream. Configuration the
# command hands git, a -c or --config-env of push, remote, remotes or branch given to a push, or of alias or
# include or a GIT_CONFIG variable given to any git, which an alias makes a push, is refused, and so is an
# alias that runs push, whose words the guard does not read, the tree's or one the call writes with git config
# or a clone's -c; where the call makes an alias the guard does not read, by an include key, a renamed section,
# a key of another form or a value the shell writes, a word git has no command of is refused. The tree is read
# where the command names it with a cd or a pushd of the shell that runs the push, or an env -C, as commands.sh
# places it, -C, --git-dir or GIT_DIR, exported by its own word or by a later export, its path literal or a
# variable an earlier command of the same shell surely gives a literal value and no other word names; one named
# by another variable is read as the directory the command runs from, or not at all.
# The branch and the configuration are read as the hook finds them and as the git and gh commands that may run
# before the push may leave them, one written after it in a substitution, a loop or a function among them: a
# push of HEAD, @ or no refspec is refused where one of them may leave HEAD on the trunk or on a branch the
# guard cannot read, a tree the call itself makes included, and one of no refspec or a source alone where one
# changes a push, remote, branch or include key, adds a mirror remote or, under push.default=upstream or
# tracking, may set an upstream. A push that names its destination, <src>:<dst>, passes each of these. The
# guard does not tell one tree from another, and reads no && between a change of branch and a push: git -C
# <other> checkout master refuses a push of HEAD beside it, and a push of HEAD from a tree on the trunk is
# refused though the call leaves the trunk first. A push with a word the shell may write over, which
# commands.sh marks, or one whose program the reader leaves unknown, is refused, and no marker lifts it; a
# command whose words hold no git, "$t" push, reads as no push.
# gh api writes a ref with no git, so this blocks too, with no marker, a write of git/refs or of a branch's rename
# whose ref is master or main under refs/heads/, as a push of it is: the ref of the endpoint of a PATCH or a
# DELETE, the ref field of a POST, the branch and the new_name of a rename, each value of a field and of the JSON
# of --input. A write whose ref it does not read is refused: none sent, one gh or the shell fills, one with a %
# escape, one read from a file or stdin, an --input that holds no JSON object, and a query string, which GitHub
# may read in place of a field. A tag ref is no branch and passes. The merges, merge-guard.sh refuses; a commit,
# leak-guard.sh; a GraphQL mutation that writes a ref, pr-body-guard.sh; and a forced move, rewrite-guard.sh. The
# trunk is read by those two names, as a push's is, with no lookup of the default branch of a repository.
# Silent (exit 0) on everything else. Reads the command field of the raw hook input, which
# embeds it verbatim; the description beside it is not a command.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# whether the ref <ref> a gh api call writes is the trunk or one the guard does not read, which is no ref of
# three parts, or one with an empty part, a % escape or a word gh or the shell fills; a tag is neither
trunk_ref() {
	case $1 in
		refs/tags/?*) return 1 ;;
		refs/heads/master|refs/heads/main|*[\$\`\{*?[%]*|*//*) return 0 ;;
		refs/?*/?*) return 1 ;;
	esac
	return 0
}

# exits 2 where a gh api call writes a ref that trunk_ref holds, naming the ref
ref_writes() {
	local write endpoint query rest kind ref refs
	while IFS= read -r write; do
		[ -n "$write" ] || continue
		read -r _ _ endpoint query _ <<< "$write"
		[[ $query != '?'* ]] || refuse_ref "a ref with a query string, which GitHub may read in place of a field"
		rest=${endpoint#repos/*/*/}
		case $rest in
			git/refs/*) kind= refs=refs/${rest#git/refs/} ;;
			git/refs) kind=ref refs=$(gh_values "$write" ref) && [ -n "$refs" ] ||
				refuse_ref "a ref sent by no field or --input the guard reads" ;;
			*) kind=new_name refs=$(gh_values "$write" new_name) && [ -n "$refs" ] ||
				refuse_ref "a new_name sent by no field or --input the guard reads"
				rest=${rest#branches/}
				! trunk_ref "refs/heads/${rest%/rename}" || refuse_ref "the branch ${rest%/rename}" ;;
		esac
		while IFS= read -r ref; do
			# a rename takes a branch's name, a leading @ being a file -F reads
			[ "$kind" != new_name ] || { [[ $ref == @* ]] || { ref=${ref#refs/}; ref=refs/heads/${ref#heads/}; }; }
			! trunk_ref "$ref" || refuse_ref "${ref//$US/ }"
		done <<< "$refs"
	done <<< "$(gh_writes "$(QUERIED=1 gh_commands "$input" words)" '' '^repos/[^/]*/[^/]*/(git/refs(/.*)?|branches/.*/rename)$')"
}

refuse_ref() {
	echo "push-guard: gh api writes $1: a write of master or main, or of a ref the guard does not read, is refused, as a push of the trunk is. The trunk takes the merge of a pull request; another ref is spelled in the call, as refs/heads/<branch>." >&2
	exit 2
}

case "$(command_words "$input")" in
	*gh*) ref_writes ;;
esac

# a cheap bail on the command's words; the command itself decides below
case "$(command_words "$input")" in
	*git*) ;;
	*) exit 0 ;;
esac

# the branch the git command <words> may leave HEAD on, printed, a ? and the command where the guard cannot
# read it, nothing where it moves no HEAD
head_after() {
	local i word name letters= long= track= detach=
	local -a words args=()
	read -ra words <<< "$1"
	case "$1 " in
		"checkout "*) letters=bB long=orphan ;;
		"switch "*) letters=cC long='create|force-create|orphan' ;;
		"worktree add "*) letters=bB ;;
		"clone "*) letters=b long=branch ;;
		"init "*) letters=b long=initial-branch ;;
	esac
	for ((i = 1; i < ${#words[@]}; i++)); do
		word=${words[i]}
		if [[ -n $letters && $word =~ ^-[flmnqstv]*[$letters](.*)$ ]]; then
			name=${BASH_REMATCH[1]:-${words[++i]}}
		elif [[ -n $long && $word =~ ^--($long)(=(.*))?$ ]]; then
			name=${BASH_REMATCH[3]:-${words[++i]}}
		elif [[ $word == -t || $word == --track* ]]; then
			track='?' # the new branch is named after the remote's
		elif [[ $word == -d || $word == --detach ]]; then
			detach=1
		elif [[ $word != -?* ]]; then
			args+=("$word")
		fi
	done
	if [ -z "$name$detach" ]; then
		case "$1 " in
			# git checkout <tree-ish> <path> moves no HEAD
			"checkout "*) name=$track; [ -n "$name" ] || [ ${#args[@]} -ne 1 ] || name=${args[0]} ;;
			"switch "*) name=${track:-${args[0]}} ;;
			"worktree add "*) name=${args[2]:-$(basename -- "${args[1]}")} ;;
			"stash branch "*|"bisect reset "*) name=${args[1]} ;;
			"symbolic-ref "*) [ ${#args[@]} -lt 2 ] || name=${args[*]: -1} ;;
			"branch "*) [[ " $1 " =~ \ (-[a-zA-Z]*[mM]|--move)\  ]] && name=${args[*]: -1} ;;
			"clone "*|"init "*|"worktree move "*|"gh-pr checkout "*|"gh-repo "*) name='?' ;;
		esac
	fi
	case $name in
		*'*'*) ;; # a pathspec, as no branch holds a *
		'?'|-|'@{'*|*[\$\`]*) echo "?$1" ;; # the last branch, or a word the shell writes
		*) echo "$name" ;;
	esac
}

# what the git command <words> run in <tree> may change before a push of the call: the branch HEAD is on,
# moved, or that of a tree it makes, created, the configuration that maps a push, reconfigured, and a
# branch's upstream, upstreamed, in the repository of the tree upstream_tree
follow() {
	local name
	case "$1 " in
		"config "*)
			# a key with a value after it, or one removed
			[[ ${1,,} =~ \ (push|remotes?|branch|include|includeif)\. ]] &&
				[[ ${1,,} =~ \ (push|remotes?|branch|include|includeif)\.[^\ ]+\ |\ (--)?(unset|unset-all|remove-section|rename-section)\  ]] &&
				reconfigured="?$1"
			return ;;
		"remote add "*--mirror*) reconfigured="?$1"; return ;;
		"checkout "*|"switch "*|"branch "*|"worktree add "*) upstreamed="?$1" upstream_tree=$2 ;;
	esac
	name=$(head_after "$1")
	[ -n "$name" ] || return
	case "$1 " in
		"clone "*|"init "*|"worktree "*|"gh-repo "*) created+=("$name") ;;
		*) moved+=("$name") ;;
	esac
}

# the destination the push of <words> from <tree> writes on the trunk, or a ? and the command of the call
# that hides it, printed, if any
trunk_write() {
	local i word name opts branch default
	local -a refspecs=() dsts=() heads=("${moved[@]}")
	push_read "$2"
	opts=" ${PUSH_OPTS[*]} "
	for word in --all --mirror --branches; do
		[[ $opts == *" $word "* ]] && { echo "$word"; return; }
	done
	branch=$(git -C "$1" symbolic-ref -q --short HEAD 2> /dev/null)
	default=$(git -C "$1" config push.default 2> /dev/null)
	# a tree the call makes is no repository yet
	git -C "$1" rev-parse --git-dir > /dev/null 2>&1 || heads+=("${created[@]}")
	for ((i = 1; i < ${#PUSH_ARGS[@]}; i++)); do
		word=${PUSH_ARGS[i]}
		# tag <name> is refs/tags/<name>, mapped by no configuration: builtin/push.c's set_refspecs
		[ "$word" != tag ] || word=:refs/tags/${PUSH_ARGS[++i]}
		refspecs+=("$word")
	done
	# with no refspec git pushes as a remote's mirror flag or push.default says: builtin/push.c's do_push
	# and setup_default_push_refspecs
	if [ ${#refspecs[@]} -eq 0 ] && [[ $opts != *" --tags "* ]]; then
		git -C "$1" config --type=bool --get-regexp '^remote\..*\.mirror$' 2> /dev/null | grep -q ' true$' &&
			{ echo 'remote.<name>.mirror'; return; }
		[ "$default" = matching ] && { echo push.default=matching; return; }
		# the branch, an empty word on a detached HEAD, which still pushes a remote's push refspecs, read
		# below for it
		refspecs=("$branch")
		dsts=("${heads[@]}")
	fi
	# a source with no destination, HEAD aside, goes where any remote's push refspecs map it, or with
	# push.default=upstream its branch's upstream: refspec_append_mapped
	for word in "${refspecs[@]}"; do
		word=${word#+} name=${word#refs/}
		[[ $word == *:* || $word == HEAD || $word == @ ]] && continue
		[ -z "$reconfigured" ] || { echo "$reconfigured"; return; }
		# a tree the call makes has no configuration yet, so that of the tree that makes it stands for it
		[[ -n $upstreamed && ${default:-$(git -C "$upstream_tree" config push.default 2> /dev/null)} =~ ^(upstream|tracking)$ ]] &&
			{ echo "$upstreamed"; return; }
		mapfile -t -O ${#refspecs[@]} refspecs < <({
			git -C "$1" config --get-regexp '^remote\..*\.push$' | cut -d ' ' -f 2-
			[[ $default =~ ^(upstream|tracking)$ ]] && git -C "$1" config --get-all "branch.${name#heads/}.merge"
		} 2> /dev/null)
	done
	for word in "${refspecs[@]}"; do
		word=${word#+}
		[ "$word" = : ] && { echo :; return; }
		word=${word##*:}
		if [[ $word = HEAD || $word = @ ]]; then
			dsts+=("$branch" "${heads[@]}")
		else
			dsts+=("$word")
		fi
	done
	for word in "${dsts[@]}"; do
		# a ref under refs/tags/ is no branch, a pattern of them included
		[[ $word == refs/tags/* ]] && continue
		name=${word#refs/}
		case ${name#heads/} in
			'?'*|*'*'*|master|main) echo "$word"; return ;;
		esac
	done
	return 1
}

cmds=$(words "$input")
git=$GIT_COMMAND
cwd=$(input_cwd "$input" "")

# configuration the command hands git, which the guard reads in the tree alone: what maps a push, given to a
# push, and an alias, an include or a GIT_CONFIG variable, given to any git, which an alias makes a push
if printf '%s\n' "$cmds" | grep -Eo "$git push( |\$)" | grep -Eiq " (-c|--config-env)[ =](push|remotes?|branch)\." ||
	printf '%s\n' "$cmds" | grep -Eo "$git( |\$)" | grep -Eiq " (-c|--config-env)[ =](alias|include(if)?)\." ||
	{ printf '%s\n' "$cmds" | grep -Eq "$git( |\$)" && assignments "$input" | grep -Eq '(^| )GIT_CONFIG[A-Z_]*='; }; then
	echo "push-guard: the command hands git configuration that can map a push onto the trunk, or make one of an alias, which the guard reads in the tree alone; set it there, or run git without it." >&2
	exit 2
fi

# the aliases the call writes, by git config or a clone's -c, which no tree holds yet, are read with the
# tree's. One the lookup cannot be handed is opaque: that of a file the call includes, of a section it
# renames, under a key of another form or with a value the shell writes
written=() opaque= lookup=(config)
while IFS= read -r word; do
	if [[ ${word,,} =~ ^alias\.[a-z][a-z0-9-]*= && $word != *[\$\`]* ]]; then
		written+=(-c "$word")
	else
		opaque=1
	fi
done < <(printf '%s\n' "$cmds" | grep -E "$git (config|clone) " |
	grep -Eio '(alias\.[^ =]+|include(if\.[^ ]*)?\.path)[ =][^ ]+|rename-section [^ ]+ (alias|include)' |
	sed 's/ /=/' | tr "$US" ' ')
[ ${#written[@]} -eq 0 ] || lookup=("${written[@]}" config --get-all)

# an alias that runs push hides the words of the push: refused, through the aliases it names, as the
# tree git runs it in and the call define them; one that runs commit is read as the commit it is
commit=commit
while IFS=$'\t' read -r tree words; do
	verb=${words%% *} seen=" "
	names=("$verb")
	# a tree the call makes is none yet: git reads there what it reads in no repository
	[ -d "$tree" ] || tree=/
	if [ -n "$opaque" ] && [ -n "$verb" ] && ! git --list-cmds=main | grep -qxF -- "$verb"; then
		echo "push-guard: 'git $verb' may be an alias the call makes that the guard does not read, and run a push; run git push itself, or the alias in a command of its own." >&2
		exit 2
	fi
	for ((i = 0; i < ${#names[@]}; i++)); do
		verb=${names[i]}
		[[ $seen != *" $verb "* ]] && value=$(git -C "$tree" "${lookup[@]}" "alias.$verb" 2> /dev/null) || continue
		if [[ $value =~ (^|[^[:alnum:]_.-])push([^[:alnum:]_.-]|$) ]]; then
			echo "push-guard: 'git ${words%% *}' runs a push through an alias, whose words the guard does not read; run git push itself." >&2
			exit 2
		fi
		[[ $value =~ (^|[^[:alnum:]_.-])commit([^[:alnum:]_.-]|$) ]] && commit+="|${words%% *}"
		seen+="$verb "
		# each value of a name is followed, since a write of the call may run before or after the word
		while read -r verb _; do names+=("$verb"); done <<< "$value"
	done
done < <(git_runs "$cmds" "$cwd" "" repo)

# a push with a word the shell may write over, or whose program the reader leaves unknown, may write the trunk
if unread=$(unread_push "$input"); then
	echo "push-guard: '$unread' is a push with a word the shell may write over, which the guard reads as written, so it cannot tell the destination or the option it becomes; spell the words out." >&2
	exit 2
fi

printf '%s\n' "$cmds" | grep -Eq "$git push( |\$)" || exit 0

if printf '%s\n' "$cmds" | grep -Eq "$git (rebase|merge|cherry-pick|am|revert|pull)( |\$)"; then
	echo "push-guard: the command runs a rebase, merge, cherry-pick, am, revert or pull and a push; one that stops on a conflict leaves HEAD on the base, and the push publishes that as the branch. Read git status, then push as a command of its own." >&2
	exit 2
fi

# a commit the pre-commit gate refuses leaves HEAD where it was, and a push that runs after it anyway
# publishes the branch without it: the push follows a commit only where && alone joins every command
# between them, so that a commit that fails stops the push. The line of a command in a substitution
# comes after the lines of the commands around it, so it is no link of that chain and its place is not
# known: a commit in one is a commit the command drops the status of, before any push of the command, and
# a push in one follows any command that does not join it
if ! joined "$input" | awk -F '\t' -v commit="$git ($commit)( |\$)" -v push="$git push( |\$)" '
	$1 == "$" {
		if ($2 ~ commit)
			subcommit = 1
		else if ($2 ~ push)
			subpush = pushed = 1
		next
	}
	{
		# a pipe drops the status of the command before it alone, so it loosens the chain only past the commit
		loose = loose || seen && ($1 == "|" ? last : $1 != "&&")
		last = $2 ~ commit
		if (last)
			seen = 1
		else if ($2 ~ push) {
			pushed = 1
			bad = bad || loose
		}
	}
	END {
		exit bad || subcommit && pushed || subpush && loose
	}'; then
	echo "push-guard: the command pushes after a commit that something other than && joins to it, so the push runs whatever the commit returned, and a commit the pre-commit gate refuses leaves HEAD where it was; join every command from the commit to the push with &&, or push as a command of its own after git log." >&2
	exit 2
fi

# what runs before a push though written after it: a substitution's command, and in a loop or a function any
if printf '%s\n' "$cmds" | grep -Eqx 'done|\}'; then
	ahead=$cmds
else
	ahead=$(joined "$input" | sed -n 's/^\$\t//p')
fi

# each git command of the call in its order, a gh one that makes or moves a tree read as one of git's
moved=() created=() reconfigured= upstreamed=
while IFS=$'\t' read -r tree words; do
	tree=${tree//$US/ }
	if [[ "$words " != "push "* ]]; then
		follow "$words" "$tree"
		continue
	fi
	words=${words//$US/ }
	words=${words#push}
	words=${words# }
	if dst=$(trunk_write "$tree" "$words"); then
		ran="git ${dst#?}"
		ran=${ran/#git gh-/gh }
		case $dst in
			'?'*) echo "push-guard: '${ran//$US/ }' changes what decides where a later push of the command goes, the branch or the configuration, and the guard cannot read what it leaves; name the destination, <src>:<dst>, or push as a command of its own after git status." >&2 ;;
			*) echo "push-guard: '$dst' writes the trunk, master or main, as the push's words, its tree's configuration or an earlier command of the call map it, which the merge of a pull request does; push a branch to a destination it names and open one." >&2 ;;
		esac
		exit 2
	fi
	git -C "$tree" rev-parse --git-dir > /dev/null 2>&1 || continue
	# shellcheck disable=SC2086 # the words of the push, as commands.sh split them
	for word in $words; do
		# a ref or an abbreviated hash git resolves before it sends, and refuses there when it cannot
		[[ $word =~ ^--force-with-lease=(refs/heads/)?([^:]*):([0-9a-f]{40})$ ]] || continue
		branch=${BASH_REMATCH[2]} sha=${BASH_REMATCH[3]}
		git -C "$tree" rev-parse --verify --quiet "$sha^{commit}" > /dev/null && continue
		echo "push-guard: the lease expects $sha, a commit $tree does not hold, and the remote refuses it as stale info; read the value from the checkout, git rev-parse origin/$branch, and write the hash out: --force-with-lease=$branch:<hash>" >&2
		exit 2
	done
done < <(git_words "$({ printf '%s\n' "$ahead" | grep -Ev "$git push( |\$)"; printf '%s\n' "$cmds"; } |
	sed -E 's#^([^ ]*/)?gh (pr checkout|repo (clone|create|fork))( |$)#git gh-\2\4#; /^git gh-/s/ --cwd=[^ ]*$//')" "$cwd" "" repo)

marked PUSH_OK "$git push( |\$)" "$input" && exit 0

# the session's cwd, each directory a cd or a pushd of the command moves to, and each push's own
trees=$(printf '%s\n' "$cwd"; printf '%s\n' "$cmds" | sed -En 's/^(cd|pushd) (.* )?--cwd=//p' | tr "$US" ' '
	git_runs "$cmds" "$cwd" push repo | cut -f 1)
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

