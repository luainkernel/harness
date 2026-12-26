#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what orders.cases reads: a session's directory a verdict or a
# refusal, its orders.txt recorded by orders.sh --record, the two messages of 2026-12-22 of
# luainkernel/harness#784 among them; the replies, one quoting the "rule text" lines of those cases; the
# transcripts, one of whose replies quoted the first and others that launched a workflow or a command; a message
# of several lines, quotes and backslashes, whose entry and whose mode it holds here, since a case reads a verdict
# alone; an entry a session with no name held, of the process 7777, what on-prompt.sh records for one of the
# process asking, handed a question, and of the process excluded, handed what carries no words of the
# maintainer's; the hand-offs that carry the task of example/project#1, mention the issue alone or drop it;
# handoff/tasks.md, which holds its "task" line twice beside a mention of #2, with the transcripts of the sessions
# on-start.sh named it to, continuing.jsonl, which read it, and shown.jsonl, which did not; the entry a session
# with no name, of the process 8888, held as it continued it, and a copy of it of the process 9999; named.sh and unnamed.sh; and a gh under stub/ that answers,
# through the filter --jq hands it, luainkernel/harness#1, open with a script, #2, merged with one, #3, closed
# unmerged, #4 and #5, Markdown alone, open and merged, #7 and #8, open and merged, whose files it does not
# answer, example/harness#1 and luainkernel/lunatik#1, open with a script, the issues example/project#1, open,
# and #2, closed, and every other path with a 404. The gh under down/ answers nothing and the one under gone/ a
# 404 to every call. The gh under shut/ answers that every issue is closed.
#
# Usage: bash tools/checks/cases/orders.fixture.sh <dir>

dir=$1
orders=$(cd "$(dirname "$0")/.." && pwd)/orders.sh
export CLAUDE_PROJECT_DIR=$dir CLAUDE_PID=fixture
cd "$dir" || exit 1
grave='Foi uma falha extremamente grave, vc deve previnir que isso aconteça novamente.. check, hook, não sei como.. mas algum mecanismo que enforce'
base='A guarda é para vc não ter levado isso para base, quando pedi explicitamente'
text='rule text luainkernel/harness#4: the reply is what a model writes'
merged='rule text luainkernel/harness#5: the reply is what a model writes'

# an entry of <message> in the orders.txt of the session's directory <name>
record() {
	printf '%s\n' "$2" > message
	bash "$orders" --record "$1" message none.jsonl > /dev/null || exit 1
}

# the directory <name> of a session, an entry of his message under each <verdict>
session() {
	local name=$1 verdict
	shift
	for verdict; do
		record "$name" "$base"
		printf '%s\n' "$verdict" >> "$name/orders.txt"
	done
}

: > none.jsonl
printf 'Feito.\n' > reply
printf 'Só o texto segura a regra: `%s`.\n' "$text" "$merged" > quote
jq -nc --arg text "Só o texto a segura: \`$text\`." '{type: "assistant", message: {role: "assistant",
	content: [{type: "text", text: $text}]}}' > quoted.jsonl || exit 1
jq -nc '{type: "assistant", message: {role: "assistant", content: [{type: "text", text: "Feito."}]}}' > unquoted.jsonl || exit 1

# the transcript of a session one of whose calls printed <text>
launched() {
	jq -nc --arg text "$1" '{type: "user", message: {content: [{type: "tool_result", content: $text}]}}'
}
launched 'Workflow launched in background. Task ID: w1' > running.jsonl || exit 1
{ cat running.jsonl; jq -nc '{type: "queue-operation", operation: "enqueue",
	content: "<task-notification>\n<task-id>w1</task-id>\n<status>completed</status>"}'; } > returned.jsonl || exit 1
launched 'Command running in background with ID: b1' > command.jsonl || exit 1

record messages "$grave"
record messages "$base"
mkdir none asked excluded
session once task question
session ordered 'task example/project#1'
session finished 'task example/project#2'
session absent 'task example/project#3'
session unnumbered 'task #1'
session open 'rule luainkernel/harness#1'
session fork 'rule example/harness#1'
session merged 'rule luainkernel/harness#2'
session closed 'rule luainkernel/harness#3'
session missing 'rule luainkernel/harness#6'
session lunatik 'rule luainkernel/lunatik#1'
session markdown 'rule luainkernel/harness#4'
session markdownmerged 'rule luainkernel/harness#5'
session unlisted 'rule luainkernel/harness#7'
session unlistedmerged 'rule luainkernel/harness#8'
session down 'rule luainkernel/harness#3'
session junk 'done, the card says it'
session second task ''
session textquoted "$text"
session textleft "$text"
session textpast "$text"
session textunquoted "$text"
session textbare 'rule text luainkernel/harness#4:'
session textmissing "$text"
sed -i 's/#4/#6/' textmissing/orders.txt
session textmerged "$merged"
session adopting task
printf 'O1 2026-12-22 23:10\n> %s\n' "$grave" > held
mkdir -p scratch/orders && cp held scratch/orders/7777.txt || exit 1

# every line of his quoted, a verdict's word, an entry's header and a backslash among them, mode 600
record quoted $'veja "isto" e \'aquilo\':\ntask\nO9 2026-01-01 00:00\n$HOME `id` a\\ntask'
[ "$(sed 1d quoted/orders.txt)" = $'> veja "isto" e \'aquilo\':\n> task\n> O9 2026-01-01 00:00\n> $HOME `id` a\\ntask' ] &&
	[ "$(stat -c %a quoted/orders.txt)" = 600 ] || exit 1
printf ' \n' > blank

# <message> handed to the hook that records every message, by a session with no name, of the process <pid>
hook() {
	jq -nc --arg prompt "$2" '{session_id: "fixture", prompt: $prompt}' |
		CLAUDE_PID=$1 bash "${orders%/tools/*}/.claude/hooks/on-prompt.sh" > /dev/null || exit 1
}

# a question is recorded too, and what carries no words of his is not
hook asking 'o acordo nao era implementar harness sem reviewer?'
for said in $'<task-notification>\n<status>completed</status>' '<agent-message from="review:113">done</agent-message>' \
	'<cross-session-message from="s2">done</cross-session-message>' auto 'auto off' continue \
	'Permission granted for this exact command only, as one whole string: "bash a.sh"' \
	'Your claude.ai usage limit has reset. Continue the task you were working on.'; do
	hook excluded "$said"
done

answer() {
	mkdir -p "answers/repos/$1/pulls/$2" && printf '{"state": "%s", "merged_at": %s}\n' "$3" "$4" > "answers/repos/$1/pulls/$2.json" || exit 1
	[ -z "$5" ] || printf '[{"filename": "%s"}, {"filename": "tools/checks.md"}]\n' "$5" > "answers/repos/$1/pulls/$2/files.json" || exit 1
}
answer luainkernel/harness 1 open null tools/checks/orders.sh
answer luainkernel/harness 2 closed '"2026-12-22T22:00:00Z"' tools/checks/pre-commit
answer luainkernel/harness 3 closed null tools/checks/orders.sh
answer luainkernel/harness 4 open null AGENTS.md
answer luainkernel/harness 5 closed '"2026-12-22T22:00:00Z"' AGENTS.md
answer luainkernel/harness 7 open null
answer luainkernel/harness 8 closed '"2026-12-22T22:00:00Z"'
mkdir -p answers/repos/example/project/issues
printf '{"state": "open"}\n' > answers/repos/example/project/issues/1.json
printf '{"state": "closed"}\n' > answers/repos/example/project/issues/2.json
printf 'A parte de hoje entrou. example/project#1 segue aberta. Nada mais espera você.\n' > dropped
printf 'example/project#1 espera a revisão da release.\n' > waiting
printf 'example/project#12 espera a revisão da release.\n' > near
printf 'O gate de example/project#1 está rodando.\n' > flying
printf 'Nada em andamento.\n' > stopped
printf 'example/project#1 segue aberta, e nada mais espera você.\n' > denied
printf 'example/project#1 is no longer blocked.\n' > unblocked
printf 'example/project#1 não está mais bloqueada.\n' > freed
printf 'Terminei o que estava em andamento, e nada espera você.\n' > finishing
printf 'Entrou.\n\n**THE SESSION CAN BE CLEARED**\n' > cleared
printf '## Queue\n1. task example/project#1: what is left.\n' > carrying.md
printf '## Queue\n1. example/project#1: what is left.\n' > mentioning.md
printf '## Queue\n1. example/project#7: another.\n' > dropping.md

mkdir handoff inherited unread midturn && cp "${orders%/*}/cases/named.sh" . || exit 1
printf '## Queue\n1. task example/project#1: what is left.\n2. example/project#2, no order of his.\n\nStill open: O3 task example/project#1.\n' > handoff/tasks.md
jq -nc --arg path "$PWD/handoff/tasks.md" '{type: "attachment", attachment: {content: ("continues " + $path + ":")}}' > shown.jsonl || exit 1
{ cat shown.jsonl; jq -nc --arg command "cat $PWD/handoff/tasks.md" '{type: "assistant", message: {content: [{type: "tool_use",
	name: "Bash", input: {command: $command}}]}}'; } > continuing.jsonl || exit 1
CLAUDE_PID=8888 bash "$orders" "" dropped continuing.jsonl > /dev/null
cp scratch/orders/8888.txt scratch/orders/9999.txt || exit 1
# sourced through BASH_ENV before the check a case runs, it runs that check itself with "" as <directory>, a session with no
# name, and exits with its code: a case cannot pass "", since its arguments are split at blanks. With $ONLY set it prints
# the output only where that is exactly $ONLY, and with $ONLY empty, the lines that hold $FOUND
cat > unnamed.sh <<'UNNAMED'
unset BASH_ENV
if [ "$1" = --carried ]; then set -- "$1" "" "${@:2}"; else set -- "" "$@"; fi
printed=$(bash "$0" "$@")
code=$?
if [ -z "$ONLY" ]; then grep -F -- "$FOUND" <<< "$printed"; elif [ "$printed" = "$ONLY" ]; then echo "$ONLY"; fi
exit $code
UNNAMED
answer example/harness 1 open null .claude/hooks/on-stop.sh
answer luainkernel/lunatik 1 open null tools/checks/orders.sh

mkdir stub down gone shut
printf '#!/bin/sh\necho closed\n' > shut/gh
cat > stub/gh <<'STUB'
#!/bin/bash
for arg; do
	[ "$prev" = --jq ] && filter=$arg
	[[ $arg == repos/* ]] && path=${arg%%\?*}
	prev=$arg
done
answer=$(dirname "$0")/../answers/$path.json
[ -f "$answer" ] || { echo 'gh: Not Found (HTTP 404)' >&2; exit 1; }
jq -r "$filter" "$answer"
STUB
printf '#!/bin/sh\necho "error connecting to api.github.com" >&2\nexit 1\n' > down/gh
printf '#!/bin/sh\necho "gh: Not Found (HTTP 404)" >&2\nexit 1\n' > gone/gh
chmod +x stub/gh down/gh gone/gh shut/gh

