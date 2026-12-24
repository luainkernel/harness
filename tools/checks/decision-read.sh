#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Whether a reader with none of the session's history, the harness-decision-reader agent, tried to refute
# the recommendation of each decision <ID> and could not. What the pass covers is the item of <items>,
# the session's decisions-items.txt, as it stands: its lines, comments, blank lines and `answered:` aside,
# whose sum names the packet tools/decision-packet.sh writes and the reader reads first, so an item edited
# after the read is one nobody read, and one unchanged is not read again. The reader's runs are those of
# every session of the checkout (reader-runs.sh), and its answer is read reason by reason and not for a
# last word: a reader may conclude that a decision holds whose own lines leave it no gain over one option. A
# decision is refuted where an earlier answer or a rule settles it, where a
# claim of its ❗ line is false, or where an option other than A is left with no gain that holds, a gain
# already given, one that only keeps a use and a false one holding none. One refuted run of an item
# refutes it: the session answers a reader it finds wrong with a `checked` line in the item, which the
# next one reads with the rest. Prints why each decision does not pass and exits 1; silent otherwise.
# tools/decisions-render.sh writes nothing of an item with no pass, and the Stop hook sends a reply back once, so
# a decision an outage cannot wait for reaches the maintainer in the reply, said unread. A run that spends the
# agent's maxTurns answers nothing, and its item stays unread.
# A change to harness-decision-reader.md runs the reader again over the items of cases/decision-read/ before it
# merges, from a session that holds the definition at the change: every item of items.md is refuted, and the one
# of control.md holds, its packet without the line that names what GitHub says, where its question is answered
# now.
#
# Usage: bash tools/checks/decision-read.sh <items> <session transcript> <ID>...   an empty <items> is the
#        decisions-items.txt of the session's directory (session-dir.sh)
#        bash tools/checks/decision-read.sh --item <items> <ID>   the item as a pass covers it, nothing where none is

. "$(dirname "$(readlink -f "$0")")/reader-runs.sh"

reader=harness-decision-reader

# the lines of the item <id> of the file <items>
item() {
	awk -v id="$2." '{ sub(/^[[:space:]]+/, ""); sub(/[[:space:]]+$/, "") }
		/^D[0-9]+\./ { on = $1 == id } on && !/^(#|answered:|$)/' 2> /dev/null < "$1" # awk would read stdin for ""
}

[ "$1" = --item ] && { item "$2" "$3"; exit 0; }
items=$1 transcript=$2
shift 2
if [ -z "$items" ]; then
	session=$(bash "$(dirname "$(readlink -f "$0")")/session-dir.sh" "$transcript")
	items=${session:+$session/decisions-items.txt}
fi

# of a run of the reader, the reasons of its answer that refute the item whose other options are <rivals>, a
# JSON array of lines, empty where it holds; nothing where the run did not read the packet <packet> or
# answered nothing
refutations() {
	jq -sc --arg packet "$2" --arg rivals "$3" 'def calls($tool): [.[] | select(.type == "assistant") |
			.message.content[]? | select(.type == "tool_use" and .name == $tool) | .input];
		select(any(calls("Read")[]; .file_path // "" | endswith($packet))) |
		(calls("StructuredOutput") | last) as $answer | select($answer.reasons | type == "array") |
		def said: "\(.word): \(.claim) (\(.found))";
		[($answer.settled[]? | "settled already by \(.by): \(.found)"),
		 ($answer.reasons[] | select(.line == "❗" and .word == "false") | "❗ \(said)"),
		 ($rivals | split("")[] as $over | select(any($answer.reasons[]; .line == $over and .word == "holds") | not) |
			"no gain holds over \($over)", ($answer.reasons[] | select(.line == $over) | "  \(said)"))]' \
		"$1" 2> /dev/null
}

# every run of the reader, walked once however many decisions the text brings
runs=$(reader_runs "$transcript" "$reader" | cut -f1)
status=0
for id; do
	text=$(item "$items" "$id")
	if [ -z "$text" ]; then
		echo "$id: no item $id in ${items:-a decisions-items.txt, the session having no name}: a decision is read as its item, so write it there, in the session's directory, /tmp/session-<name>/"
		status=1
		continue
	fi
	sum=$(printf '%s\n' "$text" | sha256sum | cut -c1-16)
	rivals=$(printf '%s\n' "$text" | sed -nE 's/^([B-Z])\).*/\1/p' | tr -d '\n')
	passed= refuted=
	while IFS= read -r run; do
		found=$(refutations "$run" "/$id-$sum.md" "$rivals")
		case $found in
		"") ;;
		"[]") passed=1 ;;
		*) refuted=$found ;;
		esac
	done < <(printf '%s\n' "$runs" | tr '\n' '\0' | xargs -0 -r grep -lsF -- "/$id-$sum.md")
	if [ -n "$refuted" ]; then
		echo "$id: the reader refutes it, so it goes back to you and not to the maintainer:"
		jq -r '.[] | "  \(.)"' <<< "$refuted"
		echo "$id: check what it says, fix the item, or, where the reader is wrong, add under it \`checked <letter or ❗>: <what you checked, with its path and line>\`, and read it again"
		status=1
	elif [ -z "$passed" ]; then
		echo "$id: no reader has read this item as it stands: run bash $(dirname "$(dirname "$(readlink -f "$0")")")/decision-packet.sh ${items%/*} $id <the checkout it is about>, and launch what it prints; one an outage cannot wait for goes in the reply, said unread, which the Stop hook sends back once"
		status=1
	fi
done
exit $status

