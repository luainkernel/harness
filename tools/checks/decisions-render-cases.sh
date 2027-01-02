#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs tools/decisions-render.sh over the items of a session this writes. It takes a first render, the render
# after an answer, one over items it refuses, one of them in a directory whose name holds a | and a &,
# one with nothing open and two in English, before an answer and after it, then, as a session does, one over
# an item no reader read, one read, one edited after the read, one the reader refutes, each written, one whose objection the
# session answered, one read twice and changed since and one answered, and compares what each prints and the
# decisions.txt,
# decisions-respondidas.txt, decisions-items.txt and decisions.sum it leaves with
# cases/decisions-render.txt: the layout is the one the maintainer took, and no verdict of
# cases.sh reads a file's text. Prints the diff and exits 1 when they differ.
#
# Usage: bash tools/checks/decisions-render-cases.sh

dir=$(cd "$(dirname "$0")" && pwd)
render=$(readlink -f "$dir/../decisions-render.sh")
session=$(mktemp -d /tmp/session-decisions-render-cases.XXXXXX) || exit 1
scratch=$(mktemp -d) || exit 1
trap 'rm -rf "$session" "$scratch"' EXIT
export TZ=UTC
# outside a session no decision has a reader; the runs of one are below
unset CLAUDE_CODE_SESSION_ID HARNESS_LANG

cat > "$session/decisions-items.txt" << 'ITEMS'
# the session's decisions: the question, what it is about, why it matters, an option a line, the first the recommended one
D7. Qual forma o arquivo das decisões toma, se o script as escreve a partir dos itens da sessão?
📌 o arquivo das decisões era escrito à mão e a formatação se perdia a cada sessão, com as letras trocadas de lugar
❗ a resposta do maintainer é o ID e a letra, e uma letra que muda responde outra pergunta
🔎 defeito: recusa inteira: A; uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa
⏸ espera a escolha do formato, que só ele faz
A) Um script lê os itens, escreve o arquivo e move as respondidas, de modo que o formato é do script
   e não da memória de uma sessão, que o reescreve a cada turno.
B) A sessão escreve o arquivo à mão, como até aqui.
C) O arquivo é escrito por um hook a cada resposta.
over B: a formatação que ele corrigiu uma sessão após outra volta a cada arquivo novo.
over C: o hook corre a cada resposta e não conhece a ordem em que as opções foram mostradas.

D8. Mantém o nome do arquivo?
📌 o nome é o que ele abre a cada turno, o caminho que ele guarda de cabeça, sem procurar
❗ trocá-lo leva a perder o que ele já sabe onde achar
🔎 defeito: recusa inteira: A; uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa
A) Sim.
B) Não.
over B: ele abre o mesmo caminho há semanas e um nome novo é um passo a mais.
ITEMS

# a render in a session: what it prints, its exit and whether the file it writes lays out the item
in_session() {
	echo "\$ decisions-render.sh <session>, in a session"
	rm -f "$session/decisions.txt"
	bash "$render" "$session" 2>&1
	echo "exit $?"
	grep -c -e '^D20\.' "$session/decisions.txt" 2> /dev/null
}

# a run of the reader over the item <id> as it stands, that gives the gain over B the word <word>
read_item() {
	bash "$dir/cases/reader-run.sh" "$CLAUDE_CONFIG_DIR/projects/p/cases.jsonl" "$session/decisions-items.txt" "$1" \
		"$(jq -nc --arg word "$2" '{reasons: [{line: "B", claim: "num turno", searched: "a árvore",
			found: "tools/decisions-render.sh:42", word: $word}], settled: []}')"
}

# what a render prints, its exit and the files it leaves
run() {
	echo "\$ ${HARNESS_LANG:+HARNESS_LANG=$HARNESS_LANG }decisions-render.sh $*"
	bash "$render" "$@" 2>&1
	echo "exit $?"
	for f in decisions.txt decisions-respondidas.txt decisions-items.txt decisions.sum; do
		[ -f "$session/$f" ] && { echo "--- $f"; cat "$session/$f"; }
	done
}
{
	run "$session/none"
	run "$session"
	# the maintainer answers `D8`, which moves out of the items with its answer
	sed -i '/^over B: ele abre/a answered: A, mantém' "$session/decisions-items.txt"
	run "$session"
	# a decision written under the others enters at the top, of the items and of the file, and stays there
	printf '\nD11. Entra no topo?\n📌 a decisão nova\n❗ é a que ele lê primeiro\n🔎 defeito: recusa inteira: A; uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Sim.\nB) Não.\nover B: c.\n' >> "$session/decisions-items.txt"
	run "$session"
	run "$session"
	# an item whose recommendation decision.sh names is refused, and the files stay as they were
	printf 'D12. Lê a constante por ponto de uso?\n📌 o compilador lê as constantes do kernel\n❗ o contrato da #78 diz onde\n🔎 necessidade: uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Lê uma vez por compilação.\nB) Lê onde o programa usa.\nover B: o contrato da #78 e os casos do scripts.sh ficam como estão.\n' >> "$session/decisions-items.txt"
	run "$session"
	sed -i '/^D12\./,$d' "$session/decisions-items.txt"
	# an item with no line that answers its merit is refused, and so is one whose line leaves a question of it unanswered
	printf 'D15. Documenta o limite?\n📌 a parada lê os arquivos instalados\n❗ um arquivo removido sob a execução muda a parada\nA) Uma cláusula no guia.\nB) Um registro na raiz.\nover B: o registro leva a parada a derrubar o runtime que a execução iniciou.\n' >> "$session/decisions-items.txt"
	run "$session"
	sed -i '/^D15\./,$d' "$session/decisions-items.txt"
	printf 'D16. Documenta o limite?\n📌 a parada lê os arquivos instalados\n❗ um arquivo removido sob a execução muda a parada\n🔎 limite: uma leitura da parada achou\nA) Uma cláusula no guia.\nB) Um registro na raiz.\nover B: o registro leva a parada a derrubar o runtime que a execução iniciou.\n' >> "$session/decisions-items.txt"
	run "$session"
	sed -i '/^D16\./,$d' "$session/decisions-items.txt"
	# an item that breaks the layout is named, and the files stay as they were
	printf 'D9. sem o resto\nA) um\nC) outro\nover B: x\n' >> "$session/decisions-items.txt"
	run "$session"
	sed -i '/^D9\./,$d' "$session/decisions-items.txt"
	# an item whose option plans on a third party with no access of the session named as failed is refused too
	printf 'D13. Como reverter as máquinas?\n📌 as máquinas de teste precisam voltar ao estado limpo\n❗ o que a sessão executa lá ela faz com o acesso que tem\n🔎 defeito: recusa inteira: A; uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Pedir ao administrador que reverta pelo hipervisor.\nB) Reverter da sessão.\nover B: não depende de ninguém.\n' >> "$session/decisions-items.txt"
	run "$session"
	sed -i '/^D13\./,$d' "$session/decisions-items.txt"
	# an item whose reason is what its option leaves undone is refused with the questions of the merit, as in a
	# reply, and so is one whose reason is a tie and a size
	printf 'D14. Documenta o limite?\n📌 a parada lê os arquivos instalados\n❗ um arquivo removido sob a execução muda a parada\n🔎 limite: uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Uma cláusula no guia.\nB) Um registro na raiz.\nover B: não adiciona nada à raiz para duas sequências que nada na árvore roda.\n' >> "$session/decisions-items.txt"
	printf 'D17. Onde o teste mora?\n📌 o caso novo de uma suite\n❗ um caso fora da suite não roda\n🔎 defeito: recusa inteira: A; uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Na suite que já existe.\nB) Num script próprio.\nover B: pega o mesmo defeito, sem script novo, em 12 linhas.\n' >> "$session/decisions-items.txt"
	run "$session"
	sed -i '/^D14\./,$d' "$session/decisions-items.txt"
	# an item whose 🔎 line opens with no kind is refused, and so is one of a defect whose recommended option only
	# documents it
	printf 'D18. Documenta a segunda execução?\n📌 o script roda duas vezes\n❗ a segunda execução sobe outro runtime\n🔎 uma execução o reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Recusar a segunda execução.\nB) Uma cláusula no guia.\nover B: a segunda execução não sobe outro runtime.\n' >> "$session/decisions-items.txt"
	printf 'D19. Documenta a segunda execução?\n📌 o script roda duas vezes\n❗ a segunda execução sobe outro runtime\n🔎 defeito: recusa inteira: A; uma execução o reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Uma cláusula no guia.\nB) Recusar a segunda execução.\nover B: quem lê sabe disso antes de escrever a chamada.\n' >> "$session/decisions-items.txt"
	run "$session"
	sed -i '/^D18\./,$d' "$session/decisions-items.txt"
	# a directory whose name holds a | and a & is named whole ahead of what a refused item is refused for
	mkdir "$session/a|&" &&
		printf 'D20. Lê a constante por ponto de uso?\n📌 o compilador lê as constantes\n❗ o contrato diz onde\n🔎 necessidade: uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Lê uma vez.\nB) Lê onde o programa usa.\nover B: o contrato existente fica como está.\n' > "$session/a|&/decisions-items.txt"
	echo '$ decisions-render.sh <session>/a|&'
	bash "$render" "$session/a|&" 2>&1
	echo "exit $?"
	# nothing open, the last item answered with no line above it
	printf 'D10. Outra?\n📌 a\n❗ b\n🔎 defeito: recusa inteira: A; uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) um\nB) dois\nover B: c.\nanswered: B\n' > "$session/decisions-items.txt"
	run "$session"
	echo "--- sha256sum -c"
	(cd "$session" && sha256sum -c decisions.sum 2>&1)

	# in English, decision.sh reading its merit and its recommendation as it reads the Portuguese ones
	rm "$session"/decisions*
	printf 'D21. Read the file once?\n📌 the script reads the items\n❗ each read costs a turn\n🔎 need: a reading of the code found it, no run reproduced it; the tree has one caller and no known consumer uses it\n⏸ waits for the layout\nA) Yes.\nB) No.\nC) At each reply.\nover B: the session reads the file in one turn.\nover C: a reply with no decision opens no file.\n\nD22. Keep the name of the file?\n📌 the name of the file\n❗ it is the path he opens\n🔎 need: a reading of the code found it, no run reproduced it; the tree has one caller and no known consumer uses it\nA) Yes.\nB) No.\nover B: he opens the same path.\n' > "$session/decisions-items.txt"
	HARNESS_LANG=en run "$session"
	echo 'answered: A, keep it' >> "$session/decisions-items.txt"
	HARNESS_LANG=en run "$session"

	# as a session runs it, under its id, its transcript and the reader's runs where Claude Code keeps them
	export CLAUDE_CODE_SESSION_ID=cases CLAUDE_CONFIG_DIR=$scratch/claude
	mkdir -p "$CLAUDE_CONFIG_DIR/projects/p"
	: > "$CLAUDE_CONFIG_DIR/projects/p/cases.jsonl"
	printf 'D20. Lê o arquivo uma vez?\n📌 o script lê os itens\n❗ cada leitura custa um turno\n🔎 necessidade: uma leitura do código achou, nenhuma execução a reproduziu; a árvore tem um chamador e nenhum consumidor conhecido a usa\nA) Sim.\nB) Não.\nover B: a sessão lê o arquivo num turno só.\n' > "$session/decisions-items.txt"
	in_session
	read_item D20 holds
	in_session
	sed -i 's/num turno só/em um turno/' "$session/decisions-items.txt"
	in_session
	# a `checked` line the read saw is no answer to its objection
	echo 'checked B: a resposta a uma leitura anterior' >> "$session/decisions-items.txt"
	read_item D20 given
	in_session
	sed -n '/^D20\./,$p' "$session/decisions.txt"
	# the session's answer goes to the file beside the objection, with no read
	echo 'checked B: o turno é o único que lê o arquivo, tools/decisions-render.sh:42' >> "$session/decisions-items.txt"
	in_session
	sed -n '/^D20\./,$p' "$session/decisions.txt"
	HARNESS_LANG=en bash "$render" "$session" 2>&1
	sed -n '/^D20\./,$p' "$session/decisions.txt"
	# a decision read twice is read no more, and its later read stands for what changed since
	sed -i 's/em um turno/num turno, e só um/' "$session/decisions-items.txt"
	in_session
	# an answered decision keeps no read for one that takes its ID later
	echo 'answered: A' >> "$session/decisions-items.txt"
	echo '$ decisions-render.sh <session>, answered'
	bash "$render" "$session" 2>&1
	echo "exit $?"
	echo "reads left: $(find "$session/read" -type f | wc -l)"
} | sed -e "s|$session|<session>|g" -e "s|$render|<render>|g" \
	-e 's/^[0-9a-f]\{64\}  /<sum>  /' -e 's/^\(Decisões\|Decisions\): .*/\1: <now>/' -e 's/^\(D[0-9]* \)([0-9/ :-]*)/\1(<now>)/' > "$scratch/got"
diff <(sed '1,/^$/d' "$dir/cases/decisions-render.txt") "$scratch/got" && echo "decisions-render-cases: same"

