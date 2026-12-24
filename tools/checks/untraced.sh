#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A failure that comes and goes is read in the journal and named by its mechanism, or carried
# as a hypothesis; "flake" is the word for a symptom nobody read, and a review that uses it
# passes over the host process, NetworkManager for one, that took the test's interface.
# Takes text files, a review body, a comment, a pull request body or a hand-back; prints each
# line that names a failure that way and exits 1, silent otherwise. tools/journal.sh prints the lines of every
# unit around the failing run. pr-body.sh, release-body.sh, review-post-guard.sh and, on an issue body,
# pr-body-guard.sh run it.

status=0
for file in "$@"; do
	hits=$(grep -niE '\bflak(e|y|es|ed|iness)\b' "$file")
	[ -z "$hits" ] && continue
	printf '%s\n' "$hits" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
	echo "$file: names a failure as a flake; read the journal around the failing run (tools/journal.sh) and name the mechanism, or write it as a hypothesis with what was not captured"
	status=1
done
exit $status

