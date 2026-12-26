#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A rule the maintainer gives lands in the harness. A correction answered with a paragraph and a note
# does not reach the next session, so the machine records what he says and the turn does not end while
# an entry of the record has no verdict. <directory>, which session-dir.sh names for a session, holds
# the record, orders.txt: an entry is a line "O<n> <date> <time>", his words under it, each behind "> ",
# and the one line the session writes, its verdict: task, task <owner>/<repo>#<N>, question, rule
# <owner>/<repo>#<N>, or rule text <owner>/<repo>#<N>: <reason>. A session with no name has no
# <directory>, "", and keeps its entries under the project's scratch/orders/, by its process, until it
# has one, and its hand-off is held to the open tasks there as a named session's is. Names each entry with no
# verdict; each rule whose pull request is of no repository named harness, is none GitHub shows, closed
# unmerged or, under "rule", changes Markdown alone; a "rule text" line neither <reply> nor an earlier text
# of the session in <transcript> quotes; and a session with no name that holds an entry; and exits 1.
# It adds " [told]" to a "rule text" line once quoted and " [merged]" to a rule merged and passed, which is not read again. GitHub is asked through gh, with the credential gh has, and a call it
# does not answer refuses nothing, and the entry is read again at the next turn.
#
# "task <owner>/<repo>#<N>" is work that goes on past the turn, and holds until the issue closes, when the line
# takes " [closed]": a session that finished the part its hand-off gave it read the whole as done. While the
# issue is open, a hand-off that does not carry that "task <owner>/<repo>#<N>" is named, and so is a reply that
# ends with nothing in flight and has no sentence that gives the issue and what it waits for, unless it ends on
# the clear notice. In flight is what the reply says is in flight, and a workflow or a subagent runs.sh reads: a
# background command is not read, since one that never ends would leave no order held. A session under another
# name, or one after a reboot cleared /tmp, starts its record without those orders, so each run enters in it,
# with no words of his, each "task <owner>/<repo>#<N>" that the hand-off the session continues carries
# (continues, flight.sh) and the record does not hold.
#
# A rule whose pull request is open passes, and handoff-ask.sh names it as one the hand-off carries. The check
# holds that each message has a verdict and not that the verdict is right: whether a message is a rule, or a task
# that the turn finishes, is the session's word. Any file but a .md is one that runs, so a pull request that adds
# a case alone passes. Words of his that reach a turn as a tool's result, an answer to a question tool or the
# reason of a refused call, run no prompt hook and are not recorded.
#
# Usage: bash tools/checks/orders.sh <directory> <reply> <transcript> [<hand-off>]
#        bash tools/checks/orders.sh --record <directory> <message> <transcript>   appends the entry
#        bash tools/checks/orders.sh --carried <directory> [<transcript>]   prints the rules not merged and the
#        tasks not closed

mode=check
case $1 in --record|--carried) mode=${1#--}; shift ;; esac
dir=$1
file=${dir:+$dir/orders.txt}
. "$(dirname "$(readlink -f "$0")")/flight.sh"
. "$(dirname "$(readlink -f "$0")")/unquoted.sh"

# the entries of <file>, a line each: its ID, the line number of its verdict and the verdict, \x1f apart
entries() {
	awk -v sep=$'\x1f' '
	function flush() { if (id != "") print id sep at sep verdict }
	/^O[0-9]+ / { flush(); id = $1; at = 0; verdict = ""; next }
	id != "" && verdict == "" && !/^>/ && NF { at = NR; verdict = $0; gsub(/^[[:space:]]+|[[:space:]]+$/, "", verdict) }
	END { flush() }' < "$1"
}

# the highest number of an entry of <file>
last() {
	awk '/^O[0-9]+ / { n = substr($1, 2) + 0; if (n > max) max = n } END { print max + 0 }' < "$1"
}

# appends the entries of stdin to <file>, numbered after its last, in a file of the owner's alone, since
# a message holds what he pasted in it
append() {
	(umask 077; mkdir -p "${1%/*}" && touch "$1") && chmod 600 "$1" || return
	awk -v n="$(last "$1")" '/^O[0-9]+ / { sub(/^O[0-9]+/, "O" (++n)) } 1' >> "$1"
}

reply=$2 # the message, under --record
transcript=$3
handoff=$4
[ "$mode" != carried ] || transcript=$2
ref='[A-Za-z0-9._-]+/[A-Za-z0-9._-]+#[0-9]+'
held=${CLAUDE_PROJECT_DIR:-.}/scratch/orders/${CLAUDE_PID:-$(basename "$transcript" .jsonl)}.txt
# the entries held while the session had no name move to its file
[ -z "$file" ] || [ ! -s "$held" ] || { append "$file" < "$held" && rm -f "$held"; }

# a task recorded once is not entered again, closed or not
if continues "$transcript"; then
	while read -r task; do
		entries "${file:-$held}" 2> /dev/null | cut -d $'\x1f' -f 3 | grep -qxE "${task//./\\.}( \[closed\])?" ||
			printf 'O0 %s\n%s\n' "$(date '+%F %H:%M')" "$task" | append "${file:-$held}"
	done < <(grep -oE "\btask $ref" "$continued")
fi

unnamed=
[ -n "$file" ] || { unnamed=1 file=$held; }

if [ "$mode" = carried ]; then
	[ -f "$file" ] || exit 0
	rules=$(entries "$file" | awk -F '\x1f' '$3 ~ /^(rule|task) / && $3 !~ /\[(merged|closed)\]$/ {
		sub(/(:| \[).*/, "", $3); printf "%s%s %s", sep, $1, $3; sep = ", " }')
	[ -z "$rules" ] || echo "$file: $rules"
	exit 0
fi

if [ "$mode" = record ]; then
	# every line of his is quoted, so none of them reads as an entry or as a verdict
	grep -q '[^[:space:]]' "$reply" || exit 0
	{ date '+O0 %F %H:%M'; awk '{ print "> " $0 }' < "$reply"; } | append "$file" || exit 0
	[ -n "$unnamed" ] || echo "O$(last "$file") $file"
	exit 0
fi

[ -f "$file" ] || exit 0

named=0
finding() { echo "$file: $*"; named=1; }

mark() { sed -i "${1}s/[[:space:]]*\$/ [$2]/" "$file"; }

# whether <reply>, or a text of the session's in <transcript>, quotes <line>: the reply of a turn sent
# back is read by no Stop, so it is found in the transcript at the next one
told() {
	grep -qF -- "$1" "$reply" && return
	[ -f "$transcript" ] && tac "$transcript" | jq -Rr --unbuffered 'fromjson? |
		select(.type == "assistant" and (.isSidechain | not)) | .message.content[]? |
		select(.type == "text") | .text' 2> /dev/null | grep -qF -- "$1"
}

# the answer of gh api to <arguments>, its error in $error
github() { timeout 10 gh api "$@" 2> "$error"; }

error=$(mktemp) || exit 0
trap 'rm -f "$error"' EXIT
goes_on "$reply" || idle=1

# names the open issue <ref> of the task <id> where the hand-off does not carry its task, or an idle reply its
# wait
held_open() {
	local at="(^|[^A-Za-z0-9._/-])${2//./\\.}([^0-9]|\$)"
	# the session that continues records the task from these words alone
	[ ! -s "$handoff" ] || grep -qE "\btask ${2//./\\.}([^0-9]|\$)" "$handoff" ||
		finding "$1: $2 is open and $handoff does not carry \"task $2\"; write those words in the queue, with all that is left of it, read in the issue, and not only the part under way"
	[ -z "$idle" ] || unquoted "$reply" | awk '{ gsub(/[.!?][*_)]*[[:space:]]+/, "&\n"); print }' |
		grep -E "$at" | affirmed | grep -qiE "$waits" ||
		[ -n "$(bash "$(dirname "$(readlink -f "$0")")/runs.sh" --agents "$transcript")" ] ||
		finding "$1: $2, work he ordered, is open and the reply ends with nothing in flight; read what is left in the issue and take the next step in this turn, or say in one sentence the issue and what it waits for"
}

if [ -n "$unnamed" ]; then
	[ -s "$file" ] || exit 0
	echo "orders: $file holds $(grep -c '^O[0-9]' "$file") message(s) of the maintainer's, and this session has no name to keep their verdicts under: have him name it, /rename, with letters, digits, dots, underscores and hyphens, and the next turn moves them to /tmp/session-<name>/orders.txt"
	# the hand-off alone is held to its tasks: the reply is sent back for the name already
	idle=
	while IFS=$'\x1f' read -r id at verdict; do
		[[ $verdict =~ ^task\ ($ref)$ ]] || continue
		issue=${BASH_REMATCH[1]}
		[ "$(github "repos/${issue%#*}/issues/${issue#*#}" --jq .state)" != open ] || held_open "$id" "$issue"
	done < <(entries "$file")
	exit 1
fi

declare -A open
while IFS=$'\x1f' read -r id at verdict; do
	[[ $verdict == *' [merged]' || $verdict == *' [closed]' ]] && continue
	line=${verdict% \[told\]}
	case $line in
		task|question) continue ;;
		"") finding "$id has no verdict"; continue ;;
	esac
	if [[ $line =~ ^task\ ($ref)$ ]]; then
		issue=${BASH_REMATCH[1]}
		[ -z "${open[$issue]}" ] || continue
		if state=$(github "repos/${issue%#*}/issues/${issue#*#}" --jq .state); then
			[ "$state" != closed ] || { mark "$at" closed; continue; }
			open[$issue]=1
			held_open "$id" "$issue"
		else
			! grep -q 'HTTP 404' "$error" || finding "$id: GitHub shows no issue $issue to gh's credential"
		fi
		continue
	fi
	if [[ $line =~ ^rule\ ($ref)$ ]]; then
		text=
	elif [[ $line =~ ^rule\ text\ ($ref):[[:space:]]*[^[:space:]] ]]; then
		text=1
	else
		finding "$id: \"$line\" is no verdict"
		continue
	fi
	pull=${BASH_REMATCH[1]}
	quoted=1
	if [ -n "$text" ] && [ "$line" = "$verdict" ]; then
		if told "$line"; then
			mark "$at" told
		else
			finding "$id: the reply leaves out a rule held by text alone; quote its line in a code span: $line"
			quoted=
		fi
	fi
	repo=${pull%#*}
	[[ $repo == */harness ]] || { finding "$id: $pull is of no harness repository"; continue; }
	if ! state=$(github "repos/$repo/pulls/${pull#*#}" --jq 'if .merged_at then "merged" else .state end'); then
		! grep -q 'HTTP 404' "$error" || finding "$id: GitHub shows no pull request $pull to gh's credential"
		continue
	fi
	[ "$state" != closed ] || { finding "$id: $pull closed without merging"; continue; }
	if [ -z "$text" ]; then
		files=$(github "repos/$repo/pulls/${pull#*#}/files?per_page=100" --paginate --jq '.[].filename') || continue
		grep -v '\.md$' <<< "$files" | grep -q . || {
			finding "$id: $pull changes only Markdown and no file that runs: name the pull request whose script holds the rule, or write: rule text $pull: <why no script can hold it>"
			continue
		}
	fi
	[ "$state" != merged ] || [ -z "$quoted" ] || mark "$at" merged
done < <(entries "$file")

[ $named -eq 0 ] ||
	echo "$file: under each entry, one line: task, work this turn finishes; task <owner>/<repo>#<N>, work that goes on past it, the issue that holds all of it; question, answered in the reply; rule <owner>/<repo>#<N>, how work is done from then on, with the harness pull request whose script holds it; or rule text <owner>/<repo>#<N>: <why no script can hold it>; an order of his older than this record that still holds enters it through orders.sh --record, in his words"
exit $named

