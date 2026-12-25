#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs the guarded write <route> with its arguments, the script of that name under write/, which runs it
# through its guard: merge, delete-branch, release-publish, release-tag, agent-review or new-files. A route
# this does not list is refused. The session runs it under one narrow permissions.allow rule that names it by its
# absolute path in the checkout sessions start in: the auto mode classifier refuses each of these writes
# where the conversation holds no order of the maintainer's, as after a /clear, and a route added here is a
# harness pull request gh_proved holds to review.js at high, which needs no rule of its own.
# A copy of this script in a worktree, where an edit of a guard or of a route would decide, matches no rule and
# goes to the classifier. What decides a write is the tree of the checkout the rule names as it stands: nothing
# reads an edit under its mount, and checkout-behind.sh alone names a mount checked out at a commit other than the
# one HEAD pins.
#
# Usage: bash tools/write.sh <route> <argument>...

case $1 in
merge|delete-branch|release-publish|release-tag|agent-review|new-files) ;;
*) echo "usage: bash tools/write.sh merge|delete-branch|release-publish|release-tag|agent-review|new-files <argument>..." >&2; exit 2 ;;
esac
exec bash "$(dirname "$(readlink -f "$0")")/write/$1.sh" "${@:2}"

