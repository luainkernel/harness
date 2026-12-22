#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs tools/status-render.sh over the items of a session this writes, under the gh of cases.sh answering
# from GitHub as it stood at a first render and as it stands when the maintainer asks for the status, which
# .claude/hooks/on-prompt.sh renders, both opened on the header tools/usage.sh --session prints over a
# transcript this writes, and at the session's render after it, for a session it keeps no transcript of,
# and, beside the items, the decisions.txt tools/decisions-render.sh lays out, a question of it over two lines,
# and compares what each step prints and the status.txt it leaves with cases/status-render.txt: the
# format is the one the maintainer took on 2026-12-10, and no verdict of cases.sh reads a file's text. Prints the diff and exits 1 when
# they differ.
#
# Usage: bash tools/checks/status-render-cases.sh

dir=$(cd "$(dirname "$0")" && pwd)
render=$(readlink -f "$dir/../status-render.sh")
session=$(mktemp -d /tmp/session-status-render-cases.XXXXXX) || exit 1
scratch=$(mktemp -d) || exit 1
trap 'rm -rf "$session" "$scratch"' EXIT
name=${session#/tmp/session-}
mkdir "$scratch/bin"
ln -s "$dir/cases/stub/gh" "$scratch/bin/gh"
export PATH=$scratch/bin:$PATH TZ=UTC CLAUDE_CONFIG_DIR=$scratch/config

# the session s spent 12 M of a ceiling of 100 M in a week that opened an hour ago, which the renders run in
git -C "$scratch" init -q && mkdir -p "$scratch/.agents" "$scratch/config/projects/-elsewhere" || exit 1
printf 'week=%s\ncap=100\n' "$(date -u -d '1 hour ago' +%FT%TZ)" > "$scratch/.agents/harness.conf"
jq -nc --arg t "$(date -u -d '30 minutes ago' +%FT%T.000Z)" '{type: "assistant", timestamp: $t, requestId: "s1",
	message: {model: "claude-opus", usage: {input_tokens: 0, cache_creation_input_tokens: 12000000,
	cache_read_input_tokens: 0, output_tokens: 0}}}' > "$scratch/config/projects/-elsewhere/s.jsonl"

cat > "$session/items.txt" << 'EOF'
# the session's items: sprint, tldr and done lines, then an item a line with its detail under it, those
# being done first and those the sprint plans under next:
sprint: Sprint 3 · o status sai de um script
tldr: O status é montado por tools/status-render.sh; a sessão edita só os itens que mudaram.
tldr: Uma linha de TL;DR que passa da largura do arquivo é quebrada sob o traço que a abre, como esta.
done: escrevi os itens do status
harness | luainkernel/harness#369 | review | agent
📌 o status sai dos itens e do GitHub, não de memória
❗ cada status escrito à mão gasta tokens | e perde detalhe
lunatik | luainkernel/lunatik#2800 | aguardando o CI | maintainer
👤 ele lê
luaebpf | luainkernel/luaebpf#40 | review rodando | agent
next:
plano | um item sem issue | escrever o plano de uma fase que não tem nome ainda | session
⏸ espera a D3
quebrado | luainkernel/harness#1 | sem o quarto campo
harness | luainkernel/harness#7 | ler | session
vazio |  | uma célula de 39 caracteres, acentuação | session
EOF
# the transcript names the session by its last title, which a /rename writes
printf '{"type":"custom-title","customTitle":"other"}\n{"type":"custom-title","customTitle":"%s"}\n' "$name" \
	> "$scratch/named.jsonl"
printf '{"type":"custom-title","customTitle":"%s"}\n' "$name-none" > "$scratch/none.jsonl"
# the decisions that wait, laid out by the script that writes them: a question that runs past a line wraps over two,
# and one whose emoji take two columns each wraps short of where a count of one would break it
cat > "$session/decisions-items.txt" << 'ITEMS'
D3. Qual forma o status toma, se ele lista cada decisão aberta com a pergunta inteira e não só a primeira linha dela?
📌 o status copiava só a linha que abre a pergunta
❗ ele lê a decisão pelo status e responde pelo ID
🔎 defeito: uma leitura do status achou, nenhuma execução o reproduziu; a árvore o roda a cada turno e nenhum consumidor conhecido o lê
A) A pergunta inteira.
B) A primeira linha.
over B: a pergunta cortada no meio não se responde.
D4. O status marca 🔄 um push, 👀 uma revisão e ✅ um merge, cada marca com duas colunas no terminal?
📌 uma marca toma duas colunas
❗ a linha que as conta como uma passa da largura
🔎 defeito: uma execução do status o reproduziu; a árvore o roda a cada turno e nenhum consumidor conhecido o lê
A) Sim.
B) Não.
over B: o terminal as mostra assim.
ITEMS
bash "$dir/../decisions-render.sh" "$session" > /dev/null || exit 1
issue='{"state":"open","html_url":"https://github.com/luainkernel/harness/issues/369","labels":[{"name":"medium"}],"closed_at":null}'
pull='{"state":"open","html_url":"https://github.com/luainkernel/lunatik/pull/2800","labels":[],"pull_request":{},"closed_at":null}'
ebpf='{"state":"open","html_url":"https://github.com/luainkernel/luaebpf/pull/40","labels":[{"name":"complexity: small"}],"pull_request":{},"closed_at":null}'
cat > "$scratch/first" << EOF
repos/luainkernel/harness/issues/369	$issue
repos/luainkernel/lunatik/issues/2800	$pull
repos/luainkernel/lunatik/pulls/2800	{"head":{"sha":"abcdef0123456789"},"merged_at":null,"draft":false}
repos/luainkernel/lunatik/commits/abcdef0123456789/check-runs	{"check_runs":[{"conclusion":"success"},{"conclusion":null}]}
repos/luainkernel/lunatik/pulls/2800/reviews?per_page=100	[{"id":5,"state":"APPROVED","user":{"login":"lneto"},"submitted_at":"2026-12-10T17:00:00Z"}]
repos/luainkernel/luaebpf/issues/40	$ebpf
repos/luainkernel/luaebpf/pulls/40	{"head":{"sha":"1111111aaaa"},"merged_at":null,"draft":true}
repos/luainkernel/luaebpf/commits/1111111aaaa/check-runs	{"check_runs":[]}
repos/luainkernel/luaebpf/pulls/40/reviews?per_page=100	[]
EOF
# then #369 closed, #2800 merged, #40 took a push and a review, and GitHub answers nothing of harness#1
cat > "$scratch/then" << EOF
repos/luainkernel/harness/issues/369	${issue/\"open\"/\"closed\"}
repos/luainkernel/lunatik/issues/2800	${pull/\"open\"/\"closed\"}
repos/luainkernel/lunatik/pulls/2800	{"head":{"sha":"abcdef0123456789"},"merged_at":"2026-12-10T19:00:00Z","draft":false}
repos/luainkernel/luaebpf/issues/40	$ebpf
repos/luainkernel/luaebpf/pulls/40	{"head":{"sha":"2222222bbbb"},"merged_at":null,"draft":false}
repos/luainkernel/luaebpf/commits/2222222bbbb/check-runs	{"check_runs":[{"conclusion":"failure"}]}
repos/luainkernel/luaebpf/pulls/40/reviews?per_page=100	[{"id":9,"state":"CHANGES_REQUESTED","user":{"login":"lneto"},"submitted_at":"2026-12-10T19:30:00Z"}]
EOF
sed -i '/issues\/369\t/s/"closed_at":null/"closed_at":"2026-12-10T18:00:00Z"/' "$scratch/then"

# what a render prints, its exit and the file it leaves
run() {
	echo "\$ status-render.sh $*"
	(cd "$scratch" && bash "$render" "$@" 2>&1)
	echo "exit $?"
	cat "$session/status.txt" 2> /dev/null
}
# what the hook hands the turn as the maintainer asks for the status in the session <transcript> names
ask() {
	echo "\$ on-prompt.sh status, $1"
	jq -cn --arg transcript "$scratch/$1" '{prompt: "status", session_id: "s", transcript_path: $transcript}' |
		(cd "$scratch" && bash "$dir/../../.claude/hooks/on-prompt.sh") | jq -r .hookSpecificOutput.additionalContext
}
{
	run "$session/none.txt"
	ask none.jsonl
	GH_ANSWERS=$scratch/first run --session s "$session/items.txt"
	GH_ANSWERS=$scratch/then ask named.jsonl
	GH_ANSWERS=$scratch/then run --session gone "$session/items.txt"
	echo "--- sha256sum -c"
	(cd "$session" && sha256sum -c status.sum 2>&1)
} | sed -e "s|$session|<session>|g" -e "s|$render|<render>|g" -e "s|$name|<name>|g" \
	-e 's/^\(\[status\] .*\)Status: .*, lido agora no GitHub$/\1Status: <now>, lido agora no GitHub/' \
	-e 's/^Status: .*, lido agora no GitHub$/Status: <now>, lido agora no GitHub/' \
	-e 's/~[0-9]* M na semana ([0-9]*% do teto)$/~<pace> M na semana (<pace>% do teto)/' > "$scratch/got"
diff <(sed '1,/^$/d' "$dir/cases/status-render.txt") "$scratch/got" && echo "status-render-cases: same"

