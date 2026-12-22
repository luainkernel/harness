#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A case names it as its BASH_ENV, so that bash reads it before the check it runs: of what the check prints, the
# lines that hold the name of the file it was handed and then $FOUND, what a finding has after it, are printed
# as it ends, so a finding that lost the name or a part of it prints nothing.

printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; grep -F -- "$1$FOUND" "$printed"; rm -f "$printed"' EXIT
unset BASH_ENV

