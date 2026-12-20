#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Opens the pull request of the branch <branch> of the repository <owner>/<repo> against <base>, titled
# <title>, its body the file <body file>, and prints its number, or prints the number of the open pull
# request GitHub already has for the branch. The head <head> is the commit the run's host passed, and the
# route opens nothing where GitHub's tip of the branch is another. The write is a POST of gh api, a draft
# where <base> is not the default branch GitHub answers for the repository, which a stacked pull request
# merged before its base would leave out of the trunk. The route hands that POST, as a PreToolUse hook input,
# to every hook of the .claude/settings.json of the project's root (project_root) whose matcher takes Bash,
# with the session's transcript, found by CLAUDE_CODE_SESSION_ID as resume-run.sh finds it, and the root as
# CLAUDE_PROJECT_DIR and as the input's cwd, so the open meets each guard the session's own typed write would
# meet: the reader's pass of the body, the title, the draft of a stacked base and a project's own, which a
# write inside a script is no call of the session for a hook to read. A hook that exits non-zero refuses, with
# its message, and no marker is forwarded: a write only a marker passes, as BODY_OK=1, is typed by the
# session. The session runs it through tools/write.sh: the auto mode classifier refuses a workflow agent's
# write, and the open of a run that passed a reader is the session's (the implement-issue skill).
#
# Usage: bash tools/write.sh pr-open <owner>/<repo> <branch> <base> <head> <title> <body file> <token file>

usage="usage: bash tools/write.sh pr-open <owner>/<repo> <branch> <base> <full head sha> <title> <body file> <token file>"
[ $# -eq 7 ] && [[ $1 =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $2 =~ ^[A-Za-z0-9_.+/-]+$ && $3 =~ ^[A-Za-z0-9_.+/-]+$ &&
	$4 =~ ^[0-9a-f]{40}$ && -n $5 && $6 =~ ^[A-Za-z0-9_.+/-]+$ ]] || { echo "$usage" >&2; exit 2; }
. "$(dirname "$(readlink -f "$0")")/../checks/project.sh"

repo=$1 branch=$2 base=$3 head=$4 title=$5
# a path the hooks read in the root they run in and gh in the directory the route runs in, the same file
body=$(realpath -- "$6")
GH_TOKEN=$(cat "$7" 2> /dev/null)
export GH_TOKEN

refuse() {
	echo "pr-open: $*, so nothing is opened" >&2
	exit 1
}

# gh prints the body of an error where the answer would be, so each lookup is read by its exit status
tip=$(gh api "repos/$repo/git/ref/heads/$branch" --jq .object.sha) || refuse "the lookup of the branch $branch of $repo failed"
[ "$tip" = "$head" ] || refuse "GitHub's tip of $branch is ${tip:0:9}, not the head ${head:0:9}"
trunk=$(gh api "repos/$repo" --jq .default_branch) || refuse "the lookup of the default branch of $repo failed"

post=(gh api -X POST "repos/$repo/pulls" -f head="$branch" -f base="$base" -f title="$title" -F body=@"$body")
[ "$base" = "$trunk" ] || post+=(-F draft=true)
# the write as a command line, each word quoted as the shell reads it back
quote=\'
command=
for word in "${post[@]}"; do
	[[ $word =~ ^[A-Za-z0-9_.,:/=@+-]+$ ]] || word="'${word//$quote/$quote\\$quote$quote}'"
	command+="$word "
done

shopt -s nullglob
[[ $CLAUDE_CODE_SESSION_ID =~ ^[A-Za-z0-9_-]+$ ]] || refuse "CLAUDE_CODE_SESSION_ID names no session"
transcripts=("${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/projects/*/"$CLAUDE_CODE_SESSION_ID".jsonl)
[ ${#transcripts[@]} -eq 1 ] || refuse "Claude Code keeps no single transcript of the session $CLAUDE_CODE_SESSION_ID"
root=$(project_root)
input=$(jq -nc --arg command "${command% }" --arg transcript "${transcripts[0]}" --arg cwd "$root" --arg session "$CLAUDE_CODE_SESSION_ID" '
	{session_id: $session, transcript_path: $transcript, cwd: $cwd, hook_event_name: "PreToolUse", tool_name: "Bash", tool_input: {command: $command}}')
hooks=$(jq -r '.hooks.PreToolUse[]? | (.matcher // "") as $matcher | select($matcher == "" or $matcher == "*" or ("Bash" | test("^(" + $matcher + ")$"))) |
	.hooks[]? | select(.type == "command") | .command' "$root/.claude/settings.json" 2> /dev/null)
[ -n "$hooks" ] || refuse "the settings of $root wire no hook before a shell call to read the open"
while IFS= read -r hook; do
	CLAUDE_PROJECT_DIR=$root bash -c "$hook" <<< "$input" || refuse "a hook of the project refused it ($hook)"
done <<< "$hooks"

open=$(gh api "repos/$repo/pulls?head=${repo%%/*}:$branch&state=open" --jq '.[0].number // empty') || refuse "the lookup of the open pull request of $branch failed"
if [ -n "$open" ]; then
	echo "$open"
else
	"${post[@]}" --jq .number
fi

