#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each fixup a review's body links that changes a line of the pull request's diff and that none
# of its inline comments links: a finding posted away from the line it could be anchored on, which a
# submitted review cannot take back. Whether a line stands in a hunk is read in the diff, not taken for
# granted. A file is a body, or the JSON gh api sends, whose body, comments and commit_id are read. A link
# is the URL of a commit of the repository, and its lines are read as those of the review's commit: one on
# top of that commit, as a fixup of another account's pull request is, has the lines it removes or
# inserts beside; one in it, read only where its subject is a fixup!, squash! or amend!, those it adds
# that are still there; a commit that is neither is not read.
# It reads a finding by its link alone: one with no fixup linked passes, as does one in a file GitHub sends no
# patch for, and one whose fixup changes no line of the diff stays in the body. A comment posted before the review
# is not read, so the body drops the link that comment carries. review-post-guard.sh runs it over a review as it
# is submitted, and not over a PUT of a posted review's body, which takes no comment.
# Usage: bash tools/checks/unanchored.sh <owner/name> <number> <commit or ""> <file>..., as review-post-guard.sh
# runs it, with the token of the call it judges in its environment.
# Prints <path>:<line>: <URL> for each, the first such line, and exits 1; exits 2 when what a link
# changes cannot be read.

repo=$1 number=$2 head=$3
shift 3
set -o pipefail
bodies='' inline=''
for file; do
	if [ "$(head -c 1 "$file")" = "{" ]; then
		bodies+=$(jq -r '.body // empty' "$file")$'\n'
		inline+=$(jq -r '.comments[]?.body // empty' "$file")$'\n'
		head=${head:-$(jq -r '.commit_id // empty' "$file")}
	else
		bodies+=$(< "$file")$'\n'
	fi
done

# the commits of the repository the text on stdin links, a sha a line
links() {
	grep -oiE "github\.com/${repo//./\\.}/(commit|pull/[0-9]+/commits)/[0-9a-f]{7,40}" | awk -F/ '{ print tolower($NF) }' | sort -u
}

held=$(links <<< "$inline")
away=$(for sha in $(links <<< "$bodies"); do
	for link in $held; do
		[[ $link == "$sha"* || $sha == "$link"* ]] && continue 2
	done
	echo "$sha"
done)
[ -n "$away" ] || exit 0

unread() {
	echo "unanchored: $1, so whether a finding has a line in the diff is not known" >&2
	exit 2
}
[ -n "$number" ] || unread "the command names no one pull request by its number or URL"

# the lines a commit, or a compare, changes, read on the side whose own lines open with the sign, a line
# "<path>\t<line>" for each: its own lines, and the two beside a place where the other side alone has some
changed() {
	jq -r --arg sign "$1" '
		.files[]? | .filename as $file
		| reduce (((.patch // "") / "\n") + ["@@"])[] as $line ({at: 0, beside: [], own: false, out: []};
			$line[:1] as $first
			| if $first == $sign then .out += [.at] | .own = true | .at += 1
			elif $first == "-" or $first == "+" then .beside = [.at - 1, .at]
			elif $first == " " or $first == "@" then
				(if .own then . else .out += .beside end) | .beside = [] | .own = false
				| if $first == " " then .at += 1 else
					.at = ([$line | scan("[-+][0-9]+")][if $sign == "-" then 0 else 1 end] // "+0" | .[1:] | tonumber) end
			else . end)
		| .out[] | "\($file)\t\(.)"'
}
# each line of stdin as the lines the compare <diff> has for it on its other side, where stdin's side is the
# one whose own lines open with the sign: the line itself, moved, or those it replaced, none where the
# other side has nothing in its place
moved() {
	jq -Rr --arg sign "$1" --slurpfile diff <(printf '%s' "$2") '
		split("\t") as [$file, $at] | ($at | tonumber) as $x
		| reduce ((([$diff[0].files[]? | select(.filename == $file) | .patch // empty][0] // "") / "\n") + ["@@"])[] as $line
			({x: 0, y: 0, mine: [], theirs: [], to: {}, past: []};
			def close: .theirs as $theirs | reduce .mine[] as $mine (.; .to[$mine] = $theirs) | .mine = [] | .theirs = [];
			$line[:1] as $first
			| if $first == $sign then .mine += [.x | tostring] | .x += 1
			elif $first == "-" or $first == "+" then .theirs += [.y] | .y += 1
			elif $first == " " then close | .to[.x | tostring] = [.y] | .x += 1 | .y += 1
			elif $first == "@" then
				close | .past += [[.x, .y - .x]]
				| [$line | scan("[-+][0-9]+") | .[1:] | tonumber] as $start
				| .x = ($start[if $sign == "-" then 0 else 1 end] // 0) | .y = ($start[if $sign == "-" then 1 else 0 end] // 0)
			else . end)
		| (.to[$x | tostring] // [$x + (last(.past[] | select(.[0] <= $x))[1] // 0)])[]
		| "\($file)\t\(.)"'
}
compare() {
	gh api "repos/$repo/compare/$1...$2" 2> /dev/null || unread "GitHub does not answer for compare/$1...$2 of $repo"
}

pull=$(gh api "repos/$repo/pulls/$number" 2> /dev/null) || unread "GitHub does not answer for pull request $number of $repo"
head=${head:-$(jq -r .head.sha <<< "$pull")}
whole=$(compare "$(jq -r .base.sha <<< "$pull")" "$head") || exit 2
# the lines a comment can be anchored on: those of each hunk on its right side
anchors=$(jq -r '.files[]? | .filename as $file | (.patch // "") / "\n" | .[]
	| capture("^@@ -[0-9,]+ \\+(?<at>[0-9]+)(,(?<n>[0-9]+))? @@")
	| range(.at | tonumber; (.at | tonumber) + (.n // "1" | tonumber)) | "\($file)\t\(.)"' <<< "$whole" | LC_ALL=C sort -u) ||
	unread "the diff of pull request $number of $repo does not parse"

found=
for sha in $away; do
	status=$(compare "$head" "$sha") || exit 2
	commit=$(gh api "repos/$repo/commits/$sha" 2> /dev/null) || unread "GitHub does not answer for commit $sha of $repo"
	case $(jq -r .status <<< "$status") in
	ahead)
		sign=- other=+
		diff=$(compare "$head" "$(jq -r '.parents[0].sha' <<< "$commit")") || exit 2 ;;
	behind|identical)
		jq -e '.commit.message | test("^(fixup|squash|amend)! ")' <<< "$commit" > /dev/null || continue
		sign=+ other=-
		diff=$(compare "$sha" "$head") || exit 2 ;;
	*) continue ;;
	esac
	line=$(changed "$sign" <<< "$commit" | moved "$other" "$diff" | LC_ALL=C sort -u |
		LC_ALL=C comm -12 - <(printf '%s\n' "$anchors") | sort -t$'\t' -k1,1 -k2,2n | awk 'NR == 1') ||
		unread "the lines commit $sha changes do not parse"
	[ -z "$line" ] || found+="${line/$'\t'/:}: https://github.com/$repo/commit/$sha"$'\n'
done

[ -z "$found" ] && exit 0
printf '%s' "$found"
exit 1

