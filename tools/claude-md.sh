#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the CLAUDE.md of a project that mounts the harness, which every project repeated by hand: the
# imports of the mount's AGENTS.md unless the project's omits key names it, of its CONVENTIONS.md unless the
# project's replaces key names conventions (project.sh), and of the project's own AGENTS.md, one a line and
# nothing else, so what is the project's own lives in that AGENTS.md (luainkernel/harness#550), and a file the
# mount asks every project to load reaches
# it when this writes the file again. Run from the root of the project, the file its first argument,
# default CLAUDE.md, and the mount its second, the path project_mount gives where none is named; the bump
# of the mount runs it, and pre-commit runs it with
# --check, which names a file that is not what it writes and exits 1, and compares nothing where the
# checkout holds none, as a project of a workspace does, or where it mounts nothing, as the harness
# does. The blank lines and the comments of a line, <!-- ... -->, of a file are the project's, as a copyright
# line its own gate asks for: Claude Code loads no comment, so neither is compared, a file that holds the
# imports beside them stays as it is, and one written again keeps the comments that open it. A project that
# mounts the harness through a layer imports the harness the layer holds, its path under the layer's
# (project_chain), and not the layer's AGENTS.md, which speaks of the layer.
#
# Usage: bash <mount>/tools/claude-md.sh [--check] [<file> [<mount>]]

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"

check=
[ "${1:-}" = --check ] && { check=1; shift; }
file=${1:-CLAUDE.md}
mount=${2-$(project_mount)}
[ -n "$mount" ] || exit 0

# a project that mounts the harness through a layer imports the harness the layer holds
mount=$(project_chain "$mount" | tail -n 1)

# a line of the file that no session loads, a blank one or a comment
aside='^(<!--([^-]|-[^-])*-->)?[[:blank:]]*$'

imports=$(
	project_listed "" "$(project_conf omits)" AGENTS.md || echo "@$mount/AGENTS.md"
	project_keeps conventions && echo "@$mount/CONVENTIONS.md"
	echo @AGENTS.md
)

[ -f "$file" ] && [ "$(grep -vE "$aside" "$file")" = "$imports" ] && exit 0

if [ -n "$check" ]; then
	[ -f "$file" ] || exit 0
	echo "claude-md: $file is not the imports $mount/tools/claude-md.sh writes: run bash $mount/tools/claude-md.sh"
	exit 1
fi

opening=
[ -f "$file" ] && opening=$(sed -E "/$aside/!Q" "$file")
printf '%s\n' "${opening:+$opening$'\n\n'}$imports" > "$file"

