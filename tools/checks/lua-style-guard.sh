#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a push of a project that sets the luastyle key adds no Lua style finding; lua-style.sh
# names one at edit time and in CI, and neither stops a push. The key, of the session's project, is yes for
# lua-style.sh's findings alone, or the name of a check of that project's own, tools/checks/<name>.sh, whose
# findings count beside them. This blocks (exit 2) a git push of the project or of a worktree of it, unless each
# push of the command runs under STYLE_OK=1, an assignment before it, as commands.sh's marked reads it, since
# lua-style.sh names some code that is right as it stands. Each commit a push names, HEAD where it names none or
# one the guard cannot resolve, is read against its merge base with origin's trunk (project_trunk), in the tree
# the push runs in, or in the project where that directory is unknown. Two pushes it cannot read are refused,
# since the hook runs before the call: one that a git of its command may run before (with_ahead, commands.sh), an
# alias among them, unless that git is one the loop passes, as add and a fetch with no destination, and one that
# names no refspec where the configuration says what it publishes. So is one of a commit with no merge base with
# that trunk, which has nothing to be read against. Each Lua file a commit changes is written as it and the base
# hold it, with the Lua files beside it, under a scratch directory that holds the project's .agents/harness.conf,
# and each checker runs there on both: a finding is one the push adds where the file holds more of its message,
# each Lua file it names and each number read alike, than at the base, so a checker compares with no revision
# itself. A checker prints one finding a line, <file>:<line>: <message>, and exits 1 where it prints one and 0
# where it prints none; one that exits otherwise gave no verdict, and the push is refused. No checker but those
# two runs, both of the session's project, and git runs no program a configuration names as core.fsmonitor or
# core.hooksPath. Silent (exit 0) on everything else. Not read: a move of HEAD by a program other than git, as gh
# pr checkout, before a push of the same command. Reads the command field of the raw hook input through
# commands.sh.

input=$(cat)

. "$(dirname "$0")/commands.sh"
. "$(dirname "$0")/added.sh"

case "$(command_words "$input")" in
	*"git "*push*) ;;
	*) exit 0 ;;
esac

cmds=$(words "$input")
printf '%s\n' "$cmds" | grep -Eq "$GIT_COMMAND push( |\$)" || exit 0
marked STYLE_OK "$GIT_COMMAND push( |\$)" "$input" && exit 0

# for every git from here on, the checkers' too; fsmonitor is off by an empty value, since git 2.34 runs false
export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=core.fsmonitor GIT_CONFIG_VALUE_0= \
	GIT_CONFIG_KEY_1=core.hooksPath GIT_CONFIG_VALUE_1=/dev/null

project=$(cd "${CLAUDE_PROJECT_DIR:-$(project_root)}" 2> /dev/null && pwd) || exit 0
luastyle=$(project_conf luastyle "$project")
[ -n "$luastyle" ] || exit 0
checkers=("$(cd "$(dirname "$0")" && pwd)/lua-style.sh")
[ "$luastyle" = yes ] || checkers+=("$project/tools/checks/$luastyle.sh")

# the repository the checkout <dir> is of
repository() {
	git -C "$1" rev-parse --path-format=absolute --git-common-dir 2> /dev/null
}

# writes under <side> the file <path> as the commit <rev> of <tree> holds it, and the Lua files beside it, which
# lua-style.sh reads for a block two scripts share
materialize() {
	local tree=$1 rev=$2 path=$3 side=$4 within= entry meta name
	[[ $path != */* ]] || within=${path%/*}/
	mkdir -p "$side/$within"
	while IFS= read -r -d '' entry; do
		meta=${entry%%$'\t'*} name=$within${entry#*$'\t'}
		[[ $meta == 100* && ($name == *.lua || $name == "$path") ]] || continue
		git -C "$tree" cat-file blob "${meta##* }" > "$side/$name"
	done < <(git -C "$tree" ls-tree -z --full-tree "$rev:${within%/}" 2> /dev/null)
}

# writes to <side>.found what <check> finds in the file <path> of <side>, nothing where that side has no such file
findings() {
	local check=$1 side=$2 path=$3 status=0
	: > "$side.found"
	[ -f "$side/$path" ] || return 0
	(cd "$side" && bash "$check" "$path") > "$side.found" || status=$?
	[ $status -eq 0 ] || { [ $status -eq 1 ] && [ -s "$side.found" ]; } && return
	{
		echo "lua-style-guard: $check gave no verdict on $path, status $status"
		cat "$side.found"
	} >&2
	exit 2
}

# the findings of the file <head> of a kind it holds more of than <base> does, a kind the message with each Lua
# file it names and each number read alike, since a rename, a line or a count moves with an edit elsewhere
grown() {
	awk '
		function kind(s) { sub(/^[^:]*:[0-9]+:/, "", s); gsub(/[^ ]*\.lua/, "F", s); gsub(/[0-9]+/, "N", s); return s }
		FILENAME == ARGV[1] { held[kind($0)]++; next }
		{ line[++n] = $0; now[kind($0)]++ }
		END { for (i = 1; i <= n; i++) if (now[kind(line[i])] > held[kind(line[i])]) print line[i] }' "$1" "$2"
}

mine=$(repository "$project")
[ -n "$mine" ] || exit 0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# a repository, so that a checker reads there the project's keys, and each file as one with no base
git init -q "$tmp" && mkdir "$tmp/.agents" || exit 0
[ ! -f "$project/.agents/harness.conf" ] || cp "$project/.agents/harness.conf" "$tmp/.agents/"
: > "$tmp/added"

# the push is refused with <why> it cannot be read
unread() {
	echo "lua-style-guard: $1" >&2
	exit 2
}

cwd=$(input_cwd "$input" "")
n=0
moved=
while IFS=$'\t' read -r dir rest; do
	# a directory that the shell writes, or that the command makes, is unknown
	[ -d "$dir" ] || dir=$project
	[ "$(repository "$dir")" = "$mine" ] || continue
	case ${rest%% *} in
		push) rest=${rest#push} ;;
		# a fetch moves a branch where a refspec names a destination; the : of a URL names none
		fetch) [[ "$rest " =~ \ [^\ @]*:[^/@\ ][^@\ ]*\  ]] && moved=fetch; continue ;;
		add|diff|log|ls-files|ls-remote|merge-base|rev-list|rev-parse|show|status) continue ;;
		# any other git, an alias among them, may move what the push publishes
		*) moved=${rest%% *}; continue ;;
	esac
	# a commit that the call itself makes is none the guard can read
	[ -z "$moved" ] || unread "git $moved may run before the push in this command; push in a command of its own"
	push_read "$rest"
	# a deletion publishes no commit
	[[ " ${PUSH_OPTS[*]} " != *' --delete '* ]] || continue
	trunk=origin/$(project_trunk "$dir")
	refspecs=("${PUSH_ARGS[@]:1}")
	if [ ${#refspecs[@]} -eq 0 ]; then
		git -C "$dir" config --get-regexp '^(remote\..*\.push|push\.default)$' | grep -qE '^remote\.| matching$' &&
			unread "the configuration says what a push with no refspec publishes; name the branch to push"
		refspecs=(HEAD)
	fi
	for ref in "${refspecs[@]}"; do
		ref=${ref#+}
		ref=${ref%%:*}
		# a refspec with no source deletes
		[ -n "$ref" ] || continue
		head=$(git -C "$dir" rev-parse -q --verify --end-of-options "$ref^{commit}" 2> /dev/null) || head=HEAD
		base=$(git -C "$dir" merge-base "$head" "$trunk" 2> /dev/null) ||
			unread "no merge base with $trunk to read the push against; fetch it, or push under STYLE_OK=1"
		n=$((n + 1))
		while IFS= read -r -d '' was && IFS= read -r -d '' path; do
			materialize "$dir" "$head" "${path#./}" "$tmp/$n/head"
			islua "$tmp/$n/head/$path" || continue
			materialize "$dir" "$base" "${was#./}" "$tmp/$n/base"
			for check in "${checkers[@]}"; do
				findings "$check" "$tmp/$n/base" "$was"
				findings "$check" "$tmp/$n/head" "$path"
				grown "$tmp/$n/base.found" "$tmp/$n/head.found" >> "$tmp/added"
			done
		done < <(git -C "$dir" diff-tree -r -z -M --diff-filter=ACMRT "$base" "$head" | regular former)
	done
done < <(git_runs "$(with_ahead "$input" "$cmds")" "$cwd" "" repo)
[ -s "$tmp/added" ] || exit 0

{
	echo "lua-style-guard: the push adds Lua style findings, each file below holding more of the kind than the trunk's:"
	awk '!seen[$0]++ { print "  " $0 }' "$tmp/added"
	echo "fix them in the commit that added them, or prefix the push with STYLE_OK=1 where the code is right as it stands"
} >&2
exit 2

