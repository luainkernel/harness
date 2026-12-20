#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (TaskStop, Bash) hook: a session stops what runs only after it asked the maintainer and
# he answered. On 2026-12-20 a session read "vamos terminar a implementacao, mas nao vamos fazer a
# revisao" as an order to stop #500's review and stopped it with TaskStop, with no question: 1.36
# million tokens read from the cache and a review that had written no finding were lost, and he wrote
# "SEMPRE antes de interromper algo confirme comigo" (luainkernel/harness#518). Blocks (exit 2) a
# TaskStop, and a kill, pkill or killall that sends a signal, in the session's own thread, unless the
# transcript shows, for each task id, pid or name the call stops, a reply of the session that names it
# and asks, with a question mark, followed by a message of the maintainer's, or a message of his that
# names it beside a word that orders a stop: the one case in which his own words are the order, and
# no reading of them is. Whether the question says what runs, what it has done, what stopping it loses
# and what goes on if it is left is the rule's, AGENTS.md; what his answer says is his. A call of a
# subagent, which has no one to ask, a kill -0 or -l, and a transcript that cannot be read pass.
# Reads the transcript from the newest message back, and stops at the question.

input=$(cat)

. "$(dirname "$0")/commands.sh"

field() {
	printf '%s' "$input" | jq -r "$1 // empty" 2> /dev/null
}

# a call inside a subagent carries agent_id, one of the main thread never does
[ -n "$(field .agent_id)" ] && exit 0
transcript=$(field .transcript_path)

targets=
case "$(field .tool_name)" in
	TaskStop) targets=$(field '.tool_input.task_id // .tool_input.shell_id') ;;
	Bash)
		case "$(command_words "$input")" in
			*kill*) ;;
			*) exit 0 ;;
		esac
		# the words each kill, pkill and killall sends a signal with names, past its options and the word
		# of an option that takes one; a signal 0 or a list sends none
		targets=$(words "$input" | awk -v us="$US" '
			{
				gsub(us, " ")
				n = split($0, w, " ")
				if (w[1] !~ /(^|\/)(kill|pkill|killall)$/)
					next
				found = 0
				for (i = 2; i <= n; i++) {
					if (w[i] ~ /^-(0|l|L)$/)
						next
					if (w[i] ~ /^-(s|n|q|u|U|P|g|G|t|T|c|J|-signal|-queue)$/) {
						i++
						continue
					}
					if (w[i] !~ /^-/) {
						print w[i]
						found = 1
					}
				}
			}')
		;;
esac
[ -n "$targets" ] || exit 0
# the call is read above whatever the transcript is, as each guard of commands.sh reads it
[ -f "$transcript" ] || exit 0

# the verdict the transcript gives for the target $1, newest message first: "ok" at a reply of the
# session that names it and asks that a message of his follows, or at a message of his that names it
# beside a word that orders a stop, and "no" at a reply that asks with none after it. The second jq
# reads no input with a try, which jq 1.6 lets catch the break that ends first()
confirmed() {
	tac "$transcript" 2> /dev/null | jq -R --unbuffered -c 'fromjson? | select(.type == "user" or .type == "assistant") |
		(.message.content | if type == "string" then . else map(select(.type? == "text") | .text) | join("\n") end) as $text |
		if .type == "user" and (.isMeta | not) and (.isSidechain | not) and (.isCompactSummary | not) and
			(.message.content | if type == "string" then test("^<(task-notification>|agent-message |cross-session-message )") | not
				else all(.[]?; .type != "tool_result") end) then {human: true, text: $text}
		elif .type == "assistant" and (.isSidechain | not) then {human: false, text: $text}
		else empty end' 2> /dev/null | jq -rn --arg target "$1" '
		def names: ($target | gsub("(?<c>[^A-Za-z0-9])"; "\\\(.c)")) as $t | test("(^|[^A-Za-z0-9])" + $t + "([^A-Za-z0-9]|$)");
		first(foreach inputs as $m ({answered: false};
			if $m.human then
				if ($m.text | names) and ($m.text | test("stop|kill|cancel|interrupt|abort|terminate|\\bpar(e|ar)\\b|\\bmat[ae]r?\\b|interromp|encerr|aborte|cancele"; "i")) then {verdict: "ok"}
				else {answered: true} end
			elif ($m.text | names) and ($m.text | test("\\?")) then {verdict: (if .answered then "ok" else "no" end)}
			else . end;
			select(.verdict) | .verdict)) // "no"'
}

missing=
while IFS= read -r target; do
	[ "$(confirmed "$target")" = ok ] || missing="$missing $target"
done <<< "$targets"
[ -n "$missing" ] || exit 0

echo "stop-guard: no question of the session that names${missing} is followed by an answer of the maintainer's, and no message of his orders it stopped by name. Ask him first, in the reply, and wait for his answer: what runs, what it has done, what stopping it loses in tokens and in time, and what goes on if it is left to run (AGENTS.md, \"Deciding what to change\"). His words that the session reads as an order to stop are confirmed the same way unless they name the run and say to stop it. A kill is by the pid or name the question names." >&2
exit 2

