#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Read by tools/write/release-publish.sh, which hands it as a hook input the gh write that publishes a draft
# release, and runs that write only where this exits 0: the session publishes a release of the harness's
# own repository, or of one a line of $HARNESS_JUDGED names, only when the draft carries the tag the
# write names, a v<major>.<minor>.<patch> no ref of the repository holds yet, and is cut on a full SHA
# of the repository's default branch whose workflow runs all passed, a repository HARNESS_JUDGED names
# passing where it has none, and which carries the agent-review status that merge-guard.sh asks of the
# pin of a bump, in the harness's own (the release skill, step 5). Blocks (exit 2) such a write
# otherwise, or where GitHub, asked with the credential the command carries, does not answer; silent
# (exit 0) on every other command.

input=$(cat)

. "$(dirname "$0")/commands.sh"

cmds=$(commands "$input")
publishes=$(gh_writes "$cmds" 'release edit' '^repos/[^/]+/[^/]+/releases/[0-9]+$')
[ -n "$publishes" ] || exit 0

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
	gh_harness "$repo" || gh_judged "$repo" || refuse "$repo is not the harness's own repository nor one HARNESS_JUDGED names"

	IFS=$'\t' read -r draft named cut <<< "$(github "repos/$repo/$id" --jq '[.draft, .tag_name, .target_commitish] | @tsv')"
	[ -n "$draft" ] || refuse "the lookup of the release ${id#releases/} of $repo failed"
	[ "$draft" = true ] || refuse "the release ${id#releases/} of $repo is no draft"
	[ "$named" = "$tag" ] || refuse "the draft carries the tag $named, not $tag"
	[[ $cut =~ ^[0-9a-f]{40}$ ]] || refuse "the draft is cut on $cut, not on a full SHA"
	refs=$(github "repos/$repo/git/matching-refs/tags/$tag" --jq '.[].ref') || refuse "the lookup of the tags of $repo failed"
	! printf '%s\n' "$refs" | grep -qxF "refs/tags/$tag" || refuse "$repo already holds the tag $tag"

	# gh_harness reads the name alone, so a layer over the harness that HARNESS_JUDGED names is judged
	own=false
	gh_harness "$repo" && ! gh_judged "$repo" && own=true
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
done <<< "$publishes"

exit 0

