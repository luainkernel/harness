#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# An effect of code that an issue, a pull request's body or a run's report states is its writer's
# reading, read in the code or shown by a probe before a reply states it (AGENTS.md, *Deciding what to
# change*): an issue said two suites failed on a file a pin removed, a session answered that the suite
# would hold a release's tag, and the suite, under set -uo pipefail with no set -e, passed. Reads the
# reply a sentence a line, its fenced blocks and quoted lines left out, for one that names a suite, a
# test, a build, a CI, a gate, a merge, a rebase, a matrix, a pipeline, a script, a compile or an
# install beside what it does to the work, fails, breaks, crashes, stops, is blocked, is held, holds a
# release, a tag, a merge, a milestone, a queue or a launch, conflicts, in English and Portuguese, and
# does not say it as its source's claim, "unchecked", "not read", "according to", "the issue says",
# "segundo", "não verificado"; names each and exits 1 where no call of the turn, read from the end of
# <transcript> to its last prompt, read code or probed it: a Read, a Grep, a NotebookRead or a
# WebFetch, or a Bash call one of whose commands is neither gh nor cd, or is a gh that reads code at a
# commit or a run, gh run, gh pr checks, gh pr diff, or gh api of contents/, compare/, commits/,
# check-runs or actions/. A gh that reads or writes an issue, an agent's or a workflow's return and a
# message read no code. A transcript that cannot be read holds no such call.
#
# Usage: bash tools/checks/effect-read.sh <reply> [<transcript>]

reply=$1 transcript=$2
[ -s "$reply" ] || exit 0

subject='\b(suites?|su(í|i)tes?|tests?|testes?|builds?|CI|gates?|merges?|rebases?|matrix|matriz|pipelines?|scripts?|compil[a-z]*|install[a-z]*|instala[a-z]*)\b'
effect='\b(fail[a-z]*|falh[a-z]*|break(s|ing)?|broken?|quebr[a-z]*|crash[a-z]*|stops?|stopped|stopping|par(ou|aram|aria|ariam)|blocked|blocking|bloque[a-z]*|held|(holds?|holding) (up |back )?((the|a|an|its|this|that) )?(release|tag|merge|milestone|queue|launch)|segur(a|am|ou|aria|ariam|ando)|trav(a|am|ou|aria|ariam|ando)|imped(e|em|iu|iria|iriam|indo)|conflict[a-z]*|conflit[a-z]*)\b'
claimed='\b(unchecked|unverified|not (yet )?(read|checked|verified)|according to|claims?|says|segundo|alega[a-z]*|afirma[a-z]*|diz|n(ã|a)o (verific|confer|li\b|lid)|sem (verificar|ler|conferir))'

# a line quoted, or in a fenced block, is one talked about
lines=$(awk '/^[[:space:]]*```/ { fenced = !fenced; next } !fenced && !/^[[:space:]]*>/' "$reply" |
	sed -E 's/([.!?;])[[:space:]]+/\1\n/g' | grep -iE "$subject" | grep -iE "$effect" | grep -viE "$claimed")
[ -n "$lines" ] || exit 0
# each command of a shell call, its pipe and its assignments left out, is read by its first word
read=$(bash "$(dirname "$(readlink -f "$0")")/turn-calls.sh" "$transcript" | jq -r '
	select((.name | IN("Read", "Grep", "NotebookRead", "WebFetch"))
		or (.name == "Bash" and any(.input.command // "" | splits("&&|\\|\\||;|\n")
			| sub("\\|.*"; "") | sub("^\\s*([A-Za-z_][A-Za-z0-9_]*=\\S*\\s+)*"; "") | select(test("\\S"));
			(test("^(gh|cd)\\b") | not)
			or test("^gh\\s+(run|pr\\s+(checks|diff))\\b|^gh\\s+api\\b.*(contents/|compare/|commits/|check-runs|actions/)"))))
	| .name' 2> /dev/null | head -n 1)
[ -z "$read" ] || exit 0
printf '%s\n' "$lines" | sed "s|^|$reply: |"
echo "$reply: states an effect of code, and no call of the turn read the code or probed it; read it in the code at the commit in question, its shell options, its callers and the checks that would see it, or run the smallest probe that shows it, or say it as its source's claim, unchecked, which moves no milestone, priority or launch"
exit 1

