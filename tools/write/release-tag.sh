#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Creates the tag <tag> on the commit <sha> of the harness <owner>/<repo>, whose push publishes its release
# through .github/workflows/release.yml, only where <repo> is a harness, <sha> holds that workflow, which GitHub
# reads at the commit of the tag, and release.sh gate, which it runs again, passes the commit, so no tag is left
# on a commit the run's gate refuses or that starts no run. The suite of a minor or a major release runs only in
# that run, so one that fails leaves the tag with no release. The session runs it through tools/write.sh: the auto
# mode classifier refuses a publish the session runs itself. Prints the gate's line and the ref.
#
# Usage: bash tools/write.sh release-tag <owner>/<repo> <tag> <sha> <file that holds the token>

[ $# -eq 4 ] && [[ $1 =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $3 =~ ^[0-9a-f]{40}$ ]] ||
	{ echo "usage: bash tools/write.sh release-tag <owner>/<repo> <tag v<major>.<minor>.<patch>> <full sha> <token file>" >&2; exit 2; }
dir=$(dirname "$(readlink -f "$0")")
. "$dir/../checks/commands.sh"

gh_harness "$1" || { echo "release-tag: $1 is no harness, whose releases alone the push of a tag publishes" >&2; exit 1; }

GH_TOKEN=$(cat "$4" 2> /dev/null)
export GH_TOKEN
workflow=.github/workflows/release.yml
gh api "repos/$1/contents/$workflow?ref=$3" --silent ||
	{ echo "release-tag: GitHub shows no $workflow at $3, whose tag would publish nothing" >&2; exit 1; }
GH_REPO=$1 bash "$dir/../release.sh" gate "$2" "$3" || exit 1
gh api -X POST "repos/$1/git/refs" -f ref="refs/tags/$2" -f sha="$3" --jq .ref

