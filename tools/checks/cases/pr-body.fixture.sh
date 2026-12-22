#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkout pr-body.cases reads a body in: a repository that
# carries no .agents/harness.conf, so the verdicts are the same in a project that mounts the harness
# and names conventions of its own.
#
# Usage: bash tools/checks/cases/pr-body.fixture.sh <dir>

git init -q -b master "$1" || exit 1

