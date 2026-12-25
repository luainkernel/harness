#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sets the new-files status, which merge-guard.sh asks of a head that adds a file where the repository says
# newfiles=yes, on the head of the pull request <N> of the repository <owner>/<repo>, and only on the record of
# a run of tools/new-files.js that read every file the pull request adds (gh_added) and refused none. A file is
# read as its blob at its path, so a head whose added files are those of the head a run read takes the status
# from that run, and one that changes or adds one wants them read again. Of the runs of the repository that read
# every one, by the args.github of their launch, the newest decides. Its answers are read in its run's journal
# under Claude Code's projects directory. With no such run, it prints the Workflow call that reads them, over the
# checkout it runs in, which holds the head and the mount; a pull request that adds none takes no status. The
# session runs it through tools/write.sh, as agent-review: the auto mode classifier refuses the session's own
# write of a status where no order of the maintainer's is in the conversation.
#
# Usage: bash tools/write.sh new-files <owner>/<repo> <N> <file that holds the token>

[ $# -eq 3 ] && [[ $1 =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $2 =~ ^[0-9]+$ ]] ||
	{ echo "usage: bash tools/write.sh new-files <owner>/<repo> <N> <token file>" >&2; exit 2; }
tools=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
. "$tools/checks/commands.sh"

repo=$1
GH_TOKEN=$(cat "$3" 2> /dev/null)
export GH_TOKEN

refuse() {
	echo "new-files: $*" >&2
	exit 1
}

# each run of the readers over the repository, a JSON object a line: when it ran and what it answered of each
# file it read, keyed by the blob and the path the reader's label names
runs() {
	local journal run stamp
	workflow_runs new-file: "$repo" .timestamp | while IFS=$'\t' read -r journal stamp; do
		run=$(dirname "$journal")
		jq -cs --arg stamp "$stamp" --arg run "${run##*/}" '
			([.[] | select(.type == "started" and (.label // "" | startswith("new-file:"))) | {key: .agentId, value: (.label | ltrimstr("new-file:"))}] | from_entries) as $files
			| {stamp: $stamp, run: $run, read: ([.[] | select(.type == "result" and $files[.agentId] != null and .result.verdict != null) | {key: $files[.agentId], value: .result}] | from_entries)}' \
			"$journal" 2> /dev/null
	done
}

head=$(gh api "repos/$repo/pulls/$2" --jq .head.sha) || refuse "the lookup of #$2 in $repo failed, so no status is set"
added=$(gh_added "$repo" "$2") || refuse "the lookup of the files #$2 adds failed, so no status is set"
if [ -z "$added" ]; then
	echo "new-files: #$2 adds no file a reader reads, so it merges with no status"
	exit 0
fi
need=$(jq -Rnc '[inputs]' <<< "$added")

run=$(runs | jq -cs --argjson need "$need" 'map(select(.read as $read | all($need[]; in($read)))) | max_by(.stamp) // empty')
if [ -z "$run" ]; then
	top=$(git rev-parse --show-toplevel 2> /dev/null)
	mount=$(project_mounted "${top:-.}")
	[ -n "$mount" ] || refuse "no run read every file #$2 adds, and ${top:-this directory} holds no checkout of the harness for a reader to read: run it in a checkout of $repo that holds the head of #$2 and its mount"
	# a project that mounts the harness through a layer mounts the layer, whose files are the mount's too
	! project_layer "$top/${mount%/*}" || mount=${mount%/*}
	for blob in $(cut -d' ' -f1 <<< "$added"); do
		git -C "$top" cat-file -e "$blob" 2> /dev/null ||
			refuse "no run read every file #$2 adds, and $top holds no $blob, one of them, which its reader would refuse: fetch the head of #$2 there, then run this route again"
	done
	echo "new-files: no run read every file #$2 adds: launch this, then run this route again"
	jq -r --arg script "$tools/new-files.js" --arg github "$repo" --arg checkout "$top" --arg mount "$mount" \
		'"Workflow({scriptPath: \($script | @json), args: \({github: $github, checkout: $checkout, mount: $mount,
			files: map(capture("^(?<blob>[^ ]+) (?<path>.*)$"))} | @json)})"' <<< "$need"
	exit 1
fi

refused=$(jq -r --argjson need "$need" '.read as $read | $need[] | . as $file | $read[$file] | select(.verdict != "pass") |
	"  \($file | sub("^[^ ]+ "; "")): \([.job, .guess] | map(select(. != null and . != "")) | join("; "))"' <<< "$run")
[ -z "$refused" ] || refuse "the newest run that read every file #$2 adds refuses, so no status is set:"$'\n'"$refused"

description="new-files.js: $(jq length <<< "$need") read, none refused, $(jq -r .run <<< "$run")"
gh api -X POST "repos/$repo/statuses/$head" -f state=success -f context=new-files -f description="$description" \
	--jq .state > /dev/null || refuse "GitHub refused the status on ${head:0:9}"
echo "new-files: ${head:0:9}: $description"

