#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash, Write and Edit) hook: a session keeps the items of its decisions and of its status
# for the maintainer in /tmp/session-<name>, the directory session-dir.sh names from the last title of
# its transcript, and an untitled session, after a compaction, took another session's directory from
# its summary, appended seven decisions to the decisions-items.txt there and rendered the
# decisions.txt the maintainer had open (luainkernel/harness#489). This blocks (exit 2) a call that
# writes under another session's /tmp/session-<name>/, or any one when the transcript carries no
# title, and says to /rename. What a call writes is read through commands.sh: a Write or an Edit's
# file, a shell call's redirections, the files of tee, touch, truncate, rm, mkdir, mv, a sed -i and
# the last of cp, install and ln, and what follows a run of tools/decisions-render.sh or
# tools/status-render.sh, which write beside the items they are given; a relative path is read as
# written and under each directory the call changes to and the call's cwd, a variable the call
# assigns and ~ expanded. Silent (exit 0) on a call that reads another session's directory, on a
# write to the session's own, and on everything else. The call carries the transcript_path of the
# session, a subagent's too, so an agent writes in its session's directory. A write by an
# interpreter or by a script it runs is not read.

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$input$(command_words "$input")" in
	*session-*) ;;
	*) exit 0 ;;
esac

case "$(printf '%s' "$input" | jq -r '.tool_name')" in
	Write|Edit)
		written=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
		;;
	Bash)
		command=$(command_text "$input")
		dirs=$({
			commands "$input" | awk '$1 == "cd" { print $2 }'
			printf '%s\n' "$input" | jq -r '.cwd // empty'
		})
		written=$({
			redirections "$input"
			commands "$input" | awk '
			{
				k = $1
				sub(/.*\//, "", k)
				all = k ~ /^(tee|touch|truncate|rm|mkdir|mv)$/
				for (i = 2; k == "sed" && i <= NF; i++)
					all = all || $i ~ /^(-[^-]*i|--in-place)/
				if (k ~ /^(cp|install|ln)$/)
					print $NF
				for (i = 1; all && i <= NF; i++)
					print $i
				for (i = 1; i <= NF; i++)
					if ($i ~ /(^|\/)(decisions|status)-render\.sh$/)
						for (j = i + 1; j <= NF; j++)
							print $j
			}'
		} | landings "$dirs" "$command")
		;;
esac

# the directory of each session a write lands in
elsewhere=$(printf '%s\n' "$written" | while IFS= read -r path; do
	[ -n "$path" ] || continue
	path=$(readlink -m -- "$path")
	[[ $path =~ ^(/tmp/session-[^/]+)(/|$) ]] && printf '%s\n' "${BASH_REMATCH[1]}"
done | sort -u)
[ -n "$elsewhere" ] || exit 0

own=$(bash "$(dirname "$0")/session-dir.sh" "$(printf '%s' "$input" | jq -r '.transcript_path // empty')")
others=$(printf '%s\n' "$elsewhere" | grep -vxF -- "${own:-/}")
[ -n "$others" ] || exit 0
others=$(printf '%s' "$others" | paste -sd ' ')

if [ -z "$own" ]; then
	echo "session-dir-guard: this session has no name, so no /tmp/session-<name>/ is its own, and $others belongs to whoever bears that name. Name it with /rename, which the transcript keeps across a compaction and a /clear, and keep its decisions-items.txt and items.txt in the /tmp/session-<name>/ that name gives." >&2
else
	echo "session-dir-guard: $others is the directory of another session, which keeps its decisions and its status there and has its decisions.txt open; this session's is $own, from the last title of its transcript. A directory a summary names is that session's, not this one's: write, and render with tools/decisions-render.sh and tools/status-render.sh, in $own." >&2
fi
exit 2

