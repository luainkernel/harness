#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The pull requests that wait on the maintainer are listed by tools/prs-render.sh, prs.txt in the directory
# session-dir.sh names, and a reply sends him to none that the list has as not ready. It acts on a <reply> that
# names the path of that prs.txt anywhere, or that asks him to read a pull request. An ask is a sentence that
# names a pull request and says `your review`, `ready for review`, `waits for you` or the like, in Portuguese or
# English, or an item that names one in a list under a line that says so and ends in a colon or is a heading;
# fenced blocks, quoted lines and text in double quotes or backticks are left out of it (unquoted.sh). A sentence
# that denies or puts off the reading asks nothing, as `ainda não está pronta para a sua revisão` and `once CI
# passes it is ready for your review`. Exits 1 and says so where there is no list; where a command of the session
# or of an agent of it pushed or merged after the list was read from GitHub, by the timestamps of <transcript>
# and of its subagents' transcripts; and for each pull request an ask names that the list has as not ready, a
# bare #<N> only where every one of that number is not ready. Silent where the transcript names no session and in
# a project that replaces the decision or the merge convention (project.sh), as one whose sessions merge their own
# pull requests, where none waits on the maintainer.
# Not read: a merge or a push by anyone else (session-prs.sh asks GitHub about the pull requests a file the reply
# names links, where gh has a credential); an ask in other words than these, a number in backticks, and a pull
# request the list does not hold. A sentence that asks him for one and only mentions another of the list is read
# as asking for both.
#
# Usage: bash tools/checks/prs-reply.sh <reply> <transcript>

dir=$(dirname "$(readlink -f "$0")")
. "$dir/project.sh"
project_keeps decision && project_keeps merge || exit 0
. "$dir/unquoted.sh"
. "$dir/commands.sh"
. "$dir/turn.sh"
. "$dir/merges.sh"

reply=$1 transcript=$2
[ -s "$reply" ] && [ -f "$transcript" ] || exit 0
session=$(bash "$dir/session-dir.sh" "$transcript")
[ -n "$session" ] || exit 0

asks='\b(sua|tua) (revis(ã|a)o|leitura|aprova(ç|c)(ã|a)o)\b'
asks+='|\b(para|pra) voc(ê|e) (ler|revisar|aprovar)\b|\bpront[ao]s? (para|pra) (ler|revisar|revis(ã|a)o|leitura)\b'
asks+='|\bvoc(ê|e) (j(á|a) )?pode (ler|revisar|aprovar)\b|\b(revise|leia|aprove)\b'
asks+='|\b(espera|esperam|aguarda|aguardam) (por )?voc(ê|e)'
asks+='|\byour (review|reading|approval)\b|\bfor you to (review|read|approve)\b|\bready (for review|to (review|be reviewed|read))\b'
asks+='|\b(please|you can|you may) (review|read|approve)\b|\b(waits?|waiting) (on|for) you\b'
# a negation before the ask in its clause, or a condition before it in its sentence
denied="(\b(n(ã|a)o|nada|nenhum[ao]?s?|sem|nem|depois|ap(ó|o)s|antes|enquanto|not|nothing|none|never|without|before|after|until)"
denied+="( +[^ .!?;,:[:space:]]+){0,5} +|\b(se|caso|quando|assim que|if|once|when)\b[^"$'\t'"]*)($asks)"

# each sentence, a tab before it and before the tab the line a list item is under
units=$(unquoted "$reply" | awk '
	{ gsub(/\*\*|__/, "") }
	/^[[:space:]]*$/ { next }
	{
		item = /^[[:space:]]*([-*+|]|[0-9]+[.)])[[:space:]]/
		if (!item)
			head = ""
		above = item ? head : ""
		n = 0
		text = $0
		gsub(/[.!?;][*_)]*[[:space:]]+/, "&\n", text)
		n = split(text, part, "\n")
		for (i = 1; i <= n; i++)
			print above "\t" part[i]
		if (!item && (/:[[:space:]]*$/ || /^#+[[:space:]]/))
			head = $0
	}')
# a list item that itself says `não` or `not` asks nothing, whatever the line it is under asks
asked=$(grep -E '#[0-9]|/pull/[0-9]|\bPRs?\b|[Pp]ull [Rr]equests?' <<< "$units" |
	grep -viE $'^[^\t]+\t.*\\b(n(ã|a)o|not)\\b' | sed -nE "h; s/$denied//gI; /$asks/I { g; p; }")
named=$(grep -cF "$session/prs.txt" "$reply")
[ -n "$asked" ] || [ "$named" != 0 ] || exit 0

render="bash tools/prs-render.sh $session <token file>"
state=$session/prs.state
if [ ! -f "$state" ]; then
	echo "$reply: hands him pull requests with no list of them read from GitHub; write it with $render and name $session/prs.txt"
	exit 1
fi

# whether a Bash call of <transcript>, or of an agent of it, pushed or merged after the list was read
since=$(head -n 1 "$state")
moved() {
	{
		echo "$transcript"
		find "${transcript%.jsonl}/subagents" -name '*.jsonl' -newer "$state" 2> /dev/null
	} | while IFS= read -r file; do
		grep -aE 'push|merge' "$file" | grep -a '"tool_use"'
	done | jq -cR --argjson since "$since" 'fromjson? | select(.type == "assistant"
		and ((.timestamp // "" | sub("\\.[0-9]+"; "") | fromdateiso8601?) // 0) > $since)
		| .message.content[]? | select(.type == "tool_use" and .name == "Bash") | {command: .input.command}
		| select(.command // "" | test("push|merge"))' 2> /dev/null |
	while IFS= read -r call; do
		cmds=$(fields "$call")
		[ -z "$(git_pushes "$cmds" .; merge_writes "$cmds")" ] || { echo moved; return; }
	done
}
named=0
if [ -n "$(moved)" ]; then
	echo "$reply: hands him pull requests after a push or a merge the list was not read after; run $render again and read it before the reply"
	named=1
fi

refs=$(grep -oE 'github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/pull/[0-9]+|([A-Za-z0-9_.-]+/)?[A-Za-z0-9_.-]*#[0-9]+' <<< "$asked" |
	sed -E 's#^github\.com/([^/]+/[^/]+)/pull/#\1\##' | tr '[:upper:]' '[:lower:]' | LC_ALL=C sort -u)
[ -z "$refs" ] || awk -F '\t' -v at="$reply" -v list="$session/prs.txt" '
	NR == FNR { if ($0 != "") asked[$0] = 1; next }
	FNR > 1 {
		entry = tolower($2)
		for (ref in asked) {
			tail = ref ~ /\// ? "" : ref ~ /^#/ ? ref : "/" ref
			if (tail == "" ? entry != ref : substr(entry, length(entry) - length(tail) + 1) != tail)
				continue
			if ($1 != "held")
				open[ref] = 1
			else
				why[ref] = $3
		}
	}
	END {
		for (ref in why)
			if (!(ref in open)) {
				printf "%s: asks him to read %s, which %s has as not ready: %s\n", at, ref, list, why[ref]
				found = 1
			}
		if (found)
			print at ": send him to what the list has to read now, or say of each of these that it is not ready and why"
		exit found
	}' <(printf '%s\n' "$refs") "$state" || named=1
exit $named

