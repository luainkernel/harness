#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what copies.cases reads: the checkouts of hook.sh, which commit through
# their hook.
#
# Usage: bash tools/checks/cases/copies.fixture.sh <dir>

bash "$(dirname "$0")/hook.sh" "$1"

