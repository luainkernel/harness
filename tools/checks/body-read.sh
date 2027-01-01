#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Whether a reader with none of a change's history passed a pull request body, or an issue body.
# One did where an agent of the reader's type, which the reader key of the project's .agents/harness.conf
# names (project.sh) and harness-body-reader is where it names none, left this text, the last its Write
# tool wrote, as review.js hands it, and answered verdict pass with no problem listed, in one of the
# session's workflow runs. Both are read
# from the agent's own transcript, which Claude Code keeps beside the session's,
# <session>/subagents/workflows/<run>/agent-<id>.jsonl, with agent-<id>.meta.json naming the agent's
# type, so no agent records a pass. pr-body-guard.sh refuses any post of a body none passed. The checks read the form
# of a body, and one that passes them all may still be unreadable. A text
# changed after the read is one nobody read.
# The runs of a session a /clear ended are the next session's too, however long ago they ran. So are the
# runs of any other session of the same directory, which is the checkout's, whose last entry's timestamp
# falls within the last day: a restart of its process starts a session that derives from none, and its
# reader's pass was read again before the body could be posted. The run file's mtime is no bound, since a
# session that adopts another's run holds a copy written later. A session of another checkout's
# directory is never listed, and the text compares byte for byte whatever the session. The
# reader's type is read from the checkout the post runs in, the one the guard reads its own project from.
# A pass counts for the kind of text its run read it as, which the run's prompt says: review.js names the file of
# the project's rules for an issue on a line of its own, and none for a pull request. With issue, a run counts where
# that line names the file the issues key of <checkout> names (project.sh), and without it where there is none.
# The reader is proved on the cases of .agents/agents/cases/harness-body-reader/, a file each, whose front matter
# gives the verdict, the title where it has one, the source and, for an issue, the file of its rules. A change to
# harness-body-reader.md or to the pr-prep skill runs them again before it merges, each through review.js as the
# pr-prep skill runs it, with body the text under the front matter, title its title, issues the file it names, repo a
# checkout of the change, reads 1, so that no writer rewrites a body the case fails, kind tests, whose readers run
# on their own models, and branch a name that says neither the case's number nor its verdict, since the reader's
# prompt carries it. A verdict that differs is the
# change's to fix. The agent is the definition the session's checkout links under .claude/agents, so run the cases
# of a change to it from a session started in a worktree of the project whose mount is at the change, and do not move
# the mount of the checkout that sessions start in, which would hand each of them a reader no review passed.
# Usage: body-read.sh <body file> <session transcript> [<checkout> [issue]]   exits 0 when a reader passed this text,
#        1 otherwise

[ -f "$1" ] || { echo "body-read: no body file at $1" >&2; exit 2; }

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/reader-runs.sh"

# how long a pass of a session this one did not derive from is read, in hours
hours=24
reader=$(project_conf reader "$3")
reader=${reader:-harness-body-reader}
rules=${4:+$(project_conf issues "$3")}

# whether the run <run>, one of the reader's, left the text of the file $1 last with a pass, its last entry
# stamped <since> or later, any time where <since> is empty
passed() {
	# the text, whatever newlines end it: a body gh api reads out of JSON ends in one
	jq -se --rawfile body "$1" --arg since "$3" --arg rules "$rules" 'def text: sub("\n+\\z"; "");
		def call($tool): [.[] | select(.type == "assistant") | .message.content[]? |
			select(.type == "tool_use" and .name == $tool) | .input] | last;
		# the Workflow tool indents each line of the prompt, and the text in it, a JSON string, is on one line
		([.[] | select(.type == "user") | .message.content | strings] | first // "" | [split("\n")[] |
			sub("^ +"; "") | select(startswith("The rules an issue is held to are `"))]) as $issue |
		call("StructuredOutput") as $answer | $answer.verdict == "pass" and ($answer.problems | length) == 0 and
			(if $rules == "" then $issue == [] else any($issue[]; endswith("/" + $rules + "`.")) end) and
			(call("Write") | .content | strings | text) == ($body | text) and
			([.[].timestamp? | strings] | last // "") >= $since' \
		"$2" > /dev/null 2>&1
}

while IFS=$'\t' read -r run since; do
	passed "$1" "$run" "$since" && exit 0
done < <(reader_runs "$2" "$reader" "$hours")
exit 1

