#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, the scripts whose headers wired.cases reads: a-guard.sh, a hook
# before Bash, b-guard.sh, one before Write and Edit, c-guard.sh, one before every tool, d.sh, one at every
# start of a session, plain.sh, a check no hook runs, .claude/hooks/on-x.sh, an adapter at Stop, and
# .claude/hooks/on-y.sh, one at a start and after a clear.
#
# Usage: bash tools/checks/cases/wired.fixture.sh <dir>

cd "$1" && mkdir -p tools/checks .claude/hooks || exit 1
header() {
	printf '#!/bin/bash\n#\n# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA\n'
	printf '# SPDX-License-Identifier: MIT OR GPL-2.0-only\n#\n%s\n\nexit 0\n' "$1"
}
header '# PreToolUse (Bash) hook: a guard of a shell call.' > tools/checks/a-guard.sh
header '# PreToolUse (Write and Edit) hook: a guard of a write.' > tools/checks/b-guard.sh
header '# PreToolUse hook: a guard of every call.' > tools/checks/c-guard.sh
header '# SessionStart hook: a check of every start.' > tools/checks/d.sh
header '# A check no hook runs.' > tools/checks/plain.sh
header '# Stop adapter: reads the reply a turn ends on.' > .claude/hooks/on-x.sh
header '# SessionStart (startup and clear) adapter: a start that is not a compaction.' > .claude/hooks/on-y.sh

