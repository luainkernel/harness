#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by a check or a Stop hook that reads more of a turn than its last message: the turn a transcript
# ends on, in parts. Requires jq.
#
# `turn_open` reads a Stop input from the standard input and fails when there is nothing to read: the input
# names no transcript, or it is the stop Claude Code makes while it continues because a Stop hook refused,
# which a heuristic passes so that a false positive costs one round. Otherwise it copies the turn out of the
# transcript, from the session's last prompt, or from the end of the turn before it where the message of
# another session opened it. The transcript is read from its end, since it grows to hundreds of megabytes and
# a hook runs at every stop. A line that is no JSON, as one being written, is skipped, one with an unpaired
# surrogate is read, and a NUL, a raw byte or an escape, is left out, since grep reads a text that holds one
# as binary. `turn_dir` is then a directory of the caller's own, removed when it exits, which holds the files
# `turn` and `last` that this file reads, `turn_transcript` the transcript and `turn_cwd` the directory the
# session works in. `turn_open prompt` copies from the last prompt whatever opened the turn, for a caller that
# holds a reply to what an earlier turn of the same prompt did.
#
# `turn <part>` prints a part of the turn:
#   prompt   the prompt's text, and that of each prompt typed while the turn ran, which Claude Code
#            writes as a queued command; a background task's notification taken out, as nobody
#            wrote it
#   prompts  every prompt of the session, typed while a turn ran or not, a compaction's summary
#            left out, as the session wrote it
#   reply    the session's text, with the input's last_assistant_message where the transcript has
#            not written it yet, a blank line between two messages, so that none runs into the next
#   inputs   the input of each tool call, one a line, as JSON
#   calls    each tool call, one a line, as JSON: its name, its input, what it printed, as result, as
#            error, whether its result carries the error mark of a call that was refused or that failed,
#            as partial, whether Claude Code cut short the file that a Read returned, which it writes
#            in an entry of its own and not in the result, and, as issue, whether it read an issue or
#            a pull request
#   results  what each tool call printed, but the calls that read an issue or a pull request
#   issues   what each tool call that read an issue or a pull request printed

# what the error result of a call that did not run opens with: in Claude Code's words where it, a permission or
# the person refused it, and where a hook did
TURN_REFUSED='^(Permission for this (action|command|tool use) (was|has been) denied|Permission to use [^ ]+( with command [\s\S]*)? has been denied|The user doesn.t want to proceed with this tool use|Claude requested permissions to .*, but you haven.t granted it yet)'
TURN_GUARDED='^PreToolUse:[^ ]+ hook error: '

# the entries a session's prompt opens a turn at, the pair of entries that ends a turn its Stop hooks
# passed, a prompt typed while a turn ran, and the text of an entry. The first of the pair stands
# alone where a Stop hook refused, so the turn goes on, and the second where no Stop hook ran, as
# after an error of the API, so the next stop still reads that turn, as it does where the first holds
# the error of a hook that did not run. The pair also ends the turn of a stop that passed because it
# was the second, so no later stop reads what that turn did past the refusal
TURN_DEFS='
	def text: if type == "string" then . else map(select(.type? == "text") | .text) | join("\n") end;
	def prompt: .type == "user" and (.isCompactSummary | not) and (.isMeta | not)
		and (.isSidechain | not) and (.message.content | type == "string"
		or (map(.type?) | index("text") and (index("tool_result") | not)));
	def ended: map(.subtype?) == ["stop_hook_summary", "turn_duration"] and ((.[0].hookErrors // []) == []);
	def queued: .type == "attachment" and .attachment.type? == "queued_command"
		and .attachment.commandMode? == "prompt" and (.attachment.isMeta | not);'

# the JSON texts on stdin, one a line, with no escape of a NUL, and with the escape of each high
# surrogate that no low one then follows as that of U+FFFD, as jq reads a low one alone: jq refuses a
# whole text for such an escape. An escaped backslash and a pair are set aside under a control
# character, which JSON escapes, so they stay. A sed does it, since the time of a gsub of jq grows
# with the square of its matches, and a hook that times out refuses nothing
turn_json() {
	local slash=$'\001' pair=$'\002' high='u[dD][89abAB][0-9a-fA-F]{2}' low='u[dD][c-fC-F][0-9a-fA-F]{2}'
	LC_ALL=C sed -E 's/\\\\/'"$slash"'/g; s/\\u0000//g; s/\\('"$high"'\\'"$low"')/'"$pair"'\1/g
		s/\\'"$high"'/\\ufffd/g; s/'"$pair"'/\\/g; s/'"$slash"'/\\\\/g'
}

# the lines of <file> from its last one: tac joins a last line that no newline ends to the one before it, and
# reads a pipe whole, where it reads a file from its end
turn_lines() {
	if [ -z "$(tail -c 1 "$1")" ]; then tac "$1"; else { cat "$1"; echo; } | tac; fi
}

turn_open() {
	local input last cut='ended or '
	[ "${1-}" = prompt ] && cut=
	input=$(turn_json)
	[ "$(printf '%s' "$input" | jq -r '.stop_hook_active // false' 2> /dev/null)" = true ] && return 1
	turn_transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty' 2> /dev/null)
	last=$(printf '%s' "$input" | jq -r '.last_assistant_message // empty' 2> /dev/null)
	turn_cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2> /dev/null)
	[ -n "$turn_transcript" ] && [ -f "$turn_transcript" ] || return 1
	turn_dir=$(mktemp -d) || return 1
	trap 'rm -rf "$turn_dir"' EXIT
	# a file, and no argument of jq: Linux refuses an argument past 128 KiB, and a reply can be longer
	printf '%s' "$last" > "$turn_dir/last"
	# the lines that are no JSON drop in a jq of their own: jq 1.6's ? catches the break that ends the turn
	turn_lines "$turn_transcript" | LC_ALL=C tr -d '\000' | turn_json | jq -cR 'fromjson?' 2> /dev/null |
		jq -nc "$TURN_DEFS"'label $out |
		foreach inputs as $entry (null; [$entry, .[0]]; .[0], if '"$cut"'(.[0] | prompt) then break $out else empty end)' 2> /dev/null |
		tac > "$turn_dir/turn"
}

turn() {
	if [ "$1" = prompts ]; then
		# as text whatever its bytes: grep stops at the first match it reads as binary
		LC_ALL=C tr -d '\000' < "$turn_transcript" | grep -aE '"type": ?"(user|queued_command)"' |
			grep -avE '"type": ?"tool_result"' |
			turn_json | jq -rR "$TURN_DEFS"'fromjson? | if prompt then .message.content | text
				elif queued then .attachment.prompt | text else empty end' 2> /dev/null
		return
	fi
	jq -rs --arg part "$1" --rawfile last "$turn_dir/last" "$TURN_DEFS"'
		def read_issue: tojson | test("issues/[0-9]|pulls/[0-9]|gh (issue|pr) view");
		[(if .[0] // {} | prompt then .[0].message.content | text else empty end),
			(.[] | select(queued) | .attachment.prompt | text)] as $prompts
		| map(select(prompt | not)) as $turn
		| [$turn[] | select(.type == "assistant") | .message.content[]? | select(.type? == "tool_use") | .id //= ""]
			as $calls
		| ($calls | map({key: .id, value: (.input | read_issue)}) | from_entries) as $issue
		| if $part == "prompt" then
			$prompts | join("\n") | gsub("<task-notification>[\\s\\S]*?</task-notification>"; "")
		elif $part == "reply" then
			[$turn[] | select(.type == "assistant") | .message.content | text | select(. != "")]
			| (if $last == "" or index($last) then . else . + [$last] end) | join("\n\n")
		elif $part == "inputs" then $calls[] | .input | tojson
		elif $part == "calls" then
			([$turn[] | select(.type == "user") | .message.content[]? | select(.type? == "tool_result")
				| {key: (.tool_use_id // ""), value: (.content // "" | text)}] | from_entries) as $printed
			| ([$turn[] | select(.type == "user") | .message.content[]? | select(.is_error? == true)
				| {key: (.tool_use_id // ""), value: true}] | from_entries) as $failed
			| ([$turn[] | select(.type == "attachment") | .attachment
				| select(.type? == "read_truncation_notice")
				| {key: (.toolUseID // ""), value: true}] | from_entries) as $partial
			| $calls[] | {name, input, result: ($printed[.id] // ""), error: ($failed[.id] // false),
				partial: ($partial[.id] // false), issue: $issue[.id]} | tojson
		else $turn[] | select(.type == "user") | .message.content[]? | select(.type? == "tool_result")
			| select(($issue[.tool_use_id // ""] // false) == ($part == "issues")) | .content | text
		end' "$turn_dir/turn" 2> /dev/null
}

