# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Takes out of a file of code each password's key whose value is no literal, for machine-leak.sh, which
# reads what is left. In code a word with no quotes is a name, a call, a type or a keyword, and the value
# is a literal where its expression, read across lines to its end, holds a quoted text or a number. A text
# that is an argument, an index, a member of a table or a side of a comparison is none, but for a default,
# and neither is one that opens with the word invented or is a placeholder whole. In a string and in a
# comment a word with no quotes can be the password itself, so a key whose separator stands in one stays,
# as it does in a file that is no code. A key kept for a literal of the code is followed by a \001, so that
# the shapes machine-leak.sh passes in a text do not pass it.
#
# Usage: key=<pattern> filled=<pattern> LC_ALL=C awk -v kind=<lua|py|c|go|json> \
#            -f tools/checks/machine-leak.awk <file>
#   key     the pattern of a password's key with its separator
#   filled  the pattern of a placeholder that another program fills
#   kind    the strings and the comments of the file: Lua's, Python's, those that C, JavaScript and
#           TypeScript share, Go's, whose `` takes no escape, or JSON's, where a word with no quotes is
#           true, false or null

BEGIN {
	key = ENVIRON["key"]
	filled = "^" ENVIRON["filled"]
	if (kind == "go" || kind == "json") { tongue = kind; kind = "c" }
	# in what plain() writes, a text with something in it, past empty ones it is joined to and the letters
	# of Python's b"" or C's L""
	text = "([A-Za-z8]?[A-Za-z8]?'[[:space:]]*)+\""
	either = "[^[:alnum:]_](or|else)"
	fallback = "([|][|]|[?][?]|" either ")[([:space:]]*" text
	# what ends a line, or opens the next one, where the value goes on
	onward = "(^|[=(|&?:+]|[.][.]|[^[:alnum:]_](and|or))[[:space:]]*$"
	more = "^[[:space:]]*((and|or)[^[:alnum:]_]|[|][|]|&&|[?:+.]" (kind == "c" ? "|" text : "") ")"
	# a text that is a default or a value by its name, the one a read of the environment or of a flag falls
	# back to, or one a type or a wrapper takes as it is
	named = "(([Vv]alue|[Dd]efault|fallback)[\"']?]?[[:space:]]*[:=]|[.]default[(])[[:space:]]*[A-Za-z8]?[\"'`][^\"'`]"
	unset = "([Ee][Nn][Vv]|flag[.])[[:alnum:]_.]*\\([^(),]*\\)?[[:space:]]*,[^()'\"]*" text
	cast = "(^|[^[:alnum:]_.])(bytes?|str(ing|dup)?|((aws|pointer)[.])?String|ptr[.]To|SecretStr)\\([[:space:]]*" text
}

# the length of what opens a string or a comment at <at>, or 0, leaving what ends it in shut, empty where
# it ends with its line, and whether it is a comment in note
function opening(line, at,    one, two, three) {
	one = substr(line, at, 1); two = substr(line, at, 2); three = substr(line, at, 3)
	note = 0
	if (kind == "lua" && (one == "[" || two == "--") && match(substr(line, at, 64), /^(--)?\[=*\[/)) {
		shut = substr(line, at, RLENGTH)
		note = gsub(/-/, "", shut) > 0
		gsub(/\[/, "]", shut)
		return RLENGTH
	}
	if (kind == "py" && (three == "\"\"\"" || three == "'''")) { shut = three; return 3 }
	if (kind == "c" && two == "/*") { shut = "*/"; note = 1; return 2 }
	if (kind == "lua" && two == "--" || kind == "c" && two == "//" || kind == "py" && one == "#") {
		note = 1
		return length(line) - at + 1
	}
	# C++'s R"x(...)x"
	if (kind == "c" && two == "R\"" && match(substr(line, at, 20), /^R"[^(" ]*\(/)) {
		shut = ")" substr(line, at + 2, RLENGTH - 3) "\""
		return RLENGTH
	}
	if (one == "\"" || one == "'" || kind == "c" && one == "`") { shut = one; return 1 }
	return 0
}

# the length of a regular expression of JavaScript at <at>, or 1: a / after a value divides it
function pattern(line, at) {
	if (kind != "c" || substr(line, at, 1) != "/" ||
		substr(line, at > 8 ? at - 8 : 1, at > 8 ? 8 : at - 1) !~ /(^|[(,=:[!&|?{};+]|=>|return)[[:space:]]*$/) return 1
	return match(substr(line, at), /^\/([^\/\\[]|\\.|\[([^]\\]|\\.)*\])+\//) ? RLENGTH : 1
}

function blank(size) {
	while (length(blanks) < size) blanks = blanks blanks "        "
	return substr(blanks, 1, size)
}

# whether a text that opens with <line> says it is no password: one a test invents, or a placeholder whole
function hollow(line) {
	return line ~ /^invented([^[:alnum:]]|$)/ || match(line, filled) &&
		substr(line, RLENGTH + 1, length(shut)) == shut && substr(line, RLENGTH + length(shut) + 1, 1) != "."
}

# <line> and its end, a character for each: its code as it stands, its comments blank, and each of its
# strings a ' where it opens, a " for each character in it, or a _ where it is hollow, and a blank where it
# ends; a comment that ends the line stays in aside
function plain(line,    at, step, chunk, part, out) {
	for (at = 1; at <= length(line); at += step) {
		if (shut == "") {
			if ((step = opening(line, at)) == 0) {
				step = pattern(line, at)
				chunk = substr(line, at, step)
				gsub(/["'`]/, "x", chunk)
				part = part chunk
			} else if (note) {
				if (shut == "") aside[NR] = substr(line, at)
				part = part blank(step)
			}
			else {
				inside = hollow(substr(line, at + step, 200)) ? "_" : "\""
				part = part "'" blank(step - 1)
			}
		} else if (shut ~ /^["'`]$/ && !(shut == "`" && tongue == "go") && substr(line, at, 1) == "\\") {
			step = 2
			part = part inside inside
		} else if (nested == "" && substr(line, at, length(shut)) == shut) {
			step = length(shut)
			part = part blank(step)
			shut = ""
		} else {
			step = shut == "`" && tongue != "go" ? nest(substr(line, at, 2)) : 1
			part = part (note ? " " : substr(inside inside, 1, step))
		}
		# mawk copies the whole text at each append
		if (length(part) > 999) { out = out part; part = "" }
	}
	out = substr(out part, 1, length(line))
	# a backslash at the end of the line, and Lua's \z, go on with the string on the next one
	if (shut ~ /^["']$/ && at < length(line) + 2 && !(kind == "lua" && line ~ /\\z[[:space:]]*$/)) shut = ""
	if (shut != "") return out (note ? " " : inside)
	return sub(/\\$/, " ", out) ? out " " : out "\n"
}

# follows, in a JavaScript template, the braces of a ${} and the templates inside them, so that the ` of
# one inside does not end the one outside; the length of what it read of <two>
function nest(two,    one, last) {
	one = substr(two, 1, 1); last = substr(nested, length(nested))
	if (last != "{" && two == "${") { nested = nested "{"; return 2 }
	if (last == "{" && one == "}" || last == "`" && one == "`") nested = substr(nested, 1, length(nested) - 1)
	else if (last == "{" && one ~ /[{`]/) nested = nested one
	return 1
}

# the code of a value up to where its expression ends, with no argument of a call, index or member of a
# table that has a name; <listed> goes on past a comma, as the values of several names do; how far it read
# stays in reach
function own(code, listed,    one, last, deep, hidden, out) {
	for (reach = 1; reach <= length(code); reach++) {
		one = substr(code, reach, 1)
		if (one ~ /[])}]/) {
			if (deep == 0) break
			if (hidden == deep) hidden = 0
			deep--
		} else if (deep == 0 && (one == ";" || one == "," && !listed)) break
		else if (deep == 0 && one == "\n" && out !~ onward && substr(code, reach) !~ more) break
		if (one ~ /[([{]/) {
			deep++
			if (!hidden && (one == "{" || last ~ /[[:alnum:]_)\]]/ && out !~ (either "$"))) {
				hidden = deep
				# a text that is a member with no name, as those of []string{"x", "y"}, or all a function returns
				if (match(substr(code, reach), "^[{]([^(){}=:]*,)?[{[:space:]]*(return[[:space:]]*)?" text "[\"[:space:]]*[,;}]")) out = out "='\""
				# the body of a function is no value
				else if (one == "{" && out ~ /=>[[:space:]]*$|(^|[^[:alnum:]_])func/) break
				else if (one == "{") out = out one
			}
		}
		if (!hidden) out = out one
		last = one
	}
	return out
}

# whether <value> holds a text that is a default or a value by its name, outside its strings and comments
function defaulted(value, code) {
	while (match(value, named)) {
		if (substr(code, RSTART + RLENGTH - 1, 1) == "\"") return 1
		value = substr(value, RSTART + RLENGTH); code = substr(code, RSTART + RLENGTH)
	}
	return 0
}

# whether the code after a key's separator gives the password itself: a text that is no argument, no index
# and no side of a comparison, wherever it stands in the value, or a number. <value> is what stands there,
# and <code> what plain() writes of it
function literal(value, code, before, found,    out) {
	if (tongue == "json" && code !~ /^[[:space:][]*((true|false|null)([^[:alnum:]_]|$)|['{\]0-9])/) return 1
	if (found ~ /:$/ && code ~ /^[ \t]*\n/ && before ~ /^[[:space:]]*(if|elif|while|for|with|case)[^[:alnum:]_]/) return 0
	if (kind == "c" && code ~ /^[^;,(\n]*\n?[[:space:]]*<\/[A-Za-z]/) return 1
	if (found ~ /s$/ || found ~ /=$/ && code ~ /^=/) return code ~ "^=*[[:space:]]*(" text "|[0-9])"
	sub(/^=/, " ", code)
	out = own(code, before ~ /^[[:space:]]*([[:alnum:]_]+[[:space:]]+)*[[:alnum:]_.]+[[:space:]]*,[[:alnum:]_.,[:space:]]*$/)
	code = substr(code, 1, reach)
	if (defaulted(substr(value, 1, reach), code) || code ~ (fallback "|" unset "|" cast)) return 1
	gsub("[=!~<>]=+[[:space:]]*(" text "[\" ]*|[0-9]+)", "x ", out)
	if (out ~ ("(^|[^=!~<>]=|[|][|]|[?][?]?|" either ")[[([:space:]]*[0-9]")) return 1
	return out ~ ("(^|[-+.|&?:=,%(>)[]|[^[:alnum:]_](and|return)|" either (kind == "c" ? "|[[:alnum:]_]" : "") ")[[:space:]]*" text)
}

# whether the text of a string ends at once after the key's separator and nothing gives a text beside it,
# joined, as the next argument, as the value of that key or as a fallback, as the question a program asks
# ends after its colon
function asked(value, code) {
	match(code, /^"*/)
	if (substr(value, 1, RLENGTH) ~ /[^[:space:]]/) return 0
	code = substr(code, RLENGTH + 1)
	sub(/^[[:space:]]*([]]?[[:space:]]*[=:]|[+,]|[.][.])/, "", code)
	return code !~ ("^[([:space:]]*" text) && own(code) !~ fallback
}

# what <lines> hold from <at> of the line <n> on, as much as tells of a value, since a line may hold a
# whole file
function ahead(lines, n, at,    out) {
	out = substr(lines[n], at, 2000)
	while (length(out) < 2000 && n < NR) out = out substr(lines[++n], 1, 2000)
	return out
}

{
	sub(/\r$/, "")
	raw[NR] = $0 "\n"
	code[NR] = plain($0)
}

END {
	for (n = 1; n <= NR; n++) {
		rest = raw[n]
		read = 0
		while (match(rest, key)) {
			before = substr(rest, 1, RSTART - 1)
			found = substr(rest, RSTART, RLENGTH)
			rest = substr(rest, RSTART + RLENGTH)
			read += length(before) + length(found)
			mark = substr(code[n], read, 1)
			value = ahead(raw, n, read + 1)
			after = ahead(code, n, read + 1)
			if (mark == "\"") found = asked(value, after) ? " " : found
			else if (mark ~ /[=:s]/) found = literal(value, after, before, found) || aside[n] ~ /(^|[^[:alnum:]])["'][^"']/ ? found "\001" : " "
			printf "%s%s", before, found
		}
		printf "%s", rest
	}
}
