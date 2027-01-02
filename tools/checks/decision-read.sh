#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Whether a reader with none of the session's history, the harness-decision-reader agent, tried to refute
# the recommendation of each decision <ID> and could not, or left an objection the session answers. The
# item is the one of <items>, the session's decisions-items.txt: its lines, comments, blank lines and
# `answered:` aside. A decision is read once, and once more only where its question, its options or an
# `over` line, the recommendation the file of the decisions shows, changed after that read: their sum names
# the packet tools/decision-packet.sh writes in read/ beside the items and the reader reads first, so a
# correction of any other line asks for no read. The reads a decision has had are the packets there a run
# answered over, and the one its sum names now even where read/ does not hold it, as after a /rename moved the
# session to another directory. After two it is read no more, and the later read stands for what
# changed since. The reader's runs are those of every
# session of the checkout (reader-runs.sh), and its answer is read reason by reason and not for a last word: a
# reader may conclude that a decision holds whose own lines leave it no gain over one option. A decision is
# refuted where an earlier answer or a rule settles it, where a claim of its ❗ line is false, or where an option
# other than A is left with no gain that holds, a gain already given, one that only keeps a use and a false one
# holding none. One refuted run of a read refutes it. A refuted decision passes once the item carries a
# `checked` line its read did not see, the session's answer, and tools/decisions-render.sh shows the two.
# Prints why each decision does not pass and exits 1; silent otherwise. tools/decisions-render.sh writes nothing
# of an item with no pass, and the Stop hook sends a reply back once, so a decision an outage cannot wait for
# reaches the maintainer in the reply, said unread.
# A run that spends the agent's maxTurns answers nothing, and is no read.
# A change to harness-decision-reader.md runs the reader again over the items of cases/decision-read/ before it
# merges, from a session that holds the definition at the change: every item of items.md is refuted, and the one
# of control.md holds, its packet without the line that names what GitHub says, where its question is answered
# now.
#
# Usage: bash tools/checks/decision-read.sh <items> <session transcript> <ID>...   an empty <items> is the
#        decisions-items.txt of the session's directory (session-dir.sh)
#        bash tools/checks/decision-read.sh --item <items> <ID>   the item, nothing where there is none
#        bash tools/checks/decision-read.sh --sum <items> <ID>   the sum that names its packet
#        bash tools/checks/decision-read.sh --due <items> <session transcript> <ID>   whether a read of it
#        is due; why not, and exit 1, where none is
#        bash tools/checks/decision-read.sh --standing <items> <session transcript> <ID>...   the objection that
#        stands against each and the session's answer, a line each, `<ID><tab><o or a><tab><text>`, in
#        Portuguese, or in English where HARNESS_LANG=en

. "$(dirname "$(readlink -f "$0")")/reader-runs.sh"

reader=harness-decision-reader

# the lines of the item <id> of the file <items>
item() {
	awk -v id="$2." '{ sub(/^[[:space:]]+/, ""); sub(/[[:space:]]+$/, "") }
		/^D[0-9]+\./ { on = $1 == id } on && !/^(#|answered:|$)/' 2> /dev/null < "$1" # awk would read stdin for ""
}

# the item <id> as the reader of <packet> read it
read_item() {
	item <(sed '/^# Where to search$/,$d' "$1" 2> /dev/null) "$2"
}

# the fields of the item on stdin, each on one line, the lines that continue it joined to it
fields() {
	awk 'NR > 1 { printf (/^(D[0-9]+\.|📌|❗|🔎|⏸|[A-Z]\)|over [A-Z]:|checked [^:]*:)/ ? "\n" : " ") }
		{ printf "%s", $0 } END { if (NR) print "" }' | tr -s '[:blank:]' ' '
}

# the sum of the question, the options and the `over` lines of the item <text>, which names its packet
subject_sum() {
	fields <<< "$1" | grep -E '^(D[0-9]+\.|[A-Z]\)|over [A-Z]:)' | sha256sum | cut -c1-16
}

[ "$1" = --item ] && { item "$2" "$3"; exit 0; }
[ "$1" = --sum ] && { text=$(item "$2" "$3"); [ -z "$text" ] || subject_sum "$text"; exit 0; }
mode=read lang=en
case $1 in
--due) mode=due; shift ;;
--standing) mode=standing; [ "$HARNESS_LANG" = en ] || lang=pt; shift ;;
esac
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
	jq -sc --arg packet "$2" --arg rivals "$3" --arg lang "$lang" 'def calls($tool): [.[] | select(.type == "assistant") |
			.message.content[]? | select(.type == "tool_use" and .name == $tool) | .input];
		def t($en; $pt): if $lang == "pt" then $pt else $en end;
		select(any(calls("Read")[]; .file_path // "" | endswith($packet))) |
		(calls("StructuredOutput") | last) as $answer | select($answer.reasons | type == "array") |
		def said: "\(t(.word; {holds: "se sustenta", given: "já dado", kept: "só mantém um uso", false: "falso"}[.word])): \(.claim) (\(.found))";
		[($answer.settled[]? | t("settled already by \(.by): \(.found)"; "já respondida por \(.by): \(.found)")),
		 ($answer.reasons[] | select(.line == "❗" and .word == "false") | "❗ \(said)"),
		 ($rivals | split("")[] as $over | select(any($answer.reasons[]; .line == $over and .word == "holds") | not) |
			t("no gain holds over \($over)"; "nenhum ganho se sustenta sobre \($over)"),
			($answer.reasons[] | select(.line == $over) | "  \(said)"))]' \
		"$1" 2> /dev/null
}

# of the runs that answered over the packet <packet> of the decision <id>, the refutations of the last that
# refutes it, [] where none does; nothing where no run answered over it
read_of() {
	local name=/${1##*/} rivals run
	# a packet read/ does not hold is one of the item as it stands
	rivals=$({ [ -e "$1" ] && read_item "$1" "$2" || item "$items" "$2"; } | sed -nE 's/^([B-Z])\).*/\1/p' | tr -d '\n')
	printf '%s\n' "$runs" | tr '\n' '\0' | xargs -0 -r grep -lsF -- "$name" |
		while IFS= read -r run; do refutations "$run" "$name" "$rivals"; done |
		jq -sc 'select(length > 0) | map(select(. != [])) | last // []'
}

# how the decision <id> stands, its item <text>: sets state to unread, changed, holds or refuted, reads to
# the number it has had and, of a refuted one, found to the refutations and answers to the `checked` lines
# its read did not see
stand() {
	local id=$1 text=$2 packet said sum now latest= current=
	sum=$(subject_sum "$text")
	now=$(dirname "$items")/read/$id-$sum.md
	reads=0 found= answers=
	while IFS= read -r packet; do
		said=$(read_of "$packet" "$id")
		[ -n "$said" ] || continue
		reads=$((reads + 1))
		[ -n "$latest" ] || latest=$packet
		[ "$packet" != "$now" ] || current=$packet
	done < <(ls -t "${now%/*}/$id-"????????????????.md 2> /dev/null; [ -e "$now" ] || echo "$now")
	[ -n "$current" ] || [ $reads -lt 2 ] || current=$latest
	if [ $reads = 0 ]; then
		state=unread
	elif [ -z "$current" ]; then
		state=changed
	else
		found=$(read_of "$current" "$id")
		state=holds
		[ "$found" = "[]" ] && return
		state=refuted
		answers=$(fields <<< "$text" | grep '^checked ' |
			grep -vxF -f <(read_item "$current" "$id" | fields | grep '^checked '))
	fi
}

# every run of the reader, walked once however many decisions the text brings
runs=$(reader_runs "$transcript" "$reader" | cut -f1)
tools=$(dirname "$(dirname "$(readlink -f "$0")")")
status=0
for id; do
	text=$(item "$items" "$id")
	if [ -z "$text" ]; then
		echo "$id: no item $id in ${items:-a decisions-items.txt, the session having no name}: a decision is read as its item, so write it there, in the session's directory, /tmp/session-<name>/"
		status=1
		continue
	fi
	stand "$id" "$text"
	case $mode:$state in
	due:unread | due:changed) ;;
	due:*)
		echo "$id: no other read: a decision is read once, and once more only where its question, its options or an \`over\` line changed after that"
		status=1
		;;
	standing:refuted)
		[ -n "$answers" ] || continue
		jq -r --arg id "$id" '.[] | "\($id)\to\t\(gsub("[\n\r\t]"; " "))"' <<< "$found"
		sed "s/^checked /$id\ta\t/" <<< "$answers"
		;;
	read:unread | read:changed)
		why="no reader has read this decision"
		[ $state = unread ] || why="its question, its options or an \`over\` line changed after its read, so it is read once more"
		echo "$id: $why: run bash $tools/decision-packet.sh ${items%/*} $id <the checkout it is about> <token file>, and launch what it prints; one an outage cannot wait for goes in the reply, said unread, which the Stop hook sends back once"
		status=1
		;;
	read:refuted)
		[ -z "$answers" ] || continue
		again=
		[ $reads -ge 2 ] || again="; where the reader is right, change the question, an option or an \`over\` line, and it is read once more"
		echo "$id: the reader refutes it:"
		jq -r '.[] | "  \(.)"' <<< "$found"
		echo "$id: check what it says and add under the item \`checked <letter or ❗>: <what you checked, with its path and line>\`, which goes to the maintainer beside the objection and asks no other read$again"
		status=1
		;;
	esac
done
exit $status

