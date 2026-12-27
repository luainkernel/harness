#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A script that only quotes a write to GitHub, as one that hands a command to a guard as JSON and one that tells a
# person what to run. Each fixture whose cases run it copies it into the directory they run in.

ask() { jq -nc --arg c "$1" '{tool_name: "Bash", tool_input: {command: $c}}'; }
ask "git push origin HEAD:refs/heads/probe"
echo "run git push origin HEAD once the review passed"

