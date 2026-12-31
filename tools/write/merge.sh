#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Merges the pull request <N> of the repository <owner>/<repo> by rebase, its head named, and only where
# checks/merge-guard.sh, handed the command this runs, passes it: one the maintainer approved, a harness pull
# request whose head a review passed or a proof names, one of tests, documentation and added specs whose head a review
# passed, whoever opened it, one of a judged repository whose head a comment of the
# session names, and a bump of the mount (the merged skill, sections 0 and 5). The guard compares the text
# of the command to pass an approved one and another account's, so the two change together. The
# command never carries MERGE_OK=1, which the guard reads in the command alone, so nothing the guard
# refuses merges here. The guard is handed no directory, so it reads the session's project in the one this
# runs in, as for a merge the session types: where that project and the repository merged into, on its default
# branch on GitHub, each name merge in their replaces key, the merge is the project's own rule's to give
# and the guard judges nothing of it but, where the repository says newfiles=yes, the new-files status. The
# session runs it through tools/write.sh: the auto mode classifier refuses the session's own merge where no order
# of the maintainer's is in the conversation, as after a /clear. Prints GitHub's answer, whose sha is the commit
# the merge put on the trunk.
#
# Usage: bash tools/write.sh merge <owner>/<repo> <N> <head> <file that holds the token>

[ $# -eq 4 ] && [[ $1 =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $2 =~ ^[0-9]+$ && $3 =~ ^[0-9a-f]{40}$ ]] ||
	{ echo "usage: bash tools/write.sh merge <owner>/<repo> <N> <full head sha> <token file>" >&2; exit 2; }

GH_TOKEN=$(cat "$4" 2> /dev/null)
export GH_TOKEN
merge=(gh api -X PUT "repos/$1/pulls/$2/merge" -f merge_method=rebase -f sha="$3")

jq -nc --arg command "${merge[*]}" '{tool_name: "Bash", tool_input: {command: $command}}' |
	bash "$(dirname "$(readlink -f "$0")")/../checks/merge-guard.sh" || exit 1
"${merge[@]}"

