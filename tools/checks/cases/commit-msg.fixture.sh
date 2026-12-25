#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts commit-msg.cases commits in, those title.fixture.sh
# builds.
#
# Usage: bash tools/checks/cases/commit-msg.fixture.sh <dir>

exec bash "$(cd "$(dirname "$0")" && pwd)/title.fixture.sh" "$1"

