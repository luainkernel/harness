#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what session-prs.cases reads: the directory of a session, which a
# link under /tmp names, with a txt for each way a paragraph lists a pull request, and for each txt a reply of
# its name that names it.
#
# Usage: bash tools/checks/cases/session-prs.fixture.sh <dir>

dir=$1
session=/tmp/session-prs-cases-${dir##*/} # two runs at once would share a link
find /tmp -maxdepth 1 -name 'session-prs-cases-*' -xtype l -delete # the links of runs that ended
mkdir "$dir/session" && ln -sfn "$dir/session" "$session" || exit 1

# the txt <name>, whose text is stdin, and the reply that names it
listing() {
	cat > "$dir/session/$1.txt" && printf 'A fila está em `%s/%s.txt`.\n' "$session" "$1" > "$dir/$1" || exit 1
}
pull=https://github.com/example/one/pull
listing open <<< "Um, head 1111aaaa
$pull/1"
listing merged <<< "Um, head 1111aaaa
$pull/1

Dois, head 2222bbbb
$pull/2"
listing said <<< "Dois, mergeada em 24/12
$pull/2"
listing elsewhere <<< "A outra foi mergeada.

Dois, fecha a issue 9
$pull/2"
listing closed <<< "Três
$pull/3"
listing head <<< "Um, head 9999ffff
$pull/1"
listing nohead <<< "Um, ahead of the others
$pull/1"
listing unknown <<< "Quatro, head 4444dddd
$pull/4"
listing nolink <<< "Dois, example/one#2, head 9999ffff"
listing decisions <<< "Dois
$pull/2"
printf 'A fila está em %s/gone.txt.\n' "$session" > "$dir/gone"
printf 'Nada a revisar.\n' > "$dir/none"
printf 'A cópia é %s/merged.txt.bak\n' "$session" > "$dir/copy"

