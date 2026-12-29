#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Workflow) hook: blocks (exit 2) a launch of the review-pr skill's review.js whose body or title would
# fail at the post. Silent (exit 0) on every other script. Reads the tool call on stdin; args passed as a string of
# JSON are read as the object it holds.
#
# The reader of review.js passes a body and a title that pr-body.sh and title.sh then fail
# at the post, so the session rewrites the text and spends another run of the reader on it. This runs both checks
# first and prints what they name. The body is read against the files `git diff --name-only --no-renames
# <base>...<head>` names, a renamed one by both its paths, and the title against the subjects of the commits of
# <base>..<head> (title.sh), in the checkout at the project argument's path, where it names one, under the one the
# repo argument gives, or the hook's cwd's where repo is absent. Where that checkout cannot read the change, there
# are no files and no subjects to read against, as pr-body-guard.sh reads a post. A text one of the reader's
# cases holds is let through, since those cases are texts the maintainer refused and the reader is proved on
# failing them (body-read.sh). The body and title of an issue, which args.issues marks, are not read: both checks
# hold the form of a pull request. A body or a title the run returns is not read here, since the prompts of its
# reviewer and its writer hold them to both checks.

input=$(cat)
dir=$(cd "$(dirname "$0")" && pwd)

printf '%s' "$input" | jq -e '(.tool_input.scriptPath // "") | test("(^|/)review-pr/review\\.js$")' > /dev/null 2>&1 || exit 0
input=$(jq -c '.tool_input.args |= (fromjson? // .)' <<< "$input" 2> /dev/null || printf '%s' "$input")

mapfile -t launch < <(printf '%s' "$input" | jq -r '.cwd // "", (.tool_input.args | .repo // "", .project // "",
	.base // "", .head // "")')
repo=${launch[1]} base=${launch[3]} head=${launch[4]}
tree=${repo:-$(git -C "${launch[0]:-.}" rev-parse --show-toplevel 2> /dev/null)}
[ -z "${launch[2]}" ] || tree=$tree/${launch[2]}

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

