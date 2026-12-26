#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names the code of another language a shell script carries inline: an interpreter of Lua, Python,
# Perl, Ruby or Node that runs code from its -e, Python's -c, or from a heredoc or a here-string when it is
# given - or no script, and a heredoc a command writes into a program file, one named .lua, .py, .pl, .rb,
# .js or .c. An interpreter is named where a command opens, past a keyword, a brace, or env, sudo, xargs or
# timeout with their options and numbers, and behind any command where its - takes a heredoc or a here-string;
# a variable named PYTHON, LUA, PERL or RUBY names one too. A heredoc into a file a variable names is not named,
# since nothing says what it holds. A program a variable holds is named where the interpreter reads it, not
# where it is assigned.
# Such code is a file of its own beside the script, which its own tools read and check; awk and sed
# one-liners stay. A finding is at the line that opens the program or, where the change adds none there, at the
# first line it adds up to the delimiter of the heredoc or the quote that closes the word.
#
# Heuristic: it nudges at edit time and in review, it does not rewrite, and it reads lines and not the
# shell's grammar: a | inside a quoted message opens a command there that the shell never runs, and
# a quote inside a $( ) of a quoted program ends it. Reads
# the lines the diff against CHECK_BASE (default HEAD) adds, every line of a file the repository does not
# track, a line a backslash continues read with the next; prints one finding per line and exits 1 when there
# are any. Files outside its scope are skipped silently, so callers can pass any path.
#
# Usage: [CHECK_BASE=origin/master] bash tools/checks/inline-code.sh <file>...

status=0
base=${CHECK_BASE:-HEAD}

. "$(dirname "$(readlink -f "$0")")/added.sh"

for file in "$@"; do
	case "$file" in
		*.sh) ;;
		*) [[ ${file##*/} != *.* && $(head -n 1 "$file" 2> /dev/null) =~ ^#!.*[/\ ](ba|da)?sh([[:space:]]|$) ]] || continue ;;
	esac
	[ -f "$file" ] || continue
	lines=$(added "$file")
	[ -n "$lines" ] || continue

	file="$file" awk -v lines="$lines" '
	BEGIN {
		file = ENVIRON["file"]
		all = (lines == "all"); split(lines, a, "\n"); for (i in a) if (a[i] != "") isadded[a[i]] = 1
		# an interpreter is spelled by its name or by a variable named for it
		pyname = "(python[0-9.]*|[$][{]?PYTHON[0-9]*[}]?)"
		other = "(lua(jit|[0-9.]+)?|perl|ruby|node(js)?|[$][{]?(LUA|PERL|RUBY)[0-9]*[}]?)"
		names = "(" pyname "|" other ")"
		python = spelled(pyname)
		others = spelled(other)
		interp = spelled(names)
		# a wrapper takes options and numbers, a duration or a variable that holds one, before its command
		wrapper = "(env|sudo|xargs|timeout)([[:space:]]+(-[^[:space:]]+|[0-9.]+[smhd]?|\"?[$][^[:space:]]*))*"
		# the words that lead into a command
		leads = "[A-Za-z_][A-Za-z_0-9]*=[^[:space:]]*|exec|command|time|if|elif|while|until|!|[{]|" wrapper
		# where a command opens, past those words
		lead = "(^|[;|&(`]|[(][)]|(then|do|else)[[:space:]])[[:space:]]*((" leads ")[[:space:]]+)*"
		flags = "([[:space:]]+-[A-Za-z0-9=-]+)*"
		# python takes its code from -c and the others from -e: the -c of perl, ruby and node checks a script
		inline = lead "(" python flags "[[:space:]]+-[A-Za-z]*c|" others flags "[[:space:]]+-[A-Za-z0-9]*e)([[:space:]\047\"]|$)"
		# an interpreter given - or no script reads its code from stdin; with the - it is matched after any word,
		# as in ssh host python3 -, and without it only where a command opens
		given = "(" lead "|[[:space:]])" interp flags "[[:space:]]+-"
		stdin = given "([[:space:]]|$)|" lead interp flags "[[:space:]]*($|[;&]|[|][|[:space:]]|[0-9]*[<>])"
		# the same from a here-string of the same command
		same = "([^;|&]|&[0-9])*<<<"
		herestring = given "[[:space:]]" same "|" lead interp flags "[[:space:]]*<<<"
		target = "(>>?[[:space:]]*|(^|[;|&(])[[:space:]]*tee" flags "[[:space:]]+)[^[:space:]<>|;&]*\\.(lua|py|pl|rb|js|c)[\"\047]?([[:space:]]|$)"
	}
	# a name after its path, the two bare or between double quotes; no = in a bare path, so an assignment is no command
	function spelled(name) {
		return "(([^[:space:]=]*/)?" name "|\"([^[:space:]\"]*/)?" name "\")"
	}
	# the line of the file L holds at pos
	function at(pos,   k) {
		for (k = nk; k > 1 && start[k] > pos; k--)
			;
		return num[k]
	}
	# names line n of the program, but once a program
	function report(n) {
		if (!named && (all || n in isadded)) {
			printf "%s:%d: %s: that code is a file of its own beside the script\n", file, n, program
			found = named = 1
		}
	}
	function opened(pos, what) {
		program = what
		named = 0
		report(at(pos))
	}
	# the program runs on past the command to the delimiter of its heredoc
	function body(   s) {
		if (!match(L, /(^|[^<])<<-?[[:space:]]*[\\\047"]?[A-Za-z_][^[:space:]\047"<>;|&()]*/))
			return
		s = substr(L, RSTART, RLENGTH)
		tabs = s ~ /<<-/
		sub(/^.*<<-?[[:space:]]*[\\\047"]?/, "", s)
		delimiter = s
	}
	# the program is the word s opens with, which runs on where its quote does not close
	function word(s) {
		sub(/^[[:space:]]+/, "", s)
		quote = substr(s, 1, 1)
		if (quote !~ /["\047]/ || closes(substr(s, 2)))
			quote = ""
	}
	# whether s holds the quote that closes the program, and from it on in after
	function closes(s,   i) {
		if (quote == "\"")
			gsub(/\\./, "", s)
		i = index(s, quote)
		after = substr(s, i)
		return i
	}
	# the interpreter the command at pos..pos+len runs, in name; returns where its name starts
	function interpreter(pos, len,   m, p) {
		m = substr(L, pos, len)
		match(m, "(^|[[:space:];|&(`/\"])" names "\"?([[:space:];|&<>]|$)")
		name = substr(m, RSTART, RLENGTH)
		p = RSTART
		if (name ~ /^[[:space:];|&(`\/"]/) {
			name = substr(name, 2)
			p++
		}
		sub(/"?[[:space:];|&<>]?$/, "", name)
		return pos + p - 1
	}
	delimiter != "" {
		line = $0
		if (tabs)
			sub(/^\t+/, "", line)
		if (line == delimiter)
			delimiter = ""
		else
			report(NR)
		next
	}
	quote != "" {
		report(NR)
		if (!closes($0))
			next
		# the line goes on as commands of the script, which may open another program
		quote = ""
		$0 = after
	}
	/^[[:space:]]*#/ && L == "" { next }
	{
		start[++nk] = length(L) + 1
		num[nk] = NR
		L = L $0
		if (L ~ /\\$/) {
			L = substr(L, 1, length(L) - 1) " "
			next
		}
		heredoc = L ~ /(^|[^<])<<[^<]/
		if (match(L, inline)) {
			flag = substr(L, RSTART, RLENGTH)
			sub(/[[:space:]\047"]$/, "", flag)
			rest = substr(L, RSTART + length(flag))
			pos = interpreter(RSTART, RLENGTH)
			match(flag, /-[A-Za-z0-9]*[ce]$/)
			opened(pos, name " runs code from its " substr(flag, RSTART, RLENGTH))
			word(rest)
		}
		else if (heredoc && match(L, stdin)) {
			pos = interpreter(RSTART, RLENGTH)
			opened(pos, name " runs code from a heredoc")
			body()
		}
		else if (match(L, herestring)) {
			rest = substr(L, RSTART + RLENGTH)
			pos = interpreter(RSTART, RLENGTH)
			opened(pos, name " runs code from a here-string")
			word(rest)
		}
		if (heredoc && match(L, target)) {
			pos = RSTART
			name = substr(L, RSTART, RLENGTH)
			sub(/[[:space:]]+$/, "", name)
			sub(/.*[\/>[:space:]]/, "", name)
			gsub(/["\047]/, "", name)
			opened(pos, "a heredoc writes " name)
			body()
		}
		L = ""
		nk = 0
	}
	END { exit found }
	' < "$file" || status=1
done
exit $status

