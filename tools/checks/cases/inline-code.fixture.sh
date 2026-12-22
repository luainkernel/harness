#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what inline-code.cases reads: a=b.sh, a shell script that carries
# Python inline.
#
# Usage: bash tools/checks/cases/inline-code.fixture.sh <dir>

cd "$1" || exit 1
printf '#!/bin/bash\npython3 -c "\nimport sys\nprint(sys.argv)\n"\n' > a=b.sh

