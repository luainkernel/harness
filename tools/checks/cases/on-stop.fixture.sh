#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the transcripts the cases of the file of the decisions and of
# the next item named ready in on-stop.cases read, each a turn that opens on a prompt and makes the
# calls its name says; replaced, a project that replaces the decision convention; and the mark
# on-prompt.sh leaves for a maintainer away, of the process 4242 the last cases of on-stop.cases name;
# woken, a turn a run's notification started after a reply that ended on the clear notice, and spoken,
# one a message of the maintainer's started after it; asked.md, the items whose D61 a reader of the checkout's
# runs passed, and unread.md, D61 reworded after the read; and held and launching, directories whose hand-off,
# of the process 4343, holds a step for his word or names it as a launch; and returned, a session handed
# a reply back for a number named alone, and quoted, one that only read a record of that; and ordered,
# a directory that holds a message of the maintainer's for a session with no name, of the process 4343,
# and unjudged.jsonl and judged.jsonl, sessions whose orders.txt holds it with no verdict and with one, and
# tasked.jsonl, one whose verdict is a task with its issue, whose task line carrying's hand-off holds; and
# prs.jsonl, a session whose list of pull requests has one as not ready.
#
# Usage: bash tools/checks/cases/on-stop.fixture.sh <dir>

dir=$1
file=/tmp/session-harness/decisions.txt
items=/tmp/session-harness/decisions-items.txt

# the transcript <name>.jsonl: a prompt, then each <tool> <input as JSON> pair as a call and its result
turn() {
	local name=$1
	shift
	jq -nc '{type: "user", message: {role: "user", content: "e as perguntas?"}}' > "$dir/$name.jsonl" || exit 1
	while [ $# -gt 1 ]; do
		jq -nc --arg tool "$1" --argjson input "$2" '
			{type: "assistant", message: {role: "assistant", content: [{type: "tool_use", id: "t", name: $tool, input: $input}]}},
			{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t", content: "ok"}]}}' \
			>> "$dir/$name.jsonl" || exit 1
		shift 2
	done
}

# a Write of <path> with <content>, an Edit of the file with <new_string>, and a Bash call of <command>
write() { jq -nc --arg path "$1" --arg content "$2" '{file_path: $path, content: $content}'; }
edit() { jq -nc --arg file "$file" --arg new "$1" '{file_path: $file, old_string: "x", new_string: $new}'; }
shell() { jq -nc --arg command "$1" '{command: $command}'; }

item=$'D61. Onde ficam as perguntas?\nA) um txt no /tmp.\nB) no PENDING.md.'
unnumbered=$'Onde ficam as perguntas?\nA) um txt no /tmp.\nB) no PENDING.md.'

turn none
turn read Read "$(jq -nc --arg file "$file" '{file_path: $file}')"
turn cat Bash "$(shell "cat $file")"
turn stamp Bash "$(shell "date > /w/stamp; cat $file")"
turn write Write "$(write "$file" "$item")"
turn edit Edit "$(edit y)"
turn multiedit MultiEdit "$(jq -nc --arg file "$file" '{file_path: $file, edits: [{old_string: "x", new_string: "y"}]}')"
turn heredoc Bash "$(shell "cat > $file <<'Q'"$'\n'"$item"$'\nQ')"
turn sed Bash "$(shell "sed -i '/^D60/d' $file")"
turn tee Bash "$(shell "printf 'D61\\n' | tee -a $file")"
turn mv Bash "$(shell "grep -v D60 $file > /w/q && mv /w/q $file")"
turn cp Bash "$(shell "cp /w/q $file")"
turn named Write "$(write /w/QUESTIONS.txt "$item")"
turn workdir Write "$(write /w/session-harness/decisions.txt "$item")"
turn old Write "$(write /tmp/harness-decisoes.txt "$item")"
turn srv Write "$(write "/srv$file" "$item")"
turn bak Write "$(write "$file.bak" "$item")"
turn unnumbered Write "$(write "$file" "$unnumbered")"
turn listed Write "$(write "$file" $'1. Onde ficam as perguntas?\n\n  a) um txt no /tmp.\n  b) no PENDING.md.')"
turn edit-unnumbered Edit "$(edit $'D60. Qual base?\nA) master.\n\nOnde ficam as perguntas?\nA) um txt no /tmp.')"
turn multiedit-unnumbered MultiEdit "$(jq -nc --arg file "$file" '{file_path: $file,
	edits: [{old_string: "x", new_string: "D60. Qual base?"}, {old_string: "y", new_string: "Onde ficam as perguntas?\nA) um txt no /tmp."}]}')"
turn heredoc-unnumbered Bash "$(shell "cat > $file <<'Q'"$'\n'"$unnumbered"$'\nQ')"
# the items written, by a Write or a heredoc, the render run, by bash, sh or as the command, and the
# render's text and the items only read
turn items Write "$(write "$items" "$item")"
turn items-heredoc Bash "$(shell "cat > $items <<'Q'"$'\n'"$item"$'\nQ')"
turn render Bash "$(shell "bash /w/tools/decisions-render.sh /tmp/session-harness")"
turn render-sh Bash "$(shell "/bin/sh /w/tools/decisions-render.sh /tmp/session-harness")"
turn render-run Bash "$(shell "date > /w/stamp; /w/tools/decisions-render.sh /tmp/session-harness")"
turn render-read Bash "$(shell "sed -n 1,20p /w/tools/usage.sh /w/tools/decisions-render.sh")"
turn items-read Read "$(jq -nc --arg file "$items" '{file_path: $file}')"
turn whole Write "$(write "$file" $'Decisões de 2026-12-05. Responda pelo ID e pela letra.\n\nRegras\n\n'"$item"$'\nRecomendo A, porque sobre B ele lê um arquivo só.')"
turn note Write "$(write "$file" $'Decisões de hoje.\nNota: veja a) do D61.\nD61. Onde ficam as perguntas?\nA) um txt no /tmp.')"
# a turn that pushed, one that ran a call in the background, one that watched one, one that commented
# through gh api, whose field makes it a POST, and one that only read GitHub through a GraphQL query
turn pushed Bash "$(shell "git -C /w push origin HEAD")"
turn background Bash "$(jq -nc '{command: "bash /w/wait.sh", run_in_background: true}')"
turn monitor Monitor "$(jq -nc '{command: "bash /w/wait.sh", description: "the suite"}')"
turn commented Bash "$(shell "gh api repos/o/r/issues/1/comments -f body=taken")"
turn queried Bash "$(shell "gh api graphql -f query='{viewer{login}}'")"
# one that read with a field under GET, one that edited a notebook, launched a workflow or an agent,
# committed, opened a pull request, started or reran a CI run, posted through gh api's method, or
# ran a GraphQL mutation
turn searched Bash "$(shell "gh api -X GET search/issues -f q=repo:o/r")"
turn notebook NotebookEdit "$(jq -nc '{notebook_path: "/w/n.ipynb", new_source: "x"}')"
turn workflow Workflow "$(jq -nc '{scriptPath: "/w/run.js"}')"
turn agent Agent "$(jq -nc '{subagent_type: "Explore", prompt: "x"}')"
turn committed Bash "$(shell "git -C /w commit -m x")"
turn opened Bash "$(shell "gh pr create --fill")"
turn dispatched Bash "$(shell "gh workflow run checks.yml --ref review/1")"
turn reran Bash "$(shell "gh run rerun 42 --failed")"
turn posted Bash "$(shell "gh api -X POST repos/o/r/issues/1/labels")"
turn mutated Bash "$(shell "gh api graphql -f query='mutation{closeIssue(input:{issueId:\"x\"}){clientMutationId}}'")"
# a txt of the answers written by a Write or a heredoc, one written by a name that runs on past .txt,
# and one written under another root than /tmp
answers=/tmp/session-harness/respostas.txt
turn answers Write "$(write "$answers" $'Respostas\n')"
turn answers-heredoc Bash "$(shell "cat > $answers <<'Q'"$'\nRespostas\nQ')"
turn answers-bak Write "$(write "$answers.bak" $'Respostas\n')"
turn answers-srv Write "$(write "/srv$answers" $'Respostas\n')"
# the file and the txt of the answers written in the turn before the last prompt, and the file in this
# one before a compaction's summary
turn earlier Write "$(write "$file" "$item")"
jq -nc '{type: "user", message: {role: "user", content: "e as perguntas?"}}' >> "$dir/earlier.jsonl" || exit 1
turn earlier-answers Write "$(write "$answers" $'Respostas\n')"
jq -nc '{type: "user", message: {role: "user", content: "e as perguntas?"}}' >> "$dir/earlier-answers.jsonl" || exit 1
turn compacted Write "$(write "$file" "$item")"
jq -nc '{type: "user", isCompactSummary: true, message: {role: "user", content: "This session is being continued."}}' \
	>> "$dir/compacted.jsonl" || exit 1

# a reply that ended on the clear notice, then a notification, or a message of the maintainer's and the reply to it
notice=$'---\n\n# 🧹🧹🧹 THE SESSION CAN BE CLEARED 🧹🧹🧹\n\n1. `/clear`\n2. `continue`\n\nHand-off: `h.md`\n\n---'
jq -nc '{type: "user", timestamp: "2026-12-17T09:30:00Z", message: {role: "user", content: "go"}}' > "$dir/woken.jsonl" || exit 1
jq -nc --arg text "$notice" '{type: "assistant", message: {role: "assistant", content: [{type: "text", text: $text}]}}' >> "$dir/woken.jsonl" || exit 1
cp "$dir/woken.jsonl" "$dir/spoken.jsonl" || exit 1
jq -nc '{type: "user", timestamp: "2026-12-17T10:00:00Z", message: {role: "user", content: "<task-notification>\n<status>completed</status>\n</task-notification>"}}' >> "$dir/woken.jsonl" || exit 1
jq -nc '{type: "user", timestamp: "2026-12-17T10:00:00Z", message: {role: "user", content: "continue"}}' >> "$dir/spoken.jsonl" || exit 1
jq -nc '{type: "user", timestamp: "2026-12-17T10:01:00Z", message: {role: "user", content: "<task-notification>\n<status>completed</status>\n</task-notification>"}}' >> "$dir/spoken.jsonl" || exit 1

# the item of the decision the replies lay out, the reader's run that passed it, and the item edited after it
printf '%s\n' 'D61. Onde ficam as perguntas?' '📌 a sessão pergunta' '❗ ele lê cada uma' 'A) um txt no /tmp.' 'B) no PENDING.md.' \
	'over B: ele lê um arquivo só.' > "$dir/asked.md" || exit 1
sed 's/um arquivo só/um arquivo/' "$dir/asked.md" > "$dir/unread.md" || exit 1
bash "$(dirname "$0")/reader-run.sh" "$dir/reader.jsonl" "$dir/asked.md" D61 \
	'{"reasons":[{"line":"B","claim":"um arquivo","searched":"a árvore","found":"a:1","word":"holds"}],"settled":[]}' || exit 1

git init -q "$dir/replaced" && mkdir "$dir/replaced/.agents" && printf 'replaces=decision\n' > "$dir/replaced/.agents/harness.conf" || exit 1
mkdir -p "$dir/scratch/auto" && touch "$dir/scratch/auto/4242"

# a session handed a reply back for a number named alone, and one that only read a record of that
jq -nc '{type: "user", isMeta: true, message: {role: "user",
	content: "Stop hook feedback:\nthe reply:1:A #11 mergeou.\nthe reply: names an issue or a pull request by its number alone; say what it is"}}' \
	> "$dir/returned.jsonl" || exit 1
turn quoted Bash "$(shell 'cat old.jsonl')"
jq -c --rawfile text "$dir/returned.jsonl" '(.message.content[]? | objects | select(.type == "tool_result") | .content) = $text' \
	"$dir/quoted.jsonl" > "$dir/quoted.tmp" && mv "$dir/quoted.tmp" "$dir/quoted.jsonl" || exit 1

# a session its transcript titles, whose directory under /tmp, a link to one here, holds a decisions.txt no render wrote
run=${dir##*/} # in each title: two runs at once would share a link
title=on-stop-cases-$run
find /tmp -maxdepth 1 -name 'session-on-stop-*' -xtype l -delete # the links of runs that ended
jq -nc --arg title "$title" '{type: "custom-title", customTitle: $title}' > "$dir/titled.jsonl" || exit 1
mkdir "$dir/session" && printf 'Decisões\n' > "$dir/session/decisions.txt" && ln -sfn "$dir/session" "/tmp/session-$title" || exit 1

# a message of the maintainer's, held for a session with no name, and in the orders.txt of a session, the
# directory of each a link under /tmp to one here, with no verdict and with one
order=$'O1 2026-12-22 23:10\n> O formato do log entra primeiro na base, e as outras mudanças vêm depois'
mkdir -p "$dir/ordered/scratch/orders" && printf '%s\n' "$order" > "$dir/ordered/scratch/orders/4343.txt" || exit 1
for session in unjudged judged tasked; do
	jq -nc --arg title "on-stop-$session-cases-$run" '{type: "custom-title", customTitle: $title}' > "$dir/$session.jsonl" || exit 1
	mkdir "$dir/$session" && printf '%s\n' "$order" > "$dir/$session/orders.txt" &&
		ln -sfn "$dir/$session" "/tmp/session-on-stop-$session-cases-$run" || exit 1
done
printf 'task\n' >> "$dir/judged/orders.txt" || exit 1
printf 'task example/project#1\n' >> "$dir/tasked/orders.txt" || exit 1

# a session whose hand-off holds a step for the maintainer's word, and one whose hand-off names it as a launch
mkdir -p "$dir/held/scratch/handoff" "$dir/launching/scratch/handoff" "$dir/carrying/scratch/handoff" || exit 1
printf '## Queue\n1. task example/project#1: what is left.\n' > "$dir/carrying/scratch/handoff/4343-cases.md" || exit 1
printf '## Próximo passo, com o OK dele\n' > "$dir/held/scratch/handoff/4343-cases.md" || exit 1
printf '## Próximo passo, a lançar primeiro\n' > "$dir/launching/scratch/handoff/4343-cases.md" || exit 1

# a session whose list of pull requests, the prs.state a render leaves, has one as not ready
jq -nc --arg title "on-stop-prs-cases-$run" '{type: "custom-title", customTitle: $title}' > "$dir/prs.jsonl" || exit 1
mkdir "$dir/prs" && printf '1767312000\nheld\texample/one#3\tCI falhou\n' > "$dir/prs/prs.state" &&
	ln -sfn "$dir/prs" "/tmp/session-on-stop-prs-cases-$run" || exit 1

