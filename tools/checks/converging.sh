#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each file of a layer that copies one its mount holds and is not declared. It reads the checkout <dir>
# where its .agents/harness.conf says layer=yes, and names each file its index carries at
# a path the harness mount holds, under tools/, .agents/ or .claude/hooks/, or inside a skill directory of
# a name the mount's holds, which its converging key does not list or its own key does not match, and each
# path under a listed one that the commit adds lines to, and each entry the commit adds to the key that
# names nothing the layer carries at HEAD, and each path the mount holds that its own key matches and
# that the key at HEAD did not, unless the layer carries it at HEAD or it is tools/checks/pre-commit, which
# a layer keeps its own to run the mount's: a copy that was edited once passes copies.sh, and from then on
# every session improves the copy and the base never gets the fix. The key lists
# what the layer still converges and only shrinks: the commit that introduces it lists what the layer
# carries, and no later one adds a file under it or a name to it, and the own key, which exempts what its
# regex matches, widens over no other path the layer does not already carry, so a regex that reaches a
# skill is no way to keep a copy of it. A link and a mount are no copy. It
# reads the index against HEAD, so pre-commit, which the Checks run of a layer stages a pull request's diff
# for, holds each commit and each pull request; a checkout that is no layer is not read, and one whose mount
# is not checked out says on stderr that nothing was compared. placement-guard.sh refuses the edit of a file
# neither key names; the added lines wait for the commit, since an edit's input does not carry the file as it
# stood. Exits 1 when it names one.
#
# Usage: bash tools/checks/converging.sh [<dir>]

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

cd "${1:-.}" && top=$(git rev-parse --show-toplevel) && cd "$top" || exit 1

# the value of <key> in the .agents/harness.conf of <rev>, `:` for the index or `HEAD:` for the commit
conf() {
	git show "$1.agents/harness.conf" 2> /dev/null | sed -n "s/^$2=//p" | tail -n 1
}

[ "$(conf : layer)" = yes ] || exit 0
mount=$(project_mounted "$top")
if [ -z "$mount" ]; then
	echo "converging: no checkout of the harness is mounted, so nothing was compared" >&2
	exit 0
fi

paths=(tools .agents .claude/hooks)

# the paths among the lines of `git ls-files -s` or `git ls-tree -r` on stdin that the mount holds: a file
# at a path it tracks or inside a skill directory it has, which is no link and no mount
carried() {
	awk -F'\t' 'NR == FNR { held[$0]; if (match($0, /^\.agents\/skills\/[^\/]+\//)) held[substr($0, 1, RLENGTH)]; next }
		$1 !~ /^(120000|160000) / && ($2 in held ||
			(match($2, /^\.agents\/skills\/[^\/]+\//) && substr($2, 1, RLENGTH) in held)) { print $2 }' \
		<(git -C "$top/$mount" -c core.quotePath=false ls-files -- "${paths[@]}") -
}

own=$(conf : own)
key=$(conf : converging)
found=
while read -r path; do
	[ -n "$path" ] && ! project_listed "$own" "$key" "$path" && found+="converging: $path is a path the mount ($mount) holds"$'\n'
done < <(git -c core.quotePath=false ls-files -s -- "${paths[@]}" | carried)

while IFS= read -r -d '' path; do
	project_listed "" "$key" "$path" && [[ $(difflines . --cached -- ":(literal)$path") != 0\ * ]] && found+="converging: $path is listed, and the change adds lines to it"$'\n'
done < <(plaindiff . --cached --name-only --no-renames -z)

carriedhead=$(git -c core.quotePath=false ls-tree -r HEAD -- "${paths[@]}" 2> /dev/null | carried)

# the paths the mount holds that the extended regex <own> matches: what the own key exempts, beside the
# pre-commit that runs the mount's, which a layer keeps from the commit that adds it
exempt() {
	[ -z "$1" ] || git -C "$top/$mount" -c core.quotePath=false ls-files -- "${paths[@]}" | grep -vxF tools/checks/pre-commit | grep -E -- "$1"
}

while read -r path; do
	[ -n "$path" ] && ! grep -qxF -- "$path" <<< "$carriedhead" &&
		found+="converging: the own key now exempts $path, a path the mount holds that the layer does not carry at HEAD"$'\n'
done < <(LC_ALL=C comm -13 <(exempt "$(conf HEAD: own)" | LC_ALL=C sort -u) <(exempt "$own" | LC_ALL=C sort -u))

while read -r entry; do
	[ -n "$entry" ] || continue
	while read -r path; do
		project_listed "" "$entry" "$path" && continue 2
	done <<< "$carriedhead"
	found+="converging: $entry joins the key, and the layer carries nothing under it at HEAD"$'\n'
done < <(LC_ALL=C comm -13 <(conf HEAD: converging | tr ' ' '\n' | LC_ALL=C sort -u) <(tr ' ' '\n' <<< "$key" | LC_ALL=C sort -u))

[ -n "$found" ] || exit 0
printf '%s' "$found"
echo "A layer reaches the harness through its mount alone (AGENTS.md, \"The harness in a project\"): make the change in the mount's file, as a pull request of $(project_repo "$top/$mount"); a value a shared script reads goes to a key of the layer's .agents/harness.conf, and what speaks of the layer alone to a rule, check or skill of its own under a name the mount does not use. A file the layer still converges is listed under the converging key of its .agents/harness.conf, which the commit that introduces it fills and every later one only shrinks."
exit 1

