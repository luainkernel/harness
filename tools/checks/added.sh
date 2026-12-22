#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the file checks that read only what a change adds, against the revision $base names.

# the lines the change adds to a file, or "all" for one git does not track or whose base does not resolve, as
# a repository with no commit; CHECK_STAGED reads the index
added() {
	local dir name
	dir=$(dirname "$1"); name=$(basename "$1")
	git -C "$dir" ls-files --error-unmatch "$name" > /dev/null 2>&1 || { echo all; return; }
	git -C "$dir" rev-parse -q --verify "$base" > /dev/null 2>&1 || { echo all; return; }
	git -C "$dir" diff ${CHECK_STAGED:+--cached} -U0 "$base" -- "$name" 2> /dev/null |
		awk '/^@@/ { split($3, h, /[+,]/); n = (h[3] == "" ? 1 : h[3]); for (i = 0; i < n; i++) print h[2] + i }'
}

