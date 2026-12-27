#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: an implementation is written by implement-issue's agents, so its implementer
# and its review are not the session's (the implement-issue skill, "Launching agents"). This
# blocks (exit 2) a git commit in the session's own thread that stages code, a path the code key of the
# tree's .agents/harness.conf matches (project.sh), staged before the call or by a git add in it.
#
# A checkout of the harness, one with the origin of the harness this runs from, or of a layer over it, whose
# .agents/harness.conf says layer=yes, is judged by its own code key and never by that of a project around it.
# Where it sets none, its code is every file under tools/, .agents/, .github/ and .claude/hooks/ but the
# documents (*.md), the cases (tools/checks/cases/) and their runners (*-test and *-cases, .js or .sh).
#
# A fixup, a squash or an amend corrects a commit a review reads, and passes while it changes at most 20 lines
# of code, the bound that agent-review.sh gives a fix with no second review: past it the correction is a new
# shape, which is an agent's too. Several corrections of 20 lines each pass, since each is read alone. It blocks
# as well a commit whose directory holds an expansion the reader left as text, since its project is not known.
#
# Two assignments, set before each commit they are to pass (marked, commands.sh), lift the block. IMPLEMENT_OK=1,
# for code the maintainer asked the session to write, passes any commit. LESSON_OK=1, for the small fix of a
# lesson, which the implement-issue skill has the session write in the turn that learned it, passes a commit of at
# most 100 lines of code, and only in a checkout of the harness or of a layer; it is not for an issue taken from
# the queue. Silent (exit 0) on everything else, and on a tree whose project names no code.

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*"git "*commit*) ;;
	*) exit 0 ;;
esac

# a call inside a subagent carries agent_id, one of the main thread never does
[ -n "$(printf '%s' "$input" | jq -r '.agent_id // empty' 2> /dev/null)" ] && exit 0

marked IMPLEMENT_OK "$GIT_COMMAND commit( |\$)" "$input" && exit 0

cmds=$(words "$input")
cwd=$(input_cwd "$input" "")
added=$(git_words "$cmds" "$cwd" add)
harness=$(project_repo "$(harness_root)")

# the lines the commit changes of the files of code on stdin, in the tree <dir>: those staged, and those of
# a file the call adds, <added>, that the index does not hold yet
changed() {
	local paths fresh
	mapfile -t paths
	mapfile -t fresh < <(printf '%s\n' "${paths[@]}" | grep -xF -- "$2")
	{
		git -C "$1" --literal-pathspecs diff --cached --numstat --no-renames -- "${paths[@]}"
		[ ${#fresh[@]} -eq 0 ] || {
			git -C "$1" --literal-pathspecs diff --numstat --no-renames -- "${fresh[@]}"
			git -C "$1" --literal-pathspecs ls-files -o --exclude-standard -z -- "${fresh[@]}" |
				(cd "$1" && xargs -0 -r cat --) | awk 'END { print NR, 0 }'
		}
	} 2> /dev/null | awk '{ n += $1 + $2 } END { print n + 0 }'
}

while IFS=$'\t' read -r dir rest; do
	case $dir in
	*'$'*|*'`'*)
		echo "implement-guard: this commit runs in $dir, which the guard cannot read, so it cannot tell whether it carries code: spell the path out, in the git -C or the cd before it. IMPLEMENT_OK=1, as a command prefix, commits code the maintainer asked the session itself to write." >&2
		exit 2 ;;
	esac
	top=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null)
	repo=$(project_repo "$dir")
	notcode='^$' lesson=
	if project_layer "$top" || { [ -n "$repo" ] && [ "${repo,,}" = "${harness,,}" ]; }; then
		lesson=' The small fix of a lesson (that skill), and no issue taken from the queue, commits under LESSON_OK=1, as a command prefix.'
		code=$(project_value code 2> /dev/null < "$top/.agents/harness.conf")
		[ -n "$code" ] ||
			code='^(tools|\.agents|\.github|\.claude/hooks)/' notcode='\.md$|^tools/checks/cases/|-(test|cases)\.(js|sh)$'
	else
		code=$(project_conf code "$dir")
	fi
	[ -n "$code" ] || continue
	adds=$(printf '%s\n' "$added" | dir="$dir" awk -F'\t' '$1 == ENVIRON["dir"] { print $2 }' | tr ' \037' '\n ')
	staged=$({ git -C "$dir" diff --cached --name-only --no-renames -z 2> /dev/null | tr '\0' '\n'
		printf '%s\n' "$adds"; } | grep -E "$code" | grep -vE "$notcode" | sort -u)
	[ -n "$staged" ] || continue
	files=$(paste -sd' ' <<< "$staged")
	if [ -n "$lesson" ] && marked LESSON_OK "$GIT_COMMAND commit( |\$)" "$input"; then
		lines=$(changed "$dir" "$adds" <<< "$staged")
		[ "$lines" -gt 100 ] || continue
		echo "implement-guard: LESSON_OK=1 is the fix of a lesson, at most 100 lines of code, and this commit changes $lines ($files); a larger one is an issue of the queue, which goes to agents through implement-issue (its \"Launching agents\")." >&2
		exit 2
	fi
	case " $rest " in
	*" --fixup"*|*" --squash"*|*" --amend"*|*" -m fixup! "*|*" -m squash! "*|*" -m amend! "*)
		lines=$(changed "$dir" "$adds" <<< "$staged")
		[ "$lines" -gt 20 ] || continue
		echo "implement-guard: this correction, in the session's own thread, changes $lines lines of code ($files), and the session writes one of 20 lines at most; a larger one is a new shape, which goes to agents through implement-issue (its \"Launching agents\"). IMPLEMENT_OK=1, as a command prefix, commits one the maintainer asked the session itself to write." >&2
		exit 2 ;;
	esac
	echo "implement-guard: this commit, in the session's own thread, carries code ($files); an implementation goes to agents through implement-issue (its \"Launching agents\"), and a correction of at most 20 lines is git commit --fixup=<hash>.$lesson IMPLEMENT_OK=1, as a command prefix, commits one the maintainer asked the session itself to write." >&2
	exit 2
done < <(git_runs "$cmds" "$cwd" commit)
exit 0

