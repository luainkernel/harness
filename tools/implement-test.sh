#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs the implement-issue workflow under node over the answers a JSON file holds, and prints its result's
# why, the reason it opened no pull request, and exits 1 where that does not open with the file's why, or,
# where the file gives none, where the run gives one. The file maps the first word of an agent's label,
# implement, open, compose, to the agent's answer, absent where the agent died; review to what a nested
# review.js returns, or to a string, the message it throws with, or to a list of those, one a call; unreadable
# to the message every nested call throws, as the Workflow tool refuses a scriptPath the session cannot read, or
# a review.js of another revision refuses a launch of no arguments, a call that names no github otherwise running
# review.js itself, neither one listed in launched; args to what
# the launch passes over issue, github, kind, reason, row, settled, scratch and repo; guard passes the launch through
# workflow-effort-guard.sh first, which writes the row of its kind into it, and whose systemMessage prompted reads
# under guard; content is the answer of the agent that reads whether a review's diff holds more than comments, that
# it does where the file gives none; and prompted maps such a
# word, or review, to the strings the agent's prompt, or the arguments of a nested review as JSON, carries,
# where it exits 1 too and prints each one they lack; options maps such a word to the model and effort
# its agent runs at, where it exits 1 and prints each that differs; requires maps such a word to the fields the
# schema of its agent's answer must require, or such a word, a dot and an array of that answer to those of each
# item, where it exits 1 and prints each it does not; launched lists, in order, the first words of the agents and
# the reviews the run launches, review for each nested one, and returned maps a key of the result to the word
# whose answer it carries, each exiting 1 where the run differs. A run that throws, a launch the script refuses
# among them, has its message for its why. The cases of
# tools/checks/cases/implement-test.cases run it. A file that names "workflow": "land" runs land.js in place:
# its args hold pr, github, scratch, repo and permission under what the launch passes, land maps to the answer
# of the agent that lands the pull request and read to the reader's, absent where either died, and throws maps
# either word to the message its run throws with. A file that names "workflow": "review" runs review.js, whose
# args hold pr, branch, head and base beside github, scratch and repo, and review maps to the answer of the
# agent that reviews. A file that names "workflow": "post" runs post.js, whose args hold writes beside github,
# scratch and repo, post maps to the answer of the agent that posts and review to what review.js returns to it; a
# run of implement.js runs the post.js it nests over the same answers. A file that names "workflow": "new-files"
# runs new-files.js, whose args hold checkout, mount and one file, and prompted and options read its readers under
# new-file, the label among the options. A file that names "workflow": "security-review" runs security-review.js,
# whose args hold base, head, scope, kind, reason and row beside github, scratch and repo, programs maps to the
# answer of the agent that runs the programs and reviewer to the reviewer's. A result maps fields of the run's
# result to the JSON they must hold, and the script exits 1 and prints each that differs.
#
# Usage: bash tools/implement-test.sh <answers.json>

node "$(dirname "$0")/implement-test.js" "$1"

