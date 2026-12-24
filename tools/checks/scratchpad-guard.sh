#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash, Write and Edit) hook: the agents a session launches share its scratchpad, where one
# commits with the message, or runs the script, that another wrote under the same name. This blocks (exit
# 2) a subagent's write of a file at the root of the scratchpad, which the hook input names as
# scratchpad_dir: a Write or an Edit, or a shell write as call_writes of commands.sh reads it. Silent
# (exit 0) on the session's own calls, which carry no agent_id, on a write into a directory of the
# scratchpad, on a read, where the input names no scratchpad, and on a write call_writes does not read,
# a program's own among them. The root alone is refused, since a name there, msg or body.md, is one two
# agents pick alike, and a directory an agent makes is named after its work; a copy into the scratchpad
# directory itself lands at the root and is refused too.

input=$(cat)

pad=$(printf '%s' "$input" | jq -r 'select(.agent_id) | .scratchpad_dir // empty')
[ -n "$pad" ] || exit 0

. "$(dirname "$0")/commands.sh"

case "$(printf '%s' "$input" | jq -r '.tool_name')" in
	Write|Edit)
		written=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
		;;
	Bash)
		written=$(call_writes "$input")
		;;
esac

pad=$(realpath -m -- "$pad")
root=$(printf '%s\n' "$written" | while IFS= read -r path; do
	[[ $path == /* ]] || continue
	path=$(realpath -m -- "$path")
	[[ $path != "$pad" && ${path%/*} != "$pad" ]] || printf '%s ' "$path"
done)
[ -n "$root" ] || exit 0

echo "scratchpad-guard: a write to ${root}puts a file at the root of the scratchpad, which every agent of this session shares, where another's file of the same name takes its place: write it under $pad/$(printf '%s' "$input" | jq -r '.agent_id')/, a directory of your own, which mkdir -p makes before a redirection, or under the scratch directory your prompt names." >&2
exit 2

