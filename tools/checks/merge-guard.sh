#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: the session merges a pull request without the maintainer only when the
# posting account opened it on the repository's default branch, it changes the harness alone, its head carries the
# agent-review status, or the pull request changes no file gh_proved names, but as a port or a fix with its cases, and a
# comment of the posting account on it names the head, and passed every workflow run, and none of its
# commits waits for a squash, which
# the Checks run warns of without failing (CONVENTIONS.md, "Patches and commits"). A repository whose CI
# runs no job, which a line "<owner>/<name> <ERE>" of $HARNESS_LOCAL_GATES names in the machine's
# environment, passes where its head has no workflow run on a comment of the posting account that names
# the head and holds a line the ERE matches, the one its local gate prints on a pass. A repository a line
# of $HARNESS_JUDGED names, where the maintainer ordered the session's harness pull requests merged on its
# own evaluation, passes on a comment of the posting account that names the head, on a pull request
# labelled harness or of the harness's own repository, in place of the paths, the review and the CI. A bump of the mount, whose
# one file is the submodule, carries the agent-review status of the harness commit it pins instead, a
# commit on the harness's trunk that a release tag names and that passed every workflow run of its own
# (the merged skill, section 5). The settings and the CLAUDE.md that the bump writes beside the mount are
# part of it where they are what the scripts of the pinned commit, on the harness's trunk, write over the project,
# the keys of the settings but hooks those of the base; a bump that changes them otherwise is read as any pull request.
# A pull request of the harness's own repository, by the name its checkout's origin gives, is the
# harness whole. This blocks
# (exit 2) a gh write that merges a pull request other than by rebase, or one that GitHub, asked with
# the credential the command carries, does not answer is such a pull request, unless the merge
# runs under MERGE_OK=1, an assignment before it (marked, commands.sh), set when the maintainer ordered that merge in his own words; silent (exit 0) on
# everything else, and in a project that replaces the merge convention (project.sh). Reads the command
# field of the raw hook input through commands.sh, as stacked-guard.sh does.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# a cheap bail on the command's words; the command itself decides below
case "$(command_words "$input")" in
	*"gh api"*merge*|*"gh pr "*|*"gh -"*) ;;
	*) exit 0 ;;
esac
project_keeps merge "$(input_cwd "$input")" || exit 0

marked MERGE_OK '^([^ ]*/)?gh (pr merge|api repos/[^/ ]+/[^/ ]+/pulls/[0-9]+/merge)( |$)' "$input" && exit 0

cmds=$(commands "$input")
merges=$(gh_writes "$cmds" 'pr merge' '^repos/[^/]+/[^/]+/pulls/[0-9]+/merge$')
[ -n "$merges" ] || exit 0

refuse() {
	echo "merge-guard: $1. The session merges only a harness pull request review.js passed (CONVENTIONS.md, \"Patches and commits\"); one the maintainer ordered merged in his own words takes MERGE_OK=1 as a prefix of the merge." >&2
	exit 2
}

token=$(gh_token "$input")
# gh prints the body of an error where the answer would be, so an answer is printed only where gh
# succeeded, and the error it prints on stderr says why one failed
github() {
	local answer
	answer=$(GH_TOKEN=$token gh api "$@") && printf '%s' "$answer"
}

# whether a tag of the repository <repo> names the commit <sha>: a mount pins a release, and the trunk
# between two releases reaches no project (the merged skill, section 5)
tagged() {
	github "repos/$1/tags?per_page=100" --paginate --jq '.[].commit.sha' | grep -qx "$2"
}

# the comments of the account <login> on the pull request <number> of the repository <repo> that name
# the head <sha>
naming() {
	github "repos/$1/issues/$2/comments?per_page=100" --paginate \
		--jq ".[] | select(.user.login == \"$3\") | .body | select(contains(\"${4:0:9}\"))"
}

# whether a comment of the account <login> on the pull request <number> of the repository <repo> names
# the head <sha> and holds a line that the ERE after <repo> on a line of $HARNESS_LOCAL_GATES matches
gated() {
	local gate
	gate=$(printf '%s\n' "$HARNESS_LOCAL_GATES" | awk -v repo="$1" '
		NF > 1 && tolower($1) == tolower(repo) { sub(/^[^ \t]+[ \t]+/, ""); print; exit }')
	[ -n "$gate" ] && naming "$@" | grep -qE -- "$gate"
}

# whether the pull request <number> of the repository <repo> carries the label harness
labelled() {
	github "repos/$1/issues/$2/labels" --jq '.[].name' | grep -qx harness
}

# whether the files <paths> of the pull request <repo> opens at <head> that the scripts of a mount write over a
# project, its .claude/settings.json and its CLAUDE.md, are what settings.sh and claude-md.sh of the commit <pin> of
# <upstream>, which sits at <mount>, write over the project's tree at <head>, and the keys of that settings file
# but hooks are those the branch <base> holds; read from the tarballs of both commits, which GitHub answers with
# no checkout of the session's
written() {
	local tree base status
	tree=$(mktemp -d) || return 1
	base=$(github "repos/$1/contents/.claude/settings.json?ref=$4" -H 'Accept: application/vnd.github.raw+json' | jq -S 'del(.hooks)')
	GH_TOKEN=$token gh api "repos/$1/tarball/$2" | tar -xz -C "$tree" --strip-components=1 &&
	mkdir -p "$tree/$5" && GH_TOKEN=$token gh api "repos/$6/tarball/$7" | tar -xz -C "$tree/$5" --strip-components=1 &&
	(
		cd "$tree" && git init -q || exit 1
		if grep -qxF .claude/settings.json <<< "$3"; then
			bash "$5/tools/settings.sh" written.json "$5" > /dev/null &&
				[ "$(jq -S .hooks .claude/settings.json)" = "$(jq -S .hooks written.json)" ] &&
				[ "$(jq -S 'del(.hooks)' .claude/settings.json)" = "$base" ] || exit 1
		fi
		! grep -qxF CLAUDE.md <<< "$3" ||
			{ bash "$5/tools/claude-md.sh" written.md "$5" > /dev/null && cmp -s CLAUDE.md written.md; } || exit 1
	)
	status=$?
	rm -rf "$tree"
	return $status
}

# the repository and the commit, "<owner>/<name> <sha>", the pull request of the repository <repo> whose head
# is <head> pins when its files, <paths>, are one submodule, beside the settings and the CLAUDE.md that the
# mount's scripts write where they are what those of the commit it pins write (written), the keys of the
# settings but hooks those of the branch <base>, and only where the commit is on the trunk of the harness, since
# written runs its scripts; nothing for any other
pinned() {
	local type pin url mount
	mount=$(printf '%s\n' "$3" | grep -vxF -e .claude/settings.json -e CLAUDE.md)
	[ -n "$mount" ] && [ "$(printf '%s\n' "$mount" | wc -l)" -eq 1 ] || return 0
	IFS=$'\t' read -r type pin url <<< "$(github "repos/$1/contents/$mount?ref=$2" --jq '[.type, .sha, .submodule_git_url // ""] | @tsv')"
	[ "$type" = submodule ] || return 0
	url=$(printf '%s' "$url" | sed -E 's#\.git$##; s#/+$##; s#^.*[:/]([^/:]+/[^/:]+)$#\1#')
	case $url in ../*) url=${1%%/*}/${url#../} ;; esac
	[ "$mount" = "$3" ] || { gh_harness "$url" && GH_TOKEN=$token gh_ontrunk "$url" "$pin" &&
		written "$1" "$2" "$3" "$4" "$mount" "$url" "$pin"; } || return 0
	printf '%s %s\n' "$url" "$pin"
}

checks=$(cd "$(dirname "$0")" && pwd)

while IFS= read -r merge; do
	if [ "$(printf '%s' "$merge" | awk '{ print $2 }')" = pr ]; then
		printf '%s\n' "$merge" | grep -Eq -- ' (--rebase|-r)( |$)'
	else
		printf '%s\n' "$merge" | grep -Eq -- ' merge_method=rebase( |$)'
	fi || refuse "a pull request merges by rebase, as the maintainer's do and the merged skill reads them"

	repo=$(gh_repo "$merge")
	repo=${repo:-{owner\}/{repo\}}
	number=$(gh_number "$merge")
	read -r state base author head <<< "$(github "repos/$repo/pulls/$number" --jq '[.state, .base.ref, .user.login, .head.sha] | @tsv')"
	[ -n "$head" ] || refuse "the lookup of #$number failed"
	trunk=$(github "repos/$repo" --jq .default_branch)
	[ "$state" = open ] && [ -n "$trunk" ] && [ "$base" = "$trunk" ] || refuse "#$number is not open on the default branch, ${trunk:-whose lookup failed}"
	login=$(github user --jq .login)
	[ "$author" = "$login" ] || refuse "#$number was not opened by the posting account"
	subjects=$(github "repos/$repo/pulls/$number/commits?per_page=100" --paginate --jq '.[].commit.message | split("\n")[0]')
	[ -n "$subjects" ] || refuse "the lookup of the commits of #$number failed"
	! printf '%s\n' "$subjects" | grep -qE '^(fixup|amend|squash)! ' ||
		refuse "#$number carries a fixup!, amend! or squash! commit, which folds before the merge"

	if gh_judged "$repo"; then
		gh_harness "$repo" || labelled "$repo" "$number" || refuse "#$number of $repo, which HARNESS_JUDGED names, is not labelled harness"
		[ -n "$(naming "$repo" "$number" "$login" "$head")" ] ||
			refuse "no comment of the posting account on #$number names its head, ${head:0:9}, the evaluation it merges on"
		continue
	fi

	paths=$(github "repos/$repo/pulls/$number/files?per_page=100" --paginate --jq '.[] | .filename, .previous_filename // empty')
	[ -n "$paths" ] || refuse "the lookup of the files of #$number failed"
	read -r upstream pin <<< "$(pinned "$repo" "$head" "$paths" "$base")"
	# a pull request of the harness's own repository, or one that moves a mount of it, is the harness whole;
	# another's paths are read from no checkout, since they are its repository's and not the session's
	if ! gh_harness "$repo" && ! gh_harness "$upstream"; then
		outside=$(printf '%s\n' "$paths" | (cd / && bash "$checks/harness-mixed.sh" --outside))
		[ -z "$outside" ] || refuse "#$number changes what is not the harness: $(echo $outside)"
	fi

	if [ -n "$pin" ]; then
		GH_TOKEN=$token gh_ontrunk "$upstream" "$pin" || refuse "${pin:0:9}, which #$number pins, is not on the trunk of $upstream"
		tagged "$upstream" "$pin" || refuse "${pin:0:9}, which #$number pins, is no release tag of $upstream"
		GH_TOKEN=$token gh_reviewed "$upstream" "$pin" || refuse "${pin:0:9}, which #$number pins, carries no agent-review status"
		GH_TOKEN=$token gh_passed "$upstream" "$pin" || refuse "the CI of ${pin:0:9}, which #$number pins, has not passed"
	else
		GH_TOKEN=$token gh_reviewed "$repo" "$head" || GH_TOKEN=$token gh_proved "$repo" "$number" "$login" "$head" ||
			refuse "the head of #$number, ${head:0:9}, carries no agent-review status, nor a proof that names it"
	fi
	GH_TOKEN=$token gh_passed "$repo" "$head" || { [ $? -eq 2 ] && gated "$repo" "$number" "$login" "$head"; } ||
		refuse "the CI of ${head:0:9} has not passed, nor a local gate HARNESS_LOCAL_GATES names for $repo in a comment that names that head"
done <<< "$merges"

exit 0

