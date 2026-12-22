#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names a deferral a change adds to the C of the project's own tree: a work, a delayed work, an irq_work or
# a tasklet, and a call of the project's own that defers, the ones its deferral key names
# (project.sh). .agents/rules/kernel.md, "Hazards and refusals", has a hazard refused in its context before
# it is engineered around, and a deferral that keeps an unsafe call working is weighed as a capability
# against that refusal. luainkernel/lunatik#1719 wrote the rule, and #1622 still carried a thread's stop
# handed to lunatik_defer, a back reference and a flush at its module's exit until the maintainer asked
# why the flush was needed; the end that could not wait was then left to the thread's own body, and the
# three went. The files read are those the code key names, less its generated, vendored and tests keys.
#
# Heuristic: a deferral can be the kernel's answer, as the core's deferred close is in luainkernel/lunatik,
# so it annotates and the commit body names the refusal it was weighed against. Reads the lines the
# diff against CHECK_BASE (default HEAD) adds, every line of a file the repository does not track;
# prints one finding per line and exits 1 when there are any. Files outside its scope are skipped
# silently, so callers can pass any path.
#
# Usage: [CHECK_BASE=origin/master] bash tools/checks/deferral.sh <file.c|file.h>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

status=0
base=${CHECK_BASE:-HEAD}

for file in "$@"; do
	case "$file" in
		*.c|*.h) ;;
		*) continue ;;
	esac
	[ -f "$file" ] || continue
	# the path in the tree, so that a checkout under a directory named lib is not all in scope
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null) || continue
	path=$(git -C "$(dirname "$file")" rev-parse --show-prefix)${file##*/}
	project_code "$top" "$path" && ! project_has tests "$top" "$path" || continue
	lines=$(added "$file")
	[ -n "$lines" ] || continue

	# the names a regex of the project's alternates with the kernel's, which awk takes from the environment so
	# that no escape of it is read twice
	OWN=$(project_conf deferral "$top") file="$file" awk -v lines="$lines" '
	BEGIN {
		file = ENVIRON["file"]
		all = (lines == "all"); split(lines, a, "\n"); for (i in a) if (a[i] != "") isadded[a[i]] = 1
		names = "queue_work|queue_delayed_work|schedule_work|schedule_delayed_work|irq_work_queue|init_irq_work|INIT_WORK|INIT_DELAYED_WORK|tasklet_schedule|tasklet_init|tasklet_setup"
		if (ENVIRON["OWN"] != "") names = ENVIRON["OWN"] "|" names
		deferral = "(^|[^A-Za-z0-9_])(" names ")[[:space:]]*\\("
	}
	/^[[:space:]]*(\/?\*|#[[:space:]]*define)/ { next }
	(all || isadded[FNR]) && $0 ~ deferral {
		printf "%s:%d: a deferral this change adds: refuse the call in the context that makes it unsafe before deferring it, and name in the commit body the refusal it was weighed against (.agents/rules/kernel.md, Hazards and refusals)\n", file, FNR
		found = 1
	}
	END { exit !found }
	' < "$file" && status=1
done

exit $status

