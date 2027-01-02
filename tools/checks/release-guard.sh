#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: the session publishes no release by a command of its own, so this blocks
# (exit 2) a gh write that publishes one: gh release create or new with no --draft, gh release edit
# --draft=false, a gh api write to repos/<owner>/<repo>/releases that does not say draft true, and one to
# releases/<id> that says a draft other than true, the writes gh and GitHub's REST API publish by. A harness,
# a repository of the harness's own name, publishes a release by the push of its tag (write/release-tag.sh).
# A release of a repository that is neither a harness nor a judged one, whose harness.conf on its default
# branch says judged=yes, or a line of $HARNESS_JUDGED names where it has no judged key (gh_judged), passes
# under RELEASE_OK=1, an assignment before the write (marked, commands.sh), set when the maintainer ordered
# that release; silent (exit 0) on every other command.
# A write spelled by curl, a GraphQL mutation, a repository's id, GH_REPO or a word the shell expands that
# the command does not itself assign is pr-body-guard.sh's to refuse.
#
# Read too by tools/write/release-publish.sh, which hands it the gh write that publishes a draft release
# as an input that names no hook event, and runs that write only where this exits 0: only when the draft carries
# the tag the write names, a v<major>.<minor>[.<patch>] no ref of the repository holds yet, and is cut on a full
# SHA of the repository's default branch whose workflow runs, where it has any, all passed (the release skill,
# step 5). It asks for no agent-review status. A judged repository that is no harness publishes so with no order.
# Another project's release publishes only with its order, a passage the file $RELEASE_ORDER names: it names a
# release or the tag, and stands in the AGENTS.md of the default branch, or in a message the maintainer typed
# since the newest release. What the passage orders is not read: the session reads it before it names it.
# A harness whose Actions starts no job publishes this way too,
# only as the next version, cut on a commit with no workflow run that carries the agent-review status and a comment
# that holds the line its gate key matches, a line a gate key of none does not ask for and a key left out refuses,
# and, for a minor or a major version, a comment that holds the line its suite key matches, which a suite key of none
# or left out refuses (gh_gated).
# Blocks (exit 2) such a write otherwise, or where GitHub, asked with the credential the command carries, does not
# answer.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# a cheap bail on the command's words; the command itself decides below
case "$(command_words "$input")" in
	*"gh api"*releases*|*releases*"gh api"*|*"gh release "*|*"gh -"*) ;;
	*) exit 0 ;;
esac

# the values the gh release write <post> gives --draft, a line each, true where -d or --draft stands alone;
# fails where gh only prints its help
switched() {
	printf '%s\n' "$1" | awk "$GH_VALUED"'
	{
		split($0, W, " ")
		for (i = 4; i <= NF; i++)
			if ($i == "-d" || $i == "--draft")
				print "true"
			else if (match($i, /^(-d|--draft)=/))
				print substr($i, RLENGTH + 1)
			else if ($i == "--help")
				exit 1
			else if (valued(1, $i))
				i++
	}'
}

# whether the gh write <post> publishes a release: one that creates it unless it says draft true, and one
# that updates it where it says a draft that is not true
publishes() {
	local noun what said file json=unset create=
	read -r _ noun what _ <<< "$1"
	case "$noun $what" in "release create"|"release new"|api\ */releases) create=1 ;; esac
	if [ "$noun" = api ]; then
		said=$(gh_field "$1" draft)
		file=$(gh_body "$1" | sed -n 's/^input //p' | tail -n 1)
		if [ -n "$file" ]; then
			json=$([ -f "$file" ] && jq -r 'if has("draft") then .draft | tostring else "unset" end' "$file" 2> /dev/null)
			json=${json:-unreadable}
			# beside --input gh sends the fields in the query string, so the JSON alone creates a draft
			[ -z "$create" ] || said=
		fi
	else
		said=$(switched "$1") || return 1
	fi
	[ "$json" = unset ] || said+=${said:+$'\n'}$json
	[ -n "$said" ] || { [ -n "$create" ]; return; }
	grep -qvxF true <<< "$said"
}

# words, so that a repository or an id a variable of the command holds reads as its value
writes=$(gh_writes "$(gh_commands "$input" words)" 'release (create|new|edit)' '^repos/[^/]+/[^/]+/releases(/[0-9]+)?$')
publishing=$(while IFS= read -r write; do
	[ -n "$write" ] && publishes "$write" && printf '%s\n' "$write"
done <<< "$writes")
[ -n "$publishing" ] || exit 0

# an input that names no hook event is the one a write route hands its guard
if ! jq -e 'has("hook_event_name") | not' <<< "$input" > /dev/null 2>&1; then
	ordered=
	marked RELEASE_OK '^([^ ]*/)?gh (release (create|new|edit)|api repos/[^/ ]+/[^/ ]+/releases(/[0-9]+)?)( |$)' "$input" &&
		ordered=1
	while IFS= read -r publish; do
		repo=$(gh_target "$publish" "$input")
		if [ -n "$ordered" ] && ! gh_harness "$repo"; then
			declared=$(GH_TOKEN=$(gh_token "$input") gh_declared "$repo") ||
				{ echo "release-guard: the lookup of the harness.conf $repo declares by failed, so RELEASE_OK=1 lifts nothing: run the write again once GitHub answers." >&2; exit 2; }
			! gh_judged "$repo" "$declared" && continue
		fi
		echo "release-guard: this write publishes a release. A harness's is published by the push of its tag, through tools/write.sh release-tag, or, where its Actions starts no job, through tools/write.sh release-publish, and a judged repository's through tools/write.sh release-publish (the release skill); another's takes RELEASE_OK=1 as a prefix of the write, where the maintainer ordered that release. A draft passes: gh release create --draft, or a POST whose JSON, written by a command of its own, says draft true." >&2
		exit 2
	done <<< "$publishing"
	exit 0
fi

refuse() {
	echo "release-guard: $1. The session publishes this way only a release cut on a commit of the trunk whose workflow runs, where it has any, all passed: a judged repository's, another project's that is ordered (the release skill, step 5) or a harness's whose local gate passed where Actions starts no job." >&2
	exit 2
}

token=$(gh_token "$input")
# gh prints the body of an error where the answer would be, so an answer is printed only where gh
# succeeded, and the error it prints on stderr says why one failed
github() {
	local answer
	answer=$(GH_TOKEN=$token gh api "$@") && printf '%s' "$answer"
}

# refuses the release <tag> of the harness <repo>, cut on the commit <sha> with no workflow run, unless <sha> carries
# the agent-review status and a comment that holds the line of the local gate the harness.conf <declared> declares,
# for a <tag> that ends in .0 a comment that holds the line of its suite too, and <tag> is the next version after the
# newest release
ungated() {
	GH_TOKEN=$token gh_reviewed "$1" "$3" || refuse "${3:0:9} carries no agent-review status"
	GH_TOKEN=$token gh_gated "$1" "$3" "$4" || refuse "no comment on ${3:0:9} holds the line of a local gate $1 declares"
	[[ $2 != *.0 ]] || GH_TOKEN=$token gh_gated "$1" "$3" "$4" suite ||
		refuse "no comment on ${3:0:9} holds the line of a suite $1 declares, which $2, a minor or a major release, asks"
	GH_TOKEN=$token GH_REPO=$1 bash "$(dirname "$0")/../release.sh" next "$2" "$3" || refuse "$2 is not the next release of $1"
}

ordered() {
	local order since plain='def plain: gsub("[[:space:]]+"; " ") | ltrimstr(" ") | rtrimstr(" ");'
	order=$(cat -- "$RELEASE_ORDER" 2> /dev/null)
	jq -ne --arg order "$order" --arg tag "$2" '$order | ascii_downcase | contains("release") or contains($tag)' > /dev/null || return
	GH_TOKEN=$token gh_file "$1" AGENTS.md |
		jq -Rse --arg order "$order" "$plain"' plain | contains($order | plain)' > /dev/null && return
	# a typed order covers one release, so a message older than the newest release orders none
	since=$(github "repos/$1/releases?per_page=100" --jq '[.[].published_at | strings] | max // ""') || return
	typed | jq -ne --arg order "$order" --arg since "$since" \
		"$plain"' any(inputs; .at > $since and (.text | plain | contains($order | plain)))' > /dev/null
}

while IFS= read -r publish; do
	[ "$(printf '%s' "$publish" | awk '{ print $2 }')" = api ] || refuse "a release is published through gh api, as tools/write/release-publish.sh writes it"
	repo=$(gh_repo "$publish")
	id=$(printf '%s\n' "$publish" | grep -oE 'releases/[0-9]+' | head -n 1)
	tag=$(gh_field "$publish" tag_name)
	[[ $tag =~ ^v[0-9]+(\.[0-9]+){1,2}$ ]] || refuse "the write names ${tag:+the tag $tag, }no v<major>.<minor>[.<patch>] tag"
	declared=$(GH_TOKEN=$token gh_declared "$repo") || refuse "the lookup of the harness.conf $repo declares by failed"
	gh_harness "$repo" || gh_judged "$repo" "$declared" || ordered "$repo" "$tag" ||
		refuse "no order of this release of $repo: release-publish takes, before the token file, a file that holds the passage that orders it, which names a release or $tag, copied from the AGENTS.md $repo holds on its default branch or from a message the maintainer typed since its newest release"

	IFS=$'\t' read -r draft named cut <<< "$(github "repos/$repo/$id" --jq '[.draft, .tag_name, .target_commitish] | @tsv')"
	[ -n "$draft" ] || refuse "the lookup of the release ${id#releases/} of $repo failed"
	[ "$draft" = true ] || refuse "the release ${id#releases/} of $repo is no draft"
	[ "$named" = "$tag" ] || refuse "the draft carries the tag $named, not $tag"
	[[ $cut =~ ^[0-9a-f]{40}$ ]] || refuse "the draft is cut on $cut, not on a full SHA"
	refs=$(github "repos/$repo/git/matching-refs/tags/$tag" --jq '.[].ref') || refuse "the lookup of the tags of $repo failed"
	! printf '%s\n' "$refs" | grep -qxF "refs/tags/$tag" || refuse "$repo already holds the tag $tag"

	GH_TOKEN=$token gh_ontrunk "$repo" "$cut" || refuse "${cut:0:9} is not on the trunk of $repo"
	GH_TOKEN=$token gh_passed "$repo" "$cut"
	case $? in
		0) ! gh_harness "$repo" || refuse "Actions ran on ${cut:0:9} of $repo, a harness, whose release the push of its tag publishes" ;;
		2) ! gh_harness "$repo" || ungated "$repo" "$tag" "$cut" "$declared" ;;
		3) refuse "GitHub did not answer for the workflow runs of ${cut:0:9}" ;;
		*) refuse "the CI of ${cut:0:9} has not passed" ;;
	esac
done <<< "$publishing"

exit 0

