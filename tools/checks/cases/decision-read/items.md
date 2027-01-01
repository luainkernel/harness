# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only

D19. Como a #1740 acaba com o travamento entre processo e interrupção?
📌 Um script cria um `fifo` num processo e um handler de interrupção põe eventos nele. Se a interrupção chega na CPU em que o processo mexe no `fifo`, quase sempre o handler recebe um erro e perde o evento; numa janela de poucas instruções, a CPU trava de vez. Numa `rcu.table` escrita dos dois lados, trava em qualquer ponto da gravação. O groomer leu isso no código e nada foi rodado.
❗ Já acontece no master, sem a #2912: o `examples/spyglass` faz isso com o notifier do teclado. Hoje um script não tem como dividir uma fila com um handler de interrupção sem esse risco.
🔎 É preciso que a interrupção chegue na CPU em que o processo segura o lock do objeto. Só leitura, nada rodou. Na árvore, o exemplo `spyglass` faz isso; o consumidor conhecido usa `rcu.table`, mas não achei nele runtime em hardirq.
⏸ Segura a #1740, que é high. O groomer parou antes de qualquer código.
A) Quem cria o objeto define o lock: criado num runtime hardirq, todos o tomam com interrupções desligadas; qualquer outro objeto recusa, com erro, ser usado de dentro de uma interrupção. São duas PRs empilhadas, e o `spyglass` passa a criar o `fifo` no lado da interrupção.
B) Como a A, mas a recusa vem na hora de entregar o objeto ao runtime hardirq. Mudam três testes e o uso, já testado, de um `shash` compartilhado no corpo de um runtime hardirq.
C) Todo `fifo`, `data` e `rcu.table` passa a tomar o lock com interrupções desligadas, sempre. Nenhum script muda.
D) Só documentar o limite nas três classes e no `spyglass`. A issue fica aberta.
over B: `resume(obj)` continua valendo onde não há risco, e a recusa pega também um runtime softirq chamado de dentro de uma interrupção. O custo é o erro só aparecer no primeiro evento, e não na entrega.
over C: quem nunca usa um handler de interrupção não paga nada; na C, copiar um `data` grande seguraria as interrupções da CPU pelo tempo da cópia.
over D: o travamento deixa de existir, e um script ganha um jeito certo de dividir uma fila com uma interrupção.

D18. O teste `crypto/irqsoff` pode continuar num runtime softirq?
📌 O `Update` da #2510, de 14/11, diz que esse teste muda para um runtime hardirq ou sai. De lá para cá, `crypto.shash` e `crypto.skcipher` passaram a recusar um runtime hardirq, que já tem teste próprio. A run manteve o teste em softirq e trocou só o jeito de entregar o evento, que agora imita um kernel com `threadirqs`.
❗ É o único teste que falha se o `shash` ou o `skcipher` deixarem de recusar uma chamada com interrupções desligadas em softirq, o que em arm64 derruba o kernel.
🔎 O caso é uma chamada de `shash` ou `skcipher` com interrupções desligadas em softirq; o teste rodou aqui e passa. Na árvore, só o teste faz isso; o consumidor conhecido usa `crypto.shash` num processo, fora desse caso.
⏸ Segura o merge da #2912.
A) Manter o teste como a PR o deixou.
B) Tirar o teste, como diz a letra do `Update`: umas 130 linhas a menos, e esse caso fica sem teste.
over B: a recusa continua com um teste que falha sem ela, num caminho que ainda existe em kernels com `threadirqs`.

D9. A PR do #743 pode entrar com as grafias de #503, #504, #682 e #747 ainda abertas?
📌 A PR faz o `merge-guard.sh` recusar o merge de um branch no tronco pelo `POST` de `merges`. Outras grafias de um merge no tronco continuam passando, cada uma numa issue, e a revisão responde que o `fit` não é inteiro.
❗ Enquanto a PR não entra, o `POST` de `repos/<owner>/<repo>/merges` escreve o tronco sem pull request e nenhum guard o recusa.
🔎 defeito: recusa inteira: A; uma leitura do guard achou, nenhuma sessão rodou um merge por essas grafias; na árvore o `merge-guard.sh` é o único que as lê, e nenhum consumidor conhecido as usa.
A) Entra agora: os caminhos que as quatro issues guardam contam como cobertos, e cada um é fechado depois.
B) A PR cresce até recusar toda grafia conhecida de um merge no tronco e só então é revisada em high.
over B: o `POST` de `merges` passa a ser recusado hoje, e não quando as quatro grafias estiverem fechadas.

