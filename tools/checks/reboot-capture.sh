#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A reboot clears /tmp, where every session keeps its scratch files, and takes the oops and the
# pinned modules with it. tools/prereboot.sh saves them for every session on the host, so the session
# that asks for the reboot runs it: the others learn of the reboot when it is done.
# The request is the imperative or the need said to the maintainer. What only a reboot clears, said of
# the host, asks for one only while the host is stuck, a module pinned or a lunatik process in D state:
# on a sound host it describes what a bug would leave, and asks for nothing. A restart of Claude Code, of its
# process or of the session, clears nothing of the host and asks for no capture.
# Takes text files, a reply; when one asks for a reboot and the checkout holds no scratch/reboot-*
# capture taken in the last hour, prints the lines that ask and exits 1.
#
# Usage: bash tools/checks/reboot-capture.sh <file>...

ask='(pe(c|ç)o|pedir|pedindo|pede) (que (voc(e|ê) )?)?(o |um )?(reboot|rein(i|í)cio|reinicie)|precis(o|amos) (de )?(um )?(reboot|rein(i|í)cio)|precis(o|amos) que (voc(e|ê) )?reinici|reinicie o host|reboote o host|(pode|poderia) (rebootar|reiniciar|dar (um )?reboot)|(please |can you |could you )reboot|(i|we) need a reboot|reboot (is|é|e) (the maintainer|seu|sua|do maintainer)'
need='precis[a-z]* (de )?(um )?(reboot|rein(i|í)cio)|s(o|ó) (um )?(reboot|rein(i|í)cio) (resolve|limpa|tira|libera)|(needs?|requires?) a reboot|only a reboot|reinici(a|ar) o host|reboot the (host|machine)'

checks=$(dirname "$(readlink -f "$0")")
. "$checks/project.sh"
common=$(project_common)
project=${common:+$(dirname "$common")}
project=${project:-${CLAUDE_PROJECT_DIR:-$PWD}}
[ -n "$(find "$project/scratch" -maxdepth 1 -name 'reboot-*' -mmin -60 2>/dev/null)" ] && exit 0

! bash "$checks/pinned.sh" > /dev/null 2>&1 || ps -eo stat=,comm= | grep -qE '^D[^ ]* +lunatik' && ask="$ask|$need"

status=0
for file in "$@"; do
	[ -f "$file" ] || continue
	said=$(sed -E 's/"[^"]*"//g; s/`[^`]*`//g' "$file") # a phrase quoted is one talked about, not one said
	# a restart of Claude Code, of its process or of the session clears nothing of the host
	said=$(sed -E 's/(reinici[a-z]*|rein[ií]cio|restart[a-z]*|reboot[a-z]*) (d?[oa] |the )?(claude|processo|process|sess[aã]o|session)//Ig' <<< "$said")
	printf '%s\n' "$said" | grep -qiE "$ask" || continue
	printf '%s\n' "$said" | grep -niE "$ask" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
	echo "$file: asks for a reboot with no capture taken in the last hour; run bash tools/prereboot.sh first, which saves every session's /tmp, the oops and the pinned modules under scratch/reboot-<time>/"
	status=1
done
exit $status

