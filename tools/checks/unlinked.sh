#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each rule of .agents/rules, each skill of .agents/skills and each agent of .agents/agents that the
# project loads and no link the index of the checkout <dir> tracks under .claude/rules, .claude/skills or
# .claude/agents reaches, as `unlinked: <path>`, and exits 1 when it names one. Claude Code loads a rule, a
# skill or an agent of a project through the link .claude/ holds to it, and one the harness gains after the
# project linked its files loads in no session of the project, without a word, and links.sh names a link that
# points at nothing and not the one that was never made: with no link to harness-decision-reader, no decision
# of the project is read. What the project loads is the rules, skills and agents of its own tree, of the layer
# that mounts the harness where it has one, and of the harness, the nearest first: a layer's file under the
# name of the harness's stands for it, and any link of the project's reaches its own file, while a mount's is
# reached by the link of its name alone. A file of a mount the omits key of the project's .agents/harness.conf
# names is not asked (project.sh): a file of the project's own under the name of one, as Lunatik's c.md and
# api.md, or a copy of it, loads in place of the mount's and is declared there, since a name that matches is
# no link to it. No key leaves out a file of the project's own. With --write it makes each link it would name,
# relative, where nothing stands at its path, or a dangling link, or, for a mount's file, a link into another
# mount, as to the harness's where the layer came to carry a copy; it leaves a file or a directory there, a
# link to anything else and a .claude/rules, .claude/skills or .claude/agents that is itself a link, names
# what it left and exits 1. A second run writes nothing. A project that tracks nothing under .claude/rules
# and .claude/skills does not load its rules through Claude Code, whatever it tracks under .claude/agents, so
# it passes the check silent, as does the harness's own checkout. The harness it reads is the directory <harness> where one is given,
# else, of a checkout of the project's repository, a worktree of it among them, the one that checkout mounts at
# the path the project does, since a worktree's commit runs the hooks of the main checkout and links into its
# own mount, and of any other checkout the one this script is in.
# Where a checkout holds no mount there, it compares nothing, says so on stderr and passes, and --write exits 1.
# pre-commit runs it, so it fails each commit and the `Checks` run of every tree that runs the mount's gate, as
# a bump of the mount that adds one of them fails until the project links it or names it; the bump runs it with
# --write, as it runs settings.sh and claude-md.sh.
# Usage: bash <mount>/tools/checks/unlinked.sh [--write] [<dir> [<harness>]]

. "$(dirname "$(readlink -f "$0")")/project.sh"

write=
[ "${1:-}" = --write ] && { write=1; shift; }
cd "${1:-.}" && top=$(git rev-parse --show-toplevel) && cd "$top" || exit 1
harness=${2:-$(project_harness "$top")}
# it links each directory of .agents/ whole
[ "$top" -ef "$harness" ] && exit 0

tracked=$(git ls-files -- .claude/rules .claude/skills .claude/agents | sed -E 's#^(\.claude/[^/]+(/[^/]+)?).*#\1#')
[ -n "$write$(git ls-files -- .claude/rules .claude/skills)" ] || exit 0
if [ ! -d "$harness/.agents" ]; then
	echo "unlinked: ${harness#"$top"/} holds no checkout of the harness, so nothing was compared" >&2
	[ -z "$write" ]
	exit
fi

# the trees whose rules, skills and agents the project loads, the nearest first
layer=$(git -C "$harness" rev-parse --show-superproject-working-tree 2> /dev/null)
trees=(.)
project_layer "$layer" && ! [ "$layer" -ef "$top" ] && trees+=("$layer")
trees+=("$harness")

# whether the link <link> reaches <file> and, for the check, which reads the commit, is tracked, itself or
# as a file of a directory that is a tracked link
reaches() {
	[ "$1" -ef "$2" ] && { [ -n "$write" ] || grep -qxF -e "$1" -e "${1%/*}" <<< "$tracked"; }
}

# whether the link <link> may be written to reach <file>: nothing stands there, or a dangling link, or, where
# <file> is a mount's, a link into another mount, in a directory that is no link
writable() {
	local tree
	[ ! -L "${1%/*}" ] && [[ $2 == "$top"/* ]] || return 1
	[ -e "$1" ] || return 0
	[ -L "$1" ] && [[ $2 != "$top"/.agents/* ]] || return 1
	for tree in "${trees[@]:1}"; do
		[[ $(realpath -- "$1") != "$(realpath -- "$tree")"/.agents/* ]] || return 0
	done
	return 1
}

omits=$(project_conf omits . | tr ' ' '\n')
declare -A taken
unlinked=
for tree in "${trees[@]}"; do
	for file in "$tree"/.agents/rules/*.md "$tree"/.agents/skills/*/ "$tree"/.agents/agents/*.md; do
		file=${file%/}
		[ -e "$file" ] || continue
		kind=${file%/*}
		kind=${kind##*/}
		name=${file##*/}
		link=.claude/$kind/$name
		[ -z "${taken[$link]:-}" ] || continue
		if [ "$tree" != . ] || project_layer .; then
			taken[$link]=1
		fi
		[ "$tree" = . ] || ! grep -qxF "$name" <<< "$omits" || continue
		reaches "$link" "$file" && continue
		if [ "$tree" = . ]; then
			for other in .claude/"$kind"/*; do
				! reaches "$other" "$file" || continue 2
			done
		fi
		target=$(cd "$tree" && pwd -P)/.agents/$kind/$name
		if [ -n "$write" ] && writable "$link" "$target"; then
			mkdir -p "${link%/*}" && ln -sfn "../../${target#"$top"/}" "$link" || exit 1
			continue
		fi
		[[ $unlinked == *"unlinked: $link"$'\n'* ]] || unlinked+="unlinked: $link"$'\n'
	done
done

[ -n "$unlinked" ] || exit 0
printf '%s' "$unlinked"
echo "Claude Code loads a rule, a skill or an agent only through a link under .claude/: <mount>/tools/checks/unlinked.sh --write makes the links it can; one of a mount that a file of the project's own stands in place of is named under the omits key of .agents/harness.conf."
exit 1

