#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs the implement-issue workflow under node over the answers a JSON file holds, and prints its result's
# why, the reason it opened no pull request, and exits 1 where that does not open with the file's why, or,
# where the file gives none, where the run gives one. The file maps the first word of an agent's label,
# implement, open, compose, to the agent's answer, absent where the agent died; review to what a nested
# review.js returns, or to a string, the message it throws with, or to a list of those, one a call; and
# args to what the launch passes over issue, github, effort, scratch and repo; and prompted maps such a
# word, or review, to the strings the agent's prompt, or the arguments of a nested review as JSON, carries,
# where it exits 1 too and prints each one they lack; launched lists, in order, the first words of the agents
# and the reviews the run launches, review for each nested one, and returned maps a key of the result to the
# word whose answer it carries, each exiting 1 where the run differs. A run that throws has its message
# for its why. The cases of tools/checks/cases/implement-test.cases
# run it.
#
# Usage: bash tools/implement-test.sh <answers.json>

node "$(dirname "$0")/implement-test.js" "$1"

