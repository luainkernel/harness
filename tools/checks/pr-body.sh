#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Checks a pull request body against the pr-prep skill. It asks for at most four
# paragraphs outside its fenced examples, the first one the failure or the need in one plain sentence, no em dash, no "Test plan" section,
# no failure named as a flake (untraced.sh), no decision handed over without the three (decision.sh), no plan
# on a third party before the session's own access failed (own-access.sh), and a body tied to an issue in words GitHub
# does not act on (Part of, Top of, Bottom of, Answers, reported as) closes one or names
# the one it leaves open (closing.sh), no session link, and no footer an assistant appends, which a
# Co-Authored-By trailer on the commit replaces. With the files the change carries, a
# change that reaches what a script writes or calls shows it
# in a fenced block or says why no script is shown, and the commits' own words, the cases'
# plumbing, the fixups and the push, stay out of a body whose change is not the tests or the
# harness; with none, it asks for no example and looks for those words in every body. What a script
# writes or calls is what the api key of the project's .agents/harness.conf matches (project.sh). A
# repository whose replaces key names footer admits the footer and counts it as no paragraph; one that
# names body keeps a form of its own, so the paragraphs, the first sentence, the fenced example, the
# commits' words, the em dash and the Test plan are not read. The key is read in TARGET_REPLACES, which
# pr-body-guard.sh sets to that of the repository the body is written to, else in the checkout. Takes
# the body file and the changed files; prints what fails and exits 1, silent otherwise.
# Usage: pr-body.sh <body file> [<changed file>...]

. "$(dirname "$0")/closing.sh"
. "$(dirname "$(readlink -f "$0")")/project.sh"

[ $# -gt 0 ] || { echo "usage: pr-body.sh <body file> [<changed file>...]" >&2; exit 2; }

file=$1
shift
# a body the check cannot read passes nothing, as it would pass an empty one
body=$(cat "$file" 2> /dev/null) || { echo "$file: cannot be read"; exit 1; }
replaced=${TARGET_REPLACES-$(project_conf replaces)}
footer='^🤖|Generated with \[Claude Code\]'
# where the footer convention is replaced, its line is no paragraph and no text of the body
! project_replaced footer <<< "$replaced" || body=$(printf '%s\n' "$body" | grep -Ev "$footer")

status=0
# the form of a body, which a project that keeps one of its own replaces
if ! project_replaced body <<< "$replaced"; then
	# an example in a fenced block counts as no paragraph
	paragraphs=$(printf '%s\n' "$body" | awk 'BEGIN{n=0; blank=1} /^[[:space:]]*(```|~~~)/{fence=!fence; blank=1; next}
		fence{next} /^[[:space:]]*$/{blank=1; next} {if (blank) n++; blank=0} END{print n}')
	if [ "$paragraphs" -gt 4 ]; then
		echo "$file: $paragraphs paragraphs; a body is the need, what the change lets a script do, what changes and what it costs, four at most"
		status=1
	fi
	# the first sentence's words outside its code spans: 81 is the longest a merged body opened on
	words=$(printf '%s\n' "$body" | awk '/^[[:space:]]*(```|~~~)/{if (text != "") exit; fence=!fence; next}
		fence{next} /^[[:space:]]*$/{if (text != "") exit; next} {text = text " " $0}
		END{gsub(/`[^`]*`/, "`", text); if (match(text, /[.!?][[:space:]]+[A-Z#`"*(]/)) text = substr(text, 1, RSTART)
			n = split(text, word, /[[:space:]]+/); for (i = 1; i <= n; i++) count += word[i] ~ /[[:alnum:]]/; print count + 0}')
	if [ "$words" -gt 81 ]; then
		echo "$file: the first sentence runs $words words; it is the failure or the need in one plain sentence, what a script meets, and the mechanism goes in the commits"
		status=1
	fi
	api=$(project_conf api)
	if [ -n "$api" ] && printf '%s\n' "$@" | grep -qE "$api" &&
		! printf '%s\n' "$body" | grep -qE '^[[:space:]]*(```|~~~)' && ! printf '%s\n' "$body" | grep -qE '\b([Nn]othing a|[Nn]o) script\b'; then
		echo "$file: the change reaches what a script writes or calls, and the body shows no code: show it in a fenced block that reads on its own, or say why no script is shown, as \"Nothing a script calls changes\""
		status=1
	fi
	# the tests and the harness are where these words name the subject
	if [ $# -eq 0 ] || [ -n "$(printf '%s\n' "$@" | bash "$(dirname "$0")/harness-mixed.sh" --outside | grep -v '^tests/')" ]; then
		backstage=$(printf '%s\n' "$body" | awk '/^[[:space:]]*(```|~~~)/{fence=!fence; next} !fence' | sed 's/`[^`]*`//g' |
			grep -oiE '\b(cells?|stimul(us|i)|plan lines?|fixups?|(auto)?squash(ed|es|ing)?|this push)\b' | sort -fu | paste -sd , | sed 's/,/, /g')
		if [ -n "$backstage" ]; then
			echo "$file: carries the commits' words ($backstage); a body says what a reader of the change meets, and how it was tested, fixed and pushed goes in the commits$([ $# -gt 0 ] || echo ", unless the change is the tests' or the harness's, which the changed files, given after the body, say")"
			status=1
		fi
	fi
	if printf '%s' "$body" | grep -q '—'; then
		echo "$file: carries an em dash"
		status=1
	fi
	if printf '%s' "$body" | grep -qi 'test plan'; then
		echo "$file: carries a Test plan section"
		status=1
	fi
fi
# a session link opens a session to whoever reads the body; an id tells one from a mention of its shape
if grep -q 'claude\.ai/code/session_[[:alnum:]]' "$file"; then
	echo "$file: carries a session link; no pull request body carries one"
	status=1
fi
if printf '%s\n' "$body" | grep -Eq "$footer"; then
	echo "$file: carries an assistant footer; the commit's Co-Authored-By trailer is the only one"
	status=1
fi
if printf '%s\n' "$body" | grep -Eq "$(ties)" && ! printf '%s\n' "$body" | grep -Eiq "$(closes)|$(leaves)"; then
	echo "$file: tied to an issue, closes none: Closes #N, or #N, which it does not close"
	status=1
fi
bash "$(dirname "$0")/untraced.sh" "$file" || status=1
bash "$(dirname "$0")/decision.sh" "$file" || status=1
bash "$(dirname "$0")/own-access.sh" "$file" || status=1
exit $status

