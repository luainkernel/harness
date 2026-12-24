#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (EnterWorktree) hook: a session enters a worktree only with no workflow and no background
# agent of its own in flight, since Claude Code holds every subagent of a session that enters one to its
# isolation, those already running among them, which lose their shell. Blocks (exit 2) an EnterWorktree
# in the session's own thread while runs.sh --agents reads a run in flight, and names each. A call of a
# subagent passes: Claude Code refuses one from the repository's checkout, and one pinned to a worktree
# switches alone, as the tool says. So does a call whose transcript cannot be read. runs.sh reads no teammate
# of an agent team, no agent the user resumed from its view, no run a subagent launched and no transcript a
# /clear ended that stayed in another directory, the session having moved since. A run whose end never
# reaches the transcript, its process gone, stays named, and git -C still works on the other tree.
#
# Usage: bash tools/checks/worktree-guard.sh

# a call of a subagent carries agent_id and gets no transcript here, and runs.sh reads none from no path
transcript=$(jq -r 'select(.agent_id | not) | .transcript_path // empty' 2> /dev/null)
runs=$(bash "$(dirname "$0")/runs.sh" --agents "$transcript" | paste -sd, | sed 's/,/, /g')
[ -n "$runs" ] || exit 0

echo "worktree-guard: entering a worktree would take the shell from the agents of the runs in flight: $runs. Work in the other tree without entering it, git -C <dir> or ( cd <dir> && ... ), or wait for each run to end." >&2
exit 2

