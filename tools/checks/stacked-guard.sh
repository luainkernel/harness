#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a pull request opened on a base other than the trunk, the branch its
# repository merges into (gh_trunk), opens as a draft, and one moved onto such a base is a draft
# already. GitHub does not merge a draft, and a stacked pull request merged before its base
# goes into the base's branch and not into the trunk. This blocks
# (exit 2) a gh write that creates a pull request on another base without asking for a draft, or
# moves one there that GitHub, asked with the credential the command carries, does not answer is a
# draft; silent (exit 0) on everything else. Reads the command field of the raw hook input through
# commands.sh, as pr-body-guard.sh does, each flag and field as a word of its own and the word an option
# takes as its value none, in the directory the write runs in; a base the --input JSON gives where this cannot read it is unknown, and read as another.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# a cheap bail on the command's words; the command itself decides below
case "$(command_words "$input")" in
	*"gh api"*pulls*|*"gh pr "*|*"gh -"*) ;;
	*) exit 0 ;;
esac

# <writes> with each gh api write's options as gh reads them: a field or the --input one word with its
# value, --raw-field=, --field= or --input=, and each other option dropped with its value, so that no
# value of an option reads as a field or an input
sent() {
	printf '%s\n' "$1" | awk "$GH_VALUED"'
	$2 == "api" {
		split($0, W, " ")
		line = $1 " " $2 " " $3
		for (i = 4; i <= NF; i++)
			if ($i ~ /^(-f|--raw-field)$/)
				line = line " --raw-field=" $(++i)
			else if ($i ~ /^(-F|--field)$/)
				line = line " --field=" $(++i)
			else if ($i == "--input")
				line = line " --input=" $(++i)
			else if (valued(1, $i))
				i++
			else
				line = line " " $i
		$0 = line
	}
	{
		print
	}'
}

cmds=$(gh_commands "$input" words)
creates=$(sent "$(gh_writes "$cmds" 'pr (create|new)' '^repos/[^/]+/[^/]+/pulls$')")
moves=$(sent "$(gh_writes "$cmds" 'pr edit' '^repos/[^/]+/[^/]+/pulls/[0-9]+$')")
[ -n "$creates$moves" ] || exit 0

# whether the create <write> asks for a draft: --draft or -d on gh pr, past each option's value,
# draft=true in the JSON gh api sends, which takes the fields beside it to the query string, or a
# draft=true field
draft() {
	local body
	if [ "$(printf '%s' "$1" | awk '{ print $2 }')" = pr ]; then
		printf '%s' "$1" | awk "$GH_VALUED"'
		{
			split($0, W, " ")
			for (i = 3; i <= NF; i++)
				if ($i ~ /^(--draft|-d)$/)
					exit 0
				else if (valued(1, $i))
					i++
			exit 1
		}'
		return
	fi
	body=$(gh_body "$1")
	if [ "${body%% *}" = input ]; then
		[ "$(jq -r '.draft' "${body#* }" 2> /dev/null)" = true ]
	else
		[ "$(gh_field "$1" draft)" = true ]
	fi
}

# the base of the write <post> on the trunk <trunk>, or ?, which is no branch name, where gh sends the JSON
# of an --input that is no object this reads: a missing or empty file, stdin, a process substitution or
# a path opening with ~, which the shell expands where it is unquoted
based() {
	local base body
	read -r base _ <<< "$(gh_named "$1" "$2")"
	body=$(gh_body "$1")
	if [ "${body%% *}" = input ]; then
		case ${body#* } in
		'~'*) base='?' ;;
		*) [ "$(jq -r type "${body#* }" 2> /dev/null)" = object ] || base='?' ;;
		esac
	fi
	printf '%s\n' "$base"
}

# what a refusal of a base ? adds
unknown() {
	[ "$1" != '?' ] || echo " Its --input is no JSON object this reads, so its base is unknown: write the JSON to a file and pass its path."
}

while IFS= read -r move; do
	trunk=$(gh_trunk "$input" "$move")
	base=$(based "$move" "$trunk")
	[ "$base" = "$trunk" ] && continue
	repo=$(gh_repo "$move")
	case "$(printf '%s' "$move" | awk '{ print $2 }')" in
	pr)
		number=$(printf '%s' "$move" | awk "$GH_VALUED"'{ split($0, W, " "); for (i = 3; i <= NF; i++) if (valued(1, $i)) i++; else if ($i ~ /^(#|.*\/pull\/)?[0-9]+$/) { sub(/.*[#\/]/, "", $i); print $i; exit } }')
		;;
	*)
		number=$(gh_number "$move")
		;;
	esac
	[ -n "$number" ] && [ "$(cd "$(gh_cwd "$input" "$move")" 2> /dev/null && GH_TOKEN=$(gh_token "$input") gh api "repos/${repo:-{owner\}/{repo\}}/pulls/$number" --jq .draft 2>/dev/null)" = true ] && continue
	echo "stacked-guard: a pull request moved onto $base, not $trunk, is a draft first (gh pr ready --undo <number>): GitHub will not merge a draft before its base, and the merged skill marks it ready when it retargets it.$(unknown "$base")" >&2
	exit 2
done <<< "$moves"

while IFS= read -r create; do
	trunk=$(gh_trunk "$input" "$create")
	base=$(based "$create" "$trunk")
	[ "$base" = "$trunk" ] || draft "$create" && continue
	echo "stacked-guard: a pull request on $base, not $trunk, opens as a draft (-F draft=true, \"draft\": true in the --input JSON, or --draft): GitHub will not merge a draft before its base, and the merged skill marks it ready when it retargets it.$(unknown "$base")" >&2
	exit 2
done <<< "$creates"

exit 0

