#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what queue-idle.cases reads: two hand-offs under handoff/, pt.md and
# en.md, whose queues hold example/one#1, whose item wraps, and example/two#22 beside an item with no issue, and
# name example/three#3 outside the queue; the replies idle, which names neither, flight, cleared, both and near,
# which names numbers that only begin or end as those; and the transcripts of sessions that a start named each
# hand-off to: pt and en, which read theirs, unread, which did not, called, which read it and then named
# example/one#1 in a call and example/two#22 in a text, and moved, which read pt.md by its name after a cd.
#
# Usage: bash tools/checks/cases/queue-idle.fixture.sh <dir>

cd "$1" && mkdir handoff || exit 1
queue() {
	printf '# Hand-off\n\n## %s\n1. The first item,\n   example/one#1.\n2. An item with no issue.\n3. example/two#22, after it.\n\n## %s\n1. example/three#3\n' "$1" "$2"
}
queue 'Lançar primeiro' 'Feito nesta sessão' > handoff/pt.md
queue 'Launch first' 'Done' > handoff/en.md
printf 'The bump merged.\n' > idle
printf 'The bump merged, and the suite is running.\n' > flight
printf 'The bump merged, and nothing is running.\n' > stopped-en
printf 'O bump entrou, e nada está rodando.\n' > stopped-pt
printf 'The bump merged.\n\n# THE SESSION CAN BE CLEARED\n' > cleared
printf 'example/one#1 waits for the lab, and example/two#22 for it.\n' > both
printf 'example/one#12 and other.example/two#22 merged.\n' > near

start() {
	jq -nc --arg path "$PWD/handoff/$1.md" \
		'{type: "attachment", attachment: {content: ("a first message of only \"continue\" continues " + $path + ":\n" + $path)}}'
}
call() {
	jq -nc --arg command "$1" '{type: "assistant", message: {content: [{type: "tool_use", name: "Bash", input: {command: $command}}]}}'
}
said() { jq -nc --arg text "$1" '{type: "assistant", message: {content: [{type: "text", text: $text}]}}'; }
for name in pt en; do
	{ start $name; call "cat $PWD/handoff/$name.md"; } > $name
done
{ start pt; call 'git status'; } > unread
{ start pt; call "cd $PWD/handoff; cat pt.md"; } > moved
{ start pt; call "cat $PWD/handoff/pt.md"; call 'git log --grep example/one#1'; said 'example/two#22 waits.'; } > called

