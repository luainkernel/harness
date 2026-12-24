#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# An answer longer than a terminal shows at once goes to a txt of the session, beside its file of the
# decisions, and the reply gives the verdict and names the file (CONVENTIONS.md, *Deciding what to
# change*), so he reads it with no scrolling back. Names a reply, the turn's last
# message, of more than 30 lines that are not blank, unless it names a /tmp/session-<name>/<subject>.txt
# that the turn wrote, read from the end of <transcript> to its last prompt: a Write, an Edit or a
# MultiEdit of it, or a Bash call that names it after a redirection, tee, sed -i, mv or cp. Exits 1 when
# it names one; silent where the transcript cannot be read and in a project that replaces the decision
# convention (project.sh). A path that runs on past .txt, as respostas.txt.bak, is not that txt. The text
# between the turn's calls is no answer and is not read.
#
# Usage: bash tools/checks/long-answer.sh <reply> <transcript>

. "$(dirname "$(readlink -f "$0")")/project.sh"
project_keeps decision || exit 0

reply=$1
transcript=$2
[ -s "$reply" ] && [ -f "$transcript" ] || exit 0

# the lines a terminal shows at once
long=30
[ "$(grep -c '[^[:space:]]' "$reply")" -gt "$long" ] || exit 0

# a txt of the session, not followed by more of a name, as .bak, though a full stop may follow it
txt='/tmp/session-[^/[:space:]]+/[^/[:space:]]+\.txt(?![[:alnum:]_-]|\.[[:alnum:]])'
calls=$(bash "$(dirname "$(readlink -f "$0")")/turn-calls.sh" "$transcript")
written=$(jq -r --arg txt "$txt" '.input |
	if (has("content") or has("new_string") or has("edits")) and (.file_path // "" | test("^" + $txt + "$"))
	then .file_path
	else .command // "" | select(test("(>|\\btee\\b|\\bsed -i|\\bmv\\b|\\bcp\\b)[^;&|]*" + $txt))
		| scan($txt) end' 2> /dev/null <<< "$calls" | LC_ALL=C sort -u)
named=$(grep -oP "$txt" "$reply" | LC_ALL=C sort -u)
[ -n "$written" ] && [ -n "$(LC_ALL=C comm -12 <(printf '%s\n' "$written") <(printf '%s\n' "$named"))" ] && exit 0

grep -m 3 '[^[:space:]]' "$reply" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
echo "$reply: runs past $long lines and names no txt of the session the turn wrote; write the answer to /tmp/session-<name>/<subject>.txt, in the maintainer's language, lines of 78 columns at most, a section for each question under a banner of = lines and each command he copies alone on its line, and give the verdict in a few lines and the file's name"
exit 1

