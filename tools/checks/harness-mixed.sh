#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The harness is the rules, the checks, the workflows and the skills. A commit that
# carries one of those together with code or tests hides it: the reviewer reads the
# feature, the rule lands unread, and a maintainer who wants one without the other
# has nothing to pick. CONVENTIONS.md sanctions harness artifacts travelling together in
# one pull request; it does not sanction them riding inside an implementation.
#
# Reads commits, not files, since the mixing is a property of a commit: takes commits
# or a rev-range (bash tools/checks/harness-mixed.sh origin/master..HEAD), default HEAD.
# Besides the shape it is for, it fires on a change that moves a line of AGENTS.md or a
# workflow with what that line describes, as a new directory's Layout row does. A commit's
# tools/checks/copyright-exempt, a list of globs over the project's files, counts as neither
# harness nor other, since a glob lands in the commit of the file it names.
# Heuristic: it nudges a review, it does not rewrite.
#
# With --outside, reads paths on stdin and prints those that are not the harness, which
# merge-guard.sh reads a pull request's files with. The harness is its directories and the mount the
# project carries it at, less what the tools key of the project's .agents/harness.conf names, the
# project's own tools that live there (project.sh). In the harness's own checkout, the one the script
# runs from, every path is the harness, its README and its licenses too. Handed the <tools> and the <mount> of a
# repository, --outside reads both from them alone, so the project the script runs in names nothing there.

. "$(dirname "$(readlink -f "$0")")/project.sh"
tools=$(project_conf tools)
mount=$(project_mount)
[ "$(git rev-parse --show-toplevel 2> /dev/null)" -ef "$(harness_root)" ] && own=1

kind() {
	[ -n "$own" ] && { echo harness; return; }
	[ -n "$tools" ] && [[ $1 =~ $tools ]] && { echo other; return; }
	[ -n "$mount" ] && [ "$1" = "$mount" ] && { echo harness; return; }
	case "$1" in
		AGENTS.md|CLAUDE.md|.luarc.json|tools/*|.agents/*|.github/*|.claude/*) echo harness ;;
		.gitignore|.gitmodules|.editorconfig|LICENSE) echo neither ;; # neither, and in both kinds of commit
		*) echo other ;;
	esac
}

if [ "$1" = --outside ]; then
	[ $# -eq 1 ] || tools=$2 mount=$3 own=
	while IFS= read -r f; do
		[ -z "$f" ] || [ "$(kind "$f")" = harness ] || printf '%s\n' "$f"
	done
	exit 0
fi

status=0

for commit in $(git rev-list --no-walk "${@:-HEAD}"); do
	harness="" other=""
	while IFS= read -r -d '' f; do
		[ -n "$f" ] && [ "$f" != tools/checks/copyright-exempt ] || continue
		case "$(kind "$f")" in
			harness) harness="$harness  $f
" ;;
			other) other=$f ;;
		esac
	done < <(git show --name-only --no-renames -z --format= "$commit")
	[ -n "$harness" ] && [ -n "$other" ] || continue

	printf '%s "%s" mixes the harness into a change of its own:\n%s' "${commit:0:9}" \
		"$(git show -s --format=%s "$commit")" "$harness"
	status=1
done

[ $status -eq 0 ] || echo "the harness of one incident is its own commit, and its own pull request"
exit $status

