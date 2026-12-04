#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Makes the empty directory <dir> the checkout of a project whose .agents/harness.conf names deps/ as
# the code another project wrote, which machine-leak.cases reads its files from. The cases hand the
# check a path under a scratch directory, so the key matches the directory anywhere in the path.
#
# Usage: bash tools/checks/cases/machine-leak.fixture.sh <dir>

cd "$1" || exit 1
git init -q . && mkdir .agents && echo 'vendored=(^|/)deps/' > .agents/harness.conf

