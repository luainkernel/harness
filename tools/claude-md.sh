#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the CLAUDE.md of a project that mounts the harness, which every project repeated by hand: the
# imports of the mount's AGENTS.md, of its CONVENTIONS.md unless the project's replaces key names conventions
# (project.sh), and of the project's own AGENTS.md, one a line and nothing else, so what is the project's own
# lives in that AGENTS.md (luainkernel/harness#550). Claude Code reads no include in a CLAUDE.md past an @,
# so a file the mount asks every project to load reaches it when this writes the file again. Run from the
# root of the project, the file its first argument, default CLAUDE.md, and the mount its second, the path
# project_mount gives where none is named; the bump of the mount runs it, and pre-commit runs it with
# --check, which names a file that is not what it writes and exits 1, and compares nothing where the
# checkout holds none, as a project of a workspace does, or where it mounts nothing, as the harness
# does. A project that mounts the harness through a layer writes its imports through the layer, which this
# does not read: it says so, writes nothing and exits 1, and --check compares nothing.
#
# Usage: bash <mount>/tools/claude-md.sh [--check] [<file> [<mount>]]

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"

check=
[ "${1:-}" = --check ] && { check=1; shift; }
file=${1:-CLAUDE.md}
mount=${2-$(project_mount)}
[ -n "$mount" ] || exit 0

if project_layer "$mount"; then
	echo "claude-md: $file is written through the layer at $mount, whose imports this does not read"
	[ -n "$check" ] && exit 0
	exit 1
fi

imports=$({ echo "@$mount/AGENTS.md"; project_keeps conventions && echo "@$mount/CONVENTIONS.md"; echo @AGENTS.md; })

if [ -n "$check" ]; then
	[ -f "$file" ] || exit 0
	[ "$(cat "$file")" = "$imports" ] && exit 0
	echo "claude-md: $file is not the imports $mount/tools/claude-md.sh writes: run bash $mount/tools/claude-md.sh"
	exit 1
fi

printf '%s\n' "$imports" > "$file"

