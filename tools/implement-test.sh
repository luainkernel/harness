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
# args to what the launch passes over issue, github, effort, scratch and repo. The cases of
# tools/checks/cases/implement-test.cases run it.
#
# Usage: bash tools/implement-test.sh <answers.json>

node "$(dirname "$0")/implement-test.js" "$1"

