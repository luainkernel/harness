#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Reads what a release of <tag> cut on <sha>, a commit of the checkout it runs in, takes from <owner>/<repo>
# before its draft (the release skill, steps 3 to 5), and writes nothing to GitHub. It refuses, exit 1, a <tag>
# that a release, a draft among them, or a ref of the repository carries, and a <sha> that is no commit here,
# then prints
#   the previous tag, that of the latest published release, or that there is none
#   the CI of <sha> as ci-wait.sh reads it, without waiting, and whether every run passed
#   the commits since the previous tag, or all of them, oldest first, each with the pull requests GitHub names
#   for it, then their authors with their counts and the Full Changelog line
# Given the file of the notes, it writes <notes>.json beside it, the JSON of the draft, named
# <the repository's name> <tag>, and prints its path.
# Exits 1 too where GitHub does not answer, whose error gh prints, or the checkout lacks the previous tag.
# Usage: bash tools/release-packet.sh <owner>/<repo> <tag> <sha> <file that holds the token> [<notes file>]

die() { echo "release-packet: $*" >&2; exit 1; }
usage() { echo "usage: $0 <owner>/<repo> <tag> <full sha> <token file> [<notes file>]" >&2; exit 2; }

repo=$1 tag=$2 sha=$3 notes=$5
[[ ($# -eq 4 || $# -eq 5) && $repo =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $sha =~ ^[0-9a-f]{40}$ && -r $4 ]] || usage
git check-ref-format "refs/tags/$tag" || usage
[ $# -eq 4 ] || [ -r "$notes" ] || usage
[ "$(git cat-file -t "$sha" 2> /dev/null)" = commit ] || die "$sha is no commit of this checkout"

GH_TOKEN=$(cat "$4" 2> /dev/null)
export GH_TOKEN
# releases/tags/<tag> answers for no draft, so the releases are listed
releases=$(gh api --paginate "repos/$repo/releases?per_page=100" \
	--jq '.[] | "\(.draft or .prerelease) \(.created_at) \(.tag_name)"') || die "GitHub did not list the releases of $repo"
! cut -d' ' -f3 <<< "$releases" | grep -qxF -- "$tag" || die "a release of $repo carries $tag"
refs=$(gh api "repos/$repo/git/matching-refs/tags/$tag" --jq '.[].ref') || die "GitHub did not answer for the tags of $repo"
! grep -qxF "refs/tags/$tag" <<< "$refs" || die "a ref of $repo carries $tag"

# the latest release as GitHub's releases/latest reads it: no draft nor prerelease, the newest by created_at
previous=$(grep '^false ' <<< "$releases" | sort | tail -n 1 | cut -d' ' -f3)
range=$sha
log=commits/$tag
if [ -n "$previous" ]; then
	git rev-parse -q --verify "refs/tags/$previous^{commit}" > /dev/null ||
		die "the checkout has no tag $previous: git fetch origin tag $previous"
	range=refs/tags/$previous..$sha
	log=compare/$previous...$tag
fi
echo "previous tag: ${previous:-none}"

ci=$(bash "$(dirname "$0")/ci-wait.sh" --once "$repo" "$sha" "$4")
status=$?
[ -n "$ci" ] || die "GitHub did not answer for the CI of $sha"
echo "CI of $sha:"
sed 's/^pending /in progress /' <<< "$ci"
case $status in
0) echo "every run passed" ;;
1) echo "not every run passed" ;;
esac

echo "commits, oldest first:"
while read -r commit short subject; do
	pulls=$(gh api "repos/$repo/commits/$commit/pulls" --jq '.[] | "#\(.number)"') ||
		die "GitHub did not answer for the pull requests of $short"
	pulls=${pulls//$'\n'/ }
	echo "$short $subject (${pulls:-no pull request})"
done < <(git log --reverse --abbrev=9 --format='%H %h %s' "$range")
echo "authors:"
git shortlog -sn "$range"
echo "**Full Changelog**: https://github.com/$repo/$log"

[ $# -eq 5 ] || exit 0
jq -n --arg tag "$tag" --arg sha "$sha" --arg name "${repo#*/} $tag" --rawfile body "$notes" \
	'{tag_name: $tag, target_commitish: $sha, name: $name, body: $body, draft: true}' > "$notes.json" ||
	die "$notes.json was not written"
echo "$notes.json"

