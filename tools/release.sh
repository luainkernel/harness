#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The steps of the release of a harness, each one a command, which .github/workflows/release-call.yml and
# write/release-tag.sh run (the release skill). Each reads the repository of the checkout it runs in, or the one
# GH_REPO names:
#
#   gate <version> <commit>    exits 0 only when <version> is a v<major>.<minor>.<patch>, the next patch, minor or
#                              major one of the newest release where there is one, and <commit> is on master and
#                              past that release, its newest Checks run completed with success and its commit
#                              status agent-review is success. The run is read by the path of its workflow, since
#                              a name can repeat, and by its commit, since it may start on a branch of any name
#   next <version> <commit>    exits 0 only when <version> is the next patch, minor or major one of the newest
#                              release and <commit> past it, where there is one: the check release-guard.sh makes
#                              of a harness's release where no workflow runs
#   facts <commit>             prints, as JSON, what the notes take from outside the commits: the repository; the
#                              previous release, the newest published and not the nearest tag, which gate may have
#                              refused, empty for a first release; the release of luainkernel/harness that <commit>
#                              mounts where its .gitmodules names it, empty where it mounts none; the authors of
#                              the commits since the previous release, with the GitHub login of each; and the open
#                              issues labelled `severity: high`
#   notes <version> <commit> <facts file>
#                              prints the notes, which git-cliff renders with the cliff.toml of the tree that
#                              holds this script, never one of the checkout
#
# gate, next and facts read GitHub through gh, and run no code of <commit>: a workflow hands them the token of gh
# in GH_TOKEN, and a person the file that holds it, <token file>. notes runs git-cliff, which needs no
# credential. Exits 1 where a check of gate or next fails, GitHub does not answer, <commit> mounts no release of
# luainkernel/harness or the checkout lacks a commit the notes read, and 2 on a bad argument.
#
# Usage: bash tools/release.sh gate <version> <commit> [<token file>]
#        bash tools/release.sh next <version> <commit> [<token file>]
#        bash tools/release.sh facts <commit> [<token file>]
#        bash tools/release.sh notes <version> <commit> <facts file>

set -euo pipefail

HARNESS=luainkernel/harness

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"

refuse() {
	echo "release: $1" >&2
	exit 1
}

# the newest release, the highest version published, or nothing before the first
newest_release() {
	gh api --paginate 'repos/{owner}/{repo}/releases?per_page=100' --jq '.[] | select(.draft | not) | .tag_name' |
		sort -V | tail -n 1 || refuse "GitHub did not answer for the releases"
}

# how GitHub places <commit> against <base>: ahead, behind, identical or diverged
placed() {
	gh api "repos/{owner}/{repo}/compare/$1...$2" --jq .status ||
		refuse "GitHub did not answer for the place of $2 on $1"
}

# refuses a <version> that is not next after the newest release, and a <commit> that is not past it: the
# publish makes the release the latest, which the mounts follow
next() {
	local version=$1 commit=$2 newest major minor patch place
	newest=$(newest_release) || exit 1
	[ -n "$newest" ] || return 0
	IFS=. read -r major minor patch <<< "${newest#v}"
	case $version in
	"v$major.$minor.$((patch + 1))" | "v$major.$((minor + 1)).0" | "v$((major + 1)).0.0") ;;
	*) refuse "$version is not the next patch, minor or major version after $newest, the newest release" ;;
	esac
	place=$(placed "$newest" "$commit") || exit 1
	[ "$place" = ahead ] || refuse "$commit is not past $newest, the newest release"
}

gate() {
	local version=$1 commit=$2 place run review
	[[ $version =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || refuse "$version is no v<major>.<minor>.<patch>"

	place=$(placed master "$commit") || exit 1
	[[ $place = identical || $place = behind ]] || refuse "$commit is not on master"
	next "$version" "$commit"

	run=$(gh api "repos/{owner}/{repo}/actions/workflows/checks.yml/runs?head_sha=$commit&per_page=100" \
		--jq '.workflow_runs | max_by(.created_at) // empty | "\(.status) \(.conclusion)"') ||
		refuse "GitHub did not answer for the Checks run of $commit"
	[ "$run" = "completed success" ] || refuse "the newest Checks run of $commit is ${run:-absent}, not completed success"

	review=$(gh api "repos/{owner}/{repo}/commits/$commit/status?per_page=100" \
		--jq '.statuses[] | select(.context == "agent-review") | .state') ||
		refuse "GitHub did not answer for the commit statuses of $commit"
	[ "$review" = success ] || refuse "the commit status agent-review of $commit is ${review:-absent}, not success"

	echo "release: $version may be cut on $commit"
}

facts() {
	local commit=$1 repository previous path pin='' mount='' list authors issues
	repository=$(gh api 'repos/{owner}/{repo}' --jq .full_name) ||
		refuse "GitHub did not answer for the repository of this checkout"
	previous=$(newest_release) || exit 1
	list="commits?sha=$commit&per_page=100"
	[ -z "$previous" ] || list="compare/$previous...$commit?per_page=100"

	if path=$(gitmodules_path "$HARNESS" --blob "$commit:.gitmodules"); then
		pin=$(git ls-tree "$commit" "$path" | awk '$1 == "160000" { print $3 }')
	fi
	if [ -n "$pin" ]; then
		# an annotated tag is listed twice, the second time as <tag>^{} with its commit
		mount=$(git ls-remote "https://github.com/$HARNESS.git" 'refs/tags/v*' | awk -v pin="$pin" '
			$1 == pin { sub("^refs/tags/", "", $2); sub(/\^\{\}$/, "", $2); tag = $2 }
			END { print tag }') || refuse "the tags of $HARNESS cannot be read"
		[ -n "$mount" ] || refuse "$commit mounts $HARNESS at $pin, which is no release of it"
	fi

	# compare holds its commits under .commits, and the list of commits is the list itself
	authors=$(gh api --paginate "repos/$repository/$list" \
		--jq '(.commits? // .)[] | {name: .commit.author.name, login: .author.login}' |
		jq -s 'group_by(.login // .name) | sort_by(-length) | map(.[0])') ||
		refuse "GitHub did not answer for the commits of the release"
	issues=$(gh api --paginate "repos/$repository/issues?state=open&labels=severity:%20high&per_page=100" \
		--jq '.[] | select(.pull_request | not) | {number, title}' | jq -s .) ||
		refuse "GitHub did not answer for the open issues"

	jq -n --arg repository "$repository" --arg previous "$previous" --arg mount "$mount" \
		--argjson contributors "$authors" --argjson known_issues "$issues" \
		'{$repository, $previous, $mount, $contributors, $known_issues}'
}

# the facts reach the template as the `extra` of the release, which git-cliff leaves to the one who
# edits its context
notes() {
	local version=$1 commit facts=$3 previous config
	config=$(dirname "$0")/../cliff.toml
	# git-cliff reads a range with no .. as a full SHA, and walks to the root from it
	commit=$(git rev-parse --verify "$2^{commit}") || refuse "$2 is no commit"
	previous=$(jq -r .previous "$facts")
	# a tag of the range that no release was published for would split the notes in two
	git-cliff --offline --config "$config" --tag-pattern "^$version\$" --tag "$version" \
		--context "${previous:+$previous..}$commit" |
		jq --slurpfile facts "$facts" '.[0].extra = $facts[0]' |
		git-cliff --offline --config "$config" --from-context -
}

case "${1:-} $#" in
"gate 3" | "next 3" | "facts 2" | "notes 4") "$@" ;;
"gate 4" | "next 4" | "facts 3") project_token "${!#}"; "${@:1:$#-1}" ;;
*) sed -n 's/^# \(Usage: .*\)/\1/p; s/^#  \( *bash .*\)/ \1/p' "$0" >&2; exit 2 ;;
esac

