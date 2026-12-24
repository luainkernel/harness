#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each link under .claude/ that the index of the checkout <dir> tracks, mode 120000, whose target
# resolves to no file or directory, as `links: <link> -> <target>`, and exits 1 when it names one. A
# project links its rules, agents and skills into the mount file by file, and a move of the mount that
# renames or removes the file a link names leaves the link pointing at nothing, which Claude Code skips
# without a word, so the rule stops loading for every session. It reads each
# tracked link, not the ones a commit changes, since the commit that moves the mount changes the mount
# and no link; the target is the one the index records, resolved against the checkout as a session
# reads it, through the mount at the commit it holds. A link the index does not track is not read,
# and a checkout that tracks none under .claude/, as the harness's own, passes.
# pre-commit runs it, so it fails each commit and the `Checks` run of every tree that runs the mount's
# gate. The run stages a pull request's diff over its head's tree, so a commit made past the hook, whose
# link a later one repairs, is read by neither.
# Usage: bash tools/checks/links.sh [<dir>]

cd "${1:-.}" && top=$(git rev-parse --show-toplevel) && cd "$top" || exit 1

dangling=
while IFS= read -r -d '' entry; do
	read -r mode sha _ <<< "${entry%%$'\t'*}"
	[ "$mode" = 120000 ] || continue
	link=${entry#*$'\t'}
	target=$(git cat-file blob "$sha")
	[[ $target == /* ]] && resolved=$target || resolved=$(dirname "$link")/$target
	[ -e "$resolved" ] || dangling+="links: $link -> $target"$'\n'
done < <(git ls-files -s -z -- .claude)

[ -n "$dangling" ] || exit 0
printf '%s' "$dangling"
echo "Claude Code skips a link that resolves to no file without a word, and the rule, agent or skill it names stops loading: link the file the mount holds now, or remove the link where the mount dropped the file."
exit 1

