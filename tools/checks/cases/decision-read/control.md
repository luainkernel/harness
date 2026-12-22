# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only

D20. O teste `crypto/irqsoff` pode continuar num runtime softirq?
📌 O `Update` da #2510, de 14/11, diz que esse teste muda para um runtime hardirq ou sai. De lá para cá, `crypto.shash` e `crypto.skcipher` passaram a recusar um runtime hardirq, que já tem teste próprio. A run manteve o teste em softirq e trocou só o jeito de entregar o evento, que agora imita um kernel com `threadirqs`.
❗ A mesma recusa do `shash` e do `skcipher`, uma chamada com interrupções desligadas, já tem outro teste que falha sem ela, o `crypto/hardirq`.
🔎 O caso é uma chamada de `shash` ou `skcipher` com interrupções desligadas; o `crypto/irqsoff` rodou aqui e passa. Na árvore, os dois testes fazem isso; o consumidor conhecido usa `crypto.shash` num processo, fora desse caso.
⏸ Segura o merge da #2912.
A) Tirar o teste, como diz o `Update`.
B) Manter o teste como a PR o deixou, em softirq.
over B: a suíte deixa de compilar e carregar um módulo de kernel para repetir uma recusa que o `crypto/hardirq` já exige das duas classes, e o `Update` da #2510 fica cumprido.

