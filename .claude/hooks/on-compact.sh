#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# SessionStart (compact) adapter: what the session corrected before it survives only in the
# summary, and a compacted session removed a crash guard on the host, recommended a model by precedent,
# cited a rule it had not read and asked the maintainer what the conventions settle; and a summary can
# list a caution of the session's own among his limits. This prints the rules for these into the context
# as the tree states them now, each read from its file by the words it opens with, so the hook keeps no
# copy of them; a rule it cannot find is named instead. It then says where his decisions are read, and
# that a limit the summary gives as his stands only with its source. It names the hand-off the session wrote,
# to read before anything else, and, where the compaction came under the hand-off limit (context.sh, COMPACTED),
# asks for the hand-off and a restart of the process, which compacts at the window it read as it started.

root="$(dirname "$0")/../.."
rules='AGENTS.md|**Verify, do not assume.**
AGENTS.md|* A step the session can take it takes, and a write to GitHub is one
AGENTS.md|* A fact the maintainer states is taken as given
AGENTS.md|* A call the conventions here already settle is made, not escalated
AGENTS.md|* "The tree does it" is a fact about the tree, not a reason.
.agents/rules/tests.md|* a test that guards a kernel crash is not proved by removing the guard'

echo "The session was compacted: what it corrected before survives only in the summary. These rules, read from the tree now, are the ones a compacted session broke:"
while IFS='|' read -r file opening; do
	rule=$(awk -v opening="$opening" '
		!found && index($0, opening) == 1 { found = 1; print; next }
		found && (/^[[:space:]]*$/ || /^\* / || /^[0-9]+\. /) { exit }
		found { print }' "$root/$file" 2> /dev/null)
	if [ -n "$rule" ]; then
		printf '\n%s:\n%s\n' "$file" "$rule"
	else
		printf '\nThe rule opening with "%s" is not in %s; .claude/hooks/on-compact.sh names it.\n' "$opening" "$file"
	fi
done <<< "$rules"

printf '\nThe decisions the maintainer took are read where they were written, an issue, a document or the memory, before the summary is acted on; one the conversation alone held is written now, and the reply names where. A limit the summary gives as his stands only with its source, an issue, a document, the memory or his words with their date: one with none is the session'"'"'s own caution, and is never told as his.\n'

# the hand-off on-prompt.sh names for this process and session, which a compaction keeps
command -v jq > /dev/null || exit 0
input=$(cat)
handoff=${CLAUDE_PROJECT_DIR:-.}/scratch/handoff/${CLAUDE_PID:+$CLAUDE_PID-}$(jq -r '.session_id // empty' <<< "$input").md
[ -f "$handoff" ] && printf '\nThe session wrote its hand-off before the compaction, %s: read it before anything else.\n' "$handoff"

# a process compacts at the window it read as it started, so one that compacted under the hand-off
# limit compacts as early after every summary until it starts again
context=$(COMPACTED=1 bash "$root/tools/checks/context.sh" "$(jq -r '.transcript_path // empty' <<< "$input")")
[ -n "$context" ] && printf '\nThis process compacted at %s tokens of context, under the hand-off limit: write the hand-off now, with what tools/checks/handoff-ask.sh lists, and ask the maintainer to close Claude Code and open it again, `claude` and then `continue`, a restart of the process and not of the machine.\n' "$context"
exit 0

