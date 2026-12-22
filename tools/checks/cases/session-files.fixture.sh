#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the directories of a session the cases of session-files.cases
# name: one a render left, one for each way the file of the decisions leaves its render, written by hand,
# edited after it, or with its items edited after or gone, and one a session left a status.txt in.
#
# Usage: bash tools/checks/cases/session-files.fixture.sh <dir>

dir=$1
tools=$(cd "$(dirname "$0")/../../.." && pwd)

# the decisions of <name>, rendered from one item
decisions() {
	mkdir -p "$dir/$1" || exit 1
	printf 'D1. Qual forma?\n📌 o arquivo\n❗ o formato\n🔎 defeito: uma leitura achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) um\nB) outro\nover B: o formato é do script.\n' > "$dir/$1/decisions-items.txt"
	bash "$tools/tools/decisions-render.sh" "$dir/$1" || exit 1
}
decisions rendered
# a status.txt no render of this tree wrote, which no check reads
decisions leftover
printf 'Status\n' > "$dir/leftover/status.txt"
decisions edited
echo "D2. outra, escrita à mão" >> "$dir/edited/decisions.txt"
decisions stale
echo "D2. outra" >> "$dir/stale/decisions-items.txt"
mkdir "$dir/byhand"
printf 'Decisões\nD1. Qual forma?\n' > "$dir/byhand/decisions.txt"
decisions noitems
rm "$dir/noitems/decisions-items.txt"
mkdir "$dir/answered"
printf 'D1. Qual forma?\n📌 o arquivo\n❗ o formato\n🔎 defeito: uma leitura achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) um\nB) outro\nover B: o formato é do script.\nanswered: A\nD2. Outra?\n📌 o arquivo\n❗ o formato\n🔎 defeito: uma leitura achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) um\nB) outro\nover B: o formato é do script.\n' > "$dir/answered/decisions-items.txt"
bash "$tools/tools/decisions-render.sh" "$dir/answered" || exit 1
mkdir "$dir/empty"
printf 'items\n' > "$dir/empty/decisions-items.txt"

