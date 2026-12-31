#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# SessionStart hook: what stays on the machine, since no repository can declare it, is listed here and
# nowhere else, and a session that starts where one is missing is told which. It
# prints a line for each variable of the list the environment lacks and one for each path
# LUNATIK_CONSUMERS names that holds no clone; a variable set empty says the machine has none. Ahead of them it
# prints what a machine below the toolchain is told (toolchain.sh). Silent otherwise.
#
# Usage: bash tools/checks/machine-env.sh

. "$(dirname "$0")/toolchain.sh"
toolchain_check || echo "$toolchain_text"

# each variable of the env of ~/.claude/settings.json and what it holds
while read -r name holds; do
	[ -n "${!name+set}" ] ||
		echo "machine-env: $name is not set in the env of ~/.claude/settings.json: $holds; set it empty where this machine has none"
done <<'LIST'
LUNATIK_CONSUMERS the paths of this machine's clones of the consumers, the private ones among them, split at colons
HARNESS_MOUNTS the private repositories that mount the harness, owner/name a line, or their owners alone
LIST

IFS=: read -ra clones <<< "$LUNATIK_CONSUMERS"
for clone in "${clones[@]}"; do
	[ -z "$clone" ] || [ -e "$clone/.git" ] ||
		echo "machine-env: LUNATIK_CONSUMERS names $clone, which holds no clone"
done
exit 0

