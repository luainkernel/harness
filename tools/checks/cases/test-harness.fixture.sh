#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees test-harness.cases reads: suite/, whose
# .agents/harness.conf names tests/ as its tests and whose tests/lib.sh reads BUG and WARNING, with a
# script that runs a script and reads nothing of the run, one that skips on srcversion alone, one whose
# header says check_dmesg reads UBSAN, one that does none of that, and a Lua script that runs a case under a
# condition and one that takes the case harness from another module; the same script that reads nothing of
# its run beside the suite, under tools/; and bare/, with no tests key, holding it under tests/.
#
# Usage: bash tools/checks/cases/test-harness.fixture.sh <dir>

cd "$1" || exit 1
for tree in suite bare; do
	git init -q -b master "$tree" && mkdir -p "$tree/.agents" "$tree/tests/net" "$tree/tools" || exit 1
done
printf 'tests=^tests/\n' > suite/.agents/harness.conf
printf '# no tests\n' > bare/.agents/harness.conf
printf "KTAP_ERRORS='BUG:|WARNING:'\nrun_script() { lunatik run \"\$1\"; }\n" > suite/tests/lib.sh
runs() { printf 'lunatik run "$dir/%s"\nexit 0\n' "$1"; }
runs noload > suite/tests/net/noload.sh
cp suite/tests/net/noload.sh suite/tools/noload.sh
cp suite/tests/net/noload.sh bare/tests/net/noload.sh
printf '. tests/lib.sh\nrun_script load\nif [ "$(cat /sys/module/x/srcversion)" = "$(modinfo -F srcversion x)" ]; then exit 0; fi\n' > suite/tests/net/srcversion.sh
printf '# check_dmesg reads a UBSAN report\n. tests/lib.sh\nrun_script load\n' > suite/tests/net/dmesg.sh
printf '# check_dmesg reads a BUG report\n. tests/lib.sh\nrun_script load\ngrep -q set /proc/kallsyms || exit 1\n' > suite/tests/net/clean.sh
printf 'local test = require("tests.lib").test\nif multi then\n\ttest("on many CPUs", function() end)\nend\n' > suite/tests/net/cond.lua
printf 'local test = require("util").test\n' > suite/tests/net/other.lua
printf 'local test = require("tests.lib").test\ntest("on one", function() end)\n' > suite/tests/net/plain.lua
cp suite/tests/net/cond.lua suite/tests/net/a=b.lua

