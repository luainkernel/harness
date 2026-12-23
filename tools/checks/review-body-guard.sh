#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Workflow) hook: the reader of review.js passes a body and a title that pr-body.sh and
# title.sh then fail at the post, so the session rewrote the text and spent another run of the reader
# on it (luainkernel/harness#560). Blocks (exit 2) a launch of the review-pr skill's review.js whose
# body or title argument they fail, printing what they name; silent (exit 0) on every other script and
# on a launch that carries neither. The body is read against the files `git diff --name-only --no-renames
# <base>...<head>` names, a renamed one by both its paths, in the checkout the repo argument gives, the
# harness's own checkout of the project argument's where it names one and the hook's cwd's where repo is
# absent, as review.js takes them, with none where that checkout cannot read the change, as
# pr-body-guard.sh reads a post. A text one of the reader's cases holds is let through, since those cases
# are texts the maintainer refused and the reader is proved on failing them (tools/checks.md). A launch of
# an issue's body, which args.issues marks, passes: both checks hold the form of a pull request.
#
# It blocks too a launch that runs the reviewer, args.reviewer not false, over a change of a repository named
# harness whose every file a proof merges, and one that holds other scripts beside a file no proof merges
# (gh_unproved, commands.sh), naming them to split off: the cases and fixtures, commands.sh, project.sh,
# hooks.sh and Markdown go with such a file. It blocks one whose repo, base or head is missing, or that git
# cannot read in that checkout. args.confirmed, the maintainer's words, lifts these, as it does a launch of
# implement.js. Reads the tool call on stdin.

input=$(cat)
dir=$(cd "$(dirname "$0")" && pwd)

printf '%s' "$input" | jq -e '(.tool_input.scriptPath // "") | test("(^|/)review-pr/review\\.js$")' > /dev/null 2>&1 || exit 0
printf '%s' "$input" | jq -e '(.tool_input.args.issues? // "") == ""' > /dev/null 2>&1 || exit 0
. "$dir/commands.sh"

mapfile -t launch < <(printf '%s' "$input" | jq -r '.cwd // "", (.tool_input.args | .repo // "", .project // "", .base // "", .head // "",
	.github // "", .reviewer != false, (.confirmed | type == "string" and test("\\S")))')
repo=${launch[1]} base=${launch[3]} head=${launch[4]} github=${launch[5]}
tree=${repo:-$(git -C "${launch[0]:-.}" rev-parse --show-toplevel 2> /dev/null)}
[ -z "${launch[2]}" ] || tree=$tree/${launch[2]}

refuse() {
	echo "review-body-guard: $1" >&2
	exit 2
}

# the reviewer of a change of the harness reads what no proof merges, in a pull request of its own
if [ "${launch[6]}" = true ] && [ "${launch[7]}" = false ] && gh_harness "$github"; then
	for name in repo base head; do
		[ -n "${!name}" ] || refuse "args.$name is missing, so the change this reviewer of $github reads is unknown: pass it."
	done
	listed=$(git -C "$tree" -c core.quotePath=false diff --name-status --no-renames "$base...$head" 2> /dev/null) ||
		refuse "git cannot read $base...$head in $tree: pass in args.repo, args.base and args.head a checkout and two commits it holds."
	listed=$(sed 's/^A\t/+/; s/^D\t/-/; s/^[A-Z]\t//' <<< "$listed")
	unproved=$(gh_unproved "$github" "$listed")
	[ -n "$unproved" ] ||
		refuse "no file of $base...$head needs a reviewer, so it merges on its proof (CONVENTIONS.md, \"Patches and commits\"): launch it with args.reviewer false, or, where the maintainer asked for this review, with his words in args.confirmed."
	reviewed=$(cut -f 1 <<< "$unproved")
	others=$(while IFS= read -r file; do
		file=${file#[-+]}
		case $file in
		*.md|tools/checks/cases/*|tools/checks/commands.sh|tools/checks/project.sh|tools/checks/hooks.sh) continue ;;
		*.sh|*.js) ;;
		tools/*.*) continue ;;
		tools/*) ;;
		*) continue ;;
		esac
		grep -qxF -- "$file" <<< "$reviewed" || printf '  %s\n' "$file"
	done <<< "$listed")
	[ -z "$others" ] || refuse "a reviewer of the harness reads only the files no proof merges, in a pull request of their own. Split off:
$others
and review what stays:
$(awk -F '\t' '{ print "  " $1 " needs a reviewer" ($2 == "" ? "" : ", or its cases, " $2) }' <<< "$unproved")
Where the maintainer asked for this review whole, his words go in args.confirmed."
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
printf '%s' "$input" | jq -j '.tool_input.args.body // ""' > "$tmp/body" 2> /dev/null
printf '%s' "$input" | jq -j '.tool_input.args.title // ""' > "$tmp/title" 2> /dev/null
[ -s "$tmp/body" ] || [ -s "$tmp/title" ] || exit 0

files=()
[ -z "$base" ] || [ -z "$head" ] ||
	mapfile -d '' -t files < <(git -C "$tree" diff -z --name-only --no-renames "$base...$head" 2> /dev/null)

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
	findings+=$(cd "$tree" 2> /dev/null; bash "$dir/title.sh" "$(< "$tmp/title")")
fi
[ -n "$findings" ] || exit 0

echo "review-body-guard: the reader of this launch would pass a text the post guard refuses:" >&2
echo "${findings//$tmp\/body/args.body}" >&2
echo "review-body-guard: fix the body or the title in the arguments and launch again." >&2
exit 2

