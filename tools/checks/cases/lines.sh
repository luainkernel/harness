#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Compares what a script prints with the lines EXPECT holds, for a case that names a copy of this file, which its
# fixture writes, as its BASH_ENV: bash reads it before the script, so what the script prints is set aside, and, as
# it ends, the difference is printed and the exit is 3, so a case reads the script's own verdict where there is none.

# a script the case's own runs is read as it is
unset BASH_ENV
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'ended=$? status=; exec >&3; diff <(printf "%s${EXPECT:+\n}" "$EXPECT") "$printed" || status=3; rm -f "$printed"; exit ${status:-$ended}' EXIT

