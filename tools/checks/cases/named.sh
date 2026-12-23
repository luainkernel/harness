#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A case names it as its BASH_ENV, so that bash reads it before the check it runs: of what the check prints, the
# lines that hold the name of the file it was handed and then $FOUND, what a finding has after it, are printed
# as it ends, so a finding that lost the name or a part of it prints nothing. Where $ONLY is set, the check's whole
# output is printed only where it is $ONLY, so a finding beside the one a case expects prints nothing.

printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3
	if [ -z "${ONLY-}" ]; then grep -F -- "$1$FOUND" "$printed"; elif [ "$(< "$printed")" = "$ONLY" ]; then echo "$ONLY"; fi
	rm -f "$printed"' EXIT
unset BASH_ENV

