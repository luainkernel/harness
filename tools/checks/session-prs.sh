#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A file that lists pull requests for the maintainer is read against GitHub as it is handed to him, since
# he picks what to review from it. Reads each /tmp/session-<name>/<subject>.txt that <reply> names, but
# decisions.txt, whose text its render and its reader hold, and in it each paragraph that links a pull
# request, https://github.com/<owner>/<repo>/pull/<N>. Names a pull request that is merged or closed where
# its paragraph does not say so, and one whose paragraph gives a head, "head <SHA>", that is not the one
# GitHub has, and exits 1. A pull request with no link is not read, nor is what the text says of one, what it
# blocks or what waits for it. GitHub is asked once, through gh, with the credential gh has, and what it does
# not answer refuses nothing.
#
# Usage: bash tools/checks/session-prs.sh <reply>

reply=$1
[ -s "$reply" ] || exit 0

# a line <file> <owner>/<repo> <N> <ended> <heads> for each pull request a paragraph links, tabs between:
# whether the paragraph says that one ended, 1 or 0, and the heads it gives, a space between two
listed=$(grep -oP '/tmp/session-[^/[:space:]`]+/[^/[:space:]`]+\.txt(?![[:alnum:]_-]|\.[[:alnum:]])' "$reply" |
	LC_ALL=C sort -u | while read -r file; do
	[ "${file##*/}" != decisions.txt ] && [ -f "$file" ] || continue
	awk -v RS= -v OFS='\t' '
		{
			text = tolower($0)
			ended = text ~ /(^|[^a-z])(merged|closed|mergead[ao]|fechad[ao])/
			heads = ""
			for (rest = text; match(rest, /head [0-9a-f]+/); rest = substr(rest, RSTART + RLENGTH))
				if (RLENGTH >= 12)
					heads = heads (heads == "" ? "" : " ") substr(rest, RSTART + 5, RLENGTH - 5)
			for (rest = $0; match(rest, /github\.com\/[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\/pull\/[0-9]+/);) {
				split(substr(rest, RSTART, RLENGTH), part, "/")
				rest = substr(rest, RSTART + RLENGTH)
				print FILENAME, part[2] "/" part[3], part[5], ended, heads
			}
		}' "$file"
done)
[ -n "$listed" ] || exit 0

query=$(cut -f 2,3 <<< "$listed" | sort -u | awk -F '[\t/]' '
	{ printf " p%d: repository(owner: \"%s\", name: \"%s\") { nameWithOwner pullRequest(number: %d) { number state headRefOid } }", NR, $1, $2, $3 }')
answer=$(timeout 20 gh api graphql -f query="{$query }" 2> /dev/null)
state=$(jq -r '.data[]? | select(.pullRequest) | [(.nameWithOwner | ascii_downcase) + "#\(.pullRequest.number)",
	(.pullRequest.state | ascii_downcase), .pullRequest.headRefOid] | @tsv' 2> /dev/null <<< "$answer")
[ -n "$state" ] || exit 0

awk -F '\t' '
	NR == FNR { state[$1] = $2; head[$1] = $3; next }
	{
		id = tolower($2) "#" $3
		if (!(id in state))
			next
		if (state[id] != "open") {
			if ($4 == 0) {
				print $1 ": lists " $2 "#" $3 ", which is " state[id]
				named = 1
			}
			next
		}
		n = split($5, given, " ")
		for (i = 1; i <= n && index(head[id], given[i]) != 1; i++);
		if (n > 0 && i > n) {
			print $1 ": gives " $2 "#" $3 " the head " given[1] ", and GitHub has " substr(head[id], 1, 8)
			named = 1
		}
	}
	END { exit named }' <(printf '%s\n' "$state") <(printf '%s\n' "$listed") && exit 0
echo "a file handed to the maintainer is out of date: read each of its pull requests on GitHub, and its headings, its order and what it says each one blocks against that, and write it again before the reply names it"
exit 1

