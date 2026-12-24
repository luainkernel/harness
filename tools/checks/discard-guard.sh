#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a checkout or a restore of a path, a hard reset and a forced checkout or
# switch write over the work tree, and a change nobody committed goes with no copy left. Blocks
# (exit 2) such a command while a file it writes over holds one, naming the files: the work is
# committed first, and a defect planted to prove a test is reverted with `git apply -R` of its patch.
# Blocks too every git stash but list and show, marker or not: the stack is the repository's and not the
# worktree's, so what it holds may be another session's. Reads the command field of the raw hook input
# through commands.sh, so a command that only mentions a checkout passes. DISCARD_OK=1, an assignment before
# each command that writes over (marked, commands.sh), runs it once the files it names hold nothing to keep.

input=$(cat)

. "$(dirname "$0")/commands.sh"
shopt -s extglob

case "$(command_words "$input")" in
	*checkout*|*restore*|*reset*|*switch*|*stash*) ;;
	*) exit 0 ;;
esac

cmds=$(words "$input")
cwd=$(input_cwd "$input" "")
found=

# ahead of the marker, which says nothing of what another session left on the stack
if git_words "$cmds" "$cwd" stash | cut -f 2- | grep -Evq '^(list|show)( |$)'; then
	echo "discard-guard: git stash has no place here: the stack belongs to the repository and not to the worktree, so what it holds may be another session's. Set work aside with a commit, and compare two revisions with a worktree or git show <ref>:<path>; git stash list and git stash show only read the stack." >&2
	exit 2
fi

# what the repository at <tree> holds uncommitted under the paths after it, or anywhere with none
check() {
	local tree=$1 file
	shift
	git -C "$tree" rev-parse --git-dir > /dev/null 2>&1 || return
	while read -r file; do
		[ -n "$file" ] && found="$found  $tree: $file"$'\n'
	done < <(git -C "$tree" status --porcelain --untracked-files=no -- "$@" | cut -c4-)
}

while IFS=$'\t' read -r tree words; do
	# shellcheck disable=SC2086 # the words of the checkout, as commands.sh split them
	set -- $words
	set -- "${@//$US/ }"
	args=()
	forced=0
	while [ $# -gt 0 ]; do
		case "$1" in
			--) shift; break ;;
			-b|-B|--orphan) shift ;; # a new branch carries the work tree, unless forced
			--force) forced=1 ;;
			-*([dlmqt23])f*) forced=1; [[ $1 != -*[bB] ]] || shift ;; # past a b, the letters are a branch's name
			-*) ;;
			*) args+=("$1") ;;
		esac
		shift
	done
	# the words past --, or past a first one that names a commit, are paths, and all of them when it names none
	if [ $# -gt 0 ]; then
		check "$tree" "$@"
	elif [ ${#args[@]} -gt 0 ] && ! git -C "$tree" rev-parse --verify --quiet "${args[0]}^{commit}" > /dev/null 2>&1; then
		check "$tree" "${args[@]}"
	elif [ ${#args[@]} -gt 1 ]; then
		check "$tree" "${args[@]:1}"
	elif [ $forced -eq 1 ]; then
		check "$tree"
	fi
done < <(git_words "$cmds" "$cwd" checkout)

while IFS=$'\t' read -r tree words; do
	# shellcheck disable=SC2086 # the words of the restore, as commands.sh split them
	set -- $words
	set -- "${@//$US/ }"
	paths=()
	staged=0
	worktree=0
	while [ $# -gt 0 ]; do
		case "$1" in
			--) shift; paths+=("$@"); break ;;
			-S|--staged) staged=1 ;;
			-W|--worktree) worktree=1 ;;
			-s|--source) shift ;;
			-*) ;;
			*) paths+=("$1") ;;
		esac
		shift
	done
	[ $staged -eq 1 ] && [ $worktree -eq 0 ] && continue # the index alone
	[ ${#paths[@]} -gt 0 ] && check "$tree" "${paths[@]}"
done < <(git_words "$cmds" "$cwd" restore)

while IFS=$'\t' read -r tree words; do
	case " $words " in
		*" --hard "*) check "$tree" ;;
	esac
done < <(git_runs "$cmds" "$cwd" reset)

while IFS=$'\t' read -r tree words; do
	case " $words " in
		*" -"*([dmqt])f*([dmqt])" "*|*" --force "*|*" --discard-changes "*) check "$tree" ;;
	esac
done < <(git_runs "$cmds" "$cwd" switch)

[ -n "$found" ] || exit 0
marked DISCARD_OK "$GIT_COMMAND (checkout|restore|reset|switch)( |\$)" "$input" && exit 0

{
	echo "discard-guard: this command writes over changes nobody committed:"
	printf '%s' "$found"
	echo "discard-guard: commit them first, and revert a planted defect with git apply -R of its patch; re-run with DISCARD_OK=1 as a command prefix only when what is listed holds nothing to keep."
} >&2
exit 2

