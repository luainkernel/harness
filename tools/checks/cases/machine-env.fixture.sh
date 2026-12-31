#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what machine-env.cases reads: clone/, a checkout, stub/, a directory
# that holds none, old/, a PATH whose jq and git stubs print a version below the toolchain, and holds.sh, which
# a case names as its BASH_ENV: it gives bash such a version and, as the script ends, names each line of EXPECT
# that what the script printed does not hold.
#
# Usage: bash tools/checks/cases/machine-env.fixture.sh <dir>

cd "$1" && git init -q clone && mkdir stub old || exit 1
printf '#!/bin/sh\necho jq-1.6\n' > old/jq && printf '#!/bin/sh\necho git version 2.34.1\n' > old/git &&
	chmod +x old/jq old/git || exit 1
cat > holds.sh <<'HOLDS'
BASH_VERSION='5.1.16(1)-release'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; while IFS= read -r line; do grep -qF -- "$line" "$printed" || echo "missing: $line"; done <<< "$EXPECT"; rm -f "$printed"' EXIT
HOLDS

