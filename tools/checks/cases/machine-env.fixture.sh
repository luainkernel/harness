#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what machine-env.cases reads: clone/, a checkout, and stub/, a
# directory that holds none.
#
# Usage: bash tools/checks/cases/machine-env.fixture.sh <dir>

cd "$1" && git init -q clone && mkdir stub || exit 1

