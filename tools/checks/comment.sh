#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the file checks that read a line's comment, whose awk program $comment_awk opens: comment(s)
# is where the comment of a line of the awk variable lang, c, lua or sh, opens outside the strings that
# open on the line, or 0 when it carries none. A string that spans lines is read line by line, as the
# code it embeds.

# <path>'s language as $comment_awk names it, or nothing; with no extension, by the file's <first line>
comment_language() {
	case ${1##*/} in # a pattern .agents/rules/comments.md lacks never loads it
		*.c | *.h | *.js | *.ts | *.go | *.rs | *.java | *.S | *.ld | *.dts | *.css) echo c ;;
		*.lua | *.sql) echo lua ;;
		*.sh | *.bash | *.py | *.awk | *.mk | *.yml | *.yaml | *.toml | *.conf | *.cfg | *.ini | *.cmake | *.service | \
			Makefile | Kbuild | Kconfig | Dockerfile | .gitignore | .gitattributes) echo sh ;;
		*.*) ;;
		*)
			case $2 in
				'#!'*lua*) echo lua ;;
				'#!'*node*) echo c ;;
				'#!'*sh* | '#!'*python*) echo sh ;;
			esac ;;
	esac
}

comment_awk='
function comment(s,    at, open, rest, n) {
	while (match(substr(s, at + 1), (lang == "c" ? "/[*/]" : lang == "lua" ? "--|\\[=*\\[" : "#") "|[\"\047]")) {
		at += RSTART; open = substr(s, at, RLENGTH)
		if (open !~ "^[[\"\047]") {
			if (lang != "sh" || at == 1 || substr(s, at - 1, 1) ~ /[[:space:]]/) return at
			continue
		}
		at += RLENGTH - 1; rest = substr(s, at + 1)
		if (open ~ /^\[/) { gsub(/\[/, "]", open); n = index(rest, open); n = n ? n + length(open) - 1 : length(rest) }
		else n = match(rest, lang == "sh" && open == "\047" ? "^[^\047]*\047" : "^([^\\\\" open "]|\\\\.)*" open) ? RLENGTH : length(rest)
		at += n
	}
	return 0
}
'

