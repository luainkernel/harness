#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The bounds a count reads in a document's prose, by default those of Simplified Technical English
# (ASD-STE100): the words of a sentence (rule 6.3), the sentences of a paragraph (rule 6.6) and, in a line,
# the semicolons (rule 8.1) and the contractions (rule 4.2). The project's .agents/harness.conf gives each
# bound as ste_words, ste_sentences, ste_semicolons and ste_contractions, a number or off. A code span, a
# quoted text and a text in parentheses are one word each.
#
# It reads the documents whose path ste_documents matches, an extended regex, Markdown where the project
# names none, and leaves out what ste_unread and the vendored key match, and a document whose front matter
# gives a lang: other than English. Front matter, code, headings, table rows, block quotes and the lines of
# HTML and of images are no prose.
#
# A file is read whole. CHECK_STAGED=1 reads the index and judges the lines the change adds. CHECK_LINES
# judges those line numbers of a file the caller holds outside the index, and reads no path key for it. A
# sentence or a paragraph is judged where one of its lines is, and named at the first of them.
#
# Usage: [CHECK_BASE=origin/master] [CHECK_STAGED=1] bash tools/checks/ste.sh <file>...
#        CHECK_LINES="<line> <line>..." bash tools/checks/ste.sh <file>

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

declare -A bound=([words]=25 [sentences]=6 [semicolons]=0 [contractions]=0)
for name in "${!bound[@]}"; do
	value=$(project_conf "ste_$name")
	bound[$name]=${value:-${bound[$name]}}
	[[ ${bound[$name]} =~ ^([0-9]+|off)$ ]] && continue
	echo "ste: ste_$name=$value is no number and not off" >&2
	exit 2
done
base=${CHECK_BASE:-HEAD}
documents=$(project_conf ste_documents)
documents=${documents:-'\.md$'}
unread=$(project_conf ste_unread)
vendored=$(project_conf vendored)

status=0
for file in "$@"; do
	if [ -z "${CHECK_LINES+given}" ]; then
		[[ $file =~ $documents ]] || continue
		[ -z "$unread" ] || ! [[ $file =~ $unread ]] || continue
		[ -z "$vendored" ] || ! [[ $file =~ $vendored ]] || continue
	fi
	lines=${CHECK_LINES-all}
	[ -z "$CHECK_STAGED" ] || lines=$(added "$file")
	[ -n "$lines" ] || continue
	if [ -n "$CHECK_STAGED" ]; then
		git show ":./${file#./}"
	else
		cat -- "$file"
	fi | file="$file" awk -v words="${bound[words]}" -v sentences="${bound[sentences]}" \
		-v semicolons="${bound[semicolons]}" -v contractions="${bound[contractions]}" '
	# the lines to judge come as a file of their own, past what an argument holds in a long document
	NR == FNR { for (i = 1; i <= NF; i++) judged[$i] = 1; next }
	# the first judged line of <from> to <to>, or 0
	function hit(from, to,   i) {
		for (i = from; i <= to; i++) if ("all" in judged || i in judged) return i
		return 0
	}
	function found(at, count, unit, where, limit, rule, key) {
		printf "%s:%d: %d %s%s in a %s, past the bound of %d (rule %s, %s)\n",
			ENVIRON["file"], at, count, unit, count == 1 ? "" : "s", where, limit, rule, key
		bad = 1
	}
	# <text> with each match of <re> made the one word Q, its newlines kept
	function mask(text, re,   out, held) {
		while (match(text, re)) {
			held = substr(text, RSTART, RLENGTH)
			gsub(/[^\n]/, "", held)
			out = out substr(text, 1, RSTART - 1) "Q" held
			text = substr(text, RSTART + RLENGTH)
		}
		return out text
	}
	function newlines(s) { return gsub(/\n/, "\n", s) }
	# a sentence that opens on the line <at> of the file
	function sentence(s, at,   i, n, count, part, from, to) {
		match(s, /^[ \t\n]*/)
		from = at + newlines(substr(s, 1, RLENGTH))
		s = substr(s, RLENGTH + 1)
		sub(/[ \t\n]+$/, "", s)
		to = from + newlines(s)
		n = split(s, part, /[ \t\n]+/)
		for (i = 1; i <= n; i++) if (part[i] ~ /[[:alnum:]]/) count++
		if (!count) return
		total++
		if (words != "off" && count > words + 0 && (i = hit(from, to)))
			found(i, count, "word", "sentence", words, "6.3", "ste_words")
	}
	# the paragraph held in para[1..held], which opens on the line <first>
	function flush(   text, i, n, l, line, at, c, prev) {
		if (!held) return
		text = para[1]
		for (i = 2; i <= held; i++) text = text "\n" para[i]
		text = mask(text, "``([^`]|`[^`])*``")
		text = mask(text, "`[^`]*`")
		text = mask(text, "\"[^\"]*\"")
		gsub(/\]\([^)\n]*\)/, "]", text)
		gsub(/&#?[[:alnum:]]+;/, "Q", text)
		n = split(text, line, "\n")
		for (i = 1; i <= n; i++) {
			at = first + i - 1
			if (!hit(at, at)) continue
			l = line[i]
			c = gsub(/;/, ";", l)
			if (semicolons != "off" && c > semicolons + 0)
				found(at, c, "semicolon", "line", semicolons, "8.1", "ste_semicolons")
			l = " " tolower(line[i]) " "
			gsub(/\342\200\231/, "\047", l)
			c = gsub(/(n\047t|\047re|\047ll|\047ve|[^a-z]i\047m|[^a-z](it|that|there|here|what|where|who|how|he|she|let)\047s|[^a-z](i|you|he|she|it|we|they|there|that|who)\047d)[^a-z]/, " ", l)
			if (contractions != "off" && c > contractions + 0)
				found(at, c, "contraction", "line", contractions, "4.2", "ste_contractions")
		}
		do { prev = text; text = mask(text, "\\([^()]*\\)") } while (text != prev)
		gsub(/e\.g\.|i\.e\.|vs\./, "Q", text)
		total = 0
		at = first
		while (match(text, /[.?!]+["\047)\]*_]*([ \t\n]+|$)/)) {
			l = substr(text, 1, RSTART + RLENGTH - 1)
			text = substr(text, RSTART + RLENGTH)	# sentence() moves RSTART
			sentence(l, at)
			at += newlines(l)
		}
		sentence(text, at)
		if (sentences != "off" && total > sentences + 0 && (i = hit(first, first + held - 1)))
			found(i, total, "sentence", "paragraph", sentences, "6.6", "ste_sentences")
		held = 0
	}
	function add(s) {
		if (!held) first = FNR
		para[++held] = s
	}
	FNR == 1 { sub(/^\357\273\277/, "") }
	{ sub(/\r$/, "") }
	FNR == 1 && /^---[ \t]*$/ { front = 1; next }
	front {
		if ($0 ~ /^(---|\.\.\.)[ \t]*$/) front = 0
		else if (sub(/^lang:[ \t]*["\047]?/, "") && /^[A-Za-z]/ && tolower($0) !~ /^en([^a-z]|$)/) exit
		next
	}
	{
		match($0, /^[ \t]*/)
		indent = substr($0, 1, RLENGTH)
		gsub(/\t/, "    ", indent)
		indent = length(indent)
		bare = substr($0, RLENGTH + 1)
		# the run of backquotes or tildes that opens the line
		run = ""
		if (bare ~ /^(```|~~~)/) {
			c = substr(bare, 1, 1)
			while (substr(bare, length(run) + 1, 1) == c) run = run c
		}
	}
	fence != "" {
		if (run != "" && index(run, fence) == 1 && bare ~ /^(`+|~+)[ \t]*$/) fence = ""
		next
	}
	comment { if (/-->/) comment = 0; next }
	bare == "" { flush(); quote = table = 0; next }
	table { next }
	!held && indent >= (list ? 8 : 4) { next }
	run != "" && !(c == "`" && index(substr(bare, length(run) + 1), "`")) { flush(); fence = run; next }
	bare ~ /^<!--/ && !/-->/ { flush(); comment = 1; next }
	bare ~ /^>/ { flush(); quote = 1; next }
	bare ~ /^##?#?#?#?#?([ \t]|$)/ { flush(); quote = 0; next }
	held && !list && bare ~ /^(=+|-+)[ \t]*$/ { held = 0; next }
	bare ~ /^(-[- \t]*-[- \t]*-|\*[* \t]*\*[* \t]*\*|_[_ \t]*_[_ \t]*_)[- *_\t]*$/ { flush(); quote = 0; next }
	bare ~ /^:?-+:?[ \t]*\|[ \t|:-]*$/ { if (held) held--; flush(); table = 1; next }
	bare ~ /^\|/ || bare ~ /^<!--/ || bare ~ /^!\[/ || bare ~ /^\[[^]]+\]:[ \t]/ { flush(); next }
	# a placeholder such as <name> opens a line of a paragraph, and HTML does not interrupt one
	!held && bare ~ /^<[A-Za-z\/!?]/ { next }
	bare ~ /^([-*+]|[0-9]+[.)])([ \t]|$)/ {
		flush()
		quote = 0
		list = 1
		sub(/^([-*+]|[0-9]+[.)])[ \t]*/, "", bare)
		sub(/^\[[ xX]\][ \t]+/, "", bare)
		if (bare != "") add(bare)
		next
	}
	quote { next }
	{
		if (!indent && !held) list = 0
		add(bare)
	}
	END { flush(); exit bad }
	' <(printf '%s\n' "$lines") - || status=1
done
exit $status

