#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts checkout-behind.cases starts sessions in: behind/,
# one commit behind the trunk its origin/master names, ahead/, which has a commit of its own beside
# that, and level/, at its trunk.
#
# Usage: bash tools/checks/cases/checkout-behind.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
for checkout in behind ahead level; do
	git init -q -b master "$checkout" && git -C "$checkout" commit -q --allow-empty -m root &&
		git -C "$checkout" commit -q --allow-empty -m next &&
		git -C "$checkout" update-ref refs/remotes/origin/master HEAD || exit 1
done
git -C behind reset -q --hard HEAD~1 && git -C ahead reset -q --hard HEAD~1 &&
	git -C ahead commit -q --allow-empty -m own

