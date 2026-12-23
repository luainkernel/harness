#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the fixtures of settings.cases and wired.cases: the scripts they write, each a header that declares a
# hook, or none, over a body that does nothing.

# a script whose header is <line>
header() {
	printf '#!/bin/bash\n#\n# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA\n'
	printf '# SPDX-License-Identifier: MIT OR GPL-2.0-only\n#\n%s\n\nexit 0\n' "$1"
}

# the script <path>, whose header is <line>
script() {
	mkdir -p "$(dirname "$1")" && header "$2" > "$1"
}

