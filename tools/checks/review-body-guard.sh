#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Workflow) hook: blocks (exit 2) a launch of the review-pr skill's review.js whose body or title would
# fail at the post, and one that runs the reviewer on a change of the harness that should not go to it. Silent
# (exit 0) on every other script. Reads the tool call on stdin; args passed as a string of JSON are read as the
# object it holds.
#
# The body and the title: the reader of review.js passes a body and a title that pr-body.sh and title.sh then fail
# at the post, so the session rewrites the text and spends another run of the reader on it. This runs both checks
# first and prints what they name. The body is read against the files `git diff --name-only --no-renames
# <base>...<head>` names, a renamed one by both its paths, and the title against the subjects of the commits of
# <base>..<head> (title.sh), in the checkout the repo argument gives, the harness's own checkout of the project
# argument's where it names one and the hook's cwd's where repo is absent, as review.js takes them, with none
# where that checkout cannot read the change, as pr-body-guard.sh reads a post. A text one of the reader's
# cases holds is let through, since those cases are texts the maintainer refused and the reader is proved on
# failing them (body-read.sh). The body and title of an issue, which args.issues marks, are not read: both checks
# hold the form of a pull request. A body or a title the run returns is not read here, since the prompts of its
# reviewer and its writer hold them to both checks.
#
# The reviewer: on a repository named harness, a launch whose args.reviewer is not false, one with args.issues too,
# is blocked where
# - no file of the change requires a review (gh_unproved, commands.sh), so it merges on its proof;
# - other scripts sit beside the files that require one: it names them to split off. Cases, fixtures, commands.sh,
#   project.sh, hooks.sh and Markdown may stay;
# - repo, base or head is missing, or git cannot read the change in that checkout.
# The maintainer's words in args.confirmed lift these three, and not the checks of the body and the title.

input=$(cat)
dir=$(cd "$(dirname "$0")" && pwd)

printf '%s' "$input" | jq -e '(.tool_input.scriptPath // "") | test("(^|/)review-pr/review\\.js$")' > /dev/null 2>&1 || exit 0
# = and not |=, which on jq 1.6 drops the args it rewrites through fromjson?
input=$(jq -c '[.tool_input.args | strings | fromjson?][0] as $args | if $args then .tool_input.args = $args else . end' \
	<<< "$input" 2> /dev/null || printf '%s' "$input")
. "$dir/commands.sh"

mapfile -t launch < <(printf '%s' "$input" | jq -r '.cwd // "", (.tool_input.args | .repo // "", .project // "",
	.base // "", .head // "", .github // "", .reviewer != false, (.confirmed | type == "string" and test("\\S")))')
repo=${launch[1]} base=${launch[3]} head=${launch[4]} github=${launch[5]} reviewer=${launch[6]} confirmed=${launch[7]}
tree=${repo:-$(git -C "${launch[0]:-.}" rev-parse --show-toplevel 2> /dev/null)}
[ -z "${launch[2]}" ] || tree=$tree/${launch[2]}

refuse() {
	echo "review-body-guard: $1" >&2
	exit 2
}

# read before the issues key lets a launch through, since review.js runs a reviewer under it too
if [ "$reviewer" = true ] && [ "$confirmed" = false ] && gh_harness "$github"; then
	lift="Where the maintainer asks for this review as it stands, his words go in args.confirmed."
	for name in repo base head; do
		[ -n "${!name}" ] || refuse "args.$name is missing, so the change this reviewer reads is unknown: pass it. $lift"
	done
	listed=$(git -C "$tree" -c core.quotePath=false diff --name-status --no-renames "$base...$head" 2> /dev/null) ||
		refuse "git cannot read $base...$head in $tree: name in args.repo, args.base and args.head a checkout and two commits it holds. $lift"
	listed=$(sed 's/^A\t/+/; s/^D\t/-/; s/^.\t//' <<< "$listed")
	unproved=$(gh_unproved "$github" "$listed")
	[ -n "$unproved" ] ||
		refuse "no file of $base...$head holds it to a review, so it merges on its proof (CONVENTIONS.md, \"Patches and commits\"): launch it with args.reviewer false. $lift"
	others=$(sed 's/^[-+]//' <<< "$listed" | grep -E '\.(sh|js|awk)$|^tools/(.*/)?[^./]+$' |
		grep -vE '^tools/checks/(cases/|(commands|project|hooks)\.sh$)' | grep -vxF -e "$unproved")
	[ -z "$others" ] || refuse "a reviewer of the harness reads the files a proof does not merge in a pull request of their own. Split off:
$others
and keep for the reviewer:
$unproved
$lift"
fi

printf '%s' "$input" | jq -e '(.tool_input.args.issues? // "") == ""' > /dev/null 2>&1 || exit 0

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
printf '%s' "$input" | jq -j '.tool_input.args.body // ""' > "$tmp/body" 2> /dev/null
printf '%s' "$input" | jq -j '.tool_input.args.title // ""' > "$tmp/title" 2> /dev/null
[ -s "$tmp/body" ] || [ -s "$tmp/title" ] || exit 0

files=()
commits=
if [ -n "$base" ] && [ -n "$head" ]; then
	mapfile -d '' -t files < <(git -C "$tree" diff -z --name-only --no-renames "$base...$head" 2> /dev/null)
	commits=$(git -C "$tree" log --format=%s "$base..$head" 2> /dev/null)
fi

# a text of one of the reader's cases: the body under a case's front matter, the title its front matter gives
cases=$dir/../../.agents/agents/cases/harness-body-reader
held() {
	local file
	for file in "$cases"/*.md; do
		case $1 in
		body) [ "$(awk 'NR == 1 && /^---$/ { fm = 1; next } fm && /^---$/ { fm = 0; next } !fm' "$file")" = "$(< "$tmp/body")" ] && return 0 ;;
		title) [ "$(sed -n 's/^title: "\(.*\)"$/\1/p' "$file" | head -n 1)" = "$(< "$tmp/title")" ] && return 0 ;;
		esac
	done
	return 1
}

findings=
if [ -s "$tmp/body" ] && ! held body; then
	findings+=$(cd "$tree" 2> /dev/null; bash "$dir/pr-body.sh" "$tmp/body" "${files[@]}")
fi
if [ -s "$tmp/title" ] && ! held title; then
	findings+=$(cd "$tree" 2> /dev/null; TITLE_COMMITS=$commits bash "$dir/title.sh" "$(< "$tmp/title")")
fi
[ -n "$findings" ] || exit 0

echo "review-body-guard: the reader of this launch would pass a text the post guard refuses:" >&2
echo "${findings//$tmp\/body/args.body}" >&2
echo "review-body-guard: fix the body or the title in the arguments and launch again." >&2
exit 2

