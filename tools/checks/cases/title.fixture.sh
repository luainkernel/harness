#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts title.cases runs title.sh in: replacing/, a git
# repository whose .agents/harness.conf says replaces=title, and keeping/, one whose says replaces=decision.
#
# Usage: bash tools/checks/cases/title.fixture.sh <dir>

cd "$1" || exit 1
for project in replacing:title keeping:decision; do
	git init -q "${project%%:*}" && mkdir "${project%%:*}/.agents" &&
		printf 'replaces=%s\n' "${project##*:}" > "${project%%:*}/.agents/harness.conf" || exit 1
done

