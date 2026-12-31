#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the items and the reader's runs decision-read.cases reads:
# items.md and control.md, the items of decision-read/, the two decisions of luainkernel/harness#730, a
# decision already answered and the first of the two inverted, whose recommendation holds, each with the
# answer the reader gave it, recorded once in decision-read/<name>.json and written here as its run in
# session.jsonl; reworded.md, the control with its `over` line reworded after the read, corrected.md, it
# with its 📌 and ❗ lines corrected, and checked.md, it with a `checked` line; the items of a decision at
# each stage it was read or edited at, `<stage>.md`; rules.md, items of two rivals whose runs each give an
# answer by hand: D1 holds, D2 has a false
# claim on its ❗ line, D3 is settled already, D4 has no gain that holds over one rival, D5 was refuted by
# one run and passed by another, D6 has a run that answered nothing, D7 was read by an agent of another
# type, and D8 passed in a run of another session, other.jsonl.
#
# Usage: bash tools/checks/cases/decision-read.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
dir=$1
cp "$cases"/decision-read/*.md "$dir" || exit 1
: > "$dir/session.jsonl"
: > "$dir/other.jsonl"
sed 's/fica cumprido/fica atendido/' "$dir/control.md" > "$dir/reworded.md" || exit 1
{ cat "$dir/control.md"; echo 'checked B: o teste que sobra carrega um módulo a menos'; } > "$dir/checked.md" || exit 1
sed -e 's/De lá para cá/Desde então/' -e 's/já tem outro teste/tem outro teste/' "$dir/control.md" > "$dir/corrected.md" || exit 1

# a run of the reader, in the session <transcript>, over the item <id> of <items>, that answered <answer>
read_item() {
	bash "$cases/reader-run.sh" "$dir/$1.jsonl" "$dir/$2" "$3" "$4" "$5" || exit 1
}

for id in D19 D18 D9; do
	read_item session items.md $id "$(cat "$cases/decision-read/$id.json")"
done
read_item session control.md D20 "$(cat "$cases/decision-read/control.json")"

# an answer that gives each reason <line> the word <word>, `line=word` each, and lists <settled>
answer() {
	local settled=$1
	shift
	jq -nc --arg settled "$settled" '{reasons: [$ARGS.positional[] | split("=") |
			{line: .[0], claim: "a claim", searched: "the tree", found: "a:1", word: .[1]}],
		settled: (if $settled == "" then [] else [{by: $settled, found: "#1"}] end)}' --args "$@"
}

for id in 1 2 3 4 5 6 7 8; do
	printf '%s\n' "D$id. Which one?" '📌 the case' '❗ the merit' 'A) one' 'B) two' 'C) three' 'over B: b' 'over C: c' ''
done > "$dir/rules.md" || exit 1
read_item session rules.md D1 "$(answer '' ❗=holds B=holds B=kept C=given C=holds)"
read_item session rules.md D2 "$(answer '' ❗=false B=holds C=holds)"
read_item session rules.md D3 "$(answer 'D1 answered A' B=holds C=holds)"
read_item session rules.md D4 "$(answer '' B=holds C=given C=kept C=false)"
read_item session rules.md D5 "$(answer '' B=holds)"
read_item session rules.md D5 "$(answer '' B=holds C=holds)"
read_item session rules.md D6 ""
read_item session rules.md D7 "$(answer '' B=holds C=holds)" harness-body-reader
read_item other rules.md D8 "$(answer '' B=holds C=holds)"

# the item <id> of <stage>.md: its ❗ line <why>, its `over B` line <over> and each line <more> after them
stage() {
	local stage=$1 id=$2 why=$3 over=$4
	shift 4
	printf '%s\n' "$id. Which one?" '📌 the case' "❗ $why" 'A) one' 'B) two' "over B: $over" "$@" > "$dir/$stage.md" || exit 1
}
refuted=$(answer '' B=given)
holds=$(answer '' B=holds)

# refuted, then answered, or corrected in its ❗ line, which asks for no other read
stage refused D31 merit gain
read_item session refused.md D31 "$refuted"
stage refused-answered D31 merit gain 'checked B: the other option lacks it, at a:1'
stage refused-corrected D31 'the merit, corrected' gain
# refuted, then changed and not read again
stage once D32 merit gain
read_item session once.md D32 "$refuted"
stage once-changed D32 merit 'another gain' 'checked B: rewritten'
# refuted, changed and read a second time, which holds
stage mended-first D33 merit gain
read_item session mended-first.md D33 "$refuted"
stage mended D33 merit 'another gain'
read_item session mended.md D33 "$holds"
stage mended-changed D33 merit 'a third gain'
# refuted, answered, changed and refuted again: the answer to the first read is none to the second
stage twice-first D34 merit gain
read_item session twice-first.md D34 "$refuted"
stage twice D34 merit 'another gain' 'checked B: the first answer'
read_item session twice.md D34 "$refuted"
stage twice-answered D34 merit 'another gain' 'checked B: the first answer' 'checked B: the second answer'
stage twice-changed D34 merit 'a third gain' 'checked B: the first answer'
stage twice-changed-answered D34 merit 'a third gain' 'checked B: the first answer' 'checked B: the second answer'
# the question wrapped again after the read
printf '%s\n' 'D36. Which one of the two?' '📌 the case' '❗ merit' 'A) one' 'B) two' 'over B: gain' > "$dir/wrapped-first.md" || exit 1
read_item session wrapped-first.md D36 "$holds"
printf '%s\n' 'D36. Which one' '   of the two?' '📌 the case' '❗ merit' 'A) one' 'B) two' 'over B: gain' > "$dir/wrapped.md" || exit 1
# a run over the changed item that answered nothing is no read
stage unanswered-first D37 merit gain
read_item session unanswered-first.md D37 "$holds"
stage unanswered D37 merit 'another gain'
read_item session unanswered.md D37 ""
# the items moved to the directory of a session renamed since the reads, with no read/ of its own
mkdir "$dir/renamed" && cp "$dir"/control.md "$dir"/refused.md "$dir"/refused-answered.md "$dir/renamed/" || exit 1

