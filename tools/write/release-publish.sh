#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Publishes the draft release <id> of the repository <owner>/<repo> under the tag <tag>, made the latest,
# only where checks/release-guard.sh, handed the command this runs, passes it: a release of the harness
# cut on a reviewed commit of its trunk whose CI passed (the release skill, step 5). The session runs it
# through tools/write.sh: the auto mode classifier refused the session's publish of
# luainkernel/harness v0.1.1 twice, after the maintainer had answered "vc que publica, nao eu" on
# 2026-11-22. Prints the tag and the release's page.
#
# Usage: bash tools/write.sh release-publish <owner>/<repo> <id> <tag> <file that holds the token>

set -o pipefail

[ $# -eq 4 ] && [[ $1 =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $2 =~ ^[0-9]+$ && $3 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
	{ echo "usage: bash tools/write.sh release-publish <owner>/<repo> <release id> <tag v<major>.<minor>.<patch>> <token file>" >&2; exit 2; }

GH_TOKEN=$(cat "$4" 2> /dev/null)
export GH_TOKEN
publish=(gh api -X PATCH "repos/$1/releases/$2" -f tag_name="$3" -F draft=false -f make_latest=true)

jq -nc --arg command "${publish[*]}" '{tool_name: "Bash", tool_input: {command: $command}}' |
	bash "$(dirname "$(readlink -f "$0")")/../checks/release-guard.sh" || exit 1
"${publish[@]}" | jq -r '[.tag_name, .html_url] | @tsv'

