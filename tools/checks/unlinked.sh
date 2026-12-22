#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each rule of the harness's .agents/rules and each skill of its .agents/skills that no link the
# index of the checkout <dir> tracks under .claude/rules or .claude/skills reaches, as `unlinked: <path>`,
# and exits 1 when it names one, unless the omits key of the project's .agents/harness.conf names it
# (project.sh): Claude Code loads a rule or a skill of a project through the link .claude/ holds to it,
# and one the harness gains after the project linked its files loads in no session of the project, without
# a word, as c.md, api.md and design.md loaded in neither Lunatik nor luaebpf, and links.sh names a link
# that points at nothing and not the one that was never made (luainkernel/harness#546). A file of the
# project's own under the name of one, as Lunatik's c.md and api.md, or a copy of it, loads in place of the
# harness's and is declared under omits, since a name that matches is no link to it. A project that tracks
# nothing under .claude/rules and .claude/skills does not load its rules through Claude Code, and the
# harness's own checkout loads none through links, so each passes silent. The harness it reads is the
# directory <harness> where one is given, else, of a checkout of the project's repository, a worktree of
# it among them, the one that checkout mounts at the path the project does, since a worktree's commit runs
# the hooks of the main checkout and links into its own mount (luainkernel/harness#598), and of any other
# checkout the one this script is in. Where a checkout that tracks links holds no mount there, it compares
# nothing, says so on stderr and passes.
# pre-commit runs it, so it fails each commit and the `Checks` run of every tree that runs the mount's
# gate, as a bump of the mount that adds a rule fails until the project links it or names it.
# Usage: bash tools/checks/unlinked.sh [<dir> [<harness>]]

. "$(dirname "$(readlink -f "$0")")/project.sh"

# the mount the checkout <top> holds where it is of the project's repository, else the harness this script is in
tree_harness() (
	# shellcheck disable=SC2046 # a worktree's hook exports GIT_DIR, which git -C obeys over the directory it names
	unset $(git rev-parse --local-env-vars)
	harness=$(harness_root) root=$(project_root)
	# not project_common, which answers the superproject's where the project is itself a submodule
	common() { git -C "$1" rev-parse --path-format=absolute --git-common-dir; }
	[ "$(common "$1")" != "$(common "$root")" ] || harness=$1${harness#"$root"}
	printf '%s\n' "$harness"
)

cd "${1:-.}" && top=$(git rev-parse --show-toplevel) && cd "$top" || exit 1
harness=${2:-$(tree_harness "$top")}
[ "$top" -ef "$harness" ] && exit 0

rules=$(git ls-files -- .claude/rules | sed 's#^\.claude/rules/##; s#/.*##')
skills=$(git ls-files -- .claude/skills | sed 's#^\.claude/skills/##; s#/.*##')
[ -n "$rules$skills" ] || exit 0
if [ ! -d "$harness/.agents" ]; then
	echo "unlinked: ${harness#"$top"/} holds no checkout of the harness, so nothing was compared" >&2
	exit 0
fi

omits=$(project_conf omits . | tr ' ' '\n')
unlinked=
for rule in "$harness"/.agents/rules/*.md; do
	[ -f "$rule" ] || continue
	name=${rule##*/}
	{ [ ".claude/rules/$name" -ef "$rule" ] && grep -qxF "$name" <<< "$rules"; } || grep -qxF "$name" <<< "$omits" || unlinked+="unlinked: .claude/rules/$name"$'\n'
done
for skill in "$harness"/.agents/skills/*/; do
	[ -d "$skill" ] || continue
	name=$(basename "$skill")
	{ [ ".claude/skills/$name" -ef "$skill" ] && grep -qxF "$name" <<< "$skills"; } || grep -qxF "$name" <<< "$omits" || unlinked+="unlinked: .claude/skills/$name"$'\n'
done

[ -n "$unlinked" ] || exit 0
printf '%s' "$unlinked"
echo "Claude Code loads a rule or a skill of the harness only through a link under .claude/: link the file the mount holds, or name it under the omits key of .agents/harness.conf where a file of the project's own stands in its place."
exit 1

