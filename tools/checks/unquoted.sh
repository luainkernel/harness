#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks that read what a reply says and not what it talks about, next-idle.sh and merge-idle.sh:
# `unquoted` prints the lines of a file, its fenced blocks, quoted lines and text in double quotes or backticks
# left out.

unquoted() {
	awk '/^[[:space:]]*```/ { fenced = !fenced; next }
		!fenced && !/^[[:space:]]*>/ { gsub(/`[^`]*`|"[^"]*"/, ""); print }' < "$1"
}

