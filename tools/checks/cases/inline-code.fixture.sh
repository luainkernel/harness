#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what inline-code.cases reads: a=b.sh, a shell script that carries
# Python inline; heredoc-held.sh and quoted-held.sh, whose variable holds the Python that python3 reads from a
# here-string, and wrapped.sh, which runs it through a function; and handed.sh, which hands the variable to grep,
# to jq and to a script of Python. And repo/, a repository whose staged change adds new.sh, nodiff.sh, whose -diff
# attribute hides its lines, and converted.sh, whose attribute names a diff driver, each with a heredoc of Python;
# adds a line above and below the one kept.sh holds; and renames other/a.sh and other/b.sh, which hold one too,
# to sub/moved.sh and sub/second.sh, a line added to each.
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

git init -q -b master repo && mkdir repo/other repo/sub && cd repo || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
heredoc=("python3 - <<'PYTHON'" 'print()' PYTHON)
printf '%s\n' '#!/bin/bash' 'one=1' "${heredoc[@]}" 'two=2' > kept.sh
printf '%s\n' '#!/bin/bash' "${heredoc[@]}" a=1 a=2 a=3 > other/a.sh
printf '%s\n' '#!/bin/bash' "${heredoc[@]}" b=1 b=2 b=3 > other/b.sh
printf '%s\n' 'nodiff.sh -diff' 'converted.sh diff=conv' > .gitattributes
git add -A && git commit -q -m base || exit 1
sed -i '1a zero=0' kept.sh && echo 'three=3' >> kept.sh || exit 1
git mv other/a.sh sub/moved.sh && git mv other/b.sh sub/second.sh || exit 1
echo 'a=4' >> sub/moved.sh && echo 'b=4' >> sub/second.sh || exit 1
for f in new.sh nodiff.sh converted.sh; do printf '%s\n' '#!/bin/bash' "${heredoc[@]}" > $f; done
git add -A

