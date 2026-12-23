#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: the session publishes no release by a command of its own, so this blocks
# (exit 2) a gh write that publishes one: gh release create or new with no --draft, gh release edit
# --draft=false, a gh api write to repos/<owner>/<repo>/releases that does not say draft true, and one to
# releases/<id> that says a draft other than true, the writes gh and GitHub's REST API publish by. A
# release of a repository that is neither the harness's own nor a judged one, whose harness.conf on its default
# branch says judged=yes, or a line of $HARNESS_JUDGED names where it has no judged key (gh_judged), which the
# route below does not serve, passes under RELEASE_OK=1, an assignment before the write (marked,
# commands.sh), set when the maintainer ordered that release; silent (exit 0) on every other command.
#
# Read too by tools/write/release-publish.sh, which hands it the gh write that publishes a draft release
# as an input that names no hook event, and runs that write only where this exits 0: the session publishes
# a release of the harness's own repository, or of a judged one, only when the
# draft carries the tag the write names, a v<major>.<minor>.<patch> no ref of the repository holds yet,
# and is cut on a full SHA of the repository's default branch whose workflow runs all passed, a
# judged repository passing where it has none, and which carries the agent-review status
# that merge-guard.sh asks of the pin of a bump, in the harness's own (the release skill, step 5). Blocks
# (exit 2) such a write otherwise, or where GitHub, asked with the credential the command carries, does
# not answer.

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
		for (i = 4; i <= NF && $i != "--"; i++)
			if ($i == "-d" || $i == "--draft")
				print "true"
			else if (match($i, /^(-d|--draft)=/))
				print substr($i, RLENGTH + 1)
			else if ($i == "--help")
				exit 1
			# the long options of gh release that take a value and valued does not list
			else if (valued(1, $i) || $i ~ /^--(discussion-category|notes-start-tag|tag|target)$/)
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
		echo "release-guard: this write publishes a release. One of the harness, or of a judged repository, is published through tools/write.sh release-publish (the release skill, step 5), and another's takes RELEASE_OK=1 as a prefix of the write, where the maintainer ordered that release. A draft passes: gh release create --draft, or a POST whose JSON, written by a command of its own, says draft true." >&2
		exit 2
	done <<< "$publishing"
	exit 0
fi

refuse() {
	echo "release-guard: $1. The session publishes only a harness release cut on a reviewed commit of the trunk whose CI passed (the release skill, step 5)." >&2
	exit 2
}

token=$(gh_token "$input")
# gh prints the body of an error where the answer would be, so an answer is printed only where gh
# succeeded, and the error it prints on stderr says why one failed
github() {
	local answer
	answer=$(GH_TOKEN=$token gh api "$@") && printf '%s' "$answer"
}

while IFS= read -r publish; do
	[ "$(printf '%s' "$publish" | awk '{ print $2 }')" = api ] || refuse "a release is published through gh api, as tools/write/release-publish.sh writes it"
	repo=$(gh_repo "$publish")
	id=$(printf '%s\n' "$publish" | grep -oE 'releases/[0-9]+' | head -n 1)
	tag=$(gh_field "$publish" tag_name)
	[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || refuse "the write names ${tag:+the tag $tag, }no v<major>.<minor>.<patch> tag"
	declared=$(GH_TOKEN=$token gh_declared "$repo") || refuse "the lookup of the harness.conf $repo declares by failed"
	judged=false
	! gh_judged "$repo" "$declared" || judged=true
	gh_harness "$repo" || $judged || refuse "$repo is not the harness's own repository nor a judged one"

	IFS=$'\t' read -r draft named cut <<< "$(github "repos/$repo/$id" --jq '[.draft, .tag_name, .target_commitish] | @tsv')"
	[ -n "$draft" ] || refuse "the lookup of the release ${id#releases/} of $repo failed"
	[ "$draft" = true ] || refuse "the release ${id#releases/} of $repo is no draft"
	[ "$named" = "$tag" ] || refuse "the draft carries the tag $named, not $tag"
	[[ $cut =~ ^[0-9a-f]{40}$ ]] || refuse "the draft is cut on $cut, not on a full SHA"
	refs=$(github "repos/$repo/git/matching-refs/tags/$tag" --jq '.[].ref') || refuse "the lookup of the tags of $repo failed"
	! printf '%s\n' "$refs" | grep -qxF "refs/tags/$tag" || refuse "$repo already holds the tag $tag"

	# gh_harness reads the name alone, so a layer over the harness that is judged is read as judged
	own=false
	gh_harness "$repo" && ! $judged && own=true
	GH_TOKEN=$token gh_ontrunk "$repo" "$cut" || refuse "${cut:0:9} is not on the trunk of $repo"
	GH_TOKEN=$token gh_passed "$repo" "$cut" || case $? in
		2) ! $own || refuse "the CI of ${cut:0:9} has not passed" ;;
		3) refuse "GitHub did not answer for the workflow runs of ${cut:0:9}" ;;
		*) refuse "the CI of ${cut:0:9} has not passed" ;;
	esac
	! $own || GH_TOKEN=$token gh_reviewed "$repo" "$cut" || case $? in
		2) refuse "GitHub did not answer for the statuses of ${cut:0:9}" ;;
		*) refuse "${cut:0:9} carries no agent-review status" ;;
	esac
done <<< "$publishing"

exit 0

