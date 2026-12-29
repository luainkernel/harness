#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: Claude Code loads a rule of .claude/rules when the Read or the Edit tool opens a
# file its paths match, and a shell command loads none. This refuses (exit 2) a command that writes such a
# file while the context that runs it has not loaded the rule, and names each rule. The rules are those of
# the nearest .claude/rules above the file, its harness-clone/ among them, unless that is the one of $HOME;
# where a link there dangles, as in a worktree whose mount is not filled, the rule of that name under
# $CLAUDE_PROJECT_DIR stands for it. The .claude/rules of a mounted harness, which the project's settings
# exclude (settings.sh), counts as none. A rule is loaded where the transcript of the call, an agent's own,
# holds past its last compaction a nested_memory attachment or a Read of a rule of its file name, in any
# checkout; a cat loads none. Silent (exit 0) on a command that writes no covered file and where there is no
# transcript to read. The files written are those call_writes of commands.sh names and, where one is a
# directory, or the call holds a mkdir that may make it one, the names a cp, mv, ln or install lands there. A
# write a program makes of itself, as python, and the files under a directory copied whole are not read. Of a
# glob in the paths list of the front matter, only **, * and . are read.

input=$(cat)

. "$(dirname "$(readlink -f "$0")")/commands.sh"
written=$(call_writes "$input")
[ -n "$written" ] || exit 0

# prints each of the rule files given whose paths match $rel
match='
FNR == 1 { open = $0 == "---"; paths = 0; next }
$0 == "---" { open = 0 }
!open { next }
/^paths:/ { paths = 1; next }
!/^[ \t]*-/ { paths = 0 }
paths {
	gsub(/^[ \t]*-[ \t]*|["\047 \t]/, "")
	gsub(/[.]/, "[.]")
	gsub(/\*\*\//, "\001")
	sub(/\/\*\*$/, "\002")
	gsub(/\*/, "[^/]*")
	gsub(/\001/, "(.*/)?")
	sub(/\002/, "/.*")
	if (ENVIRON["rel"] ~ ("^" $0 "$"))
		print FILENAME
}'

# the rules whose paths match the file <path>
covering() {
	local dir=${1%/*} rule rules=()
	while [[ $dir && ( ! -d $dir/.claude/rules || -d $dir/.claude/rules/harness-clone &&
			-n $(git -C "$dir" rev-parse --show-superproject-working-tree 2> /dev/null) ) ]]; do
		dir=${dir%/*}
	done
	[[ $dir && $dir != "$HOME" ]] || return 0
	for rule in "$dir"/.claude/rules/{,harness-clone/}*.md; do
		[ -e "$rule" ] || rule=$CLAUDE_PROJECT_DIR/.claude/rules/${rule##*/}
		[ ! -e "$rule" ] || rules+=("$rule")
	done
	[ ${#rules[@]} -eq 0 ] || rel=${1#"$dir"/} awk "$match" "${rules[@]}"
}

names=$(landed "$(fields "$input")")
covered=$(while IFS= read -r file; do
	# a path in no directory is a sed -i script, unless the shell expands it or the call makes the directory
	[[ -d ${file%/*} || $file == *[\$\`]* || $input == *mkdir* ]] || continue
	covering "$file"
	# a directory, or one the call may make, takes the names that land in it
	[ -d "$file" ] || [[ $input == *mkdir* ]] || continue
	while IFS= read -r name; do
		[ -z "$name" ] || covering "$file/$name"
	done <<< "$names"
done <<< "$written" | xargs -r -d '\n' realpath -- | sort -u)
[ -n "$covered" ] || exit 0

field() {
	printf '%s' "$input" | jq -r "$1 // empty"
}

transcript=$(field .transcript_path)
agent=$(field .agent_id)
[ -z "$agent" ] || transcript=$(find "${transcript%.jsonl}/subagents" -name "agent-$agent.jsonl" 2> /dev/null | head -n 1)
[ -f "$transcript" ] || exit 0

# the names of the rules loaded
loaded=$(grep -E '"(compact_boundary|nested_memory|Read)"' "$transcript" | jq -Rr 'fromjson? |
	if .subtype == "compact_boundary" then "compacted"
	elif .attachment.type == "nested_memory" then .attachment.path
	else .message.content? | arrays | .[] | select(.type == "tool_use" and .name == "Read") | .input.file_path end' |
	awk '$0 == "compacted" { split("", seen) } match($0, /.*\/rules\//) { seen[substr($0, RLENGTH + 1)] = 1 }
		END { for (rule in seen) print rule }')

missing=$(while IFS= read -r rule; do
	grep -qxF -- "${rule##*/}" <<< "$loaded" || printf ' %s' "$rule"
done <<< "$covered")
[ -n "$missing" ] || exit 0

echo "rule-guard: this command writes a file covered by rules this context has not loaded. Read each with the Read tool, then run it again:$missing" >&2
exit 2

