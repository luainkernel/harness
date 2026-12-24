#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A wait on the maintainer is a decision the file of the decisions holds by its ID (CONVENTIONS.md,
# *Deciding what to change*): a reply that tells him no decision is open and then lists a pull request
# as waiting for his agreement, with no ID, hides one. Reads the reply, its fenced blocks and quoted
# lines left out, for a line that says no decision of his is open, and names each line that says an
# item waits for his agreement, approval or decision with no ID `D<number>` on it, and exits 1. It is silent in
# a project that replaces the decision convention (project.sh).
#
# Usage: bash tools/checks/no-decision-claim.sh <reply>

. "$(dirname "$(readlink -f "$0")")/project.sh"
project_keeps decision || exit 0

reply=$1
[ -s "$reply" ] || exit 0

none='n(ã|a)o h(á|a) (mais )?(nenhuma )?(novas? )?decis((ã|a)o|(õ|o)es)|nenhuma (nova )?decis(ã|a)o|sem (decis((ã|a)o nova|(õ|o)es novas)|novas? decis((ã|a)o|(õ|o)es))|\bno (new |open |pending |more |further )?decisions?\b'
sua='(sua|seu) (concord(â|a)ncia|aprova(ç|c)(ã|a)o|decis(ã|a)o|resposta|ok)\b'
your='(your|the maintainer.s) (agreement|approval|decision|answer|go)\b'
wait="\\b((esper|aguard)[a-z]* ((a|o|pel[ao]|por) )?|(dependem?|pendentes?) d[aoe] )$sua|\\b(a?wait(s|ing)?( for| on)?|pending( on)?) $your"

# a claim quoted, or in a fenced block, is one talked about
prose=$(awk '/^[[:space:]]*```/ { fenced = !fenced; next } !fenced && !/^[[:space:]]*>/' < "$reply")
grep -qiE "$none" <<< "$prose" || exit 0
lines=$(grep -iE "$wait" <<< "$prose" | grep -vE '\bD[0-9]+\b')
[ -n "$lines" ] || exit 0
printf '%s\n' "$lines" | at="$reply: " awk '{ print ENVIRON["at"] $0 }'
echo "$reply: says no decision is open for the maintainer, and these lines say an item waits for his agreement or decision with no ID; give each wait its ID in the file of the decisions and name it there, or drop the claim"
exit 1

