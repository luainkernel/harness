#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the directories of a session the cases of session-files.cases
# name: one a render left, for the decisions and for the status, and one for each way a file leaves
# its render, written by hand, edited after it, or with its items edited after it.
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
# the status of <name>, as status-render.sh leaves it: the file and its items under their sums
status() {
	mkdir -p "$dir/$1" || exit 1
	printf 'sprint: um\nharness | -  | um passo | agent\n' > "$dir/$1/items.txt"
	printf 'Status\n' > "$dir/$1/status.txt"
	(cd "$dir/$1" && sha256sum status.txt items.txt > status.sum) || exit 1
}

decisions rendered
status rendered
decisions edited
echo "D2. outra, escrita à mão" >> "$dir/edited/decisions.txt"
decisions stale
echo "D2. outra" >> "$dir/stale/decisions-items.txt"
mkdir "$dir/byhand"
printf 'Decisões\nD1. Qual forma?\n' > "$dir/byhand/decisions.txt"
printf 'Status\n' > "$dir/byhand/status.txt"
status editedstatus
echo "uma linha à mão" >> "$dir/editedstatus/status.txt"
status staleitems
echo "harness | - | outro passo | agent" >> "$dir/staleitems/items.txt"
status noitems
rm "$dir/noitems/items.txt"
mkdir "$dir/answered"
printf 'D1. Qual forma?\n📌 o arquivo\n❗ o formato\n🔎 defeito: uma leitura achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) um\nB) outro\nover B: o formato é do script.\nanswered: A\nD2. Outra?\n📌 o arquivo\n❗ o formato\n🔎 defeito: uma leitura achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) um\nB) outro\nover B: o formato é do script.\n' > "$dir/answered/decisions-items.txt"
bash "$tools/tools/decisions-render.sh" "$dir/answered" || exit 1
mkdir "$dir/empty"
printf 'items\n' > "$dir/empty/items.txt"

