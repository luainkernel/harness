#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (TaskStop, Bash) hook: a session stops what runs only after it asked the maintainer and
# he answered, a task of its own that no longer serves aside. A message of his read as an order to stop is
# confirmed the same way, since a run stopped on a misreading loses all it read and wrote. Blocks (exit 2) a
# TaskStop, and a kill, pkill or killall that sends a signal, in the session's own thread, unless the
# transcript shows, for each task id, pid or name the call stops, a reply of the session that names it
# and asks, with a question mark, followed by a message of the maintainer's, or a message of his that
# names it beside a word that orders a stop: the one case in which his own words are the order, and
# no reading of them is. A TaskStop passes too, with no question, on a run that no longer serves: a tool
# result of the transcript shows that the session launched it, and a line of a message of the session's since
# the maintainer's last, `superseded: <task id>, <what replaced it>`, says why; whether that is so is the
# session's word. Whether the question says what runs, what it has done, what stopping it loses and what goes
# on if it is left is the rule's, AGENTS.md; what his answer says is his. A call of a
# subagent, which has no one to ask, a kill -0 or -l, and a transcript that cannot be read pass.
# Reads the transcript from the newest message back, and stops at the question. It sees no kill a script
# runs, and a target a variable names, which no question can name, is refused: a kill is by the pid or the name.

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
# reads no input with a try, which jq 1.6 lets catch the break that ends first(). "ok" too, where $2 is
# true, at a line of the session's that says what superseded $1, with no message of his after it
confirmed() {
	tac "$transcript" 2> /dev/null | jq -R --unbuffered -c 'fromjson? | select(.type == "user" or .type == "assistant") |
		(.message.content | if type == "string" then . else map(select(.type? == "text") | .text) | join("\n") end) as $text |
		if .type == "user" and (.isMeta | not) and (.isSidechain | not) and (.isCompactSummary | not) and
			(.message.content | if type == "string" then test("^<(task-notification>|agent-message |cross-session-message )") | not
				else all(.[]?; .type != "tool_result") end) then {human: true, text: $text}
		elif .type == "assistant" and (.isSidechain | not) then {human: false, text: $text}
		else empty end' 2> /dev/null | jq -rn --arg target "$1" --argjson launched "$2" '
		def names: ($target | gsub("(?<c>[^A-Za-z0-9])"; "\\\(.c)")) as $t | test("(^|[^A-Za-z0-9])" + $t + "([^A-Za-z0-9]|$)");
		first(foreach inputs as $m ({answered: false};
			if $m.human then
				if ($m.text | names) and ($m.text | test("stop|kill|cancel|interrupt|abort|terminate|\\bpar(e|ar)\\b|\\bmat[ae]r?\\b|interromp|encerr|aborte|cancele"; "i")) then {verdict: "ok"}
				else {answered: true} end
			elif $launched and (.answered | not) and any($m.text | split("\n")[];
				startswith("superseded: " + $target + ", ") and test(", .*[^[:space:]]")) then {verdict: "ok"}
			elif ($m.text | names) and ($m.text | test("\\?")) then {verdict: (if .answered then "ok" else "no" end)}
			else . end;
			select(.verdict) | .verdict)) // "no"'
}

# whether a tool result of the session's thread says that it launched the task $1
launched() {
	[ "$(field .tool_name)" = TaskStop ] && grep -F -- "ID: $1" "$transcript" | jq -R -e -n --arg target "$1" '
		any(inputs | fromjson? | select(.type == "user" and (.isSidechain | not)) | .message.content | arrays | .[] |
			select(.type? == "tool_result") | .content | if type == "string" then . else (.[]? | .text? // empty) end;
			startswith("Command running in background with ID: " + $target + ".") or
			startswith("Workflow launched in background. Task ID: " + $target + "\n"))' > /dev/null 2>&1
}

missing=
while IFS= read -r target; do
	launched "$target" && own=true || own=false
	[ "$(confirmed "$target" $own)" = ok ] || missing="$missing $target"
done <<< "$targets"
[ -n "$missing" ] || exit 0

echo "stop-guard: no question of the session that names${missing} is followed by an answer of the maintainer's, and no message of his orders it stopped by name. Ask him first, in the reply, and wait for his answer: what runs, what it has done, what stopping it loses in tokens and in time, and what goes on if it is left to run (AGENTS.md, \"Deciding what to change\"). His words that the session reads as an order to stop are confirmed the same way unless they name the run and say to stop it. A task this session launched that no longer serves, its input replaced or its result read by nothing, needs no question: write a line 'superseded: <task id>, <what replaced it>' before the call. A kill is by the pid or name the question names." >&2
exit 2

