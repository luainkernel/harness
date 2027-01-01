#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Renders the decisions that wait on the maintainer, decisions.txt in the directory of the session, from
# the items the session keeps in decisions-items.txt there, so a decision costs an edit of its item and
# a run, and its layout, the part of it the maintainer corrected one session after another, is the
# script's and not the session's memory. <directory> is the session's, the
# one tools/checks/session-dir.sh names.
# <directory>/decisions-items.txt holds, for each decision and in the order the maintainer reads them,
# the lines `D<n>. <question>`, `📌 <what it is about>`, `❗ <why it matters>`, `🔎 <kind>: <what reaching the
# defect takes and whether a run reproduced it or only a reading found it, who uses the path in the tree and
# in the known consumers>`, optionally `⏸ <why it stopped>`, an option a line, `A) <the recommended one>`,
# `B) <another>` and so on, in the order they are shown, and `over <letter>: <why the recommended one
# beats it>` for each option but the first; a line that opens with none of them continues the line above
# it, and a line opening with # is a comment.
# `answered: <the answer>` under an item moves it, with its question and the answer, to
# decisions-respondidas.txt, and out of the items, its reads removed from read/. A decision already shown
# keeps its letters, so the recommended option is the first of the items, always `A)`, and a decision
# rewritten with another recommended one takes a new ID. A `checked <letter or ❗>: <what>` line, the
# session's answer to a reader that refuted the item (tools/checks/decision-read.sh), is laid out under the
# recommendation beside the objection it answers, where that one stands, and nowhere otherwise. An item
# whose ID the decisions.txt the last render wrote does not show moves to the top of the items, under the
# lines that open the file, those new in one render in their order: a decision enters at the top, where the
# maintainer reads first, whatever line the session wrote it on, and an item already shown keeps the place
# the session gave it.
# The file is plain text, what the script writes around the items in Portuguese, or in English where the
# machine's environment sets HARNESS_LANG=en: the header with the date, the line he answers by, the legend
# of the marks and the path of the answered ones, then each decision under two blank lines and
# a rule of = above its `D<n>. <question>` line and a rule under it, the body indented three spaces with
# a blank line between its parts and between its options, each option lettered `D<n>A)`, as he answers it,
# wrapped at 78 columns, and the line
# `Recomendo D<n>A, porque sobre B ... e sobre C ...`, whose ID and letter are the item's. Writes
# decisions.sum beside it, which tools/checks/session-files.sh reads to name a decisions.txt written by
# hand.
# Prints each item it cannot lay out, an ID repeated, a missing question, 📌 or ❗, fewer than two options,
# letters that do not run from A, an option with no `over`, and what tools/checks/decision.sh, which it
# runs over the 🔎 line, the options and the recommendation it would write, names, and exits 1 without
# writing a file; exits 2 without a readable decisions-items.txt. Where CLAUDE_CODE_SESSION_ID names a
# session, decision.sh also names an item tools/checks/decision-read.sh does not pass, one no reader read
# among them, whose packet tools/decision-packet.sh writes.
#
# Usage: bash tools/decisions-render.sh <directory>

dir=${1%/}
items=$dir/decisions-items.txt
[ -f "$items" ] && [ -r "$items" ] || { echo "usage: $0 <directory of the session, which holds decisions-items.txt>" >&2; exit 2; }
# a plan on a third party an option carries is refused as in a reply or a body
bash "$(dirname "$(readlink -f "$0")")/checks/own-access.sh" "$items" || exit 1
WIDTH=78
if [ "$HARNESS_LANG" = en ]; then
	title="Decisions: $(date '+%Y-%m-%d, %H:%M')" now=$(date '+%Y-%m-%d %H:%M')
	how='Answer by the ID and the letter' example='e.g.'
	legend='Legend: 📌 what it is about · ❗ why it matters · 🔎 reach and use · ⏸ why it stopped'
	kept='The answered ones are in' none='No open decision.'
	log='Decisions answered, in the order they were answered'
	objected="The reader's objection, which stands:" replied="The session's answer: "
	answer='Answer: ' recommend='Recommendation: ' because=', because ' than='over ' also=' and '
else
	title="Decisões: $(date '+%Y-%m-%d, %Hh%M')" now=$(date '+%d/%m %H:%M')
	how='Responda pelo ID e pela letra' example='ex.:'
	legend='Legenda: 📌 do que se trata · ❗ por que importa · 🔎 alcance e uso · ⏸ por que parou'
	kept='As respondidas ficam em' none='Nenhuma decisão aberta.'
	log='Decisões respondidas, na ordem em que foram respondidas'
	objected='Objeção do leitor, que fica de pé:' replied='Resposta da sessão: '
	answer='Resposta: ' recommend='Recomendo ' because=', porque ' than='sobre ' also=' e '
fi
# the reader of each decision ran in the session, which Claude Code names to each command; outside it there is
# no reader, and decision.sh reads the form alone
. "$(dirname "$(readlink -f "$0")")/checks/reader-runs.sh"
if [ -n "$CLAUDE_CODE_SESSION_ID" ]; then
	export DECISION_TRANSCRIPT=$(session_transcript) DECISION_ITEMS=$items
fi

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

# the IDs the last render showed, each at the head of its question's line; none at a first render
shown=$(grep -oE '^D[0-9]+\.' "$dir/decisions.txt" 2> /dev/null | tr -d . | tr '\n' ' ')
[ -f "$dir/decisions.txt" ] && first=0 || first=1

# the objections that stand, laid out beside their decisions
if [ -n "$DECISION_TRANSCRIPT" ]; then
	bash "$(dirname "$(readlink -f "$0")")/checks/decision-read.sh" --standing "$items" "$DECISION_TRANSCRIPT" \
		$(sed -nE 's/^[[:space:]]*(D[0-9]+)\..*/\1/p' "$items" | sort -u)
fi > "$tmp/standing"

# in the C locale awk reads a byte at a time, as mawk does: a column is a byte that continues none, two for an emoji
LC_ALL=C awk -v items="$items" -v width=$WIDTH -v now="$now" -v out="$tmp" \
	-v shown="$shown" -v firstrender=$first -v answer="$answer" -v recommend="$recommend" \
	-v because="$because" -v than="$than" -v also="$also" \
	-v standing="$tmp/standing" -v objected="$objected" -v replied="$replied" '
	function columns(s,   wide) { wide = gsub(/[\360-\364]|❗|⏸|✅/, "&", s); return length(s) - gsub(/[\200-\277]/, "", s) + wide }
	function rule(   s, i) { for (i = 0; i < width; i++) s = s "="; return s }
	# a continuation stands under the text past the mark or the letter its line opens with, and flat under the line
	function wrap(lead, text, file, flat,   n, w, i, line) {
		n = split(text, w, " ")
		line = lead w[1]
		for (i = 2; i <= n; i++)
			if (columns(line) + 1 + columns(w[i]) > width) {
				print line > file
				line = lead (flat ? "" : "   ") w[i]
			} else
				line = line " " w[i]
		print line > file
	}
	function problem(msg) {
		printf "%s:%d: %s%s\n", items, first, id == "" ? "" : id ": ", msg > "/dev/stderr"
		bad = 1
	}
	function reason(s) { sub(/[.[:space:]]+$/, "", s); return s }
	function field(key, text) { cur = key; f[key] = text }
	function mark(m, key,   text) {
		text = line
		sub("^" m "[[:space:]]*", "", text)
		sub(/^\357\270\217[[:space:]]*/, "", text)
		field(key, text)
	}
	function part(m, key, file) {
		if (f[key] == "")
			return
		wrap("   ", m " " f[key], file)
		print "" > file
	}
	function check(   i, l) {
		if (f["q"] == "") problem("no question")
		if (f["pin"] == "") problem("no 📌 line")
		if (f["why"] == "") problem("no ❗ line")
		if (nopt < 2) problem("fewer than two options")
		for (i = 1; i <= nopt; i++) {
			l = substr("ABCDEFGHIJKLMNOPQRSTUVWXYZ", i, 1)
			if (f["let" i] != l) problem("option " i " is lettered " f["let" i] ", where it takes " l)
			if (i > 1 && f["over" l] == "") problem("no `over " l ":` line, and the recommendation names every other option")
		}
		for (l in over)
			if (index("BCDEFGHIJKLMNOPQRSTUVWXYZ", l) == 0 || index("ABCDEFGHIJKLMNOPQRSTUVWXYZ", l) > nopt)
				problem("`over " l ":` names no option but the first")
	}
	function flush(   o, i, l, why, fresh) {
		if (id == "")
			return
		if (f["answered"] != "") {
			wrap("", id " (" now "): " f["q"], out "/answered")
			wrap("   ", answer f["answered"], out "/answered")
			print "" > out "/answered"
			print id > out "/gone"
		} else {
			fresh = !firstrender && !(id in was)
			if (fresh) {
				sub(/\n+$/, "\n", raw)
				printf "%s\n", raw > out "/new"
			} else
				printf "%s", raw > out "/rest"
			check()
			o = out (fresh ? "/opennew" : "/open")
			print "\n\n" rule() > o
			wrap("", id ". " f["q"], o)
			print rule() "\n" > o
			part("📌", "pin", o)
			part("❗", "why", o)
			part("🔎", "reach", o)
			part("⏸", "stop", o)
			for (i = 1; i <= nopt; i++) {
				wrap("   ", id f["let" i] ") " f["opt" i], o)
				print "" > o
			}
			for (i = 2; i <= nopt; i++) {
				l = f["let" i]
				why = why (why == "" ? "" : also) than l " " reason(f["over" l])
			}
			wrap("   ", recommend id "A" because why ".", o, 1)
			if (id in said) {
				print "" > o
				wrap("   ", objected, o)
				for (i = 1; i <= said[id]; i++)
					if (kind[id, i] == "o")
						# a reason under the option it is given over keeps its indent
						wrap(word[id, i] ~ /^  / ? "     " : "   ", "- " word[id, i], o)
					else {
						print "" > o
						wrap("   ", replied word[id, i], o)
					}
			}
			# what decision.sh reads of a decision: its ID, its merit, its options and its recommendation
			dec = out "/decision-" first
			print id ". " f["q"] "\n" > dec
			if (f["reach"] != "")
				print "🔎 " f["reach"] "\n" > dec
			for (i = 1; i <= nopt; i++)
				print id f["let" i] ") " f["opt" i] > dec
			print "\n" recommend id "A" because why "." > dec
			close(dec)
			print first "\t" id > out "/decisions"
		}
		id = ""
		raw = ""
		nopt = 0
		split("", f)
		split("", over)
	}
	BEGIN {
		n = split(shown, ids, " "); for (i = 1; i <= n; i++) was[ids[i]] = 1
		while ((getline got < standing) > 0) {
			split(got, t, "\t")
			said[t[1]]++
			kind[t[1], said[t[1]]] = t[2]
			word[t[1], said[t[1]]] = t[3]
		}
	}
	{ line = $0; sub(/^[[:space:]]+/, "", line); sub(/[[:space:]]+$/, "", line) }
	line ~ /^D[0-9]+\./ {
		flush()
		id = line
		sub(/\..*/, "", id)
		if (id in seen) { first = NR; problem("the ID is in the items twice") }
		seen[id] = 1
		first = NR
		raw = $0 "\n"
		text = line
		sub(/^D[0-9]+\.[[:space:]]*/, "", text)
		field("q", text)
		next
	}
	id == "" {
		if (line == "" || line ~ /^#/) print $0 > out "/head"
		else { first = NR; problem("a line before any item") }
		next
	}
	{ raw = raw $0 "\n" }
	line == "" || line ~ /^#/ { next }
	line ~ /^📌/ { mark("📌", "pin"); next }
	line ~ /^❗/ { mark("❗", "why"); next }
	line ~ /^🔎/ { mark("🔎", "reach"); next }
	line ~ /^⏸/ { mark("⏸", "stop"); next }
	line ~ /^[A-Z]\)/ {
		nopt++
		f["let" nopt] = substr(line, 1, 1)
		text = substr(line, 3)
		sub(/^[[:space:]]+/, "", text)
		field("opt" nopt, text)
		next
	}
	line ~ /^over [A-Z]:/ {
		text = substr(line, 8)
		sub(/^[[:space:]]+/, "", text)
		over[substr(line, 6, 1)] = 1
		field("over" substr(line, 6, 1), text)
		next
	}
	line ~ /^checked [^:]*:/ { field("checked", line); next }
	line ~ /^answered:/ { sub(/^answered:[[:space:]]*/, "", line); field("answered", line); next }
	{ f[cur] = f[cur] " " line }
	END {
		flush()
		printf "" > out "/rest"
		printf "" > out "/decisions"
		exit bad
	}' "$items" || bad=1

# the check that reads every decision reads each item's, so that a reason it refuses, or a merit it is not
# asked, is refused here
while IFS=$'\t' read -r line id; do
	found=$(bash "$(dirname "$(readlink -f "$0")")/checks/decision.sh" "$tmp/decision-$line") && continue
	printf '%s\n' "$found" | from="$tmp/decision-$line: " to="$items:$line: " id="$id: " awk 'index($0, ENVIRON["from"]) == 1 {
		rest = substr($0, length(ENVIRON["from"]) + 1); sub("^" ENVIRON["id"], "", rest); print ENVIRON["to"] ENVIRON["id"] rest }'
	bad=1
done < "$tmp/decisions"
[ -z "$bad" ] || exit 1

answered=$dir/decisions-respondidas.txt
# the items new in this render open the decisions, as they open the items below
if [ -s "$tmp/new" ]; then
	cat "$tmp/opennew" "$tmp/open" > "$tmp/all" 2> /dev/null
	mv "$tmp/all" "$tmp/open"
fi
open=$(grep -m 1 -oE '^D[0-9]+' "$tmp/open" 2> /dev/null)
{
	echo "$title"
	echo
	echo "$how${open:+ ($example ${open}A)}."
	echo
	echo "$legend"
	echo
	echo "$kept $answered."
	if [ -s "$tmp/open" ]; then
		cat "$tmp/open"
	else
		echo
		echo "$none"
	fi
} > "$dir/decisions.txt"

if [ -s "$tmp/answered" ]; then
	[ -f "$answered" ] || printf '%s\n\n' "$log" > "$answered"
	cat "$tmp/answered" >> "$answered"
	# an answered decision's reads are not those of one that takes its ID later
	while read -r id; do rm -f "$dir/read/$id"-*; done < "$tmp/gone"
fi
if [ -s "$tmp/new" ]; then
	# the item that stood above a new one at the end of the file keeps no blank line under it
	cat "$tmp/head" "$tmp/new" "$tmp/rest" 2> /dev/null | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' > "$items"
elif [ -s "$tmp/answered" ]; then
	cat "$tmp/head" "$tmp/rest" 2> /dev/null > "$items"
fi
(cd "$dir" && sha256sum decisions.txt decisions-items.txt > decisions.sum)
exit 0

