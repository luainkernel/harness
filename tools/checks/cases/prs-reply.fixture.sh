#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what prs-reply.cases reads: the directory of a session, which a
# link under /tmp names, with the prs.state a render leaves, the replies, one a file, and the transcripts:
# pushed before the list was read, pushed after it, one that only read about a push after it, one whose
# agent merged after it, one of a session that rendered no list and one with no title; and replaced and
# merged, projects that replace the decision and the merge convention.
#
# Usage: bash tools/checks/cases/prs-reply.fixture.sh <dir>

dir=$1
name=prs-reply-cases-${dir##*/} # two runs at once would share a link
session=/tmp/session-$name
find /tmp -maxdepth 1 -name 'session-prs-reply-cases-*' -xtype l -delete # the links of runs that ended
mkdir "$dir/session" && ln -sfn "$dir/session" "$session" || exit 1
printf '%s\n' 1767312000 $'now\texample/one#1\t' $'held\texample/one#3\tCI falhou' \
	$'held\texample/one#4\tsem revisão de agente' $'now\texample/two#4\t' $'held\texample/one#13\tCI rodando' \
	$'approved\texample/one#6\t' $'other\texample/one#8\t' > "$dir/session/prs.state"

# the transcript <name>.jsonl of a session titled <title>, empty for none
transcript() {
	: > "$dir/$1.jsonl"
	[ -z "$2" ] || jq -nc --arg title "$2" '{type: "custom-title", customTitle: $title}' >> "$dir/$1.jsonl"
}
# a Bash call of <command> at <time>, appended to <file>
call() {
	jq -nc --arg time "$2" --arg command "$3" '{type: "assistant", timestamp: $time, message: {role: "assistant",
		content: [{type: "tool_use", id: "t", name: "Bash", input: {command: $command}}]}}' >> "$dir/$1"
}
before=2026-01-01T00:00:00.000Z after=2026-01-03T00:00:00.000Z
transcript read "$name"
call read.jsonl $before 'git push origin HEAD'
transcript pushed "$name"
call pushed.jsonl $after 'cd /w && git -C /w/t push --force-with-lease origin HEAD:refs/heads/b'
transcript grepped "$name"
call grepped.jsonl $after 'git log --grep="git push" | grep merge'
transcript agent "$name"
mkdir -p "$dir/agent/subagents/workflows/wf" || exit 1
call agent/subagents/workflows/wf/agent-a.jsonl $after 'gh pr merge 3 -R example/one --rebase'
transcript nolist "$name-none"
transcript untitled ""
# the project <name> whose harness.conf replaces the convention <convention>
project() {
	git -C "$dir" init -q "$1" && mkdir "$dir/$1/.agents" && echo "replaces=$2" > "$dir/$1/.agents/harness.conf"
}
project replaced decision && project merged merge || exit 1

# the reply <file>
reply() { printf '%s\n' "$2" > "$dir/$1"; }
# what tells him to read a pull request the list has as not ready, its CI failed or its review missing; named and
# namednone only name the file of a list, and count only says how many wait
reply asked 'Revise a example/one#3.'
reply waits 'A [one#4](https://github.com/example/one/pull/4) espera a sua revisão.'
reply ready 'example/one#3 is ready for your review.'
reply url 'Para você ler: https://github.com/example/one/pull/3'
reply bare 'As PRs #1 e #3 aguardam você.'
reply under $'**Esperam a sua revisão:**\n\n- example/one#1\n- example/one#3, a das tabelas'
reply heading $'## Para você revisar\n- example/one#4'
reply named "A fila está em $session/prs.txt."
reply count 'Há 3 PRs que esperam a sua leitura.'
reply namednone "A fila está em $session-none/prs.txt."
# what only mentions one, or says it is not ready
reply mention 'A example/one#3 teve o CI falho e eu a conserto.'
reply denied 'A example/one#3 ainda não está pronta para a sua revisão.'
reply later 'Quando a CI passar, a example/one#3 vai para a sua revisão.'
reply without 'A example/one#4 foi mergeada sem a sua revisão.'
reply english 'example/one#3 is not ready for your review.'
reply underno $'Esperam a sua revisão:\n- example/one#1\n- example/one#3: ainda não, o CI falhou'
reply quoted 'O guard recusou "revise a example/one#3" ontem.'
reply over 'Revise a example/one#1; a example/one#3 está com o CI falho.'
reply ended $'Esperam a sua revisão:\n- example/one#1\n\nO resto segue:\n- example/one#3'
# what the list has to read, what he approved, one of another account and one it does not hold
reply now 'Para você ler: example/one#1.'
reply approved 'A example/one#6 espera a sua aprovação.'
reply other 'Revise a example/one#8.'
reply samenumber 'Revise a #4.'
reply similar 'Revise a example/one#1 e a two#4.'
reply unlisted 'Revise a example/one#30.'
# no pull request asked of him
reply decision 'A decisão D5 espera a sua revisão.'
reply nothing 'Nada para você revisar nas PRs.'

