#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# SessionStart (startup and clear) adapter: tells a starting session which hand-off under scratch/handoff/ it
# continues, the file a session writes before it is cleared (on-prompt.sh), with its open decisions, its runs in
# flight and the pull requests that wait. That is the newest one the same Claude Code process wrote, whose
# CLAUDE_PID a clear keeps, else the newest whose process no longer runs; the hook is silent when there is none.
# The hand-off only sums up what was argued with the maintainer, so the hook also prints, from the transcript of
# the session that wrote it, each reply to him since his last message, except one the Stop hook sent back.

transcripts=$(dirname "$(jq -r '.transcript_path // empty' 2> /dev/null)")
dir=${CLAUDE_PROJECT_DIR:-.}/scratch/handoff
handoffs=$(ls -t "$dir" 2> /dev/null)
[ -n "$handoffs" ] || exit 0

# the process that wrote the hand-off <name>, which on-prompt.sh names <pid>-<session>.md
writer() {
	[[ $1 =~ ^([0-9]+)- ]] && printf '%s' "${BASH_REMATCH[1]}"
}

# whether the process <pid> still runs: its session continues its own hand-off
running() {
	[ -n "$1" ] && kill -0 "$1" 2> /dev/null
}

# the replies to the maintainer in the transcript <file> since his last message, newest first
replies() {
	tac "$1" 2> /dev/null | jq -nRr 'label $his | foreach (inputs | fromjson? | select(.isSidechain | not)) as $entry ({};
		.reply = null
		| if $entry.origin.kind == "human" then break $his
		elif $entry.isMeta and ($entry.message.content | type == "string" and startswith("Stop hook feedback:")) then .refused = true
		elif $entry.type == "assistant" and $entry.message.stop_reason == "end_turn" then
			([$entry.message.content[]? | select(.type == "text") | .text] | join("\n")) as $text
			| if $text == "" then . elif .refused then .refused = false else .reply = $text end
		else . end;
		.reply // empty)'
}

continued=
while read -r name; do
	pid=$(writer "$name")
	if [ -n "$CLAUDE_PID" ] && [ "$pid" = "$CLAUDE_PID" ]; then
		continued=$name
		break
	fi
	[ -n "$continued" ] || running "$pid" || continued=$name
done <<< "$handoffs"

[ -n "$continued" ] || exit 0
echo "The hand-off a session left before it was cleared, read before anything else: a first message that says only \"continue\", or \"auto\" for a maintainer away, continues $dir/$continued. The others are in $dir."
said=$(replies "$transcripts/$(basename "${continued#"$(writer "$continued")"-}" .md).jsonl")
[ -z "$said" ] || printf 'What that session told the maintainer since his last message, newest first, which stands until he or a finding changes it:\n\n%s\n' "$said"
exit 0

