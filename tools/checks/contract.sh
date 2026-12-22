#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A guard in the core is for the honest mistake, and a script that reaches into the runtime's own
# bookkeeping, the registry, a class metatable or an object's __gc, is out of contract (.agents/rules/kernel.md,
# "Deciding what to change"): a finding whose stimulus is such a script closes as not a defect.
# luainkernel/lunatik#1067 and #1106 were filed with that stimulus and answered with a pull request each
# before the family was read as one. What the bookkeeping looks like in a script is the stimulus key of the
# project's .agents/harness.conf (project.sh), an extended regex, CONTRACT_STIMULUS in its place where
# pr-body-guard.sh reads the project of the write it checks. Takes text files, a finding about to be filed;
# prints each line that names such a stimulus and exits 1, silent otherwise, and silent where the project
# names none.

. "$(dirname "$(readlink -f "$0")")/project.sh"

stimulus=${CONTRACT_STIMULUS-$(project_conf stimulus)}
[ -n "$stimulus" ] || exit 0

status=0
for file in "$@"; do
	hits=$(grep -nE "$stimulus" "$file")
	[ -z "$hits" ] && continue
	printf '%s\n' "$hits" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
	echo "$file: the stimulus reaches into the runtime's own bookkeeping, which is out of contract (.agents/rules/kernel.md, a guard in the core is for the honest mistake); close it as not a defect, or pass CONTRACT_OK=1 where a script using the API as documented reaches the same path"
	status=1
done
exit $status

