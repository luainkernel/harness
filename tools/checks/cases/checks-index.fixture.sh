#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the trees checks-index.cases reads, and beside them show.sh, which a
# case names as its BASH_ENV: as the script ends, it prints how tools/checks.md differs from that of right.
#   right  a script of two events, one of none whose first sentence ends in a semicolon, names.sh, one whose name
#          a locale sorts past it and C before it, two that others source, one of awk, a git hook, and one of
#          .claude/hooks, with their index
#   lacks  right, its index without the lines that mention names.sh
#   old    right, its index with another sentence for the hook of .claude/hooks
#   mute   right, and a script whose header holds its license alone, which the index lists with no sentence
#   plain  right, its tools/checks.md without the comments of an index
#   none   right, without tools/checks.md
#
# Usage: bash tools/checks/cases/checks-index.fixture.sh <dir>

cd "$1" || exit 1
mkdir -p right/tools/checks right/.claude/hooks || exit 1
printf '#!/bin/bash\n#\n# SPDX-License-Identifier: MIT\n#\n# %s\n# %s\n# %s\n\n# not the header.\n' \
	'PreToolUse (Bash) hook: a push is read' 'before it runs, a.b among it. The rest is detail.' \
	'Stop hook: the same.' > right/tools/checks/push.sh
printf '#!/bin/bash\n#\n# Names a file\\n of two lines; the rest is detail.\n' > right/tools/checks/names.sh
printf '#!/bin/bash\n#\n# Names two.\n' > right/tools/checks/names-two.sh
printf '#!/bin/bash\n#\n# The words of a file, sourced by names.sh. The rest is detail.\n' > right/tools/checks/words.sh
printf '#!/bin/bash\n#\n# Sourced, after words.sh, by names.sh: the lines of a file.\n' > right/tools/checks/lines.sh
printf '# Reads a word, for names.sh.\n' > right/tools/checks/word.awk
printf '#!/bin/bash\n#\n# Commit-msg hook: reads a subject.\n' > right/tools/checks/commit-msg
printf '#!/bin/bash\n#\n# Stop adapter: reads the reply.\n' > right/.claude/hooks/on-stop.sh
cat > right/tools/checks.md <<'MD'
# Checks

<!-- index: bash tools/checks-index.sh writes it -->

### PreToolUse

- `push.sh`: a push is read before it runs, a.b among it

### Stop

- `push.sh`: a push is read before it runs, a.b among it
- `.claude/hooks/on-stop.sh`: reads the reply

### Libraries

- `lines.sh`: Sourced, after words.sh, by names.sh: the lines of a file
- `words.sh`: The words of a file, sourced by names.sh
- `word.awk`: Reads a word, for names.sh

### Git hooks

- `commit-msg`: reads a subject

### Checks

- `names-two.sh`: Names two
- `names.sh`: Names a file\n of two lines

<!-- index end -->

The text after it.
MD
for tree in lacks old mute plain none; do
	cp -r right "$tree" || exit 1
done
sed -i '/names\.sh/d' lacks/tools/checks.md
sed -i 's/reads the reply/reads the prompt/' old/tools/checks.md
printf '#!/bin/bash\n#\n# SPDX-License-Identifier: MIT\n\necho\n' > mute/tools/checks/mute.sh
sed -i '/^### Checks/,/names\.sh/s/^- `names-/- `mute.sh`: \n&/' mute/tools/checks.md
sed -i '/<!-- index/d' plain/tools/checks.md
rm none/tools/checks.md

cat > show.sh <<'SHOW'
trap 'diff ../right/tools/checks.md tools/checks.md' EXIT
SHOW

