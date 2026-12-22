#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what release-body.cases names as its BASH_ENV (named.sh).
#
# Usage: bash tools/checks/cases/release-body.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1"

