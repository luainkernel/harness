#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Checks a pull request title or a commit subject against the form of its project: <area>: <what changes>,
# as the pr-prep skill's conventions.md has it, or <type>(<scope>)!: <subject> where the types key lists the
# types it admits (project.sh).
# The <area>: form is the area, a colon and what changes for whoever uses it, in one plain clause of 60
# characters at most, with none of the words that open a subordinate clause, where, whose, which, so, as and
# their kin; a relative "that" is part of a plain clause, and a word in a code span or in a name, socket.so,
# is none of them. The why goes in the body.
# The typed form takes a type of the list, a scope and a ! that are optional, ": " and the subject, with no
# limit of length or of clause, and may open with [do-not-merge: fixup pending] before the type. Where
# TITLE_COMMITS holds the subjects of the commits of the pull request the title is of, a line each, the title
# is also that of its one commit, fixup!, amend! and squash! set aside, and carries a ! where a commit is
# marked with one; a caller that gives none skips those two rules.
# A fixup!, amend! or squash! subject, a revert, the Reapply git writes for the revert of one, and a merge
# pass the form. Takes each title as an argument, or one a line on stdin; prints what fails and exits 1,
# silent otherwise, as it is in a project that replaces the title convention and lists no types (project.sh),
# unless TITLE_KEPT is set, which pr-body-guard.sh sets where the repository the title is written to keeps it
# or lists types, whatever the checkout it runs in does, with TITLE_TYPES that repository's types key.
# Usage: title.sh [<title>...]

. "$(dirname "$(readlink -f "$0")")/project.sh"
read -ra listed <<< "${TITLE_TYPES-$(project_conf types)}"
types=${listed[*]}
[ -n "$types$TITLE_KEPT" ] || project_keeps title || exit 0

[ $# -gt 0 ] || { mapfile -t titles; set -- "${titles[@]}"; }

pending='[do-not-merge: fixup pending] '
typed='^([^():! ]+)(\([^()]+\))?!?: [^ ]'
marked='^[^():! ]+(\([^()]+\))?!: '
status=0

# what the commits of its pull request, their subjects in TITLE_COMMITS, ask of the title <title>
commits_ask() {
	local own
	own=$(grep -vE '^(fixup|amend|squash)! ' <<< "$TITLE_COMMITS")
	if [[ -n $own && $own != *$'\n'* && $1 != "$own" ]]; then
		echo "\"$1\": is not the subject of its pull request's one commit; the title is \"$own\""
		status=1
	fi
	if grep -qE "$marked" <<< "$TITLE_COMMITS" && ! [[ $1 =~ $marked ]]; then
		echo "\"$1\": carries no !, which a commit of its pull request is marked with"
		status=1
	fi
}

for title; do
	if [ -n "$types" ]; then
		[[ $title != "$pending"?* ]] || title=${title#"$pending"}
		commits_ask "$title"
	fi
	case $title in
		""|"fixup! "*|"amend! "*|"squash! "*|"Revert \""*|"Reapply \""*|"Merge "*) continue ;;
	esac
	if [ -n "$types" ]; then
		if ! [[ $title =~ $typed && " $types " == *" ${BASH_REMATCH[1]} "* ]]; then
			echo "\"$title\": opens with no type of this project; a title is \"<type>(<scope>)!: <subject>\", the scope and the ! optional, the type one of: $types"
			status=1
		fi
		continue
	fi
	if ! printf '%s\n' "$title" | grep -qE '^[A-Za-z0-9_./-]+(, [A-Za-z0-9_./-]+)*: [^ ]'; then
		echo "\"$title\": names no area; a title is \"<area>: <what changes for whoever uses it>\""
		status=1
	fi
	if [ ${#title} -gt 60 ]; then
		echo "\"$title\": runs ${#title} characters; a title is one plain clause of 60 at most, and the why goes in the body"
		status=1
	fi
	# the words of the clause after the area, its code spans left out; socket.so and issue-since.sh are names
	words=$(printf '%s\n' "${title#*: }" | sed 's/`[^`]*`//g' | tr -s ' ' '\n' | sed 's/^(//; s/[,;:)]*$//' |
		grep -xE 'where|whose|which|so|as|since|because|unless|when|while|whereas|although|though|if' | paste -sd , | sed 's/,/, /g')
	if [ -n "$words" ]; then
		echo "\"$title\": opens a subordinate clause ($words); a title is one plain clause, and the why goes in the body"
		status=1
	fi
done
exit $status

