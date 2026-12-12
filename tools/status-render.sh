#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Renders the status a session keeps for the maintainer, status.txt beside <items>, from the items the
# session writes and from GitHub, so a status costs a run and an edit of the items that changed rather
# than a rewrite of the whole file, and what GitHub answers is read at each render rather than kept by
# hand (luainkernel/harness#369). <items> holds, a line each, `sprint: <text>`, `tldr: <text>` and
# `done: <text>`, what the session did in the sprint, kept until it ends, and then the items, each a line
# `<theme> | <owner>/<repo>#<n>, or a name | <next step> | <who takes it>` followed by its detail lines,
# 📌 what it is about, ❗ why it matters, ⏸ why it stopped and 👤 who does it, and a line that opens
# with none of them and holds no | is a detail line too; a line opening with # is a comment. A line
# `now:` opens the items being done, the default, and a line `next:` those the sprint plans. GitHub
# gives each reference its state, its merge, its head, its labels, its CI and its last review, which
# the session does not write.
# The file, plain text read in a terminal and in the maintainer's language, holds a TL;DR, what the sprint
# did, the done: lines and each item GitHub says merged or closed, what is being done and what is planned,
# each of the two a table aligned by column -t, under 40 characters a cell and five columns, over the
# detail of each item, a blank line between two, and the questions of decisions.txt beside <items> that
# wait on him, each over the lines it takes there, each part under its title between two rules of =: he
# asked on 2026-12-12 for the done, the doing and the planned apart, and read what moved since the last
# status as noise. status.github beside it keeps what GitHub answered at the last render. --session
# opens the status on the header tools/usage.sh --session prints for the session <id>, what it spent of
# the week's ceiling.
# Prints, for the session, each item whose next step or detail says it runs or waits while GitHub says
# it merged or closed, or it took a push or a review since the last render (luainkernel/harness#358),
# each line of <items> it cannot read, each cell it cuts at 39 characters and what kept usage.sh from
# the header, and exits 1 where it prints one; exits 2 without a readable <items>. Writes status.sum beside
# status.txt, the sums of that file and of <items>, which tools/checks/session-files.sh reads to name a
# status.txt written by hand or items edited since the render.
#
# Usage: bash tools/status-render.sh [--session <id>] <items>

session=
[ "$1" = --session ] && { session=$2; shift 2; }
items=$1
[ -f "$items" ] && [ -r "$items" ] || { echo "usage: $0 [--session <id>] <items>" >&2; exit 2; }
# column aligns by characters, and in the C locale it escapes each byte of an accented one
export LC_ALL=C.UTF-8
dir=$(dirname "$items")
facts=$dir/status.github
WIDTH=78
CELL=39
# what says an item runs or waits, in the maintainer's language and in English
WAITS='rodando|running|em curso|in flight|aguard|espera|waiting|waits|fila|queue|🔄|⏸'

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
named=0
name() {
	echo "$1"
	named=1
}

# <time>, an ISO 8601 time GitHub gives, as the maintainer reads it
clock() {
	date -d "$1" '+%d/%m %H:%M'
}

# the items, a line each: now or next, theme, reference or name, next step, who, then the detail lines joined by \x1f
parse() {
	# in the C locale gawk counts bytes as mawk does, and a character is a byte that continues none
	LC_ALL=C awk -v items="$items" -v cell=$CELL -F ' *[|] *' '
	function chars(s) { return length(s) - gsub(/[\200-\277]/, "", s) }
	function head(s, n,   i) {
		for (i = 1; i <= length(s); i++)
			if (substr(s, i, 1) !~ /[\200-\277]/ && n-- == 0)
				break
		return substr(s, 1, i - 1)
	}
	function flush() { if (item != "") print part "\t" item "\t" detail; item = ""; detail = "" }
	BEGIN { part = "now" }
	/^#/ || /^[[:space:]]*$/ { next }
	/^(now|next):[[:space:]]*$/ { flush(); part = substr($0, 1, index($0, ":") - 1); next }
	/^(sprint|tldr|done): / { next }
	NF > 1 && !/^[[:space:]]*(📌|❗|⏸|👤)/ {
		flush()
		if (NF != 4) {
			printf "%s:%d: an item line holds %d cells; it takes four, theme | reference or name | next step | who\n", items, NR, NF > "/dev/stderr"
			next
		}
		for (i = 1; i <= 4; i++) {
			sub(/^[[:space:]]+/, "", $i); sub(/[[:space:]]+$/, "", $i)
			if ($i == "") {
				printf "%s:%d: cell %d is empty; it takes a word, a - where there is none\n", items, NR, i > "/dev/stderr"
				$i = "-"
			}
			if (chars($i) > cell) {
				printf "%s:%d: \"%s\" runs past %d characters; shorten it\n", items, NR, $i, cell > "/dev/stderr"
				$i = head($i, cell - 1) "…"
			}
		}
		item = $1 "\t" $2 "\t" $3 "\t" $4
		next
	}
	item == "" { printf "%s:%d: a detail line before any item\n", items, NR > "/dev/stderr"; next }
	{ sub(/^[[:space:]]+/, ""); detail = detail (detail == "" ? "" : "\x1f") $0 }
	END { flush() }' "$items"
}

# what GitHub answers of <owner>/<repo>#<n>: its state (open, merged or closed), head, last review,
# the cell of the table, the line of the detail and the time it merged or closed, tab separated
github() {
	local repo=${1%#*} number=${1##*#} issue pull head checks reviews state cell link review="" when=""
	issue=$(gh api "repos/$repo/issues/$number" 2> /dev/null) && [ -n "$issue" ] || return 1
	state=$(jq -r .state <<< "$issue")
	link="🔗 $(jq -r '.html_url + ([.labels[].name] | if length > 0 then " · rótulos: " + join(", ") else "" end)' <<< "$issue")"
	if [ "$(jq -r '.pull_request != null' <<< "$issue")" = false ]; then
		cell="issue aberta"
		if [ "$state" = closed ]; then
			when=$(jq -r .closed_at <<< "$issue")
			cell="issue fechada $(clock "$when")"
		fi
		printf '%s\t-\t-\t%s\t%s\t%s\n' "$state" "$cell" "$link" "$when"
		return
	fi
	pull=$(gh api "repos/$repo/pulls/$number" 2> /dev/null) && [ -n "$pull" ] || return 1
	head=$(jq -r .head.sha <<< "$pull")
	link+=" · head ${head:0:7}"
	if [ "$(jq -r '.merged_at != null' <<< "$pull")" = true ]; then
		state=merged when=$(jq -r .merged_at <<< "$pull")
		cell="mergeada $(clock "$when")"
	elif [ "$state" = closed ]; then
		when=$(jq -r .closed_at <<< "$pull")
		cell="PR fechada $(clock "$when")"
	else
		checks=$(gh api "repos/$repo/commits/$head/check-runs" 2> /dev/null) || return 1
		reviews=$(gh api "repos/$repo/pulls/$number/reviews?per_page=100" 2> /dev/null) || return 1
		review=$(jq -r 'last // empty | "\(.id)\t\(.state) de \(.user.login) \(.submitted_at)"' <<< "$reviews")
		[ "$(jq -r .draft <<< "$pull")" = true ] && cell=rascunho || cell="PR aberta"
		cell+=", $(jq -r '[.check_runs[] | .conclusion] |
			if length == 0 then "sem CI"
			elif any(. == null) then "CI rodando"
			elif all(. == "success" or . == "skipped" or . == "neutral") then "CI ok"
			else "CI falhou" end' <<< "$checks")"
		if [ -n "$review" ]; then
			cell+=", revisada"
			link+=" · revisão ${review#*$'\t'}"
			link=${link% *}" $(clock "${review##* }")"
			review=${review%%$'\t'*}
		fi
	fi
	printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$state" "$head" "${review:--}" "$cell" "$link" "$when"
}

parse 2> "$tmp/unread" > "$tmp/items"
while IFS= read -r line; do name "$line"; done < "$tmp/unread"

# GitHub read once a reference, all at once, and the header beside it
i=0
while IFS=$'\t' read -r _ _ ref _; do
	i=$((i + 1))
	[[ $ref =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+#[0-9]+$ ]] || continue
	{ github "$ref" > "$tmp/$i" || : > "$tmp/$i.none"; } &
done < "$tmp/items"
[ -z "$session" ] || { bash "$(dirname "$0")/usage.sh" --session "$session" > "$tmp/spend" 2>&1 || mv "$tmp/spend" "$tmp/spend.none"; } &
wait
[ -f "$tmp/spend.none" ] && name "$(< "$tmp/spend.none")"

# what status.github kept: the facts of the last render, the last of two where an earlier render kept two
declare -A last
if [ -f "$facts" ]; then
	while IFS=$'\t' read -r ref was is; do
		[ "${ref:0:1}" = "#" ] || last[$ref]=${is:-$was}
	done < "$facts"
fi

for part in now next; do
	printf 'Tema\tItem\tOnde está\tPróximo passo\tQuem\n' > "$tmp/table.$part"
	: > "$tmp/detail.$part"
done
: > "$tmp/done"
: > "$tmp/facts"
i=0
while IFS=$'\t' read -r part theme ref next who lines; do
	i=$((i + 1))
	state=
	cell=-
	link=
	warning=
	if [ -s "$tmp/$i" ]; then
		IFS=$'\t' read -r state head review cell link closed < "$tmp/$i"
		facts_now="$state $head $review"
		printf '%s\t%s\n' "$ref" "$facts_now" >> "$tmp/facts"
		# the sweep: an item that says it runs or waits, against what GitHub says since the last render
		says=$(printf '%s\n' "$next" "${lines//$'\x1f'/$'\n'}" | grep -m 1 -iE "$WAITS")
		read -r _ lasthead lastreview <<< "${last[$ref]:-$facts_now}"
		moved=
		case $state in
			merged) moved="merged" ;;
			closed) moved="closed" ;;
			*) [ "$lasthead" = "$head" ] || moved="took a push"
				[ "$lastreview" = "$review" ] || moved="${moved:+$moved and }got a review" ;;
		esac
		if [ -n "$says" ] && [ -n "$moved" ]; then
			[ "$state" = open ] && moved+=" since the last render"
			name "$ref: the item says it runs or waits, \"${says:0:60}\", and GitHub says it $moved; read it there and edit the item"
			warning="⚠ o GitHub passou deste item: $cell; o item ainda diz \"${says:0:40}\""
		fi
	elif [ -e "$tmp/$i.none" ]; then
		cell="GitHub não respondeu"
		name "$ref: GitHub does not answer; the row says so"
	fi
	# what GitHub says merged or closed is what the sprint did, a line with no detail
	if [ "$state" = merged ] || [ "$state" = closed ]; then
		echo "✅ $ref ($theme): $cell" >> "$tmp/done"
		continue
	fi
	printf '%s\t%s\t%s\t%s\t%s\n' "$theme" "$ref" "$cell" "$next" "$who" >> "$tmp/table.$part"
	{
		[ -s "$tmp/detail.$part" ] && echo
		echo "- $ref ($theme)"
		[ -z "$lines" ] || printf '%s\n' "${lines//$'\x1f'/$'\n'}"
		[ -z "$link" ] || echo "$link"
		[ -z "$warning" ] || echo "$warning"
	} >> "$tmp/detail.$part"
done < "$tmp/items"

# a continuation stands under the text past the mark or the dash its line opens with; in the C locale awk
# reads a byte at a time, as mawk does, and a column is a byte that continues none, two for an emoji
wrap() {
	LC_ALL=C awk -v width=$WIDTH '
	function columns(s,   wide, bytes, cont) {
		wide = gsub(/[\360-\364]|❗|⏸|✅/, "&", s)
		bytes = length(s)
		cont = gsub(/[\200-\277]/, "", s)
		return bytes - cont + wide
	}
	{
		lead = substr($0, 1, match($0, /[^ ]/) - 1)
		n = split($0, words, " ")
		out = lead words[1]
		for (w = 2; w <= n; w++) {
			if (columns(out) + 1 + columns(words[w]) > width) {
				print out
				out = lead "   " words[w]
			} else
				out = out " " words[w]
		}
		print out
	}'
}

# a section opens on its title between two rules of =, as decisions-render.sh sets off a question
section() {
	printf '%*s\n' $WIDTH '' | tr ' ' =
	echo "$1"
	printf '%*s\n' $WIDTH '' | tr ' ' =
}

# a part of the items, its table over the detail of each, the legend over the first detail the file shows
legend=
part() {
	section "$1"
	if ! [ -s "$tmp/detail.$2" ]; then
		echo "- nada"
		echo
		return
	fi
	column -t -s $'\t' "$tmp/table.$2"
	echo
	if [ -z "$legend" ]; then
		echo "Legenda: 📌 do que se trata · ❗ por que importa · ⏸ por que parou · 👤 quem faz · 🔗 o GitHub" | wrap
		echo
		legend=1
	fi
	sed '/^- \|^$/!s/^/  /' "$tmp/detail.$2" | wrap
	echo
}

{
	echo "Status: $(date '+%Y-%m-%d %H:%M %Z'), lido agora no GitHub"
	sed -n 's/^sprint: //p' "$items" | wrap
	echo
	[ -s "$tmp/spend" ] && { cat "$tmp/spend"; echo; }
	section "TL;DR"
	sed -n 's/^tldr: /- /p' "$items" | wrap
	echo
	section "Feito na sprint"
	{ sed -n 's/^done: /- /p' "$items"; sed 's/^/- /' "$tmp/done"; } > "$tmp/did"
	[ -s "$tmp/did" ] || echo "- nada ainda" > "$tmp/did"
	wrap < "$tmp/did"
	echo
	part "Em andamento" now
	part "Programado" next
	decisions=$dir/decisions.txt
	if [ -f "$decisions" ] && grep -qE '^D[0-9]+\.' "$decisions"; then
		section "Decisões abertas, em $decisions"
		# decisions-render.sh wraps a question at the same width over the lines up to the rule of = under it
		awk '/^D[0-9]+\./ { question = 1 } /^=+$/ { question = 0 } question' "$decisions"
	elif [ -f "$decisions" ]; then
		section "Decisões: nenhuma aberta em $decisions"
	else
		section "Decisões: não há $decisions"
	fi
} > "$dir/status.txt"

cp "$tmp/facts" "$facts"
(cd "$dir" && sha256sum status.txt "$(basename "$items")" > status.sum)
exit $named

