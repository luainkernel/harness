#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a commit is staged by purpose, never by working tree. Staging everything
# at the end of an edit that touched several concerns fuses them into one commit, and the message
# then explains part of what it carries. This blocks (exit 2) a git add of the whole tree, -A,
# --all, -u, --update, . or :/, and a git commit -a, unless each runs under STAGE_OK=1, an assignment
# before it (marked, commands.sh); silent (exit 0) on everything else. Reads the command field of the raw hook input through commands.sh.
#
# On failure: block

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*"git "*add*|*"git "*commit*) ;;
	*) exit 0 ;;
esac

adds='-A|--all|-u|--update|\.|:/'
commits='-a|--all|-[a-zA-Z]*a[a-zA-Z]*'
cmds=$(words "$input")
git_words "$cmds" . add | cut -f 2- | grep -Eq "(^| )($adds)( |\$)" ||
	git_words "$cmds" . commit | cut -f 2- | grep -Eq "(^| )($commits)( |\$)" || exit 0
marked STAGE_OK "$GIT_COMMAND (add( [^ ]+)* ($adds)|commit( [^ ]+)* ($commits))( |\$)" "$input" && exit 0

echo "stage-guard: stage by purpose: name the files of one change (git add <paths>), read git diff --cached against the message, then commit; STAGE_OK=1, as a prefix of the add or the commit, stages a tree that holds one change only." >&2
exit 2

