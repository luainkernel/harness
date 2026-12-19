#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints the directory a session keeps its files for the maintainer in, /tmp/session-<name>, <name> the
# last title its transcript carries, a /rename's; prints nothing where the transcript cannot be read,
# names no title or names one with a character past letters, digits, a dot, an underscore and a hyphen,
# which a path takes and a name does not. on-prompt.sh keeps the items of the status there and
# tools/decisions-render.sh the items of the decisions, session-files.sh reads both and
# session-dir-guard.sh refuses a write under the directory of another session.
#
# Usage: bash tools/checks/session-dir.sh <transcript>

name=$(grep -F '"custom-title"' "$1" 2> /dev/null | tail -n 1 | jq -r '.customTitle // empty' 2> /dev/null)
[[ $name =~ ^[A-Za-z0-9._-]+$ ]] && echo "/tmp/session-$name"
exit 0

