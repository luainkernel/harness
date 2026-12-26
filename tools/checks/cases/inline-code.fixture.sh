#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what inline-code.cases reads: a=b.sh, a shell script that carries
# Python inline; heredoc-held.sh and quoted-held.sh, whose variable holds the Python that python3 reads from a
# here-string, and wrapped.sh, which runs it through a function; and handed.sh, which hands the variable to grep,
# to jq and to a script of Python.
#
# Usage: bash tools/checks/cases/inline-code.fixture.sh <dir>

cd "$1" || exit 1
printf '#!/bin/bash\npython3 -c "\nimport sys\nprint(sys.argv)\n"\n' > a=b.sh
# the here-string, written apart from its interpreter, so that the check does not name this script
held='<<<"$PROBE"'
printf '%s\n' '#!/bin/bash' "PROBE=\$(cat <<'PYTHON'" 'import sys' PYTHON ')' "python3 - \"\$@\" $held" > heredoc-held.sh
printf '%s\n' '#!/bin/bash' "PROBE='import sys" "print(sys.argv)'" "python3 $held" > quoted-held.sh
printf '%s\n' '#!/bin/bash' "on_client timeout 20 python3 -I - \"\$@\" 2>&1 $held" > wrapped.sh
printf '%s\n' '#!/bin/bash' "grep -c python3 $held" "jq . $held" "python3 probe.py - $held" \
	"python3 - < probe.py; grep x $held" > handed.sh

