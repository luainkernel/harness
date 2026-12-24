#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names, in the harness's own text, what says where a passage came from in place of what to do: an issue
# or a pull request by its number or its URL, a decision by its number, a date, and words in Portuguese,
# as a quotation of the maintainer carries. The text is read by sessions of every project, which were at
# none of the work that taught it, and the commit that adds a passage keeps its origin. The text is a
# Markdown file and the comment lines of a script or a workflow, but the cases of a check, which are data.
#
# A reference passes after "waits for", "waits on", "until" or "blocked by", since it changes what the
# reader does. What a script matches or prints, an example of a number or a phrase, is data too, and
# stands in a code span or a fenced block, which are not read.
#
# Reads a file of the harness's own checkout, and one in no repository; any other is skipped silently, so
# callers can pass any path. CHECK_STAGED=1 reads the index, and there only the lines the change adds
# against CHECK_BASE (default HEAD). Prints `<file>:<line>: provenance: ...` for each line that carries one,
# and exits 1 when any does. pre-commit refuses the lines a commit adds and on-edit.sh hands back the ones an
# edit adds, so a line already there fails nothing until it is edited. It reads words, so it does not see a
# story told with none of these.
#
# Usage: [CHECK_BASE=origin/master] [CHECK_STAGED=1] bash tools/checks/provenance.sh <file>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

status=0
base=${CHECK_BASE:-HEAD}
harness=$(project_repo "$(harness_root)")
for file; do
	[[ /$file != */cases/* ]] || continue
	bare=
	case ${file##*/} in
		*.md) prose=1 ;;
		*.sh | *.js | *.yml) prose= ;;
		*.*) continue ;;
		*) prose=; bare=1 ;;
	esac
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null)
	[ -z "$top" ] || [ "$(project_repo "$top")" = "$harness" ] || continue
	lines=all
	[ -z "$CHECK_STAGED" ] || lines=$(added "$file")
	if [ -n "$CHECK_STAGED" ]; then
		git show ":./${file#./}" 2> /dev/null
	else
		cat "$file"
	fi | file=$file LC_ALL=C awk -v prose="$prose" -v bare="$bare" -v lines="$lines" '
	function found(what) { if (lines != "all" && !(NR in isadded)) return; printf "%s:%d: provenance: %s: the commit keeps where a passage came from, and the text says what to do and why\n", ENVIRON["file"], NR, what; bad = 1 }
	BEGIN {
		split(lines, a, "\n")
		for (i in a) isadded[a[i]] = 1
		# none is a word of English or a name a script carries
		n = split("nao não vc vcs voce você pq eh isso esse essa uma quando porque muito fazer quero vamos apenas " \
			"sempre tambem também tb está são que dos das pelo pela mas foi seu sua nosso deve deveria aqui agora " \
			"antes depois ainda entao então regra", w, " ")
		for (i = 1; i <= n; i++) portuguese[w[i]] = 1
		ref = "([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)?#[0-9]+|github\\.com/[^ )]+/(issues|pull)/[0-9]+"
	}
	# a file with no extension is a script where its shebang says so, and a licence otherwise
	bare && NR == 1 && !/^#!/ { exit }
	prose && /^[ \t]*(```|~~~)/ { fenced = !fenced; next }
	fenced { next }
	!prose && !/^[ \t]*(#|\/\/|\/?\*)/ { span = 0; next }
	/^[ \t]*(#|\/\/|\*)?[ \t]*$/ { span = 0; next }
	{
		# a code span may run past its line, to the end of its paragraph
		text = ""
		m = split($0, part, "`")
		for (i = 1; i <= m; i++) {
			if (!span) text = text part[i]
			if (i < m) { span = !span; text = text " _ " }
		}
		rest = text
		gsub("(waits? (for|on)|until|blocked by) (" ref ")", "", rest)
		if (match(rest, ref)) found("an issue or a pull request, " substr(rest, RSTART, RLENGTH))
		if (match(text, /(^|[^A-Za-z0-9_])D[0-9]+([^A-Za-z0-9_]|$)/)) found("a decision by its number")
		if (match(text, /20[0-9][0-9]-[01][0-9]-[0-3][0-9]/)) found("a date, " substr(text, RSTART, RLENGTH))
		n = split(tolower(text), word, /[^a-z\200-\377]+/)
		count = 0
		split("", seen)
		for (i = 1; i <= n; i++) if (word[i] in portuguese && !(word[i] in seen)) { seen[word[i]] = 1; count++ }
		if (count > 1) found("words in Portuguese")
	}
	END { exit bad }' || status=1
done
exit $status

