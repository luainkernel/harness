#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Refuses, in each comment a change adds, what a program can tell of the one test of
# .agents/rules/comments.md, in every language comment.sh names: push-guard.sh stops the push that carries one.
# It refuses:
# - a comment of more than one line that is not the head of its file;
# - a comment that names two definitions of its file or more;
# - a comment that names one definition of its file and stands on no line of code;
# - prose that says what two names or more are.
# A definition is a function, a macro, a type or a constant the file defines at its first column. A comment
# names one where it writes it with an underscore, in capitals or as a call, and assigns nothing to it. A name
# written on the line the comment trails, or on the line under it, does not count.
# Not read: a doc block, a copyright line, a comment the change only moves, and generated and vendored files.
# A file is read a line at a time, so an indented definition is not taken for one.
# The change is what stands since CHECK_BASE (default HEAD) in the working tree, or at CHECK_HEAD where that is
# set; with no file, every file it writes. Prints `<file>:<line>: comment-test: <why> (step <N>)`, N the step of
# the test, and exits 1 where there is one.
#
# Usage: [CHECK_BASE=<base>] [CHECK_HEAD=<head>] bash tools/checks/comment-test.sh [<file>...]

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"
. "$(dirname "$(readlink -f "$0")")/comment.sh"

status=0
base=${CHECK_BASE:-HEAD}
head=$CHECK_HEAD
generated=$(project_conf generated)
vendored=$(project_conf vendored)

# each file to read, after the path it had at the base
files=()
if [ $# -eq 0 ]; then
	# git names each file from the top of its tree
	cd "$(git rev-parse --show-toplevel)" || exit 2
	mapfile -d '' -t files < <(plaindiff . -z --raw -M --diff-filter=ACMRT "$base" ${head:+"$head"} | regular was)
else
	for file; do
		files+=("$(former "$file" "$base" ${head:+"$head"})" "$file")
	done
fi
# the lines the change removes, whose comments it moves where it adds them back
removed=$(plaindiff . -M -U0 "$base" ${head:+"$head"} | hunktext -)

content() {
	if [ -n "$head" ]; then git show "$head:./$1" 2> /dev/null; else cat -- "$1"; fi
}

for ((i = 0; i < ${#files[@]}; i += 2)); do
	was=${files[i]} file=${files[i + 1]}
	[ -n "$generated" ] && [[ $file =~ $generated ]] && continue
	[ -n "$vendored" ] && [[ $file =~ $vendored ]] && continue
	[ -n "$head" ] || [ -f "$file" ] || continue
	first=
	[[ ${file##*/} == *.* ]] || first=$(content "$file" | head -n 1)
	lang=$(comment_language "$file" "$first")
	[ -n "$lang" ] || continue
	if [ -n "$head" ]; then
		lines=$(plaindiff . -M -U0 "$base" "$head" -- ":(top,literal)$was" ":(literal)$file" | hunklines)
	else
		lines=$(added "$file")
	fi
	[ -n "$lines" ] || continue

	file="$file" awk -v lang="$lang" "$comment_awk"'
	function trim(s) { gsub(/^[[:space:]]+|[[:space:]]+$/, "", s); return s }
	function word(s, name) { return s ~ ("(^|[^A-Za-z0-9_])" name "([^A-Za-z0-9_]|$)") }
	# the name the line defines at its first column, or ""
	function defined(s) {
		if (lang == "c") {
			if (sub(/^#[ \t]*define[ \t]+/, "", s)) ;
			else if (s ~ /^(typedef[ \t]+)?(static[ \t]+)?(const[ \t]+)?(struct|union|enum|class)[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*\{?[ \t]*$/)
				sub(/^.*(struct|union|enum|class)[ \t]+/, "", s)
			else if (sub(/^\}[ \t]*/, "", s)) ;
			else if (sub(/^(export[ \t]+)?(async[ \t]+)?function[ \t]+/, "", s)) ;
			else if (s ~ /^(export[ \t]+)?(const|let|var)[ \t]+([A-Z][A-Z0-9_]*[ \t]*=|[A-Za-z_][A-Za-z0-9_]*[ \t]*=[ \t]*(async[ \t]+)?(function|[A-Za-z_][A-Za-z0-9_]*[ \t]*=>|\([^()]*\)[ \t]*=>))/)
				sub(/^(export[ \t]+)?(const|let|var)[ \t]+/, "", s)
			# a statement of JavaScript needs no semicolon, so a call at the first column reads as a C function
			else if (ENVIRON["file"] ~ /\.(js|ts)$/) return ""
			else if (s ~ /^[A-Za-z_][^=(;]*\(/ && s !~ /;[ \t]*$/) { sub(/[ \t]*\(.*/, "", s); sub(/.*[ \t*]/, "", s) }
			else return ""
		}
		else if (lang == "lua") {
			if (sub(/^(local[ \t]+)?function[ \t]+/, "", s)) { sub(/[ \t]*\(.*/, "", s); sub(/.*[.:]/, "", s) }
			else if (!sub(/^local[ \t]+/, "", s) || s !~ /^[A-Z][A-Z0-9_]*[ \t]*(<const>|=)/) return ""
		}
		else if (!sub(/^(function|async def|def|class|define)[ \t]+/, "", s) && s !~ /^[A-Za-z_][A-Za-z0-9_]*[ \t]*\(\)/) {
			sub(/^(export|readonly|override|declare[ \t]+-[A-Za-z]+)[ \t]+/, "", s)
			# of the shell, NAME=value before a command defines nothing; of a Makefile, the operator takes any value
			if (s !~ /^[A-Z][A-Z0-9_]*([ \t]+[?:+]*|[?:+]+)=/ && s !~ /^[A-Z][A-Z0-9_]*=("[^"]*"|\047[^\047]*\047|\([^)]*\)|[^ \t"\047]*)[ \t]*$/) return ""
		}
		return match(s, /^[A-Za-z_][A-Za-z0-9_]*/) ? substr(s, 1, RLENGTH) : ""
	}
	# the definitions of the file the text names, past those on the line <target> the comment stands on
	function named(s, target,   w, after, seen, list) {
		count = 0
		while (match(s, /[A-Za-z_][A-Za-z0-9_]*/)) {
			w = substr(s, RSTART, RLENGTH)
			after = substr(s, RSTART + RLENGTH, 1)
			s = substr(s, RSTART + RLENGTH)
			if (!(w in defs) || (w in seen) || after == "=" || s ~ /^\.[A-Za-z]/ || word(target, w)) continue
			if (w !~ /_/ && w !~ /^[A-Z][A-Z0-9][A-Z0-9]+$/ && after != "(") continue
			seen[w]
			list = list (count++ ? ", " : "") w
		}
		return list
	}
	# whether a sentence of the text says what two names are, as "<NAME>, the ..., and <NAME_B>, the ..." does
	function glossed(s,   S, i, n, sentence) {
		for (i = split(s, S, /[.;:][[:space:]]+/); i > 0; i--) {
			sentence = S[i]
			for (n = 0; match(sentence, /(^|[^A-Za-z0-9_])([A-Za-z0-9]*_[A-Za-z0-9_]*|[A-Z][A-Z0-9][A-Z0-9]+), (the|a|an) /); n++)
				sentence = substr(sentence, RSTART + RLENGTH)
			if (n > 1) return 1
		}
		return 0
	}
	# without it, the /* of a glob in a template or of a regex makes the rest of the file one comment
	function shut(m) {
		while (m <= N && !match(L[m], /\/\*|\*\//)) m++
		return m <= N && substr(L[m], RSTART, 2) == "*/"
	}
	# match() of <re> in <s> past the quoted strings of the line: an opener one of them holds opens nothing
	function opener(s, re,   from, single) {
		single = lang == "sh" ? "\047[^\047]*\047" : "\047([^\047\\\\]|\\\\.)*\047"
		while (match(substr(s, from + 1), "\"([^\"\\\\]|\\\\.)*\"|" single "|" re)) {
			if (substr(s, from + RSTART, 1) !~ /["\047]/) { RSTART += from; return RSTART }
			from += RSTART + RLENGTH - 1
		}
		return 0
	}
	function report(n, why, step) {
		printf "%s:%d: comment-test: %s (step %d)\n", ENVIRON["file"], n, why, step
		found = 1
	}
	# the comment of the lines <s> to <e>, which trails code where <trail> is set
	function judge(s, e, trail,   i, at, text, head, legal, target, list) {
		if (!trail && L[s] ~ /^[[:space:]]*(\/\*\*|---)/) return	# a doc block
		head = !trail && s < code1 && (!described || e == N || L[e + 1] ~ /^[[:space:]]*$/)
		for (i = s; i <= e; i++) {
			if (L[i] ~ /SPDX-FileCopyrightText/) legal = 1
			if (!at && (all || (i in isadded)) && !(trim(L[i]) in gone) && L[i] !~ /SPDX-FileCopyrightText/) at = i
			text = text " " T[i]
		}
		if (!legal) described = 1	# the copyright block is no head: the one that says what the file is comes after it
		if (!at) return
		if (e > s && !head) report(at, "a comment of " (e - s + 1) " lines: one line, on the definition it is about", 3)
		if (trail) target = C[s]
		else {
			for (i = e + 1; i <= N && directive[i]; i++) ;
			if (!note[i] && !(lang == "c" && L[i] ~ /^[[:space:]]*#[[:space:]]*(if|elif|else|endif|include)/))
				target = trim(C[i])
		}
		list = named(text, target)
		if (count > 1) report(at, "names " list ": one line on each definition, or none", 3)
		else if (count == 1 && target == "") report(at, "names " list ", which the file defines: it stands on that definition", 3)
		if (glossed(text)) report(at, "prose that defines names: a definition or a default says each, and the comment goes to it", 2)
	}
	# a file and not the environment, which refuses a list as long as a large file has lines
	FILENAME == ARGV[1] { if ($0 == "all") all = 1; else isadded[$0]; next }
	FILENAME == ARGV[2] { gone[trim($0)]; next }
	{ L[++N] = $0 }
	END {
		code1 = N + 1
		for (n = 1; n <= N; n++) {
			s = L[n]; com = ""; code = s; has = 0
			if (until != "") {	# a heredoc of a shell script: its lines are no code of the file
				if (trim(s) == until) until = ""
				C[n] = s
				continue
			}
			if (closer != "") {	# inside a block comment, or a long string of Lua
				has = !string
				if (i = index(s, closer)) { com = substr(s, 1, i - 1); code = substr(s, i + length(closer)); closer = "" }
				else { com = s; code = "" }
				if (string) { com = ""; code = s }
			}
			else if (!(n == 1 && s ~ /^#!/) && (at = comment(s))) {
				has = 1; code = substr(s, 1, at - 1); com = substr(s, at)
				if (lang == "c" && com ~ /^\/\*/) {
					if (i = index(substr(com, 3), "*/")) code = code substr(com, i + 4)
					else if (trim(code) == "" || shut(n + 1)) { closer = "*/"; string = 0 }
					else { has = 0; code = s }
				}
				else if (lang == "lua" && match(com, /^--\[=*\[/)) {
					long = substr(com, 3, RLENGTH - 2); gsub(/\[/, "]", long)
					if (!index(com, long)) { closer = long; string = 0 }
				}
			}
			open[n] = closer != "" && !string
			if (closer == "" && lang == "lua" && opener(code, "\\[=*\\[")) {
				long = substr(code, RSTART, RLENGTH); gsub(/\[/, "]", long)
				if (!index(substr(code, RSTART + RLENGTH), long)) { closer = long; string = 1 }
			}
			if (lang == "sh" && code !~ /<<</ && opener(code, "<<-?[ \t]*[\\\\\047\"]?[A-Za-z_][A-Za-z0-9_]*")) {
				closing = substr(code, RSTART, RLENGTH); sub(/^<<-?[ \t]*[\\\047"]?/, "", closing)
				# a shift names no line that closes it
				for (m = n + 1; m <= N && until == ""; m++) if (trim(L[m]) == closing) until = closing
			}
			C[n] = code
			directive[n] = has && com ~ /^(#|\/\/|--)[[:space:]]*(shellcheck |eslint-|-\*-)/
			note[n] = has && !directive[n] && trim(code) == ""
			if (has && !directive[n]) {
				sub(/^[[:space:]]*(\/\*+|\/\/+|--+(\[=*\[)?|#+|\*+)[[:space:]]?/, "", com)
				sub(/\*+\/[[:space:]]*$/, "", com)
				T[n] = com
				comments[n] = 1
			}
			if (trim(code) != "" && !(n == 1 && s ~ /^#!/) && code1 > N) code1 = n
			if ((name = defined(code)) != "") defs[name]
		}
		for (n = 1; n <= N; n++) {
			if (!(n in comments)) continue
			e = n
			if (note[n]) while (e < N && note[e + 1]) e++
			else while (e < N && open[e]) e++
			judge(n, e, !note[n])
			n = e
		}
		exit found
	}
	' <(printf '%s\n' "$lines") <(printf '%s\n' "$removed") <(content "$file") || status=1
done

exit $status

