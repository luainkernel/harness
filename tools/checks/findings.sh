#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints the issues of the harness a session opened and no one has triaged, for the session named `harness`. That
# one triages them, since nothing else does once the session of <transcript> ends (the implement-issue skill,
# "Launching agents"). The output is a message to send as it is: a first line that opens with the mark
# [harness-findings], then a line with the number and the title of each issue. It prints nothing where there is
# none. The issues are the open ones the account of gh created in the repository of the harness and in the one
# of the project's mount, with no assignee and no `triaged` label. One is the session's where a call in its
# transcript, or in a subagent's, printed the issue's number and the issue was created while that call ran, so
# one the session only read is not listed, nor one opened by the session a /clear ended. One already named in a
# message the session sent under the mark is left out. With --untriaged it prints all of those issues, a line
# each, whichever session opened them and whether or not they were sent. Exits 1 where GitHub does not answer or
# there is no file at <transcript>.
#
# Usage: bash tools/checks/findings.sh <transcript> <token file>
#        bash tools/checks/findings.sh --untriaged <token file>

. "$(dirname "$(readlink -f "$0")")/project.sh"
[ $# -eq 2 ] || { echo "usage: $0 <transcript> | --untriaged, then <token file>" >&2; exit 2; }
project_token "$2"

mark='[harness-findings]'
# the seconds GitHub's clock and this machine's may differ by
slack=5

# a line <owner>/<repo>#<N>, its creation in seconds and its title, tabs between, for each issue the account
# opened in a repository of the harness that no one has taken or triaged
untriaged() {
	local me mount repo answer
	me=$(gh api user --jq .login) || return
	mount=$(project_mount)
	for repo in $({ project_repo "$(harness_root)"; [ -z "$mount" ] || project_repo "$(project_root)/$mount"; } | sort -u); do
		answer=$(gh api "repos/$repo/issues?state=open&assignee=none&creator=$me&per_page=100" --paginate) || return
		printf '%s\n' "$answer" | jq -r --arg repo "$repo" '.[] |
			select((.pull_request | not) and ([.labels[].name] | index("triaged") | not)) |
			["\($repo)#\(.number)", (.created_at | fromdate), .title] | @tsv' || return
	done
}

# a line for each call of the transcripts on stdin, their paths NUL between: C, its id and time, for each
# call, R, its id, time, whether it failed and what it printed, for each result, and S, its id and text, for
# each message under the mark
calls() {
	xargs -0 -r jq -rR --arg mark "$mark" 'fromjson? | . as $entry |
		(.timestamp // empty | sub("\\.[0-9]+"; "") | fromdate) as $at | .message.content? | arrays | .[] |
		if .type == "tool_use" then
			["C", .id, $at],
			(select(.name == "SendMessage") | (.input.message // .input.content // "" | tostring) as $text |
				select($text | startswith($mark)) | ["S", .id, $text])
		elif .type == "tool_result" then
			["R", .tool_use_id, $at,
				(if .is_error == true or ($entry.toolUseResult | objects | .success) == false then 1 else 0 end),
				(.content | if type == "string" then . else map(.text? // "") | join(" ") end)]
		else empty end | @tsv' 2> /dev/null
}

list=$(untriaged) || { echo "findings: GitHub did not answer" >&2; exit 1; }
[ -n "$list" ] || exit 0
if [ "$1" = --untriaged ]; then
	printf '%s\n' "$list" | awk -F '\t' '{ print $1 ": " $3 }'
	exit 0
fi
[ -f "$1" ] || { echo "findings: no transcript at $1" >&2; exit 1; }

{ printf '%s\0' "$1"; find "${1%.jsonl}/subagents" -name '*.jsonl' -print0 2> /dev/null; } | calls |
	LIST=$list awk -F '\t' -v mark="$mark" -v slack="$slack" '
	$1 == "C" { began[$2] = $3 }
	$1 == "S" { text[$2] = $3 }
	$1 == "R" && $2 in text {
		if (!$4)
			for (rest = text[$2]; match(rest, /[A-Za-z0-9._-]+\/[A-Za-z0-9._-]+#[0-9]+/); rest = substr(rest, RSTART + RLENGTH))
				sent[substr(rest, RSTART, RLENGTH)] = 1
		next
	}
	$1 == "R" && $2 in began { n++; from[n] = began[$2]; to[n] = $3; printed[n] = $5 }
	END {
		lines = split(ENVIRON["LIST"], line, "\n")
		for (l = 1; l <= lines; l++) {
			split(line[l], issue, "\t")
			if (issue[1] in sent)
				continue
			number = issue[1]
			sub(/.*#/, "", number)
			for (i = 1; i <= n; i++)
				if (issue[2] >= from[i] - slack && issue[2] <= to[i] + slack &&
				    printed[i] ~ "(^|[^0-9])" number "([^0-9]|$)") {
					if (!found++)
						print mark " Issues of the harness this session opened that no session has triaged: triage each and write its outcome on it (the implement-issue skill, \"Launching agents\")."
					print "- " issue[1] ": " issue[3]
					break
				}
		}
	}'
exit 0

