#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Prints the proof packet of the pull request <N> of the repository <owner>/<repo>, the one comment that carries the
# proof of its change, which the session posts and merge-guard.sh asks for before a pull request of code merges. The
# packet names the head GitHub answers, and proves that one alone, so a later commit needs another. Its parts are
# those the packet key names in the .agents/harness.conf of the repository's default branch (project.sh), so it is
# built from any directory.
#
# The session writes the parts in the file <parts>, each under a line `## <part>` of its own, and the file holds the
# parts the key names, but lines, and no other. A line `## ...` of a part's text stands in a code fence:
#   summary       at most five lines
#   requirements  an item for each requirement of the issue, `- met: <requirement>` or
#                 `- different: <requirement>, <how>`
#   defects       an item for each defect planted to test the change, `- <defect>`, and under it, indented, an item
#                 for each case that failed on it; a change no defect tests says so in one item and why under it
#   gates         the verdict of the gates, as they print it
# The part lines it counts itself, from the files GitHub answers: a row for each text the whole key matches in their
# paths, `^src/core/` one for the directory, a moved file's old path read where its new one does not match.
#
# Prints the packet and exits 0. Prints no packet and exits 1 where a part is missing, empty or not of its form,
# or its gates name another commit and not the head, and exits 2 where GitHub does not answer or the repository's keys
# ask for no packet it can build, naming on stderr the part or the key.
#
# Usage: GH_TOKEN=... bash tools/proof-packet.sh <owner>/<repo> <N> <parts>

[ $# -eq 3 ] && [[ $1 =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ && $2 =~ ^[0-9]+$ ]] ||
	{ echo "usage: bash tools/proof-packet.sh <owner>/<repo> <N> <parts file>" >&2; exit 2; }
. "$(dirname "$(readlink -f "$0")")/checks/commands.sh"
# a name is bytes, and in a UTF-8 locale the . of a key matches none that is not UTF-8
LC_ALL=C

unread() {
	echo "proof-packet: $*" >&2
	exit 2
}
refuse() {
	echo "proof-packet: $*" >&2
	exit 1
}

declared=$(gh_declared "$1") || unread "GitHub does not answer the .agents/harness.conf of $1"
read -ra asked <<< "$(project_value packet <<< "$declared")"
[ ${#asked[@]} -gt 0 ] || unread "the .agents/harness.conf of $1 sets no packet key, so it asks for no packet"
fault=$(packet_fault "$declared")
[ -z "$fault" ] || unread "the .agents/harness.conf of $1 $fault"
whole=$(project_value whole <<< "$declared")
head=$(gh api "repos/$1/pulls/$2" --jq .head.sha) || unread "GitHub does not answer #$2 of $1"
[ -r "$3" ] || unread "the file $3 cannot be read"

declare -A text
part= fence=
while IFS= read -r line || [ -n "$line" ]; do
	line=${line%$'\r'}
	if [[ $line =~ ^\ {0,3}(\`\`\`+|~~~+)([^\`]*)$ ]]; then
		if [ -z "$fence" ]; then
			fence=${BASH_REMATCH[1]}
		elif [[ ${BASH_REMATCH[1]} == "$fence"* && -z ${BASH_REMATCH[2]// } ]]; then
			fence=
		fi
	elif [[ -z $fence && $line == '## '* ]]; then
		part=${line#'## '}
		[[ $part =~ ^[a-z]+$ && $part != lines && " ${asked[*]} " == *" $part "* ]] ||
			refuse "$3 holds a section \"$part\", which is no part the packet key of $1 asks it for: a line of a part's text that opens with ## stands in a code fence"
		[ -z "${text[$part]+held}" ] || refuse "$3 holds the part $part twice"
		text[$part]=
		continue
	fi
	[ -n "$part" ] || [ -z "$line" ] || refuse "$3 opens with text under no part: $line"
	[ -z "$part" ] || text[$part]+=$line$'\n'
done < "$3"
[ -z "$fence" ] || refuse "the part $part leaves a code fence open, which would take in the parts after it"

# what the text of a part on stdin lacks of its form, a line; nothing where it has it
summary_fault() {
	[ "$(grep -c '[^[:space:]]')" -le 5 ] || echo "has more than five lines"
}
requirements_fault() {
	awk '/^- (met|different): *[^ ]/ { held = 1; next }
		/^[-*+] / { print "holds an item that is neither \"- met: \" nor \"- different: \": " $0; failed = 1; exit }
		END { if (!held && !failed) print "holds no item \"- met: <requirement>\" or \"- different: <requirement>, <how>\"" }'
}
defects_fault() {
	awk 'function ended() {
			if (item != "" && !cases) {
				print "names no case that failed on a defect, in an item indented under it: " item
				failed = 1
			}
		}
		/^[-*+] / { ended(); if (failed) exit; item = $0; cases = 0; next }
		/^[ \t]+[-*+] +[^ ]/ { cases++ }
		END {
			if (failed)
				exit
			ended()
			if (item == "")
				print "holds no item for a defect, \"- <defect>\""
		}'
}
gates_fault() {
	project_names "$head" "$(cat)"
	[ $? -ne 1 ] || echo "names another commit and not the head, $head"
}

# the table of the part lines for the pull request <N> of <repo>: the files, and the lines they add and remove, of each
# text the whole key matches; fails where GitHub does not answer or may list a part of the files
lines_part() {
	local files added removed path old
	# a tab or a newline of a name would write a column or a row of the table
	files=$(gh api "repos/$1/pulls/$2/files?per_page=100" --paginate --jq '.[] | "\(.additions) \(.deletions) " +
		([.filename, .previous_filename // empty | gsub("[[:cntrl:]]"; "?")] | join("\t"))') &&
		[ -n "$files" ] && [ "$(wc -l <<< "$files")" -lt "$LISTED_FILES" ] || return 1
	while read -r added removed path; do
		old=${path#*$'\t'} path=${path%%$'\t'*}
		[[ $path =~ $whole || $old =~ $whole ]] || continue
		printf '%s\t%s\t%s\n' "$added" "$removed" "${BASH_REMATCH[0]:-$path}"
	done <<< "$files" | awk -F '\t' '
		!($3 in files) { order[++n] = $3 }
		{ files[$3]++; added[$3] += $1; removed[$3] += $2 }
		END {
			if (!n) {
				print "No path whose whole diff the maintainer reads changes."
				exit
			}
			print "| path | files | added | removed |"
			print "| --- | ---: | ---: | ---: |"
			for (i = 1; i <= n; i++) {
				name = order[i]
				# each would end the code span or the cell the name stands in
				gsub(/[`|\\]/, "?", name)
				printf "| `%s` | %d | %d | %d |\n", name, files[order[i]], added[order[i]], removed[order[i]]
			}
		}'
}

packet=$(packet_opening "$head")$'\n'
for part in $PACKET_PARTS; do
	[[ " ${asked[*]} " == *" $part "* ]] || continue
	if [ "$part" = lines ]; then
		written=$(lines_part "$1" "$2") || unread "GitHub does not answer the files of #$2 of $1, or lists $LISTED_FILES, past which it lists none"
	else
		written=${text[$part]-}
		[[ $written == *[![:space:]]* ]] ||
			refuse "$3 lacks the part $part, which the packet key of $1 names: write it under a line \"## $part\""
		fault=$("${part}_fault" <<< "$written")
		[ -z "$fault" ] || refuse "the part $part $fault"
	fi
	packet+=$'\n'"## $part"$'\n\n'$(sed '/./,$!d' <<< "$written")$'\n'
done
printf '%s' "$packet"

