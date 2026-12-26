#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what questions-file.cases reads.
#
# Replies: 'a|&.md', which lays out a decision under a name that holds a | and a &, and one <name>.md for each
# call of reply below, some that ask a choice and some that do not.
#
# Transcripts:
# - turn.jsonl, a turn that wrote no file;
# - wrote.jsonl, a turn that wrote a decisions.txt whose options stand under a question with no ID;
# - numbered.jsonl, a turn that wrote one whose question has the ID D7;
# - titled.jsonl, a session with a title, whose directory under /tmp is a link to <dir>/session, where
#   decisions.txt holds D7;
# - both.jsonl, the titled session in the turn of numbered.jsonl.
#
# Copies named.sh there too.
#
# Usage: bash tools/checks/cases/questions-file.fixture.sh <dir>

dir=$1
cp "$(dirname "$0")/named.sh" "$dir" && cd "$dir" || exit 1
printf 'A) the mutex\nB) the spinlock\nRecommendation: D1 B, because over A it takes no sleep.\n' > 'a|&.md'
: > turn.jsonl

# the transcript <name>.jsonl of a turn that wrote the decisions.txt of <content>
wrote() {
	{
		printf '{"type":"user","message":{"content":"go"}}\n'
		printf '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Write","input":{%s}}]}}\n' \
			"\"file_path\":\"/tmp/session-cases/decisions.txt\",\"content\":\"$2\""
	} > "$1.jsonl"
}
wrote wrote 'Which lock?\nA) the mutex\nB) the spinlock\n'
wrote numbered 'D7. Which lock?\nA) the mutex\nB) the spinlock\n'

title=questions-file-cases-${dir##*/} # two runs at once would share a link
find /tmp -maxdepth 1 -name 'session-questions-file-*' -xtype l -delete # the links of runs that ended
jq -nc --arg title "$title" '{type: "custom-title", customTitle: $title}' > titled.jsonl || exit 1
mkdir session && printf 'D7. Um comentário ou as issues uma a uma?\nA) um comentário.\nB) uma a uma.\n' > session/decisions.txt &&
	ln -sfn "$PWD/session" "/tmp/session-$title" || exit 1
cat titled.jsonl numbered.jsonl > both.jsonl # the titled session, in a turn that wrote the file

# the reply <name>.md of <text>, a \n in it a newline
reply() { printf '%b\n' "$2" > "$1.md"; }
one='Você quer que eu poste um comentário único em vez de corrigir as issues uma a uma?'
reply instead "$one"
reply held "A D7 está em /tmp/session-x/decisions.txt. $one"
reply unheld "Era a D8. $one"
reply plain 'Postei o comentário e corrigi as issues, uma a uma.'
reply ou 'Corrijo agora ou espero a release?'
reply or 'Should I rebase the branch or merge master into it?'
reply rather 'Do you want me to post one comment instead of editing each body?'
reply bold '**Faço o fixup agora, ou depois da release?**'
reply sentence 'A suíte passou. Mergeio a primeira ou a segunda?\nA CI está rodando.'
reply item 'Falta só isto:\n- abro a PR agora ou espero a revisão?'
reply apart-items '- rodei no 6.6 ou no 6.8\n- posso abrir a PR?'
reply lettered 'Qual caminho?\n\n- A) o mutex\n- B) o spinlock'
reply apart '**Onde fica o arquivo?** As duas pastas servem.\nA) em /tmp\nB) em scratch'
reply after 'A) o cache\nB) os logs\n\nPosso apagar os itens do A?'
reply statement 'As opções são:\nA) o mutex\nB) o spinlock'
reply approval 'O gate passou. Do you want me to merge it?'
reply aprovo 'Aprova o merge da primeira?'
reply restated 'Começo a próxima, ou seja, a dos guias?'
reply ornot 'Rodo a suíte ou não?'
reply fenced 'O guard lê:\n\n```\nfaço agora ou espero?\n```'
reply line 'Ele perguntou:\n\n> faço agora ou espero?'
reply code 'Rodo o caso `agora ou depois` do guard?'
reply quoted 'Você viu a frase "agora ou depois" no relatório?'
reply aside 'Abro a issue das listas (uma que gera ou cobra as linhas)?'
reply advised 'D8, qual lock:\nA) o mutex\nB) o spinlock\nRecomendação: D8 A, porque sobre B ele dorme.'
reply advised-held 'D7, qual comentário:\nA) um\nB) uma a uma\nRecomendação: D7 A, porque sobre B ele lê um só.'
reply launch 'Posso lançar a próxima agora, ou espero?'
reply words 'Uso o valor de outubro?'

