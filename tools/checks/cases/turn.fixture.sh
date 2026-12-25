#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, the transcripts turn.cases reads that no row of it spells, since jq
# writes a row and refuses or repairs the text: escaped.jsonl, whose strings hold the escapes of a NUL and of
# halves of a surrogate pair, issue.jsonl, the same where the call reads an issue, raw.jsonl, escaped.jsonl with
# raw NUL bytes and a byte that is no UTF-8, queued.jsonl, where a prompt was typed while the turn ran,
# cut.jsonl, the same with a last line half written, and bare.jsonl, whose call has no id; and the Stop inputs long.json, whose reply is past the 128 KiB of an
# argument, escaped.json, half.json, whose reply the transcript lacks, cut.json,
# second.json and none.json.
#
# Usage: bash tools/checks/cases/turn.fixture.sh <dir>

cd "$1" || exit 1

# the high half of a pair alone, two pairs in both cases, a low half alone, an escaped backslash before the
# letters of an escape and before half of a pair, and the escape of a NUL, between the halves of a pair too
odd='a\ud83db\uDBFFc\ud83d\ude00\uD83D\uDE00d\udc00e\\ud800f\\\ud800g\u0000h\ud83d\u0000\ude00i\\u0000j'

# turn <command>: a turn that runs <command>, each text of it $odd
turn() {
	printf '%s\n' '{"type":"user","message":{"role":"user","content":"prompt '"$odd"'"}}' \
		'{"type":"assistant","message":{"role":"assistant","content":[{"type":"tool_use","id":"t1","name":"Bash","input":{"command":"'"$1"'"}}]}}' \
		'{"type":"user","message":{"role":"user","content":[{"type":"tool_result","tool_use_id":"t1","content":"result '"$odd"'"}]}}' \
		'{"type":"assistant","message":{"role":"assistant","content":[{"type":"text","text":"reply '"$odd"'"}]}}'
}
turn "command $odd" > escaped.jsonl
turn "gh issue view 1" > issue.jsonl
{
	printf '{"type":"user","message":{"role":"user","content":"byte \xff"}}\n'
	sed $'s/^/\003\003/; s/"type"/"ty\003pe"/' escaped.jsonl | tr '\003' '\000'
} > raw.jsonl
printf '%s\n' '{"type":"user","message":{"role":"user","content":"first"}}' \
	'{"type":"attachment","attachment":{"type":"queued_command","commandMode":"prompt","prompt":"typed <task-notification>a\nb</task-notification>later"}}' \
	'{"type":"attachment","attachment":{"type":"queued_command","commandMode":"prompt","isMeta":true,"prompt":"a note"}}' \
	'{"type":"assistant","message":{"role":"assistant","content":[{"type":"text","text":"done"}]}}' > queued.jsonl
{ cat queued.jsonl; printf '{"type":"assistant","message":{"role":"assistant","content":[{"type":"text","text":"half'; } > cut.jsonl
printf '%s\n' '{"type":"user","message":{"role":"user","content":"go"}}' \
	'{"type":"assistant","message":{"role":"assistant","content":[{"type":"tool_use","name":"Bash","input":{"command":"ls"}}]}}' > bare.jsonl

# input <transcript> <fields>: a Stop input
input() { printf '{"transcript_path":"%s","cwd":"/"%s}' "$1" "$2"; }
input queued.jsonl ',"last_assistant_message":"'"$(printf '%0140000d' 0)"'"' > long.json
input escaped.jsonl ',"last_assistant_message":"reply '"$odd"'"' > escaped.json
input queued.jsonl ',"last_assistant_message":"half \ud800."' > half.json
input cut.jsonl '' > cut.json
input queued.jsonl ',"stop_hook_active":true' > second.json
input none.jsonl '' > none.json

