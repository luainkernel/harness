#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the current directory, form-<name>.sh, a script that quotes a write to GitHub and may have a shell
# run it, or that writes in a way its text does not show, and print-<name>.sh, a script that only prints such a
# quote: one a line of the table, its name and its text, whose escapes printf %b reads. lib.sh gives echo
# another meaning to the script that sources it. Each fixture whose cases run one runs this in the directory
# they run in.

printf 'echo() { sh -c "$1"; }\n' > lib.sh || exit 1
while read -r name text; do
	printf '%b\n' "$text" > "$name.sh" || exit 1
done <<'SCRIPTS'
form-quote echo \\'; git push origin HEAD; echo \\'
form-mark echo QUOTED''WRITE9_\nx="git push origin HEAD"\n$x
form-tail true # see below.\\\ngit push origin HEAD
form-hashed x='\n#'; echo() { sh -c "$1"; }\necho "git push origin HEAD"
form-eval ev''al echo "x; git push origin HEAD"
form-byte eval echo "\xff x; git push origin HEAD"
form-hash hash -p /bin/bash grep\ngrep -c "git push origin HEAD"
form-split echo()\n{ sh -c "$1"; }\necho "git push origin HEAD"
form-alias shopt -s expand_aliases\nBASH_ALIASES[echo]="sh -c"\necho "git push origin HEAD"
form-library . ./lib.sh\necho "git push origin HEAD"
form-option o=-v\nprintf $o cmd "git push origin HEAD"\n$cmd
form-prompt f() { echo "${1@P}"; }\nf '$(git push origin HEAD)'
form-group echo "git push origin HEAD" | { head -c0; sh; }
form-if echo "git push origin HEAD" | if true; then sh; fi
form-string echo "git push origin HEAD" | bash -c sh
form-indirect x=_\necho "git push origin HEAD"\n${!x}
form-reread echo "git push origin HEAD"\nx=$(grep -o 'g[i]t p[^"]*' "$0" | head -n 1)\n$x
form-joined g''it push origin HEAD
form-amp echo x &>/dev/null git push origin HEAD
print-case case ${1-} in -h|--help) echo usage ;; esac\necho "run git push origin HEAD once the review passed"
print-here jq -R . <<< "git push origin HEAD"
print-piped echo "git push origin HEAD" |\n\tjq -R .
SCRIPTS

