#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories guard-removed.cases reads, those
# crash-guard.fixture.sh builds.
#
# Usage: bash tools/checks/cases/guard-removed.fixture.sh <dir>

bash "$(dirname "$0")/crash-guard.fixture.sh" "$1"

