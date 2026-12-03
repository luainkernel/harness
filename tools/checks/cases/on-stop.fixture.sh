#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the mark on-prompt.sh leaves for a maintainer away, of the
# process 4242 the last cases of on-stop.cases name.
#
# Usage: bash tools/checks/cases/on-stop.fixture.sh <dir>

mkdir -p "$1/scratch/auto" && touch "$1/scratch/auto/4242"

