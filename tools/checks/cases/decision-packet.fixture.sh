#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, a checkout of o/r, the items decision-packet.cases gathers and the
# gh that answers for GitHub: pull request 5 has a diff larger than a pipe holds, pull request 7 one past
# the size GitHub gives, and issue 6 is answered by a server error. D8 and D9 were each read and held, in
# runs of the session `cases` under claude/, and the `over` line of D9 was edited after its read.
#
# Usage: bash tools/checks/cases/decision-packet.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
cd "$1" || exit 1
git init -q . && git remote add origin https://github.com/o/r.git || exit 1
printf '%s\n' 'D1. Which one?' '📌 what #5 changes' 'A) one' 'B) two' '' 'D2. Which one?' '📌 what #6 asks' 'A) one' 'B) two' '' \
	'D3. Which one?' '📌 what #7 changes' 'A) one' 'B) two' '' 'D8. Which one?' 'A) one' 'B) two' 'over B: gain' '' \
	'D9. Which one?' 'A) one' 'B) two' 'over B: gain' > decisions-items.txt || exit 1
mkdir -p claude/projects/p && : > claude/projects/p/cases.jsonl || exit 1
for id in D8 D9; do
	bash "$cases/reader-run.sh" claude/projects/p/cases.jsonl decisions-items.txt "$id" \
		'{"reasons":[{"line":"B","claim":"a claim","searched":"the tree","found":"a:1","word":"holds"}],"settled":[]}' || exit 1
done
sed -i '/^D9\./,$s/^over B: gain/over B: another gain/' decisions-items.txt || exit 1
mkdir stub || exit 1
cat > stub/gh <<'STUB'
#!/bin/sh
case "$*" in
*"pulls/5 -H "*) head -c 300000 /dev/zero | tr '\0' x ;;
*"pulls/7 -H "*) echo "gh: the diff exceeded the maximum number of lines (HTTP 406)" >&2; exit 1 ;;
*"issues/6 "*) echo "gh: Server Error (HTTP 500)" >&2; exit 1 ;;
*".pull_request != null"*) echo true ;;
esac
STUB
chmod +x stub/gh

