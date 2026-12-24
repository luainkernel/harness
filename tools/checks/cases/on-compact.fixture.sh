#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Puts, in the empty directory <dir>, named.sh, which on-compact.cases names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/on-compact.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1"

