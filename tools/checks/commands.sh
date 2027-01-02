#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the command guards: what a tool command runs, read from the raw hook input, which
# embeds the command verbatim.

. "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/project.sh"

# the ASCII unit separator, which commands prints between the words of a command: the hook input is
# JSON, which escapes every control character, and command_text undoes only \n and \t, so no word
# holds it
US=$'\037'
# the ASCII record separator, which commands prints, given its sixth argument, at the start of a word
# that the shell may write over: no word that the JSON holds has it, and a word that names it with an
# ANSI-C quote reads as one that the shell writes over
RW=$'\036'
# the ASCII group separator, which commands prints, given its sixth argument, after the RW of a word
# that the shell may also split into several words or remove, so that a word after it may stand in
# its place: no word that the JSON holds has it, and a word that names it with an ANSI-C quote reads
# as one whose place the guard does not know
SPLIT=$'\035'
# what gh_commands puts ahead of the path of a file that the call writes: no file is under /dev/null, so
# a guard reads none there and gives the verdict it gives a file it cannot read
SELF_WRITTEN=/dev/null/written-by-this-call

# awk, as each guard that sources this file runs it, and each bash that the guard runs, as
# pr-body.sh, which takes the function from the environment: an awk that writes to its
# standard error gives no verdict, as one that cannot parse the program or stops at an error as it
# runs it, so the guard refuses the call, exit 2, once the command that ran the awk ends, with what
# the awk wrote. The awk runs in the C locale, so gawk reads bytes, as mawk does, and writes no
# warning of a byte that is no UTF-8, which a call or a text may hold
trap 'echo "${0##*/}: awk failed and gave no verdict, so the call is refused" >&2; exit 2' USR2
AWK_GUARD=$$
awk() {
	{ LC_ALL=C command awk "$@" 2>&1 >&3 3>&- | awk_failed 3>&-; return "${PIPESTATUS[0]}"; } 3>&1
}

# the standard error of an awk on stdin, written to the guard's own, and the signal that refuses the
# call when it holds a line
awk_failed() {
	local line
	IFS= read -r line || [ -n "$line" ] || return 0
	{ printf '%s\n' "$line"; cat; } >&2
	kill -s USR2 "$AWK_GUARD"
}
export AWK_GUARD
export -f awk awk_failed

# the command field, closed by the first bare quote, escapes undone: a line of its own is a command; or the
# fields <keys> names, read so and joined by US, an empty one where the input holds none
command_text() {
	printf '%s' "$1" | awk -v keys="${2:-command}" -v us="$US" '
	{ s = (NR > 1 ? s "\n" : "") $0 }
	END {
		m = split(keys, K, " ")
		for (k = 1; k <= m; k++) {
			if (k > 1)
				printf "%s", us
			if (!match(s, "\"" K[k] "\"[ \t]*:[ \t]*\""))
				continue
			for (i = RSTART + RLENGTH; (c = substr(s, i, 1)) != "\"" && c != ""; i++) {
				if (c == "\\") {
					c = substr(s, ++i, 1)
					c = c == "n" ? "\n" : c == "t" ? "\t" : c
				}
				printf "%s", c
			}
		}
	}'
}

# the command field with its line continuations, quotes and backslashes dropped and each run of blanks
# and newlines read as one space: the words joined as the shell joins g''h and g\<newline>h, and split
# as it splits a tab or two spaces, for a guard's cheap match on a gh noun or a git verb; where it holds a
# redirection, which may stand between a program and its noun, as gh 2>/dev/null pr, the words follow
# once more with each redirection and the word it names taken off; where a $ opens
# a quote, as g$'\x68' and g$"h" spell gh, or a % escapes a character of an endpoint, as in %63omments,
# the commands the parser reads and the files they write follow
command_words() {
	local words
	words=$(command_text "$1" | sed -e ':a' -e '/\\$/N; s/\\\n//; ta' | tr -d '\\"'\' | tr -s '[:space:]' ' ')
	printf '%s' "$words"
	case $words in
		*[\<\>]*) echo; printf '%s' "$words" | sed -E 's/[0-9]*&?[<>]+[&|]? ?[^ ;&|()<>]*//g' | tr -s ' ' ;;
	esac
	case $1 in
		*"\$'"*|*'$\"'*|*%*) { echo; commands "$1"; redirections "$1"; } | tr -s '[:space:]' ' ' ;;
	esac
}

# the awk function canon(), which reads the absolute path p with its . and .. segments as cd reads
# them, logically, and as RFC 3986, 5.2.4, removes the dot segments of a URL: each . segment and each
# empty one dropped, and each .. segment dropped with the segment before it; a relative path as it
# stands. shell_commands reads a cd with it
CANON='
function canon(p,   part, out, i, k, m) {
	if (p !~ /^\//)
		return p
	m = split(p, part, "/")
	for (i = 1; i <= m; i++)
		if (part[i] == "..")
			k -= k > 0
		else if (part[i] != "" && part[i] != ".")
			out[++k] = part[i]
	p = ""
	for (i = 1; i <= k; i++)
		p = p "/" out[i]
	return p == "" ? "/" : p
}'

# the simple commands the command field runs, one a line, its words split as the shell splits
# them and joined by US, past the words that only lead into a command: an assignment, a keyword,
# the -p of a time and the -- after a time or its -p, builtin, command but with a -v or a -V,
# which runs nothing, exec and nohup with their options, sudo, env, whose -S string is words of
# the command, time where it runs as a program, timeout, setsid, nice, taskset, setpriv, xargs,
# ip netns exec, coproc and the name it gives a compound command, tools/lunatik-host, a shell or
# a lua given a script. gh reads a flag before its noun as one after it, so the noun moves ahead
# of the flags: gh's second word is its noun. A shell's -c string, an eval, a substitution and
# a heredoc or a here-string a shell reads are commands too, the shell among them that an eval,
# a -c string, the remote command of an ssh or a group runs with the stdin that the heredoc or
# the here-string of that command gives it; other quoted text is one word, another heredoc data,
# but for each substitution in it when its word is unquoted, as bash expands it there, and the
# word of a heredoc text, a substitution in it too, since bash runs no part of that word; bash
# ends the body of a word that holds a $( or a ${ cmd; } at a line that matches its own print
# of the word, so that body is read to the end of the text as well. A process substitution,
# <(...) or >(...), is read as a command substitution is: a command, and a part of the word
# that holds it, and so is a ${ that a blank, a newline or a | opens, which bash 5.3 runs as
# commands in this shell. A substitution ends where bash ends it, past each quote, each comment,
# each backquote that a backslash quotes, the body of each heredoc and each pattern of a case,
# as listed reads it, and its text and all the text after it are read as commands as well where
# the reader is not sure of that end. A double quote ends where bash ends it, past the quotes of a
# ${ } in it, and where a shell in posix mode, as sh, ends it elsewhere, the text past that end is
# read as commands as well. The text of a ${...}, of a $[...], of an arithmetic command
# ((...)) and of the subscript after a name is a part of a word, where a << is a shift, and
# each substitution in it a command, as unit reads it, and its text and all the text after it
# are read as commands as well where the reader is not sure that bash reads a subscript or a
# (( so. With a second argument, each line opens with a tab, after && when the command runs
# only once the one before it succeeded. With a third, the words are what the command reads:
# the file a < redirects its input from is a word of it, the remote command of an ssh and a
# heredoc an ssh hands a remote shell are commands, and each line opens with a tab, after $
# when the command runs inside a command substitution, whose output the command around it takes,
# and after the $ the mark of that command: the number of its line, counted over every line,
# those with a $ too, where its words hold the substitution, that number, a = and the name
# of the variable where an assignment that leads into it holds the substitution, a + where
# another word that leads into it holds it, as the duration of a timeout, the user of a sudo
# or an assignment past a nice, which runs it as a program, or where the word of a redirection
# that is no here-string and no heredoc holds it, as < <word>, > <word> or 2> <word>, since bash
# names that word in its error where it opens no file, whatever the command, that number after
# a < where the substitution stands in a here-string of it or in the body of a heredoc of it
# whose word is unquoted, which it reads as its input, a < alone for such a substitution of a
# command that prints no line, and nothing when it prints no line and holds the substitution in
# no redirection. A substitution inside another takes its mark from the command that holds it,
# as one outside does, since that command prints its errors past the substitution around it,
# and a line whose command an assignment leads into ends with a tab and a =. The command of
# a process substitution opens with no $: it is read as a command that stands alone. With a
# fourth argument, the directory the call starts in, each line opens with the place of its command,
# which a project that mounts the harness reads: the directory it runs in, empty where the guard cannot
# know it, a tab, the GH_REPO and the GIT_DIR it runs under, each NAME=value, joined by US, or ? where
# the guard cannot know them, and a tab. That place is read by the rules of certain, so a command that
# the guard does not follow exactly leaves it unknown, and neither a command nor a > line then names a
# directory of its own. With a fifth argument, each line opens with a tab more,
# each & that sends a command to the background prints a line &, as each coproc does, and each
# redirection that opens a file for writing prints a line of its own, > and a tab and the word
# it writes, and past a tab the directory it is written from, where that is not the cwd the input
# names: >, >>, >|, &>, &>> and <> write the file their word names, and so does >& with a
# word that names no descriptor, as >& out does and >&2 does not; a redirection to /dev/null
# writes no file. With a fifth of 2, each | that forks prints a line |, one into a shell that reads its
# stdin among them, whose command the reader prints no line of. With a sixth argument, each word that the
# shell may write over opens with
# RW: a word that holds a $ or a backquote that the shell expands, bare or in a double quote,
# a substitution, a *, a ? or a [ that a bare ] closes, which file names may replace, a brace
# whose , or .. it expands before a later }, a ~ that opens the word or follows the = or a :
# of a word that may assign, or an extended glob. An extended glob is a bare @, +, !, * or
# ? before a (, and bash reads it as one word up to the ) that closes it where extglob is on,
# so the reader reads it so, each substitution in it a command, but for a ! where a keyword
# may stand, which opens a subshell where extglob is off. SPLIT follows the RW of a word that
# the shell may also split into several words or remove: one that holds such a character bare,
# but a ~, or a "$@" or a ${ with a @ in a double quote. The program word keeps its mark where
# it may name any program, and the noun of gh takes one where another word may stand in its
# place, as the comments of command and of noun say. With a seventh argument, each line opens
# with the assignments that lead into its command and into the shell, the eval or the heredoc
# that runs it, after a GH_REPO and a GIT_DIR that it runs under, its own or theirs, or, for the GIT_DIR
# with no fourth, one an export gave the shell. With an eighth,
# a $NAME or ${NAME} outside single quotes reads as the value an assignment or an export gave
# it in a command of this shell that surely runs before it, where no other word names it and
# the shell would split or glob it into no other words. With or without it, an export of GIT_DIR
# alone reads as one written with such a value, where that value holds no expansion. With a ninth, the
# words that open with a line --- are printed instead of the commands, each as printf reads it, a \n
# escape a newline. With a tenth, given the fourth as well, each line holds in place of the words of its
# command what the command runs, its kind and its word joined by US: sh and the script a shell or
# a . reads, a < among them, else run and the program word; and the place is the directory the cds
# before it reach, empty where one is unreadable. A shell that reads its stdin prints a line of its own:
# sh and the file a < gives it, or, past a pipe, fed and the words of the commands ahead of the pipe.
#
# Without a fourth argument, the directory a command runs in is the cwd the input names, moved by each cd,
# pushd and popd of its shell that bash runs as a builtin, whether or not it runs, as one after && or in an
# if: one in a subshell, in a pipe, in a list a & ends or in a shell of its own moves that shell alone,
# and one to no directory, where no command before it may have made it, moves none, nor does the +N or -N of
# a pushd or a popd, which the reader does not follow. An env -C or --chdir moves the command env runs, its
# -c string and the heredoc a shell of it reads. A word the shell writes over stays as written, which names
# no tree. But for the marks of the sixth, a command run elsewhere than that cwd says so: git and make take
# a -C, and gh, as a cd or a pushd that moves does, a --cwd= after its words. The program runs in the C
# locale, so it reads and writes bytes, as bash reads a command, and a numeric escape writes the bytes bash
# writes for it
shell_commands() {
	command_text "$1" "cwd command" | start="$4" LC_ALL=C awk -v joins="$2" -v reads="$3" -v writes="$5" -v marks="$6" -v leading="$7" -v expanding="$8" -v texts="$9" -v runs="${10}" -v rw="$RW" -v sp="$SPLIT" -v us="$US" "$CANON"'
	function word(   t) {
		if (w == "" && !quoted)
			return
		if (texts) {
			t = w
			gsub(/\\n/, "\n", t)
			if (t ~ /^---\n/)
				print t
		}
		if (redirect) {
			if ((reads || runs) && redirect == "<") {
				inp = w
				A[++n] = 0
				W[n] = w
				X[n] = written
				S[n] = splits
			}
			else if (writes && redirect ~ />/ && w != "/dev/null" && !(redirect ~ /&$/ && w ~ /^([0-9]+-?|-)$/))
				print ">\t" w (start == "" && dir != begin ? "\t" away(dir) : "")
			if (redirect == "<<<") # a here-string, which a shell that reads its stdin runs as commands
				HSTR[++sn] = w
			redirect = 0
		}
		else if (wanted) { # the word of a heredoc, queued with whether a part of it is quoted
			HW[++hn] = w
			HQ[hn] = quoted
			HA[hn] = again # and whether bash prints it again, as substitution says
			HT[hn] = tab
			HS[hn] = wanted = 0
			HN[hn] = "" # the mark of the command that reads it, as command sets it
		}
		else {
			# whether the word may lead into an assignment, as bash reads one: an assignment whose name
			# holds no quote, 1, or a keyword that holds none and that a command may follow, 2, as the
			# -p of a time and the -- after a time or its -p are, as bash reads them, where it opens the
			# command or follows a keyword,
			# since past an assignment bash reads no keyword
			n++
			A[n] = !quoted && (w ~ /^(!|\{|if|then|elif|else|do|while|until|time)$/ ||
				w == "-p" && W[n - 1] == "time" || w == "--" && (W[n - 1] == "time" || W[n - 1] == "-p")) &&
				(n == 1 || A[n - 1] == 2) ? 2 : (quoted ? bare : w) ~ /^[A-Za-z_][A-Za-z_0-9]*(\[.*\])?\+?=/
			W[n] = w
			X[n] = written
			S[n] = splits
			K[n] = quoted
		}
		w = ""
		quoted = written = splits = brace = bracket = again = 0
		plain = dot = -1
	}
	# the character c, bare at i of s, added to the word, where written says whether the shell writes
	# over the word: a $ that opens a parameter, a * or a ?, a ] that closes a bare [ before it, which
	# bracket holds open, as a glob does, a ~ at the start of the word or past the = or a : of a word
	# that may assign, or a brace, which brace holds open, 1, and sets to 2 past a , or a .. in it,
	# before a later } that closes it; and splits whether the shell may also split the word into
	# several words or remove it, as it may do with each of these but a ~. plain is the length of the
	# word past the last bare character, and dot past the last bare .
	function letter(s, i, c,   last) {
		last = plain == length(w) ? substr(w, length(w), 1) : ""
		if (c == "$" && substr(s, i + 1, 1) ~ /[A-Za-z_0-9@*#?!$-]/ || index("*?", c) || c == "]" && bracket)
			written = splits = 1
		else if (c == "~" && (w == "" && !quoted || index("=:", last) && last != "" &&
			(quoted ? bare : w) ~ /^[A-Za-z_][A-Za-z_0-9]*=/))
			written = 1
		if (c == "[")
			bracket = 1
		if (c == "{" && !brace)
			brace = 1
		else if (brace == 1 && (c == "," || c == "." && dot == length(w)))
			brace = 2
		else if (c == "}" && brace == 2)
			written = splits = 1
		w = w c
		plain = length(w)
		if (c == ".")
			dot = plain
	}
	# a quote opens in the word: bare keeps the text the word held before its first quote
	function quote() {
		if (!quoted)
			bare = w
		quoted = 1
	}
	# whether the word at i is the -p of a time or the -- after a time or its -p, which word reads as a
	# keyword: bash reads them as options of the time keyword, and a command after them
	function timed(i) {
		return A[i] == 2 && W[i] ~ /^(-p|--)$/
	}
	# the variables the words from j on give the shell, as the assignments of a command that runs none or
	# of export, or take from it, as those of unset: each name counted, and each value kept for
	# substitute but that of a variable the shell sets itself
	function remember(j, verb,   name) {
		for (; j <= n; j++) {
			name = W[j]
			sub(/=.*/, "", name)
			seen[name]++
			if (verb == "unset" || name ~ "^(_|PWD|OLDPWD|REPLY|MAPFILE|COPROC|OPT(ARG|IND)|S?RANDOM|SECONDS|" \
			    "LINENO|HISTCMD|DIRSTACK|PIPESTATUS|GROUPS|FUNCNAME|PPID|E?UID|SHELLOPTS|BASH[A-Z_]*|EPOCH[A-Z]*)$")
				delete VAL[name]
			else if (W[j] ~ /^[A-Za-z_][A-Za-z_0-9]*=/)
				VAL[name] = substr(W[j], length(name) + 2)
		}
	}
	# how many times the command field names the variable name otherwise than as $name or ${name}
	function mentions(name,   t, T, k, c) {
		t = text
		gsub("[$]([{]" name "[}]|" name ")", "", t)
		for (k = split(t, T, /[^A-Za-z_0-9]+/); k > 0; k--)
			c += T[k] == name
		return c + 0
	}
	# whether the value VAL keeps for the variable name is the one the shell gives it: remember counted
	# each word that names it, so no command the shell may run elsewhere, later or not at all assigns it,
	# and a bare one the shell splits or globs into no other words
	function known(name, bare) {
		return (name in VAL) && mentions(name) == seen[name] &&
		    !(bare && (VAL[name] ~ /[ \t\n*?[]/ || mentions("IFS")))
	}
	# the variable $NAME or ${NAME} a $ at i of s names, bare or in double quotes, its value appended to
	# the word where it is known; returns where its name ends, or i where it appends none
	function substitute(s, i, bare,   name, k) {
		if (!expanding || child || nest || wanted ||
			!match(substr(s, i + 1), /^([A-Za-z_][A-Za-z_0-9]*|[{][A-Za-z_][A-Za-z_0-9]*[}])/))
			return i
		k = RLENGTH
		name = substr(s, i + 1, k)
		gsub(/[{}]/, "", name)
		if (!known(name, bare))
			return i
		w = w VAL[name]
		return i + k
	}
	# the words of the string s of an env -S, split at its blanks, in place of the word at t, or past
	# the word at -t, which holds the option and the string; the substitutions from from to to that
	# stand in a word after them move with it. Each is a word that env runs, where no shell reads a
	# keyword; returns the index of the first
	function spread(t, s, from, to,   part, m, d, j, b) {
		m = split(s, part, " ")
		b = t > 0 ? t : 1 - t
		d = m - (t > 0)
		if (d > 0)
			for (j = n; j >= b + (t > 0); j--)
				shift(j, j + d)
		else
			for (j = b + 1; j <= n; j++)
				shift(j, j + d)
		n += d
		for (j = from; j <= to; j++)
			QW[j] += QW[j] >= b + (t > 0) ? d : 0
		for (j = 1; j <= m; j++) {
			W[b + j - 1] = part[j]
			X[b + j - 1] = S[b + j - 1] = A[b + j - 1] = V[b + j - 1] = F[b + j - 1] = 0
			K[b + j - 1] = 1
		}
		return b
	}
	# the word at i moved to j
	function shift(i, j) {
		W[j] = W[i]; X[j] = X[i]; S[j] = S[i]; A[j] = A[i]; K[j] = K[i]; V[j] = V[i]; F[j] = F[i]
	}
	# the index past the options from i on, where an option matching arg takes the next word, which V
	# records
	function options(i, arg) {
		for (; i <= n && W[i] ~ /^-./; i++)
			if (W[i] == "--")
				return i + 1
			else if (arg && W[i] ~ arg)
				V[++i] = 1
		return i
	}
	# whether the text s holds an arithmetic expansion, a ${ with an operator or a command
	# substitution, which may assign a variable where the reader does not follow, as ${X:=v} does
	function expands(s) {
		return s ~ /\$(\(|\[|\{([^A-Za-z_}]|[A-Za-z_][A-Za-z_0-9]*[^A-Za-z_0-9}]))|`/
	}
	# whether the word w is an assignment the reader models: a literal GH_REPO, GIT_DIR or GH_TOKEN,
	# a GH_TOKEN that cat reads from a plain path, or a marker that a guard of this tree reads in the
	# text and no program reads
	function modelled(w) {
		return w ~ /^((GH_REPO|GIT_DIR|GH_TOKEN)=[^$`]*|GH_TOKEN=\$\(cat [^$`;&|()<>\047" ]+\))$/ ||
			w ~ /^[A-Z][A-Z_]*_OK=1$/
	}
	function join(i, separator,   line) {
		for (line = i <= n ? W[i] : ""; ++i <= n; )
			line = line separator W[i]
		return line
	}
	# the noun of the gh command at i moved ahead of the flags before it, where a -x or --name word
	# takes the next for its value, as gh reads them to find its noun. Where a word before the noun
	# may split, or a flag before it opens a name that the shell writes over, which may then take the
	# next word as its value or take none, another word may be the noun, so the noun, or the word after
	# gh where there is none, takes the mark of a word that the shell writes over
	function noun(i,   j, t, x, y, odd) {
		for (j = i + 1; W[j] ~ /^-/; j++) {
			odd = odd || S[j] || X[j] && W[j] ~ /^-(-[^=]*)?[$`{}*?[~]/
			if (W[j] ~ /^(-.|--[^=]+)$/)
				odd = odd || S[++j]
		}
		if (odd)
			X[j <= n ? j : i + 1] = 1
		if (j > n)
			return
		x = X[j]
		y = S[j]
		for (t = W[j]; j > i + 1; j--) {
			W[j] = W[j - 1]
			X[j] = X[j - 1]
			S[j] = S[j - 1]
		}
		W[j] = t
		X[j] = x
		S[j] = y
	}
	# the words of W from i on, joined by US as the command prints them, each that the shell may write
	# over opened by RW where marks asks for it
	function printed(i,   line, j) {
		for (j = i; j <= n; j++)
			line = line (j > i ? us : "") (marks && X[j] ? rw (S[j] ? sp : "") : "") W[j]
		return line
	}
	# the place of a command: dir, the directory the shell runs it in, opened by sp where a word the shell
	# writes over names it; old, the one a cd - goes back to; stack, the directories of pushd, each ended by a
	# newline, the top first; xrepo and xgit, the GH_REPO, with start alone, and the GIT_DIR an export set;
	# begin, the cwd of the call; and made, whether a command before may have made a directory. With start, the
	# fourth argument, dir is empty where the guard cannot know it, and lost says whether a command the guard
	# does not follow exactly came before, past which it knows no part of the place for the rest of the call, a
	# substitution of the call among it
	# the directory a cd to the word p reaches from dir, ~ and - read as bash reads them; with start,
	# nothing when the shell would expand the word, or when dir or old is unknown where p needs it
	function reach(p,   q) {
		if (p == "-") {
			if (start == "")
				return old != "" ? old : dir
			p = old
		}
		else if (p ~ /^~(\/|$)/)
			p = home substr(p, 2)
		if (start != "" && (p == "" || p ~ /[$`*?[~]/ || p !~ /^\// && dir == ""))
			return ""
		q = p ~ /^\// ? p : dir "/" p
		if (start != "" || p !~ /[$`*?[~]/ && (p ~ /^\// || !index(dir, sp)))
			return canon(q)
		gsub(sp, "", q)
		return sp q
	}
	# whether the directory p stands as the guard reads it, by test -d, whose sh a quote in p would end,
	# so such a path is taken to stand
	function stands(p) {
		return index(p, "\047") || !system("test -d \047" p "\047")
	}
	# whether the command of W at i, whose name is k, may make a directory, past which a cd to one that
	# does not stand yet may succeed
	function makes(i, k,   j) {
		if (k ~ /^(git|gh)$/) {
			for (j = i + 1; j <= n; j++)
				if (W[j] ~ /^(clone|init|worktree|submodule)$/)
					return 1
			return 0
		}
		return k !~ /^(cd|pushd|popd|export|ls|cat|echo|printf|test|\[|true|false|:|pwd)$/
	}
	# the top of stack, removed from it
	function pop(   j, top) {
		j = index(stack, "\n")
		top = substr(stack, 1, j - 1)
		stack = substr(stack, j + 1)
		return top
	}
	# moves the place that start prints by the command of W whose name k is at i, which odd says a word
	# before it leads into where the guard does not follow: a cd with no option and a directory or none,
	# which goes to HOME, a pushd with no option and one directory, a popd with no argument, and an export
	# of a literal GH_REPO or GIT_DIR alone. A command that a short list names changes neither the
	# directory nor the environment, as git, gh, cat or a printf with no -v. Every other command, and
	# each of these after && or ||, which skip says may not run, loses the place, since it may change
	# it where the guard does not follow, as a source, a function, a set -P or a cd -P does. A command
	# in a pipeline or sent to the background runs in a subshell, and moves nothing
	function certain(i, k, skip,   j, t) {
		if (!n)
			return
		lost = lost || odd # in a pipeline too, since its own GH_REPO and GIT_DIR are unknown
		if (fork || op ~ /(^|[^|])\|&?\n*$/)
			return
		j = i + 1
		if (i > n || skip && k ~ /^(cd|pushd|popd|export)$/ ||
			k !~ /^(cd|pushd|popd|export|git|gh|ls|cat|echo|printf|test|\[|true|false|:|pwd)$/ ||
			k == "printf" && join(j, " ") ~ /(^| )-v/ || k == "pushd" && (j != n || W[j] ~ /^[-+]/) ||
			k == "popd" && j <= n || k == "cd" && W[j] == "--" && j + 1 < n ||
			k == "cd" && W[j] != "--" && (j < n || W[j] ~ /^-./))
			lost = 1
		else if (k == "cd") {
			j += W[j] == "--"
			t = reach(j <= n ? W[j] : "~")
			old = dir
			dir = t
		}
		else if (k == "pushd") {
			stack = dir "\n" stack
			old = dir
			dir = reach(W[j])
		}
		else if (k == "popd" && stack != "") {
			old = dir
			dir = pop()
		}
		else if (k == "export")
			for (; j <= n; j++)
				if (W[j] !~ /^(GH_REPO|GIT_DIR)=[^$`]*$/)
					lost = 1
				else if (W[j] ~ /^GH_REPO=/)
					xrepo = substr(W[j], 9)
				else
					xgit = substr(W[j], 9)
	}
	# moves the place by the command of W whose name k is at i: an export of GIT_DIR, and a cd, a pushd or
	# a popd this shell runs, whether or not it runs; returns the directory a cd or a pushd goes to, or
	# nothing
	function move(i, k, skip, piped,   j, t, stay) {
		if (start != "") {
			certain(i, k, skip)
			return ""
		}
		# a command in a pipeline or sent to the background runs in a subshell, and moves nothing
		if (!n || i > n || fork || piped)
			return ""
		for (j = i + 1; k == "export" && j <= n; j++)
			if (W[j] ~ /^GIT_DIR=/)
				xgit = substr(W[j], 9)
		if (k !~ /^(cd|pushd|popd)$/ || W[i] != k)
			return ""
		# bash runs a builtin past these words alone: past any other, as sudo or env, it runs a program
		for (j = 1; j < i; j++)
			if (!A[j] && W[j] !~ /^(-p|--|builtin|command)$/)
				return ""
		j = i + 1
		if (k == "popd") {
			if (j > n && stack != "") {
				old = dir
				dir = pop()
			}
			else if (j == n && W[j] == "-n" && stack != "")
				pop()
			return ""
		}
		if (k == "pushd" && j <= n && W[j] == "-n") {
			stay = 1
			j++
		}
		while (k == "cd" && j <= n && W[j] ~ /^-[LPe]+$/)
			j++
		if (j <= n && W[j] == "--")
			j++
		else if (j <= n && W[j] ~ (k == "cd" ? "^-." : "^[-+]")) # an option bash refuses, or a rotation
			return ""
		if (j < n || k == "pushd" && j > n && (stay || stack == "")) # bash refuses a second word, or no other directory
			return ""
		t = j <= n ? reach(W[j]) : k == "pushd" ? pop() : reach("~") # a bare pushd swaps the two on top
		if (!made && !index(t, sp) && !stands(t))
			return ""
		if (stay) {
			stack = t "\n" stack
			return ""
		}
		if (k == "pushd")
			stack = dir "\n" stack
		old = dir
		dir = t
		return t
	}
	# the directory d as a line of a command names it, with no mark; GH_CANON splits the words at us, and
	# makes each sp one
	function away(d) {
		gsub(sp, "", d)
		gsub(writes ? "\n" : "[ \n]", sp, d)
		return d
	}
	# line, the command at i whose name is k, run in here, or, as a cd or a pushd, moving to to: where that
	# is not the cwd of the call, git and make take a -C, which each reads so, and gh, a cd and, with the
	# writes, any command a --cwd=, which gh_commands, push-guard.sh and call_writes read
	function placed(i, k, here, to, line,   d) {
		d = to != "" ? to : here
		if (d == begin)
			return line
		d = away(d)
		if (to != "" || writes || k == "gh")
			return line us "--cwd=" d
		if (k ~ /^(git|make)$/)
			return W[i] us "-C" us d substr(line, length(W[i]) + 1)
		return line
	}
	# reads a ${ cmd; } for the moves alone, since it runs in this shell: the queue prints its commands, in
	# the place they run in, and with the writes they print here as well
	function walk(s,   o, q, l, c, v, a) {
		o = nout; q = nq; l = lines; c = cur; v = surely; a = after
		cur = 0
		nested(s, 1)
		nout = o; nq = q; owned = q; lines = l; cur = c; surely = v; after = a
		op = ""
	}
	# keeps in P, under i, the place the shell is in, which restore goes back to
	function save(P, i) {
		P[i, "dir"] = dir; P[i, "old"] = old; P[i, "stack"] = stack; P[i, "repo"] = xrepo; P[i, "git"] = xgit
	}
	function restore(P, i) {
		dir = P[i, "dir"]; old = P[i, "old"]; stack = P[i, "stack"]; xrepo = P[i, "repo"]; xgit = P[i, "git"]
	}
	# a subshell opens with the place it is in, and closes back to the place outside it
	function enter() {
		save(SP, ++depth)
	}
	function leave() {
		if (depth)
			restore(SP, depth--)
	}
	# parses s, returns whether a command of s reads its commands from stdin, as parse says; s runs in
	# the place it is in, which it moves only when keep says it runs in this shell, as an eval does, and
	# under the GH_REPO repo and the GIT_DIR git of the command that runs it, where it gives them, and
	# under the assignments ld of the command that runs it, as prelude prints them
	function nested(s, keep, repo, git, ld,   d, t, hb, he, hl, r, k, pd, po, ps, pr, pg, pa, e, pl, pf) {
		d = wanted; t = tab; hb = hr; he = hn; hl = hc; k = depth; pa = pattern; e = eot
		pd = dir; po = old; ps = stack; pr = xrepo; pg = xgit; pl = xlead; pf = feed
		xlead = xlead ld
		xrepo = repo != "" ? repo : xrepo
		xgit = git != "" ? git : xgit
		nest++ # its lines end no line of the call
		eot = "" # bash parses the text as a string of its own, which a heredoc body reads to its word
		r = parse(s)
		nest--
		# a heredoc s leaves open has no body here
		wanted = d; tab = t; hr = hb; hn = he; hc = hl; depth = k; pattern = pa; eot = e; xlead = pl; feed = pf
		if (!keep) {
			dir = pd; old = po; stack = ps
		}
		if (!keep || repo != "" || git != "") {
			xrepo = pr; xgit = pg
		}
		return r
	}
	# reads as commands each here-string of a command, from from to to, which a shell that reads its
	# stdin runs; with runs, prints what else it reads there: the file a < gives it, or else, past a pipe,
	# the words of the commands ahead
	function fed(from, to, repo, git, ld, file, ahead,   j) {
		for (j = from; j <= to; j++)
			nested(HSTR[j], "", repo, git, ld)
		if (runs && (file != "" || ahead != "")) {
			gsub(/[\t\n]/, " ", ahead) # a quoted one is no new field and no new line
			keep_line(dir, repo, git, file != "" ? "sh" us file : "fed" us ahead)
		}
	}
	# holds the line of a command until its line of the call ends, as flush prints it, after its place:
	# the directory here, the GH_REPO r and the GIT_DIR g
	function keep_line(here, r, g, line) {
		HP[++nh] = here "\t" (lost ? "?" : (r != "" ? "GH_REPO=" r : "") \
			(r != "" && g != "" ? us : "") (g != "" ? "GIT_DIR=" g : "")) "\t"
		# a tab, a newline or US in the directory or in a value would move the fields of the
		# line, so its place is unknown
		if (index(here r g, "\t") || index(here r g, "\n") || index(here r g, us))
			HP[nh] = "\t?\t"
		H[nh] = line
	}
	# the assignments before the word i of the command, each NAME=value and a US, but a GH_REPO and a
	# GIT_DIR, which r and g carry
	function prelude(i,   j, s) {
		for (j = 1; j < i; j++)
			if (W[j] ~ /^[A-Za-z_][A-Za-z_0-9]*=/ && W[j] !~ /^(GH_REPO|GIT_DIR)=/)
				s = s W[j] us
		return s
	}
	# gives the mark m to each substitution that the command reads as its input: those of its
	# here-strings among the substitutions from to to, and those of the bodies of its heredocs, from hf
	# on, as expanded reads them
	function input(m, from, to, hf,   j) {
		for (j = from; j <= to; j++)
			if (R[j] == "<<<")
				O[j] = m
		for (j = hf; j <= hn; j++)
			HN[j] = m
	}
	# prints the command W holds; returns whether it is a shell that reads its commands from stdin, or
	# may read them there, as a shell whose script word the shell writes over, or whether it runs one
	# that does with its own stdin, as an eval, the -c string of a shell, the remote command of an ssh
	# and the command that closes a group do.
	# With start, its place is unknown past an option or an assignment that leads into it, but a literal
	# GH_REPO or GIT_DIR and a GH_TOKEN, literal or read by $(cat <path>), which selects a credential
	# alone; odd says so
	function command(   i, k, c, stdin, line, first, last, r, g, here, to, j, mine, hf, pre, a, assign, script, shell,
		lead, unknown, redirected, sf, se, p, long, t, m, risky, later, guess, rd, ac, ran, at, was, piped,
		file, ahead) {
		word()
		file = inp
		inp = ""
		redirected = redirs
		redirs = 0
		# a list of && and || opens where none of them, nor a |, stands before the command
		if ((n || redirected || term == "(") && op !~ /(&&|\|\|?&?)\n*$/)
			save(LP, gd)
		hf = hc + 1 # the heredocs this command reads: those queued since the command before it
		hc = hn
		sf = sc + 1 # and its here-strings
		se = sc = sn
		first = owned + 1 # the substitutions of this command, which a command nested in it does not own
		last = owned = nq
		# a < alone until the command prints a line, which a command that runs what it reads, as eval,
		# a shell or an ssh, or a command of assignments alone never prints
		input("<", first, last, hf)
		# and a + where it stands in the word of another redirection, which bash names in its error
		# where it opens no file, as true < "$(cat <file>)" prints the content of <file>
		for (j = first; j <= last; j++)
			if (R[j] && R[j] !~ /^<</)
				O[j] = "+"
		# a pattern of a case, one word with no redirection that a ) or a | ends, where pattern says that
		# one may stand, as after a case <word> in or a ;; : bash matches it and runs no command. Bash
		# refuses there a second word or a redirection, so any other command there is read as a command.
		# The reserved word esac ends the case, and the ) or the | past it closes a subshell or pipes the
		# case; with start, it prints no line there. matched says that the command was such a pattern
		matched = 0
		if (pattern && n) {
			pattern = 0
			if (n == 1 && !redirected && index(")|", term) && term != "" && (start != "" || W[1] != "esac" || K[1])) {
				pattern = term == "|" && !(W[1] == "esac" && !K[1])
				matched = 1
				n = 0
				return 0
			}
		}
		# a group hands its stdin to each command in it. A {, an if, a while, an until, a for, a select
		# or a case where a keyword may stand, or the ( of a subshell, as parse reads it, opens a level
		# of GS, which a command that reads its commands from stdin sets, as parse records it. The
		# command that closes the group, a }, a fi, a done or an esac, or the redirections past its ),
		# then reads its own here-strings and heredocs as commands, as a shell that reads its stdin does.
		# One that closes no level that s opened reads them so where any command of s before it reads
		# its stdin
		stdin = after
		after = 0
		piped = op ~ /(^|[^|])\|&?\n*$/
		# feed gathers the words of the commands so far, and ahead takes them for a command that a | leads into, with or
		# without a ( after the |; a command outside any group that no | leads into empties feed first
		if (runs) {
			if (op ~ /(^|[^|])\|&?[\n(]*$/)
				ahead = feed
			else if (gd == bottom && (n || term == "("))
				feed = ""
			if (n)
				feed = feed (feed != "" ? us : "") join(1, us)
		}
		if (n && !K[1] && W[1] ~ /^(\}|fi|done|esac)$/) {
			# a group that a pipe or a & runs moved in a shell of its own
			if (gd > bottom && GK[gd] != "" && (fork || GK[gd] == "piped"))
				restore(GP, gd)
			stdin = gd > bottom ? GS[gd--] : GS[gd]
		}
		# the word that opens a group may follow function or coproc and the name each gives
		for (j = 1; j <= n && !K[j] && (j == 1 || A[j - 1] == 2 || start == "" &&
			(W[j - 1] ~ /^(function|coproc)$/ || W[j - 2] ~ /^(function|coproc)$/)); j++)
			if (W[j] ~ /^(\{|if|while|until|for|select|case)$/) {
				GS[++gd] = 0
				save(GP, gd)
				save(LP, gd)
				GK[gd] = start != "" ? "" : piped || W[1] == "coproc" ? "piped" : "group"
				piped = 0 # the pipe runs the group, in which a command moves the commands after it
			}
		r = xrepo
		g = xgit
		odd = 0
		# whether an assignment fills the environment of the command: 1 before a word that runs another
		# command, 2 after env or sudo, which set it, and 0 past any other word, which runs it as the
		# program and prints it in an error, as nice or exec do, or past a keyword after env or sudo, which
		# runs as a program; F holds it for each assignment of this command
		fill = 1
		split("", F)
		split("", V)
		for (i = 1; i <= n; i++) {
			k = W[i]
			sub(/.*\//, "", k)
			if (W[i] ~ /^GH_REPO=/)
				r = substr(W[i], 9)
			else if (W[i] ~ /^GIT_DIR=/)
				g = substr(W[i], 9)
			cr = r # the GH_REPO and the GIT_DIR of a heredoc a shell of this command reads
			cg = g
			cl = prelude(i) # and the assignments
			cw = dir # and the directory an env -C moves it to
			# an assignment, of an element of an array or an append among them, which bash runs the
			# command after even where it refuses the assignment, as a[1]=x git push does
			assign = W[i] ~ /^[A-Za-z_][A-Za-z_0-9]*(\[.*\])?\+?=/
			if (assign || k ~ /^(!|\{|if|then|elif|else|do|while|until|lunatik-host|lua[0-9.]*)$/ ||
				k == "time" && A[i] == 2 || timed(i)) {
				odd = odd || assign && !modelled(W[i])
				if (assign)
					F[i] = fill
				else
					fill = fill == 1 && (k ~ /^(!|\{|if|then|elif|else|do|while|until|time)$/ || timed(i))
				if (k ~ /^lua[0-9.]*$/)
					script = i + 1
				continue
			}
			if (k ~ /^(builtin|command|nohup)$/) { # no option of them takes a word, as command -p takes none
				# command -v and command -V print how the shell reads each word past them and run none of
				# them, so command is the program. An option of command that the shell writes over may be a
				# -p, so the word past the options stays the program, which takes the mark of that option
				for (j = i + 1; j < options(i + 1) && !(k == "command" && W[j] ~ /^-[pvV]*[vV][pvV]*$/); j++)
					;
				if (j < options(i + 1))
					break
				i = j - 1
			}
			else if (k == "exec") # -a takes the name the command runs as
				i = options(i + 1, "^-[cl]*a$") - 1
			else if (k == "sudo")
				i = options(i + 1, "^-([AbBEeHiKklNnPSsVv]*[CDghpRrTtUu]|-(chd|chr|cl|co|g|ho|o|pro|ro|t|u)[-a-z]*)$") - 1
			else if (k == "env") {
				# the string of a -S, or of a --split-string by any prefix, is the words that env runs, as
				# spread puts them in its place, and env reads its options again from them on. One that
				# the shell writes over, or that holds a character that env reads otherwise than a blank
				# between two words, as a quote, a \, a $ or a #, leaves the command that env runs unknown,
				# and env is then a program that the guard does not know, which keeps its mark
				for (j = i + 1; !unknown && j <= n && W[j] ~ /^-./; j++) {
					if (W[j] == "--") {
						j++
						break
					}
					# -C or --chdir, by any prefix, names the directory env runs the command in, the last one given
					if (match(W[j], /^(-[0iv]*C|--c[a-z]*=?)/))
						at = RLENGTH < length(W[j]) ? substr(W[j], RLENGTH + 1) : W[j + 1]
					if (W[j] ~ /^-[0iv]*S$|^--s[-a-z]*$/)
						t = ++j # the string is the next word
					else if (W[j] ~ /^-[0iv]*S|^--s[-a-z]*=/)
						t = -j # the string is the rest of the word, past the S or the =
					else {
						# -a, -C, -f and -u take the next word, as the file of variables of a -f, which
						# uutils env reads, and which GNU env refuses as an option it does not know
						if (W[j] ~ /^-([0iv]*[aCfu]|-(a|c|f|u)[-0-9a-z]*)$/)
							V[++j] = 1
						continue
					}
					line = t > 0 ? W[t] : substr(W[j], match(W[j], /S|=/) + 1)
					if (X[j] || line ~ /[\\\047"$#\n\r\v\f]/)
						unknown = i
					else
						j = spread(t, line, first, last) - 1
				}
				if (unknown) {
					X[i = unknown] = 1
					break
				}
				i = j - 1
				i += W[i + 1] == "-" # env reads a - past its options as -i
				if (at != "" && start == "") {
					was = was != "" ? was : dir
					dir = reach(at)
					at = ""
				}
			}
			else if (k == "time") # the program, where bash reads no keyword, as GNU time with its options
				i = options(i + 1, "^-([apqvV]*[fo]|-(f|o)[a-z]*)$") - 1
			else if (k == "timeout")
				i = options(i + 1, "^-([fpv]*[ks]|-(k|s)[-a-z]*)$") # and the duration
			else if (k == "setsid")
				i = options(i + 1) - 1
			else if (k == "nice")
				i = options(i + 1, "^-(n|-a[a-z]*)$") - 1
			else if (k == "taskset")
				i = options(i + 1) # and the mask, since no option of taskset takes a word
			else if (k == "setpriv") # an option that takes a word, by the shortest prefix getopt_long admits
				i = options(i + 1, "^--(inh|am|ap|ru|rg|reu|reg|eu|eg|g|b|secu|secc|sel|pd|pt|landlock-[ar]|list-landlock-r)[-a-z]*$") - 1
			else if (k == "xargs")
				i = options(i + 1, "^-([0oprtx]*[adEILnPs]|-(a|d|max-[acp]|p)[-a-z]*)$") - 1
			else if (k == "ip" && W[i + 1] == "netns" && W[i + 2] == "exec")
				i += 3 # and the namespace
			else if (k == "coproc") {
				# a coprocess runs its command in the background and sets its name in this shell, which
				# loses the place; the name stands only before a compound command
				lost = 1
				if (writes)
					print "&"
				i += W[i + 1] ~ /^[A-Za-z_][A-Za-z_0-9]*$/ &&
					W[i + 2] ~ /^(\{|\[\[|if|for|select|case|while|until)$/
			}
			else if (k == "eval" && was == "") { # past an env it is a program, which reads no command
				lost = 1 # as a source, since its words are expanded twice
				# a command of the words that reads its commands from stdin reads the stdin of the eval
				if ((rd = nested(join(i + 1, " "), 1, r, g, prelude(i))))
					fed(sf, se, r, g, prelude(i), file, ahead)
				return rd
			}
			else if (k ~ /^(ba|da)?sh$/) {
				for (j = 1; j < i; j++) # a shell that exec or an odd word starts may move as it starts
					lost = lost || odd || W[j] ~ /^(exec|-.*)$/
				# the options as bash reads them: first the long options of bash, which -- or - opens, where
				# --rcfile and --init-file take the next word; then each letter of each word that - or +
				# opens, where a c, of either sign, runs the first word past the options, an s reads the
				# commands from stdin, and each o or O takes the next word; a - or a -- alone ends them. A
				# syntax check, as -n, still has its commands read, which costs a refusal at most. An option
				# of bash passes where it changes neither how cd reads a path, nor whether aliases expand,
				# nor the environment of the commands: a letter of a short list, an o of a short list of
				# names and a long option that only reads less or prints. Any other, as -P, -o physical,
				# -O cdable_vars, -i, -l or -a, leaves the place lost, and the shell is then a program that
				# the guard does not know, which keeps its mark; its commands are still read where it runs
				# a string or reads stdin. So is an option whose reading guess says the reader is not sure
				# of: an option that the reader does not know, one that the shell writes over, which may
				# hold any letter, a long option of a shell other than bash, which may be dash, and a word
				# that an option takes that the shell may split. The reader then reads the options past it
				# as it reads them where it is sure, and reads as commands both the first word past them
				# and what the shell reads from stdin, since either may run
				c = stdin = risky = guess = 0
				long = 1
				for (p = i; ++i <= n && W[i] ~ /^[-+]/; ) {
					if (W[i] ~ /^--?$/) {
						i++
						break
					}
					if (long && W[i] ~ /^--?(debug|debugger|dump-po-strings|dump-strings|help|init-file|login|noediting|noprofile|norc|posix|pretty-print|rcfile|restricted|verbose|version)$/) {
						risky = risky || W[i] ~ /^--?(debug|debugger|login|posix|pretty-print|restricted)$/
						guess = guess || k != "bash"
						if (W[i] ~ /(rcfile|init-file)$/)
							guess = guess || S[++i]
						continue
					}
					long = 0
					guess = guess || X[i] || W[i] !~ /^[-+][abcefhiklmnoprstuvxBCDEHIOPTV]*$/
					risky = risky || W[i] !~ /^[-+][bcefhmnopstuvxBCDET]*$/
					t = W[i]
					for (m = 2; m <= length(t); m++) {
						a = substr(t, m, 1)
						if (a == "c")
							c = 1
						else if (a == "s")
							stdin = 1
						else if (a ~ /[oO]/) {
							guess = guess || S[++i]
							risky = risky || W[i] !~ /^(errexit|nounset|pipefail|xtrace)$/
						}
					}
				}
				line = i <= n ? W[i] : ""
				if (!c && !stdin)
					ran = line
				if (risky || guess) {
					lost = 1
					if (c || guess)
						later = line # read once the shell is printed, since nested reads into W
					if (!c)
						stdin = stdin || guess || i > n || X[i]
					X[i = unknown = p] = 1
					break
				}
				if (c || stdin || i > n) {
					n = 0
					# a shell with no -c and no script reads its commands from stdin, and a command of a -c
					# string that reads its commands from stdin reads the stdin of the shell
					if ((rd = !c || line != "" && nested(line, "", r, g, prelude(p))))
						fed(sf, se, r, g, prelude(p), file, ahead)
					if (was != "")
						dir = was
					return rd
				}
				script = i
				shell = 1
				# a script word that the shell writes over may be -s, - or -i, which read the commands from
				# stdin, so its heredocs and here-strings are read as commands
				stdin = X[i]
				i-- # the script is the command
			}
			else if (reads && k == "ssh") {
				line = "^-[^-]*[BbcDEeFIiJLlmOoPpQRSWw]$" # an option that takes the next word
				i = options(options(i + 1, line) + 1, line) # past the host, as ssh reads options again
				line = join(i, " ") # ssh joins the words of the remote command as one line
				n = 0
				# the remote shell reads its commands from the stdin of the ssh where no command follows the
				# host, and else hands that stdin to a command that reads its commands from it
				if ((rd = line == "" || nested(line)))
					fed(sf, se)
				if (was != "")
					dir = was
				return rd
			}
			else
				break
			fill = k ~ /^(sudo|env)$/ ? 2 : 0
		}
		# a case <word> in, where bash reads the reserved word case, so a pattern may follow: case is the
		# first word, or follows keywords alone, and no redirection or assignment stands before it, past
		# which bash reads it as a program; and the command is the three words alone, the last an in that
		# no quote holds
		if (n)
			pattern = W[i] == "case" && !K[i] && (i == 1 || A[i - 1] == 2) && !redirected && n == i + 2 &&
				W[n] == "in" && !K[n]
		# a compound command or a function runs its commands where the guard does not follow them: the
		# word that opens one, or a body of one, loses the place
		for (j = 1; j <= n; j++)
			lost = lost || W[j] ~ /^(if|then|elif|else|while|until|for|do|\{|case|function)$/
		# an option of sudo, env or another word that leads in; and a cd, a pushd, a popd or an export
		# that is not the first word of its command, or whose name holds a /, since it may then run as a
		# program of its own and move nothing of this shell
		for (j = 1; j < i && j <= n; j++)
			odd = odd || W[j] ~ /^-/ && !timed(j)
		odd = odd || k ~ /^(cd|pushd|popd|export)$/ && (i > 1 || W[1] ~ /\//)
		# the first pattern of a case may stand on its line, where a ) or a | ends it
		if (start == "" && n && W[i] == "case" && !K[i] && n == i + 3 && W[i + 2] == "in" &&
			term != "" && index(")|", term)) {
			matched = term == ")"
			pattern = term == "|"
		}
		# a body may run or not
		surely = surely && !(n && !K[1] && W[1] ~ /^(if|then|elif|else|do|while|until)$/)
		for (ac = 1; ac < i && W[ac] ~ /^[A-Za-z_][A-Za-z_0-9]*=/; ac++)
			;
		if (surely && !child && !nest && ac == i && i > n)
			remember(1)
		else if (surely && !child && !nest && ac == i && i <= n && !K[i] && W[i] ~ /^(export|unset)$/) {
			remember(i + 1, W[i])
			# an export of GIT_DIR alone gives git the value the shell holds, so it reads as written with it
			for (j = i + 1; W[i] == "export" && j <= n; j++)
				if (W[j] == "GIT_DIR" && known(W[j], 0) && VAL[W[j]] !~ /[$`~]/)
					W[j] = W[j] "=" VAL[W[j]]
		}
		# the place the command runs in, before it moves it
		here = runs || start == "" ? dir : lost || odd ? "" : dir
		# a word that expands, but a modelled GH_TOKEN, may assign a variable where the reader does not
		# follow
		for (j = 1; j <= n; j++)
			lost = lost || !modelled(W[j]) && expands(W[j])
		to = move(i, k, op ~ /(&&|\|\|)\n*$/, piped)
		made = made || i <= n && makes(i, k)
		# the program word, where the shell writes it over, may name any program, and keeps its mark. It
		# names a program the guard knows where no part of it may split and its last segment, past its
		# last /, holds no expansion, as "$D"/x.sh and ~/bin/x do. The script of a shell or of a lua is a
		# file that it reads, and no program that it runs by name, where no option may be read from it:
		# where it opens with a letter that no expansion, no glob, no - and no + is, as
		# tests/${t}_test.lua, or, for a shell, where no part of it may split and it is the last word, as
		# bash "$t", since an option of a shell then takes no command. A word before the program that may
		# split, but an assignment that leads into the command and a modelled GH_TOKEN, which selects a
		# credential alone, may move the program to another word, so the program word then takes the mark.
		# So does a word before it that the shell writes over, but an assignment and the word that an
		# option takes, since a word that leads into the command may read it as an option that takes the
		# next word or takes none, as nice "-$X" 5 git does
		if (i <= n && X[i] && i != unknown && (!S[i] && W[i] ~ /\/[^]\/$`{}()*?[]+$/ ||
			script == i && (W[i] !~ /^[-+$`{*?[@!]/ || shell && !S[i] && i == n)))
			X[i] = 0
		for (j = lead = 1; j < i && i <= n; j++) {
			lead = lead && A[j]
			X[i] = X[i] || S[j] && !(lead && A[j] == 1) && !modelled(W[j]) || X[j] && A[j] != 1 && !V[j]
		}
		if (k == "gh")
			noun(i)
		# in reads mode a word that leads into a command, as env, xargs or sudo, runs as the command
		# where no command follows it, as a bare env prints the environment
		if (reads && i > n)
			for (i = 1; i <= n && (W[i] ~ /^[A-Za-z_][A-Za-z_0-9]*=/ ||
				W[i] ~ /^(!|\{|if|then|elif|else|do|while|until|time|builtin|command|exec|nohup|lunatik-host|lua[0-9.]*)$/ || timed(i)); i++)
				;
		for (j = 1; j < i && j <= n && !(reads && W[j] ~ /^[A-Za-z_][A-Za-z_0-9]*(\[.*\])?\+?=/); j++)
			;
		pre = j < i && i <= n # an assignment leads into the command
		line = printed(i)
		if (i <= n && start == "" && !marks)
			line = placed(i, k, here, to, line)
		mine = first # the substitutions of this command, before the lead words move first
		if (leading) {
			line = prelude(i) line
			if (line != "" || i > 1)
				line = (r != "" ? "GH_REPO=" r us : "") (g != "" ? "GIT_DIR=" g us : "") xlead line
		}
		gsub(/\n/, " ", line) # a quoted newline is not a new command
		if (line != "" && runs)
			line = ran != "" ? "sh" us ran : k ~ /^(\.|source)$/ && i < n ? "sh" us W[i + 1] : "run" us W[i]
		if (line != "") {
			# past && the shell admits only a newline or a ( before the next command
			if (joins)
				line = (op ~ /&&/ ? "&&" : op ~ /^[ \t]*\|&?[ \t]*$/ ? "|" : "") "\t" line
			if (reads) {
				line = (inner ? "$" O[q] : "") "\t" line
				input("<" (lines + 1), first, last, hf)
				for (; first <= last; first++)
					if (!R[first]) {
						a = W[QW[first]] # the word that holds it
						O[first] = QW[first] >= i ? lines + 1 : \
							a ~ /^[A-Za-z_][A-Za-z_0-9]*=/ && F[QW[first]] ? lines + 1 "=" substr(a, 1, index(a, "=") - 1) : "+"
					}
				lines++
				if (pre)
					line = line "\t="
			}
			if (start == "" && !texts)
				emit((writes ? "\t" : "") line)
			else if (start != "")
				keep_line(here, r, g, line)
			op = ""
		}
		n = 0
		if (later != "" && nested(later, "", r, g, prelude(i)))
			stdin = 1
		if (stdin)
			fed(sf, se, r, g, prelude(i), file, ahead)
		if (was != "") # what an env -C moved is the command env ran alone
			dir = was
		# a ${ cmd; } moves the commands after the one that holds it
		for (; start == "" && !texts && mine <= last; mine++)
			if (QE[mine] == "}")
				walk(Q[mine])
		return stdin
	}
	# the index of the backquote that ends the one at i, past each \ and the character it quotes, or
	# past the end of s when none does
	function tick(s, i) {
		for (i++; i <= length(s); i++)
			if (substr(s, i, 1) == "\\")
				i++
			else if (substr(s, i, 1) == "`")
				return i
		return i
	}
	# 1 when the (( at i opens an arithmetic text, as bash reads one where the ) that closes its second
	# ( stands before a ), and 0 for two subshells; 2 where the reader is not sure, as where its text
	# holds a newline or a #, which closing may read as a comment where bash reads none, or a
	# substitution whose end listed is not sure of
	function arithmetic(s, i,   j, u, r) {
		u = unsure
		unsure = 0
		j = closing(s, i + 2, ")")
		r = unsure || substr(s, i + 2, j - i - 2) ~ /[#\n]/ ? 2 : substr(s, j + 1, 1) == ")"
		unsure = u
		return r
	}
	# the index of the stop that ends the text from i on, as bash reads it: the } of a ${, the ] of a
	# $[ or of a subscript, the ) of an arithmetic text, of an extended glob or of the list of an array,
	# or the " of a double quote; past the end of s when none does. A \ quotes the character after it,
	# a quote, a $'...', a backquote, each $(, <( and >(, as ends ends it, each ${ cmd; }, as listed
	# ends it, and each ${ and $[ hold their own text, an open ( or [ of the stop nests, and in a ( a #
	# that opens a word opens a comment, as in the list of an array. In a double quote only a \, a
	# backquote, a $(, a ${ and a $[ are read. With record, each substitution it meets is a command, as
	# substitution reads it. With posix set, it reads a double quote as a shell in posix mode does: a $[
	# is no expansion, and in the word of a ${a:-word}, ${a=word}, ${a?word} or ${a+word}, with the : or
	# without, a single quote, a <( and a >( are letters
	function closing(s, i, stop, record,   c, open, depth, value) {
		open = stop == ")" ? "(" : stop == "]" ? "[" : ""
		value = posix && stop == "}" && substr(s, i) ~ /^!?([A-Za-z_][A-Za-z_0-9]*|[0-9]+|[@*#?$!-])(\[[^]]*\])?:?[-=?+]/
		for (; i <= length(s); i++) {
			c = substr(s, i, 1)
			if (c == stop && !depth)
				return i
			if (c == "\\" || c == "$" && substr(s, i + 1, 1) == "$") # past $$, a ( or a { opens nothing
				i++
			else if (c == "`" || substr(s, i + 1, 1) == "(" && (c == "$" || index("<>", c) && stop != "\"" && !value))
				i = record ? substitution(s, i, stop == "\"") : c == "`" ? tick(s, i) : ends(s, i)
			else if (c == "$" && substr(s, i + 1, 2) ~ /^\{[ \t\n|]/) # a ${ cmd; }
				i = record ? substitution(s, i, stop == "\"") : listed(s, i + 2 + (substr(s, i + 2, 1) == "|"), "}")
			else if (c == "$" && index(posix ? "{" : "{[", substr(s, i + 1, 1)))
				i = closing(s, i + 2, substr(s, i + 1, 1) == "{" ? "}" : "]", record)
			else if (stop == "\"" || value && c != "\"")
				continue
			else if (c == "$" && substr(s, i + 1, 1) == "\047")
				for (i += 2; i <= length(s) && substr(s, i, 1) != "\047"; i++)
					i += substr(s, i, 1) == "\\"
			else if (c == "\047")
				i = (c = index(substr(s, i + 1), "\047")) ? i + c : length(s)
			else if (c == "\"")
				i = record ? double_quote(s, i + 1, record) : closing(s, i + 1, "\"")
			else if (c == "#" && stop == ")" && substr(s, i - 1, 1) ~ /^[ \t\n;&|()]?$/)
				while (i < length(s) && substr(s, i + 1, 1) != "\n")
					i++
			else
				depth += (c == open) - (c == stop)
		}
		return i
	}
	# the index of the " that ends the double quote whose text runs from i on, as bash ends it, which pairs the
	# quotes inside a ${ } of it on their own, or an index past the end of s where none does. A shell in posix mode
	# may end it at another ", as where the word of a ${a:-word} is a lone single quote: the text past that " is
	# then queued as commands too, once for each distinct text, and no command from this line on has a known place
	function double_quote(s, i, record,   end, j, t) {
		end = closing(s, i, "\"", record)
		posix = 1
		j = closing(s, i, "\"")
		posix = 0
		if (j <= length(s) && j != end) {
			if (!READ[t = substr(s, j + 1)]++)
				queue(t, 1)
			lost = unknown = 1
		}
		return end
	}
	# the index of the ) that ends the $(, the <( or the >( at i: the second ) of a $(( that
	# arithmetic reads as arithmetic, and else the ) that ends its commands, as listed reads them,
	# where the end is unsure as well when arithmetic is not sure that a $(( is no arithmetic
	function ends(s, i,   a) {
		if (substr(s, i, 3) == "$((" && (a = arithmetic(s, i + 1)) == 1)
			return closing(s, i + 3, ")") + 1
		unsure = unsure || a == 2
		return listed(s, i + 2, ")")
	}
	# the index of the stop that ends the commands from i on, as the parser of bash ends a $(, a <(, a
	# >( or a ${ cmd; }, the ) or the } that stop names: past the end of s when none does. The reader
	# reads the commands word by word, as lexed reads each word, past each quote, each comment, each
	# substitution, each redirection, the body of each heredoc, as body reads it with stop, and each
	# pattern of a case, whose ) ends nothing, as bash does; a } ends a ${ cmd; } where it opens a word
	# where a reserved word may stand and closes no group of {. Where the reader is not sure of how
	# bash reads the commands, as at a << or a case in a ( of the commands, a word of a heredoc that
	# holds a $ or a backquote, or a newline in a quote or a substitution past a << on its line, it sets
	# unsure and gives the first stop past from that closing finds
	function listed(s, i, stop,   from, c, d, j, k, w, depth, L) {
		from = i
		L["start"] = 1
		for (; i <= length(s); i++) {
			c = substr(s, i, 1)
			d = substr(s, i + 1, 1)
			# bash 5.3 splits a } off the word that it opens in a ${ cmd; }, and reads it as the reserved
			# word where one may stand, as in no pattern of a case
			if (w == "" && c == "}" && stop == "}" && !depth && L["start"] && !L["braces"] && !L["redir"] &&
				!L["cond"] && !L["part"])
				return i
			if (c == "\\") {
				if (d != "\n")
					w = w c d
				i++
				continue
			}
			j = 0
			if (c == "\047")
				j = (k = index(substr(s, i + 1), "\047")) ? i + k : length(s) + 1
			else if (c == "$" && d == "\047")
				for (j = i + 2; j <= length(s) && substr(s, j, 1) != "\047"; j++)
					j += substr(s, j, 1) == "\\"
			else if (c == "\"")
				j = closing(s, i + 1, "\"")
			else if (c == "`")
				j = tick(s, i)
			else if (d == "(" && index("$<>", c))
				j = ends(s, i)
			else if (c == "$" && substr(s, i + 1, 2) ~ /^\{[ \t\n|]/)
				j = listed(s, i + 2 + (substr(s, i + 2, 1) == "|"), "}")
			else if (c == "$" && index("{[", d))
				j = closing(s, i + 2, d == "{" ? "}" : "]")
			# an extended glob, but a ! where a reserved word stands, and the list of an array
			else if (c == "(" && (w != "" && index("@+!*?", substr(w, length(w), 1)) && !(w == "!" && L["start"]) ||
				w ~ /^[A-Za-z_][A-Za-z_0-9]*\+?=$/))
				j = closing(s, i + 1, ")")
			if (j) {
				if (j > length(s))
					return j
				if (L["pend"] && index(substr(s, i, j - i + 1), "\n"))
					return doubt(s, from, stop)
				w = w substr(s, i, j - i + 1)
				i = j
				continue
			}
			if (c == "#" && w == "") {
				while (i < length(s) && substr(s, i + 1, 1) != "\n")
					i++
				continue
			}
			if (!index(" \t\n;&|()<>", c)) {
				w = w c
				continue
			}
			# a word ends: the digits before a < or a > name its descriptor
			if (w ~ /^[0-9]+$/ && index("<>", c))
				w = ""
			if (w != "" && (depth ? w ~ /^(case|esac)$/ || stop == "}" && w ~ /^}/ : lexed(L, w) < 0))
				return doubt(s, from, stop)
			w = ""
			if (index(";&|<>", c) && L["part"] && !(c == "|" && L["part"] == 4))
				return doubt(s, from, stop)
			if (c == "\n") {
				if (L["part"] == 1 || L["part"] >= 4)
					return doubt(s, from, stop)
				for (k = 1; k <= L["pend"]; k++) {
					i = body(s, i, L["word", k], L["quoted", k], L["tab", k], stop, 0)
					if (rest != "") {
						if (k < L["pend"] || !past)
							return doubt(s, from, stop)
						i = past - 1
						break
					}
					if (i >= length(s))
						return length(s) + 1
				}
				L["pend"] = 0
				L["start"] = L["start"] || !L["part"]
			}
			else if (c == ";" && index(";&", d)) { # the ;; , ;& or ;;& that ends an item of a case
				if (depth || !L["cases"] || L["part"])
					return doubt(s, from, stop)
				i += 1 + (substr(s, i, 3) == ";;&")
				L["part"] = 3
			}
			else if (c == "&" && d == ">" || index("<>", c)) {
				if (c == "<" && d == "<" && substr(s, i + 2, 1) != "<") { # a heredoc
					if (depth || !(i = delimiter(L, s, i)))
						return doubt(s, from, stop)
					continue
				}
				# the operator whole, as <<<, &>>, >>, <&, >&, <> or >|
				for (j = i; i < j + 2 && index("<>&|", substr(s, i + 1, 1)) && !(c == "<" && substr(s, i + 1, 1) == "("); )
					i++
				L["redir"] = 1
			}
			else if (c == "|" && L["part"] == 4)
				L["part"] = 5
			else if (c == "(") {
				if (L["part"] == 3 && !depth) # a ( may open a pattern
					L["part"] = 5
				else if (L["part"])
					return doubt(s, from, stop)
				else if (d == "(" && L["start"] && (k = arithmetic(s, i))) { # an arithmetic command
					if (k == 2)
						return doubt(s, from, stop)
					i = closing(s, i + 2, ")") + 1
					L["start"] = 1
				}
				else {
					depth++
					L["start"] = 1
				}
			}
			else if (c == ")") {
				if (depth)
					depth--
				else if (L["part"] == 4)
					L["part"] = 0
				else if (L["part"] || stop != ")" || L["cases"] || L["pend"])
					return doubt(s, from, stop)
				else
					return i
				L["start"] = 1
			}
			else if (index(";&|", c)) {
				i += index("&|", d) && d != "" && (c != ";")
				L["start"] = 1
			}
		}
		return i
	}
	# sets unsure, and returns the first stop past i that closing finds, where listed is not sure of
	# the end
	function doubt(s, i, stop) {
		unsure = 1
		return closing(s, i, stop)
	}
	# reads the word w of the commands that listed reads, whose state L holds; returns -1 where the
	# reader is not sure of how bash reads w, and 0 else. L holds: start, whether a reserved word may
	# stand at w, as reserved_word_acceptable in parse.y of bash reads it; time, whether a -p or a --
	# of time may stand there; name, whether w names the function of a function or the coprocess of a
	# coproc, past which a reserved word may stand; redir, whether w is the word of a redirection;
	# cond, whether w stands in a [[; part, the part of a case that w stands in: 1 its word, 2 its in,
	# 3 the start of a pattern, 4 past a word of a pattern and 5 past its ( or a |; and cases and
	# braces, the cases and the groups of { open
	function lexed(L, w,   k, t, m) {
		k = L["start"]
		t = L["time"]
		m = L["name"]
		L["start"] = L["time"] = L["name"] = 0
		if (L["redir"]) {
			L["redir"] = 0
			return 0
		}
		if (L["part"] == 3 && w == "esac") {
			L["cases"]--
			L["part"] = 0
			L["start"] = 1
			return 0
		}
		if (L["part"] == 1 || L["part"] == 2 && w == "in" || L["part"] == 3 || L["part"] == 5) {
			L["part"] = L["part"] == 1 ? 2 : L["part"] == 2 ? 3 : 4
			return 0
		}
		if (L["part"]) # no in after the word of a case, or a second word in a pattern
			return -1
		if (L["cond"]) {
			L["cond"] = w != "]]"
			L["start"] = !L["cond"]
			return w ~ /^(case|esac)$/ ? -1 : 0
		}
		if (k && w == "case") {
			L["cases"]++
			L["part"] = 1
		}
		else if (k && w == "esac") {
			if (!L["cases"]--)
				return -1
			L["start"] = 1
		}
		else if (k && w == "{")
			L["start"] = ++L["braces"]
		else if (k && w == "}" && L["braces"]) {
			L["braces"]--
			L["start"] = 1
		}
		else if (k && w == "[[")
			L["cond"] = 1
		else if (k && w ~ /^(function|coproc)$/) {
			L["name"] = 1
			L["start"] = w == "coproc"
		}
		else if (k && (w ~ /^(!|if|then|elif|else|fi|do|done|while|until|time)$/ || t && w ~ /^(-p|--)$/)) {
			L["start"] = 1
			L["time"] = w == "time" || w == "-p"
		}
		else if (m)
			L["start"] = 1
		else if (w ~ /^(case|esac)$/)
			return -1
		return 0
	}
	# the word of the heredoc whose << or <<- opens at i, as listed reads it, queued in L: its text
	# with its quotes removed, whether a part of it is quoted, and whether a - strips the tabs of its
	# body; returns where it ends, or 0 where the reader is not sure of its text, as where it holds a $
	# or a backquote, or where no word follows
	function delimiter(L, s, i,   c, w, q, t, k) {
		t = substr(s, i + 2, 1) == "-"
		for (i += 2 + t; index(" \t", substr(s, i, 1)) && i <= length(s); i++)
			;
		for (; i <= length(s) && !index(" \t\n;&|()<>", c = substr(s, i, 1)); i++)
			if (c == "\\") {
				if ((c = substr(s, ++i, 1)) != "\n") {
					w = w c
					q = 1
				}
			}
			else if (c == "\047") {
				if (!(k = index(substr(s, i + 1), "\047")))
					return 0
				w = w substr(s, i + 1, k - 1)
				i += k
				q = 1
			}
			else if (c == "\"") {
				for (q = 1; (c = substr(s, ++i, 1)) != "\""; w = w c)
					if (c == "" || c == "$" || c == "`" || c == "\\" && substr(s, i + 1, 1) == "\n")
						return 0
					else if (c == "\\" && index("\\\"$`", substr(s, i + 1, 1)))
						c = substr(s, ++i, 1)
			}
			else if (c == "$" || c == "`")
				return 0
			else
				w = w c
		if (w == "" && !q)
			return 0
		k = ++L["pend"]
		L["word", k] = w
		L["quoted", k] = q
		L["tab", k] = t
		return i - 1
	}
	# the expansion ${...} or $[...], the arithmetic command ((...)) or the subscript after a name
	# at i, whose text runs from from on to the stop that ends it, as one part of the word: bash reads
	# a << in it as a shift, and no heredoc, and each substitution in it as a command. Where sure says
	# the reader is not sure that bash reads it so, or that bash ends it where closing does, its text
	# and all the text after it are read as commands that stand alone as well, and the rest of the call,
	# and every command of its line, is unknown; returns where it ends
	function unit(s, i, from, stop, sure,   t, j) {
		t = w
		j = closing(s, from, stop, sure)
		w = t substr(s, i, j - i + 1)
		if (!sure) {
			queue(substr(s, from), 1)
			lost = unknown = 1
		}
		return j
	}
	# whether a word that opens here surely may assign, as bash reads it: each word before it in its
	# command may lead into an assignment, as word records it, and no redirection stands before it
	function assigns(   j) {
		for (j = 1; j <= n; j++)
			if (!A[j])
				return 0
		return !redirs
	}
	# queues the text t as a command, read once the call is read: in the place it runs in, and one that
	# stands alone where p says so, as the command of a process substitution. e is the stop that ends
	# the text in the call, a ) or a }, where t is the text of a $(, a <(, a >( or a ${ cmd; }, whose
	# heredocs bash then reads as body says
	function queue(t, p, e) {
		Q[++nq] = t
		QE[nq] = e
		R[nq] = redirect # the redirection it stands in, as <<< for a here-string, and so in no word
		QW[nq] = n + 1 # the word of the command that holds it, where it stands in none
		P[nq] = p
		save(QP, nq) # where it runs
		QX[nq] = xlead
		QL[nq] = cur ? cur : nout + 1 # the line of the command that holds it, as emit counts them
	}
	# prints the line of a command, past those emitted before it; a ${ cmd; } runs in this shell before
	# the command that holds it, so cur, while the reader parses one, puts its lines before that line
	function emit(line) {
		if (writes)
			print line
		else if (cur)
			BEF[cur] = BEF[cur] line "\n"
		else
			OUT[++nout] = line
	}
	# a command substitution at i, a process substitution or a ${ cmd; } of bash 5.3 is a command of
	# its own and part of the word: a $(, a <( or a >( ends where ends ends it, a ${ cmd; } where
	# listed ends it, past the | of a ${| cmd; }, and a backquote at the next backquote that no \
	# quotes, its command with each \ that quotes a \, a $, a backquote, or a " where dq says a double
	# quote holds it, removed, as bash reads it. A ${ cmd; } runs in this shell, as walk reads its moves,
	# so the place that start prints of the command that holds it, and of each command after it, is lost,
	# and the command of a ${| cmd; } stands alone, as one of a process substitution does, since bash
	# prints its output and gives the value of REPLY in its place. In the word of a heredoc, which wanted
	# says the reader reads, it is text alone, since bash only removes the quotes of that word and runs no
	# part of it. bash parses a $( or a ${ cmd; } there, though, and prints it again in the word that
	# ends the body, where again records it; returns where it ends
	function substitution(s, i, dq,   j, k, c, t, e, from) {
		unsure = 0
		if (substr(s, i, 1) == "`") {
			j = tick(s, i)
			for (k = i + 1; k < j; k++) {
				c = substr(s, k, 1)
				if (c == "\\" && index(dq ? "\\$`\"" : "\\$`", substr(s, k + 1, 1)))
					c = substr(s, ++k, 1)
				t = t c
			}
		}
		else {
			e = substr(s, i + 1, 1) == "{" ? "}" : ")"
			from = i + 2 + (e == "}" && substr(s, i + 2, 1) == "|")
			j = e == "}" ? listed(s, from, "}") : ends(s, i)
			t = substr(s, from, j - from)
			lost = lost || e == "}"
		}
		# a substitution that nothing ends, or whose end the reader is not sure of, may run where the
		# guard cannot be sure of the commands that follow it: the rest of the call, and every command
		# of its line, is unknown. The text past an unsure end may belong to the substitution, so the
		# text from its start on is read as commands as well
		if (j > length(s) || unsure) {
			lost = unknown = 1
			if (unsure)
				queue(substr(s, from), 1, e)
		}
		if (!wanted)
			queue(t, index("<>", substr(s, i, 1)) || substr(s, i, 3) == "${|", e)
		else if (substr(s, i, 1) != "`")
			again = 1
		w = w substr(s, i, j - i + 1)
		return j
	}
	# prints each command line held since the last line of the call ended, opened by its place, or by
	# an unknown place where the body of a heredoc on that line expanded: the shell expands it before
	# the command that reads it runs, and it may assign as a word does
	function flush(   k) {
		for (k = 1; k <= nh; k++)
			print (writes ? "\t" : "") (unknown ? "\t?\t" : HP[k]) H[k]
		nh = unknown = 0
	}
	# the line of s past i, into got; returns where it ends
	function take(s, i,   j) {
		j = index(substr(s, i + 1), "\n")
		got = j ? substr(s, i + 1, j - 1) : substr(s, i + 1)
		return j ? i + j : length(s)
	}
	# the body of a heredoc whose word is delim, from the line past i of s on, as bash reads it, into
	# held: up to the line that is the word; returns where that line ends, or past the end of s where
	# no line is. Under an unquoted word, which quoted says, bash joins a line that an unquoted \ ends
	# to the next one before it reads the line as the word, and <<-, which tab says, strips the tabs
	# that open the joined line. In the text of a $(, a <(, a >( or a ${ cmd; }, whose stop eot names,
	# bash also ends the body at a line that opens with the word and holds eot past it, and reads the
	# rest of that line, past the word, as commands of the text, as make_here_document in make_cmd.c
	# of bash does: rest then holds that rest, and past where it starts in s, or 0 where the line was
	# joined. cut says that s ends before its stop, so the line that ends s with no newline held it
	function body(s, i, delim, quoted, tab, eot, cut,   line, text, at, t) {
		rest = ""
		past = 0
		for (; i < length(s); text = text line "\n") {
			at = i + 1
			i = take(s, i)
			for (line = got; !quoted && line ~ /(^|[^\\])(\\\\)*\\$/ && i < length(s); line = line got) {
				line = substr(line, 1, length(line) - 1)
				i = take(s, i)
				at = 0
			}
			for (t = 0; tab && substr(line, 1, 1) == "\t"; t++)
				line = substr(line, 2)
			if (line == delim)
				break
			if (eot != "" && substr(line, 1, length(delim)) == delim &&
				(index(substr(line, length(delim) + 1), eot) || cut && i >= length(s) && substr(s, length(s), 1) != "\n")) {
				rest = substr(line, length(delim) + 1)
				past = at ? at + t + length(delim) : 0
				break
			}
		}
		held = text
		return i
	}
	# the bodies of the heredocs queued on the line that ends at i, in the order of their words, each
	# as body reads it: its substitutions read as commands when its word is unquoted, and the body as
	# bash hands it over read as commands when a shell on that line reads its stdin; returns where the
	# last delimiter line ends. Where body ends one at a line that holds the stop of the text, bash
	# reads the bodies of the heredocs after it from the next lines, and then the rest of that line as
	# the text that comes before the line past the last body, the rest of a later body first, so a
	# quote that opens in a rest goes on past it. spliced holds each rest, on a line of its own, for
	# parse to read there. Where a heredoc of the line follows such a body, the place of the line and
	# of each command after it is unknown. The body of a word that bash prints again, as again says,
	# ends at a line that matches that print, which the reader does not make: a line that matches the
	# word as written may not end it, so the body read is the text to the end of s, and the line past
	# the word as written is read as commands as well
	function heredoc(s, i,   k, text, more, from, d) {
		for (k = hr; k <= hn; k++) {
			from = i
			i = body(s, i, HW[k], HQ[k], HT[k], eot, eot != "")
			text = HA[k] ? substr(s, from + 1) : held
			if (rest != "") {
				more = rest "\n" more
				if (k < hn)
					lost = unknown = 1
			}
			if (!HQ[k])
				text = expanded(text, HN[k])
			if (HS[k]) {
				d = dir
				dir = start == "" ? HD[k] : dir
				nested(text, "", HR[k], HG[k], HL[k])
				dir = d
			}
		}
		hr = hn + 1
		spliced = more
		return i
	}
	# the substitutions of the heredoc body s, as bash expands a body whose word is unquoted, each a
	# command: a \ quotes a \, a $ or a ` after it, and opens no substitution with another character,
	# and a quote is a letter of the body. Each stands in a redirection, no word of the command that
	# reads the body, whose mark it takes from mark, and the body loses the place where a word that
	# holds it would, for the commands of its operator line too; returns the body as bash hands it
	# over, each \ that quotes removed
	function expanded(s, mark,   i, c, j, out) {
		if (expands(s))
			lost = unknown = 1
		for (i = 1; i <= length(s); i++) {
			c = substr(s, i, 1)
			if (c == "\\") {
				c = substr(s, ++i, 1)
				out = out (index("\\$`", c) ? "" : "\\") c
			}
			else if (c == "`" || c == "$" && substr(s, i + 1, 1) == "(" ||
				substr(s, i, 3) ~ /^\$\{[ \t\n|]/) {
				j = i
				i = substitution(s, i)
				R[nq] = "<<"
				O[nq] = mark
				out = out substr(s, j, i - j + 1)
			}
			else
				out = out c
		}
		w = ""
		return out
	}
	# the number the digits of base b spell from i of s on, at most m of them; e is where they end
	function number(s, i, b, m,   v, d) {
		for (e = i; e < i + m && (d = index("0123456789abcdef", tolower(substr(s, e, 1)))) && d <= b; e++)
			v = v * b + d - 1
		return v
	}
	# the bytes of the code point v in the UTF-8 that bash writes for a \u or a \U escape in a UTF-8
	# locale: from one byte to six, and none past 0x7fffffff
	function utf8(v,   n, out) {
		if (v < 128 || v >= 2 ^ 31)
			return v < 128 ? sprintf("%c", v) : ""
		for (n = 1; v >= 2 ^ (5 * n + 6); n++)
			;
		for (; n; n--) {
			out = sprintf("%c", 128 + v % 64) out
			v = int(v / 64)
		}
		return sprintf("%c", 256 - 2 ^ (7 - length(out)) + v) out
	}
	# the ANSI-C quote $'...' opening at i, its escapes undone but \c, an octal one to its low byte
	# and a \u or a \U to its UTF-8, and its text ended at a NUL, as bash ends it, added to the word;
	# returns where it ends
	function ansi(s, i,   c, k, v, nul) {
		quote()
		for (i += 2; i <= length(s) && (c = substr(s, i, 1)) != "\047"; i++) {
			if (c == "\\") {
				c = substr(s, ++i, 1)
				k = index("xuU", c)
				v = number(s, i + !!k, k ? 16 : 8, k ? 2 ^ k : 3)
				if (e > i + !!k) {
					v = k ? v : v % 256
					nul = nul || !v
					c = k > 1 ? utf8(v) : sprintf("%c", v)
					i = e - 1
				}
				else if ((k = index("abeEfnrtv", c)))
					c = substr("\a\b\033\033\f\n\r\t\v", k, 1)
				else if (!index("\\\047\"?", c))
					c = "\\" c
			}
			if (!nul)
				w = w c
		}
		return i
	}
	# parses s; returns whether a command of s reads its commands from stdin, which is then the stdin of
	# s: a command that command says so of, or a group that holds one, as command reads a group, or a
	# group that s leaves open with one in it
	function parse(s,   i, c, d, j, r, b, k, end, t) {
		n = quoted = redirect = wanted = redirs = written = splits = brace = bracket = pattern = 0
		plain = dot = -1
		w = inp = ""
		b = bottom
		GS[bottom = ++gd] = 0 # the level of s, under the groups it opens
		save(LP, gd)
		hr = hn + 1 # the heredocs of s queue past those of the text around it
		hc = hn # the last heredoc that a command of s reads, none yet
		sc = sn # and here-string
		for (i = 1; i <= length(s); i++) {
			c = substr(s, i, 1)
			if (c == "\\") {
				if ((d = substr(s, ++i, 1)) != "\n") {
					quote()
					w = w d
				}
			}
			else if (c == "$" && (j = substitute(s, i, 1)) > i)
				i = j
			else if (substr(s, i, 2) == "$$") {
				written = splits = 1
				w = w substr(s, i++, 2) # the process ID of the shell: a quote after it opens no ANSI-C quote
			}
			else if (c == "$" && substr(s, i + 1, 1) == "\047")
				i = ansi(s, i)
			else if (c == "\047") {
				j = index(substr(s, i + 1), "\047")
				j = j ? j : length(s) - i + 1
				quote()
				w = w substr(s, i + 1, j - 1)
				i += j
			}
			else if (c == "\"") {
				quote()
				end = double_quote(s, i + 1)
				end = end > length(s) ? 0 : end # where closing finds no end, the first " ends it
				for (i++; i <= length(s) && (end ? i < end : substr(s, i, 1) != "\""); i++) {
					d = substr(s, i, 1)
					k = i
					t = w
					if (d == "$" && (j = substitute(s, i, 0)) > i) {
						i = j
						continue
					}
					if (d == "`" || d == "$" && substr(s, i + 1, 2) ~ /^[({[A-Za-z_0-9@*#?!$-]/)
						written = 1
					# a "$@", and a ${ whose text holds a @, as "${a[@]}" or "${!p@}", which the shell
					# splits into a word for each value, or none, inside the quote too
					if (d == "$" && (substr(s, i + 1, 1) == "@" || substr(s, i + 1, 1) == "{" &&
						index(substr(s, i, closing(s, i + 2, "}") - i + 1), "@")))
						splits = 1
					if (substr(s, i, 3) == "$((" && arithmetic(s, i + 1) == 1)
						i = unit(s, i, i + 2, ")", 1) # an arithmetic expansion, as the one outside a quote
					else if (d == "`" || d == "$" && substr(s, i + 1, 1) == "(")
						i = substitution(s, i, 1)
					else if (substr(s, i, 3) ~ /^\$\{[ \t\n|]/) # a ${ cmd; }
						i = substitution(s, i, 1)
					else if (d == "\\" && index("\"\\$`", substr(s, i + 1, 1)))
						w = w substr(s, ++i, 1)
					else
						w = w d
					# what d opens would end at or past the " that ends the quote, so d opens nothing, as a ` that is
					# quoted inside a ${ }: the word takes d alone, and the reading goes on right after it
					if (end && i >= end) {
						i = k
						w = t d
					}
				}
			}
			# an arithmetic expansion, where arithmetic reads its text as arithmetic: a part of the word,
			# and each substitution in it a command, as unit reads it, since bash runs no command of its text
			else if (substr(s, i, 3) == "$((" && arithmetic(s, i + 1) == 1) {
				written = splits = 1
				i = unit(s, i, i + 2, ")", 1)
			}
			# a ${ that a blank, a newline or a | opens is a command substitution of bash 5.3
			else if (c == "`" || index("$<>", c) && substr(s, i + 1, 1) == "(" || substr(s, i, 3) ~ /^\$\{[ \t\n|]/) {
				written = splits = 1
				i = substitution(s, i)
			}
			else if (c == "$" && index("{[", d = substr(s, i + 1, 1))) {
				written = splits = 1
				i = unit(s, i, i + 2, d == "{" ? "}" : "]", 1)
			}
			# the subscript after a name that opens a word, which bash reads as a part of the word where
			# the word may assign, as assigns reads it, and never in the word of a heredoc
			else if (c == "[" && !quoted && !wanted && w ~ /^[A-Za-z_][A-Za-z_0-9]*$/) {
				written = splits = 1 # a glob where the word does not assign
				i = unit(s, i, i + 1, "]", assigns())
			}
			# a (( that opens a word, a part of the word where arithmetic reads it as arithmetic or is
			# not sure, and two subshells otherwise
			else if (substr(s, i, 2) == "((" && w == "" && !quoted && (d = arithmetic(s, i)))
				i = unit(s, i, i + 1, ")", d == 1)
			else if (c == " " || c == "\t")
				word()
			else if (c == "#" && w == "" && !quoted)
				while (i < length(s) && substr(s, i + 1, 1) != "\n")
					i++
			else if (c == "<" || c == ">" || c == "&" && substr(s, i + 1, 1) == ">") {
				redirs = 1
				if (w ~ /^[0-9]+$/ && !quoted)
					w = "" # the descriptor the redirection names
				word()
				if (substr(s, i, 3) == "<<<") {
					i += 2
					redirect = "<<<" # a here-string is data
				}
				else if (substr(s, i, 2) == "<<") {
					tab = substr(s, i + 2, 1) == "-"
					i += 1 + tab
					wanted = 1
				}
				else {
					# the operator whole, which tells a redirection of the input from one that writes, up to
					# the end of s, past which substr gives an empty string, which index finds in any string
					for (j = i; i < length(s) && index("<>&|", substr(s, i + 1, 1)); )
						i++
					redirect = substr(s, j, i - j + 1)
				}
			}
			# an extended glob: a ( past a bare @, +, !, * or ?, but a ! where a keyword may stand, which
			# opens a subshell where extglob is off, and its pattern up to the ) that closes it, each
			# substitution in it a command, as unit reads it
			else if (c == "(" && w != "" && plain == length(w) && index("@+!*?", substr(w, length(w), 1)) &&
				!(w == "!" && (n == 0 || A[n] == 2))) {
				written = splits = 1
				d = w
				j = closing(s, i + 1, ")", 1)
				w = d substr(s, i, j - i + 1)
				i = j
			}
			# the list of an assignment of an array, as a=(...) or a+=(...): a part of the word up to the )
			# that closes it, and each substitution in it a command, as unit reads it, since bash runs no
			# command of the list
			else if (c == "(" && !quoted && w ~ /^[A-Za-z_][A-Za-z_0-9]*\+?=$/) {
				written = 1
				i = unit(s, i, i + 1, ")", 1)
			}
			else if (index(";&|()\n", c)) {
				# a | that is no ||, or an & that is no && and no |&, forks the command it ends
				fork = c == "|" && substr(s, i + 1, 1) != "|" && substr(s, i - 1, 1) != "|" ||
					c == "&" && substr(s, i + 1, 1) !~ /[&|]/ && substr(s, i - 1, 1) !~ /[&|]/
				if (writes && fork && c == "&")
					print "&"
				if (writes > 1 && fork && c == "|")
					print "|"
				# a command before a pipe, a & or a parenthesis runs in another shell, and one past && or || may not run
				surely = surely && index(";\n", c)
				term = c # the character that ends the command
				if (command()) { # a shell on the line reads the bodies queued before it ends
					for (j = hr; j <= hn; j++) {
						HS[j] = 1
						HR[j] = cr
						HG[j] = cg
						HL[j] = cl
						HD[j] = cw
					}
					GS[gd] = 1
				}
				if (start == "" && fork && c == "&") # bash runs the whole list that a & ends in a shell of its own
					restore(LP, gd)
				fork = 0
				# a bare ;; , ;& or ;;& ends an item of a case, and a pattern may follow
				if (c == ";" && substr(s, i + 1, 1) ~ /^[;&]$/)
					pattern = 1
				if (c == "(" && substr(s, i + 1) ~ /^[ \t]*\)/)
					lost = 1 # the () of a function definition
				else if (start != "" && c == "(")
					enter()
				else if (start != "" && c == ")")
					leave()
				# a subshell opens a level of the groups, as command reads them, and the redirections past
				# its ) close it; the ( and the ) of a pattern of a case do not, and with no start the walk
				# enters and leaves a subshell here, past them
				if (c == "(" && !pattern) {
					GS[++gd] = 0
					GK[gd] = ""
					if (start == "")
						enter()
				}
				else if (c == ")" && !matched) {
					if (start == "")
						leave()
					after = gd > bottom ? GS[gd--] : GS[gd]
				}
				op = op c
				if (c == "\n" && hr <= hn) {
					i = heredoc(s, i)
					s = substr(s, 1, i) spliced substr(s, i + 1)
				}
				if (c == "\n" && !nest)
					flush()
			}
			else if (substr(s, i, 2) != "$\"") # the shell ignores the $ of an untranslated $"string"
				letter(s, i, c)
		}
		term = ""
		if (command())
			GS[gd] = 1
		if (!nest)
			flush()
		for (r = 0; gd >= bottom; gd--)
			r = r || GS[gd]
		bottom = b
		return r
	}
	{ text = (NR > 1 ? text "\n" : "") $0 }
	END {
		home = ENVIRON["HOME"]
		start = ENVIRON["start"]
		i = index(text, us)
		begin = substr(text, 1, i - 1)
		text = substr(text, i + 1)
		begin = canon(begin != "" ? begin : ENVIRON["PWD"])
		dir = start != "" ? canon(start) : begin
		surely = 1
		parse(text)
		child = 1 # a substitution parsed here runs before the commands after it
		for (q = 1; q <= nq; q++) {
			inner = !P[q]
			restore(QP, q)
			xlead = QX[q]
			depth = 0
			eot = QE[q]
			cur = QE[q] == "}" ? QL[q] : 0
			parse(Q[q])
		}
		for (k = 1; k <= nout + 1; k++)
			printf "%s%s", BEF[k], k <= nout ? OUT[k] "\n" : ""
	}'
}

# what GH_CANON reads gh's options with, shared by a reader of its words that steps past a value
GH_VALUED='
	# words prints an empty word between two blanks, so each blank ends a field, and an empty value is its option
	BEGIN { FS = "[ \t]" }
	# whether the option o of the gh command at i takes the next word as its value, as gh 2.97 defines
	# its short ones: of gh api, those that send or shape the request, and of another, those that carry
	# a text, a ref, the repository, a label, a template or an author, and -a, -c, -m, -p and -r where
	# its verb gives them a value, since another verb reads each as a switch, and so --comment of a close
	# or a reopen, --reason and --duplicate-of of gh issue close, --attach of gh pr and gh issue, and the long
	# ones of their create and edit, of gh pr merge and of gh release create and edit
	function valued(i, o,   v) {
		if (W[i + 1] == "api")
			return o ~ /^-([XfFHqtp]|-(method|field|raw-field|header|jq|template|preview|hostname|cache|input))$/
		v = W[i + 1] " " W[i + 2]
		if (v ~ / (close|reopen)$/ && o == "--comment" || v == "issue close" && o ~ /^--(reason|duplicate-of)$/ ||
			v ~ /^(pr|issue) / && o == "--attach" ||
			v ~ /^(pr|issue) (create|new)$/ &&
			o ~ /^--(assignee|blocked-by|blocking|label|milestone|parent|project|recover|reviewer|template|type)$/ ||
			v ~ /^release (create|new|edit)$/ && o ~ /^--(discussion-category|notes-start-tag|tag|target)$/ ||
			v == "pr merge" && o ~ /^--(author-email|match-head-commit)$/ ||
			v ~ /^(pr|issue) edit$/ &&
			o ~ /^--(milestone|parent|type|(add|remove)-(assignee|label|project|reviewer|blocked-by|blocking|sub-issue))$/)
			return 1
		v = v ~ /^pr (create|new)$/ ? "ampr" : v ~ /^issue (create|new)$/ ? "amp" : v ~ / edit$/ ? "m" : \
			v == "issue close" ? "cr" : v ~ / (close|reopen)$/ ? "c" : ""
		return o ~ ("^-([ABbFHlnRTt" v "]|-(body|body-file|title|subject|base|head|notes|notes-file|repo))$")
	}'

# the gh command of a line that shell_commands prints, its noun and its verb next to gh, its api endpoint
# after api as GitHub routes it, and each short option a word of its own and its value the next
GH_CANON=$GH_VALUED'
	# gh, as cobra, takes the word after an option --x or -x that holds no = as its value, and reads the
	# options anywhere: the noun and the verb move next to gh at i, where the guards read them
	function gh_order(i,   j, k, m, M, T) {
		for (j = i + 1; j <= n && m < 2; j++)
			if (W[j] == "--")
				break
			else if (W[j] !~ /^-/)
				M[++m] = j
			else if (W[j] ~ /^(--.|-.$)/ && W[j] !~ /=/)
				j++
		if (m == 2 && W[M[1]] == "api") # the word after api is its endpoint, which stays
			m = 1
		if (!m || M[m] == i + m)
			return
		for (j = 1; j <= m; j++)
			T[++k] = W[M[j]]
		for (j = i + 1; j <= n; j++)
			if (j != M[1] && (m == 1 || j != M[2]))
				T[++k] = W[j]
		for (j = 1; j <= k; j++)
			W[i + j] = T[j]
	}
	# gh, as pflag, reads a cluster of short options up to the first that takes a value, which takes the
	# rest of the word past one =, or else the next word: each option of the gh command at i becomes a
	# word of its own and its value the next, so -iF=b reads as -i -F b. A word that opens with - past a -- is
	# no option of a write, and is left out where a reader would take it for one
	function gh_flags(i,   j, k, c, v, m, at, T, end) {
		for (j = i + 2 + (W[i + 1] != "api"); j <= n; j++)
			if (end && W[j] ~ /^-./ && W[i + 1] ~ /^(api|pr|issue|release)$/)
				continue
			else if (W[j] !~ /^-./) {
				T[++m] = W[j]
				at = at ? at : m
			}
			else if (W[j] ~ /^--/) {
				T[++m] = W[j]
				end = end || W[j] == "--"
				if (valued(i, W[j]) && j < n)
					T[++m] = W[++j]
			}
			else
				for (k = 2; k <= length(W[j]); k++) {
					T[++m] = c = "-" substr(W[j], k, 1)
					v = substr(W[j], k + 1)
					if (valued(i, c)) {
						if (v ~ /^=./)
							v = substr(v, 2)
						if (v != "" || j < n)
							T[++m] = v != "" ? v : W[++j]
						break
					}
					if (v ~ /^=/) { # a value given to an option that takes none, as -i=false, which stays whole where false
						T[m] = c (v ~ /^=(0|f|F|false|False|FALSE)$/ ? v : "")
						break
					}
				}
		gh_place(i, W[i + 1] == "api" ? at : 0, T, m)
	}
	# the words T[1] to T[m] after the noun and the verb of the gh command at i, or after its api, with
	# T[at], the one word that is no option of gh api, its endpoint, before them as route spells it, and after it
	# what route drops from a ? or a # on where that holds a $, a backtick or a brace expansion, which the shell may
	# turn into more words, and, for a reader that sets QUERIED, its query string
	function gh_place(i, at, T, m,   j, k) {
		k = i + 1 + (W[i + 1] != "api")
		if (at)
			W[++k] = route(T[at])
		if (at && (match(T[at], /[?#].*([$`]|\{[^}]*(,|\.\.))/) || queried && match(T[at], /\?.*/)))
			W[++k] = substr(T[at], RSTART)
		for (j = 1; j <= m; j++)
			if (j != at)
				W[++k] = T[j]
		n = k
	}
	# the words past the verb of a gh pr or gh issue write at i that no option takes and that name a number, bare,
	# after a `#` or in a URL, of /pull/ alone for gh pr, moved next after the verb as that number for gh_number;
	# the repository of the first URL goes after the words as -R, over any other, which gh_writes keeps the last of
	function gh_selector(i,   j, k, m, num, url, repo, N, T) {
		if ((W[i + 1] " " W[i + 2]) !~ /^(pr|issue) (edit|merge|review|comment|close|reopen)$/)
			return
		for (j = i + 3; j <= n; j++) {
			if (W[j] ~ /^-./) {
				T[++k] = W[j]
				if (valued(i, W[j]) && j < n)
					T[++k] = W[++j]
				continue
			}
			num = W[j]
			sub(/^#/, "", num)
			url = ""
			if (match(W[j], /^[Hh][Tt][Tt][Pp][Ss]?:\/\/[^\/?#]+\/[^\/?#]+\/[^\/?#]+\/(pull|issues)\/[0-9]+/) &&
			    (W[i + 1] == "issue" || substr(W[j], 1, RLENGTH) ~ /\/pull\/[0-9]+$/)) {
				url = num = substr(W[j], 1, RLENGTH)
				sub(/.*\//, "", num)
				sub(/\/[^\/]+\/[0-9]+$/, "", url)
			}
			if (num !~ /^[0-9]+$/)
				T[++k] = W[j]
			else {
				N[++m] = num
				repo = repo != "" ? repo : url
			}
		}
		for (j = 1; j <= m; j++)
			W[i + 2 + j] = N[j]
		for (j = 1; j <= k; j++)
			W[i + 2 + m + j] = T[j]
		if (repo != "") {
			W[++n] = "-R"
			W[++n] = repo
		}
	}
	# the path the endpoint s names, relative to the API as gh spells it, read wider than GitHub
	# reads it, so no spelling GitHub routes to a path reads as another: the scheme and the host of a
	# URL read in lower case, the query, the fragment, a .json suffix, an empty or a dot segment and
	# the % escape of an unreserved character read as RFC 3986 normalizes them, and a segment past
	# repos/<owner>/<name> that opens with a number, past blanks and a sign, read as that number, as
	# GitHub reads pulls/3x and pulls/%203 as pulls/3
	function route(s,   host, j, c, d, p, k, m, S, P) {
		if (match(s, /^[A-Za-z][-+.A-Za-z0-9]*:\/\/[^\/?#]*/)) {
			host = tolower(substr(s, 1, RLENGTH))
			s = substr(s, RLENGTH + 1)
			if (host !~ /^https:\/\/([^@]*@)?api\.github\.com(:443)?$/)
				return host s
		}
		sub(/[?#].*/, "", s)
		for (j = 1; j <= length(s); j++) {
			c = substr(s, j, 1)
			if (c == "%" && (d = sprintf("%c", number(s, j + 1, 16, 2))) ~ /^[-.0-9A-Z_a-z~]$/ && e == j + 3) {
				c = d
				j += 2
			}
			p = p c
		}
		k = split(p, S, "/")
		for (j = 1; j <= k; j++)
			if (S[j] == "..")
				m -= m > 0
			else if (S[j] != "" && S[j] != ".") {
				P[++m] = d = S[j]
				sub(/^([[:space:]+]|%(0[9A-Da-d]|20|2[Bb]))+/, "", d)
				if (m > 3 && match(d, /^[0-9]+(_[0-9]+)*/)) {
					P[m] = substr(d, 1, RLENGTH)
					gsub(/_/, "", P[m])
				}
			}
		if (sub(/\.json$/, "", P[m]) && P[m] == "")
			m--
		s = P[1]
		for (j = 2; j <= m; j++)
			s = s "/" P[j]
		return s
	}
	function number(s, i, b, m,   v, d) {
		for (e = i; e < i + m && (d = index("0123456789abcdef", tolower(substr(s, e, 1)))) && d <= b; e++)
			v = v * b + d - 1
		return v
	}
	{
		n = split($0, W, us)
		for (i = 1; i <= n && W[i] ~ /^[A-Za-z_][A-Za-z_0-9]*=/; i++)
			if (W[i] ~ /^GIT_DIR=/)
				gitdir = substr(W[i], 9)
		# GIT_DIR=<path> git is git --git-dir=<path>, and the assignments go where no reader asks for them
		if (!keep) {
			for (j = i; j <= n; j++)
				W[j - i + 1] = W[j]
			n -= i - 1
			i = 1
			if (gitdir != "" && W[1] ~ /(^|\/)git$/) {
				for (j = ++n; j > 2; j--)
					W[j] = W[j - 1]
				W[2] = "--git-dir=" gitdir
			}
		}
		gitdir = ""
		if (W[i] ~ /(^|\/)gh$/ && i < n) {
			cwd = W[n] ~ /^--cwd=/ ? W[n--] : "" # no word of gh, so it is read past them
			gh_order(i)
			gh_flags(i)
			gh_selector(i)
			if (cwd != "")
				W[++n] = cwd
		}
		for (i = 1; i <= n; i++) {
			gsub(sp, us, W[i]) # a space of the place of a command
			if (words)
				gsub(/[ \n]/, us, W[i])
			printf "%s%s", W[i], i < n ? " " : "\n"
		}
	}'

# the simple commands the command field runs, one a line, as shell_commands reads them, with gh as
# GH_CANON orders it
commands() {
	shell_commands "$1" "" "" "" "" "" 1 | awk -v sp="$SPLIT" -v us="$US" "$GH_CANON"
}

# commands, each word a field: a space a word holds is the unit separator, and a variable stays as written
fields() {
	shell_commands "$1" "" "" "" "" "" 1 | awk -v sp="$SPLIT" -v us="$US" -v words=1 "$GH_CANON"
}

# the files the command field's redirections write, one a line, with the quotes taken off
redirections() {
	shell_commands "$1" "" "" "" 1 | awk -F '\t' '$1 == ">" { print $2 }'
}

# the words of the command field that open with a line ---, as printf reads them
texts() {
	shell_commands "$1" "" "" "" "" "" "" "" 1
}

# the commands the command field runs, each after the names of the variables it runs under, NAME=
assignments() {
	shell_commands "$1" "" "" "" "" "" 1 | awk -v sp="$SPLIT" -v us="$US" -v keep=1 -v words=1 "$GH_CANON" |
		awk -F '[ ]' -v us="$US" '{ for (i = 1; i <= NF && $i ~ /^[A-Za-z_][A-Za-z_0-9]*=/; i++) sub(/=.*/, "=", $i); gsub(us, " ") } 1'
}

# words, each command after the variables it runs under as NAME=value, a space a value holds the unit
# separator, so that its lines are words' lines; with QUERIED set, the query string of a gh api endpoint is the
# word after it
assigned() {
	shell_commands "$1" "" "" "" "" "" 1 1 | awk -v sp="$SPLIT" -v us="$US" -v keep=1 -v words=1 -v queried="$QUERIED" "$GH_CANON"
}
# whether each command of the hook input <input> that the extended regex <run> matches, as words prints it,
# runs under the marker <name>=1, an assignment before it as assigned reads it, its own or one of the shell
# that reads it, the last value given deciding, and one does: the marker in a comment, in an echo, in
# another command's words, after an export or with another value lifts nothing. With <list>, it prints
# instead each command <run> matches that carries no marker, its assignments taken off
marked() {
	# -v would read the backslashes in the regex as escapes
	assigned "$3" | run="$2" awk -v name="$1" -v list="$4" '
	BEGIN {
		run = ENVIRON["run"]
	}
	{
		match($0, /^([A-Za-z_][A-Za-z_0-9]*=[^ ]* )*/)
		set = " " substr($0, 1, RLENGTH)
		bare_at = RLENGTH + 1
		if (substr($0, bare_at) !~ run)
			next
		seen = 1
		if (!sub(".* " name "=", "", set) || set !~ /^1 /) {
			bare = 1
			if (list)
				print substr($0, bare_at)
		}
	}
	END {
		if (!list)
			exit !seen || bare
	}'
}

# the commands the command field runs, each word a field: a space a word holds is the unit separator
words() {
	shell_commands "$1" "" "" "" "" "" 1 1 | awk -v sp="$SPLIT" -v us="$US" -v words=1 "$GH_CANON"
}

# the commands the command field runs, as words prints them with the assignments that lead into each
# taken off, each after a flag and a tab: && where the command runs only once the command before it
# succeeded, | where a pipe feeds it, $ where it runs inside a substitution of another command, whose line
# comes before it, and nothing where it runs whatever the command before it returned. A command in a group, an if or a
# subshell has the flag of its own join, so the first of a group that && follows reads as one that && joins
joined() {
	shell_commands "$1" 1 1 "" "" "" 1 1 | awk -F '\t' -v us="$US" '
	{
		flag = $1 != "" ? "$" : $2
		n = split($3, W, us)
		for (i = 1; i <= n && W[i] ~ /^[A-Za-z_][A-Za-z_0-9]*=/; i++)
			;
		line = ""
		for (; i <= n; i++) {
			gsub(/ /, us, W[i])
			line = line (line == "" ? "" : " ") W[i]
		}
		print flag "\t" line
	}'
}

# the commands <cmds>, words' of the hook input <input>, behind those of them that may run before a push though
# written after it, their pushes aside: a substitution's command, and in a loop or a function any
with_ahead() {
	local ahead=$2
	printf '%s\n' "$2" | grep -Eqx 'done|\}' || ahead=$(joined "$1" | sed -n 's/^\$\t//p')
	printf '%s\n' "$ahead" | grep -Ev "$GIT_COMMAND push( |\$)"
	printf '%s\n' "$2"
}

# the first command that may be a git push whose words the shell writes over, printed with its quotes taken
# off, a status of 0 where there is one: git with the field push and a word shell_commands marks, or a command
# whose program is marked, as a lead word's or a shell's option leaves it, and whose words name push. The word
# may be the force, the remote, the branch or the push itself, which a guard that reads it as written reads
# wrongly. A message that names a push is no push, so push is a field of its own in git's words. The tree a
# -C, --git-dir or --work-tree names is none of those words, so its mark alone finds nothing: a guard reads a
# -C or --git-dir the shell writes as the directory the command runs from, or not at all, and no --work-tree,
# which leaves git pushing from the repository it finds without one
unread_push() {
	shell_commands "$1" "" "" "" "" 1 1 1 | awk -v rw="$RW" -v sp="$SPLIT" -v us="$US" '
	BEGIN {
		FS = us
		strip = "[" rw sp "]"
		push = "(^|[^A-Za-z0-9_.=-])push([^A-Za-z0-9_.=-]|$)"
		# a remote whose user part alone reads a token file: its host and repository stand as written
		token = "^https://[A-Za-z0-9._-]+:[$][(]cat [^ ()$`;|&<>]+[)]@[^@$`{}*?~[]+$"
	}
	{
		for (i = 1; i <= NF && $i ~ /^[A-Za-z_][A-Za-z_0-9]*(\[.*\])?\+?=/; i++)
			;
		unknown = $i ~ ("^" strip)
		any = unknown
		text = ""
		pushed = after = 0
		for (j = i; j <= NF; j++) {
			word = $j
			gsub(strip, "", word)
			if (j == i)
				program = word
			# the tree a -C, --git-dir or --work-tree names is no word of the push
			any = any || $j ~ ("^" strip) && !(!pushed && (after || word ~ /^(-C|--git-dir=|--work-tree=)./)) && word !~ token
			after = !pushed && word ~ /^(-C|--git-dir|--work-tree)$/
			pushed = pushed || j > i && word == "push"
			text = text (j > i ? " " : "") word
		}
		if (any && (unknown ? text ~ push : program ~ /(^|\/)git$/ && pushed) && found == "")
			found = text
	}
	END {
		if (found == "")
			exit 1
		print found
	}'
}

# git's global options that take their value in the next word, as handle_options() in git.c reads
# them
GIT_VALUE_OPTIONS='-C|-c|--git-dir|--work-tree|--namespace|--config-env|--shallow-file|--attr-source'

# git past its global options, each of those with its word, empty as -C '' or not, and -c with its key=value
# too as commands prints it, with the quotes taken off and so with any space it held, which words keeps in one word
GIT_COMMAND="^([^ ]*/)?git( ($GIT_VALUE_OPTIONS) [^ ]*| -c [^ =]+=([^ -][^ ]*( [^ -][^ ]*)*)?| -[^ ]+)*"

# the awk function under(), which reads path under the directory base, or alone where it is absolute, a
# space a word of words holds read back, and dir, the directory a reader starts from
UNDER='
	BEGIN {
		dir = ENVIRON["dir"]
	}
	function under(base, path) {
		gsub(/\037/, " ", path)
		return path == "" ? base : path ~ /^\// ? path : base "/" path
	}'

# each git <verb> among <cmds>, the commands words prints, run from the directory <cwd>: the directory it
# runs in, <cwd> and each -C of it, the one that places it where a cd moved it among them, a tab, and its
# words past <verb>, the first word no global option takes. With a fourth argument, the repository a command
# names with --git-dir, as words prints a GIT_DIR before it or exported too, is the directory printed, for a
# verb that reads the repository and no work tree; with a fifth, a tab and the key=value of each -c it
# carries follow, a space between them. An empty <verb> takes every git, its words from its verb on. A space
# one of its words or of a key=value holds stays the unit separator
git_words() {
	# words prints an empty word between two blanks, so each blank ends a field
	printf '%s\n' "$1" | dir="${2:-.}" awk -F '[ \t]' -v verb="$3" -v run="$GIT_COMMAND${3:+ $3}( |\$)" \
		-v repo="$4" -v config="$5" -v valued="^($GIT_VALUE_OPTIONS)\$" "$UNDER"'
	$0 ~ run {
		d = dir
		g = c = ""
		for (i = 2; $i ~ /^-/; i++)
			if ($i == "-C")
				d = under(d, $++i)
			else if ($i == "-c")
				c = c (c == "" ? "" : " ") $++i
			else if ($i == "--git-dir")
				g = $++i
			else if ($i ~ /^--git-dir=/)
				g = substr($i, 11)
			else if ($i ~ valued)
				i++
		if (verb != "" && $i != verb)
			next
		if (repo != "" && g != "")
			d = under(d, g)
		rest = ""
		for (i += verb != ""; i <= NF; i++)
			rest = rest (rest == "" ? "" : " ") $i
		print d "\t" rest (config != "" ? "\t" c : "")
	}'
}

# git_words, with the space a word holds put back
git_runs() {
	git_words "$@" | tr '\037' ' '
}

git_pushes() {
	git_runs "$1" "$2" push
}

# git push's long options, a colon after the one whose value is the next word where no = gives it
GIT_PUSH_OPTIONS='all branches mirror delete tags dry-run porcelain force force-with-lease force-if-includes
	thin set-upstream progress prune verify signed atomic follow-tags ipv4 ipv6 verbose quiet
	repo: receive-pack: exec: push-option: recurse-submodules:'

# the words <words> of a git push, read as parse-options reads them: PUSH_OPTS holds each option by the long
# name it is, a flag of a cluster and the unique prefix of a name included, its value after an =, even the
# one that took the next word; PUSH_ARGS the words that are no option, the remote and then the refspecs, or
# the value of --repo where there are none; PUSH_UNKNOWN the first long option it does not know, which may take the
# next word. The value of -o is the next word only where -o ends its cluster
push_read() {
	local word name long match value head i n opts=1 repo=
	local -a words
	PUSH_OPTS=() PUSH_ARGS=() PUSH_UNKNOWN=
	# bash writes a here-string longer than a pipe holds to a file, which a full disk refuses
	read -ra words < <(printf '%s\n' "$1")
	for ((i = 0; i < ${#words[@]}; i++)); do
		word=${words[i]}
		if [ $opts -eq 0 ] || [[ $word != -?* ]]; then
			PUSH_ARGS+=("$word")
		elif [[ $word == -- || $word == --end-of-options ]]; then
			opts=0
		elif [[ $word == --no-* ]]; then
			PUSH_OPTS+=("$word")
		elif [[ $word == --* ]]; then
			name=${word%%=*} match= n=0
			for long in $GIT_PUSH_OPTIONS; do
				if [[ ${long%:} == "${name#--}" ]]; then
					match=$long n=1
					break
				fi
				[[ ${long%:} == "${name#--}"* ]] && { match=$long; n=$((n + 1)); }
			done
			if [ $n -ne 1 ]; then
				PUSH_UNKNOWN=${PUSH_UNKNOWN:-$word}
				continue
			fi
			value=${word#"$name"}
			[[ $match == *: && -z $value ]] && value==${words[++i]}
			PUSH_OPTS+=("--${match%:}$value")
			[[ $match == repo: ]] && repo=${value#=}
		else
			head=${word%%o*}
			[[ $head == *f* ]] && PUSH_OPTS+=(--force)
			[[ $head == *d* ]] && PUSH_OPTS+=(--delete)
			[[ $word == "${head}o" ]] && i=$((i + 1))
		fi
	done
	[ -z "$repo" ] || [ ${#PUSH_ARGS[@]} -gt 0 ] || PUSH_ARGS=("$repo")
}

# the CLI as the command, with a verb and what follows it matching the extended regex <rest>
runs_lunatik() {
	printf '%s\n' "$1" | grep -Eq "^([^ ]*/)?lunatik $2"
}

# the CLI as the command with no verb, the REPL, or with -e or -i: a chunk written to the device
runs_repl() {
	printf '%s\n' "$1" | grep -Eq '^([^ ]*/)?lunatik( -(e|i)( |$)| --(eval|interactive)( |=|$)|$)'
}

MAKE_INSTALL='^([^ ]*/)?make( .*)? install( |$)'

runs_install() {
	printf '%s\n' "$1" | grep -Eq "$MAKE_INSTALL"
}

# the directory each make install among <cmds>, the commands fields prints, runs in, from the directory
# <cwd>: resolved against each -C of it, as git_runs resolves git's
install_dirs() {
	printf '%s\n' "$1" | dir="$2" awk -v run="$MAKE_INSTALL" "$UNDER"'
	$0 ~ run {
		d = dir
		for (i = 2; i <= NF; i++)
			if ($i == "-C" || $i == "--directory")
				d = under(d, $++i)
			else if ($i ~ /^(-C|--directory=)./)
				d = under(d, substr($i, $i ~ /^-C/ ? 3 : 13))
		print d
	}'
}

# a suite's run.sh or a script under tests/ as the command; a path to one handed to git or to a
# check is not a run, and the bare substring read every one of those as one
runs_test() {
	printf '%s\n' "$1" | grep -Eq '^([^ ]*/)?(run|tests/[^ ]*)\.sh( |$)'
}

runs_watchdog() {
	printf '%s\n' "$1" | grep -Eq '^([^ ]*/)?watchdog\.sh( |$)'
}

# the gh commands among <cmds> that write where the extended regex <path> points: a gh command whose
# noun and verb match <cli>, as `pr create`, or gh api on a matching endpoint with a method other than
# GET, or with a field and no method, which gh sends as a POST. Each is printed with its noun and its
# verb as the second and the third word: a repository option, which gh takes anywhere in any spelling
# but as another option's value, and obeys the last of, is dropped where it stands and the last one put
# at the end as -R <repo>. gh api takes none, so a -R among its words is text of a field, and stays where
# it is
gh_writes() {
	printf '%s\n' "$1" | path="$3" awk -v cli="^($2)\$" "$GH_VALUED"'
	$1 !~ /^([^ ]*\/)?gh$/ {
		next
	}
	{
		split($0, W, " ")
	}
	$2 != "api" {
		repo = line = ""
		for (i = 1; i <= NF; i++)
			if ($i ~ /^(-R|--repo)$/)
				repo = $(++i)
			else if ($i ~ /^--repo=./)
				repo = substr($i, 8)
			else {
				line = line (i > 1 ? " " : "") $i
				if (i < NF && valued(1, $i))
					line = line " " $(++i)
			}
		if (repo != "")
			$0 = line " -R " repo
	}
	($2 " " $3) ~ cli {
		print
		next
	}
	$2 == "api" {
		method = ""
		fields = 0
		for (i = 3; i <= NF; i++)
			if ($i == "-X" || $i == "--method")
				method = toupper($(++i))
			else if ($i ~ /^--method=./)
				method = toupper(substr($i, 10))
			else if ($i ~ /^(-f|-F|--field|--raw-field|--input)$/) {
				fields = 1
				i++
			}
			else if ($i ~ /^(--field=|--raw-field=|--input=)./)
				fields = 1
			else if (valued(1, $i))
				i++
		# -v would read the backslashes in the regex as escapes
		if ($3 ~ ENVIRON["path"] && (method != "" ? method != "GET" : fields))
			print
	}'
}

# the names the files of a cp, mv, install or hard ln of <words>, as fields prints them, keep where they land
# in a directory
landed() {
	awk '
	$1 !~ /(^|\/)(cp|mv|ln|install)$/ || $1 ~ /ln$/ && / -([A-Za-z]*s|-symbolic)/ { next }
	{
		for (i = 2; i <= NF; i++) {
			sub(/\/+$/, "", $i)
			sub(/.*\//, "", $i)
			print $i
		}
	}' <<< "$1"
}

# the files the command of the hook input <input> writes by name, one a line, as realpath reads each under
# the directory it is written from: the word of a redirection, the last operand of a cp, mv, ln or install or the
# directory its -t names, each word of a tee, a truncate or a sed -i, and the of= of a dd; / where a job goes to
# the background, which may write any file while gh runs. With a second argument, the files the programs write
# alone, with no redirection and no job. A write a program makes of itself is not read
call_writes() {
	shell_commands "$1" "" "" "" 1 "" "" 1 | dir=$(input_cwd "$1") programs=$2 awk -F "$US" "$UNDER"'
	function put(p) {
		sub(/^(~|[$]HOME|[$][{]HOME[}])\//, ENVIRON["HOME"] "/", p)
		print under(at, p)
	}
	ENVIRON["programs"] != "" && ($0 == "&" || /^>\t/) {
		next
	}
	$0 == "&" {
		print "/"
		next
	}
	/^>\t/ {
		split($0, W, "\t")
		at = under(dir, W[3])
		put(W[2])
		next
	}
	{
		sub(/^\t/, "")
		at = dir
		if ($NF ~ /^--cwd=/) {
			at = under(dir, substr($NF, 7))
			NF--
		}
		k = $1
		sub(/.*\//, "", k)
	}
	k ~ /^(cp|mv|ln|install)$/ && NF > 1 {
		for (i = NF; i > 2 && $i ~ /^-./; i--)
			;
		to = $i
		for (i = 2; i < NF; i++)
			if ($i ~ /^(-[A-Za-z]*t|--target-directory)$/)
				to = $(i + 1)
			else if (match($i, /^(-t|--target-directory=)/))
				to = substr($i, RLENGTH + 1)
		put(to)
	}
	k == "sed" {
		for (i = 2; i <= NF && $i !~ /^(-[A-Za-z]*i|--in-place)/; i++)
			;
		if (i > NF)
			k = ""
	}
	k ~ /^(tee|truncate|sed)$/ {
		for (i = 2; i <= NF; i++)
			if ($i !~ /^-/)
				put($i)
	}
	k == "dd" {
		for (i = 2; i <= NF; i++)
			if ($i ~ /^of=/)
				put(substr($i, 4))
	}' | while IFS= read -r file; do realpath -m -- "$file"; done
}

# the commands the hook input <input> runs, as commands prints them, or as <printer> does, words, with
# each file a gh command reads, a body, notes, the JSON gh api sends or a field's @<file>, spelled as the
# path gh reads it from: under the directory its --cwd= names, which commands gives a command that runs
# elsewhere than the input's cwd, else under that cwd, or the hook's directory when it names none. A file that
# the call writes (call_writes), or one under a directory it writes into, is spelled after $SELF_WRITTEN, since
# the guard would read what stood before it
gh_commands() {
	"${2:-commands}" "$1" | dir=$(input_cwd "$1") written=$(call_writes "$1") mark=$SELF_WRITTEN awk "$UNDER""$GH_VALUED"'
	BEGIN {
		targets = split(ENVIRON["written"], T, "\n")
	}
	# whether the call writes the file p, a link and the file it names being one
	function written(p,   cmd, i, q, real) {
		if (!targets)
			return 0
		q = p
		gsub(/\047/, "\047\"\047\"\047", q)
		cmd = "realpath -m -- \047" q "\047"
		cmd | getline real
		close(cmd)
		for (i = 1; i <= targets; i++) {
			q = T[i]
			sub(/\/$/, "", q)
			if (index(real "/", q "/") == 1)
				return 1
		}
		return 0
	}
	# the file <path> names, with the quotes gh_body takes off taken off; - is stdin, and a path that opens
	# with ~ stays as written, since the shell expands it unquoted and gh reads it under the directory
	# quoted, which the parser has taken the quotes off of by now
	function at(path) {
		gsub(/^["\047\\]+|["\047\\]+$/, "", path)
		if (path == "" || path == "-" || path ~ /^~/)
			return path
		path = under(cwd, path)
		return written(path) ? ENVIRON["mark"] path : path
	}
	# the gh api field at <i>, read from a file when it is <name>=@<file>
	function field(i,   j) {
		if (j = index($i, "=@"))
			$i = substr($i, 1, j + 1) at(substr($i, j + 2))
	}
	$1 ~ /^([^ ]*\/)?gh$/ {
		split($0, W, " ")
		cwd = $NF ~ /^--cwd=/ ? under(dir, substr($NF, 7)) : dir # the last word, past the text of a body
		for (i = 3; i <= NF; i++)
			if (i < NF && ($i ~ /^--(input|body-file|notes-file)$/ || $i == "-F" && $2 != "api")) {
				i++
				$i = at($i)
			}
			else if (match($i, /^--(input|body-file|notes-file)=/))
				$i = substr($i, 1, RLENGTH) at(substr($i, RLENGTH + 1))
			else if ($2 == "api" && $i ~ /^(-F|--field)$/)
				field(++i)
			else if ($2 == "api" && $i ~ /^--field=./)
				field(i)
			else if (valued(1, $i))
				i++
	}
	{
		print
	}'
}

# the GitHub token the command in the hook input <input> runs with: GH_TOKEN from the environment, or
# the file the command reads it from with GH_TOKEN=$(cat <file>), or with GH_TOKEN=$<name> or
# GH_TOKEN=${<name>} after <name>=$(cat <file>); nothing for a variable the command does not so assign
gh_token() {
	[ -n "$GH_TOKEN" ] && { printf '%s' "$GH_TOKEN"; return; }
	cat "$(command_text "$1" |
		grep -oE '[A-Za-z_][A-Za-z0-9_]*=\$(\(cat [^)"]+\)|\{[A-Za-z_][A-Za-z0-9_]*\}|[A-Za-z_][A-Za-z0-9_]*)' | awk '
	{
		name = substr($0, 1, index($0, "=") - 1)
		value = substr($0, length(name) + 2)
		if (value ~ /^\$\(cat /)
			file[name] = substr(value, 7, length(value) - 7)
		else {
			gsub(/[${}]/, "", value)
			file[name] = file[value]
		}
	}
	name == "GH_TOKEN" && file[name] != "" {
		print file[name]
		exit
	}')" 2>/dev/null
}

# the repository the gh write <post> targets, owner/name, from gh api's endpoint or from the -R gh_writes
# puts at the end of any other; nothing when it names none. A -R given as a URL or as git@<host>:<path> is
# read as gh reads it (go-gh, pkg/repository): the query and the fragment dropped, the %-escapes decoded,
# the slashes around the path and the .git of the name trimmed. The host stays ahead of owner/name but for
# github.com, which gh api asks
gh_repo() {
	printf '%s\n' "$1" | awk -F '[ \t]' '
	$2 == "api" {
		if (match($3, /^repos\/[^\/]+\/[^\/]+/))
			repo = substr($3, 7, RLENGTH - 6)
		next
	}
	{
		for (i = 1; i <= NF; i++)
			if ($i == "-R")
				repo = $(i + 1)
	}
	function hex(c) {
		return index("0123456789abcdef", tolower(c)) - 1
	}
	END {
		if (repo ~ /^git@/)
			sub(/:/, "/", repo)
		if (sub(/^(git@|[A-Za-z+]+:\/\/([^\/?#]*@)?)/, "", repo)) {
			sub(/[?#].*/, "", repo)
			while (match(repo, /%[0-9A-Fa-f][0-9A-Fa-f]/)) {
				byte = 16 * hex(substr(repo, RSTART + 1, 1)) + hex(substr(repo, RSTART + 2, 1))
				repo = substr(repo, 1, RSTART - 1) sprintf("%c", byte) substr(repo, RSTART + 3)
			}
			host = repo
			sub(/\/.*/, "", host)
			path = substr(repo, length(host) + 1)
			sub(/:[0-9]*$/, "", host)
			gsub(/^\/+|\/+$/, "", path)
			sub(/\.git$/, "", path)
			repo = host "/" path
		}
		if (tolower(repo) ~ /^(www\.)?github\.com\/[^\/]+\/[^\/]+$/)
			sub(/^[^\/]*\//, "", repo)
		print repo
	}'
}

# the directory the hook input <input> runs in, its cwd whole, or <else> where it names none, this shell's
# where no <else> is given. Without jq the cwd is cut at its first double quote, its backslashes read back
input_cwd() {
	local cwd
	if ! cwd=$(printf '%s' "$1" | jq -r '.cwd // empty' 2> /dev/null); then
		cwd=$(printf '%s' "$1" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
		cwd=${cwd//\\\\/\\}
	fi
	printf '%s\n' "${cwd:-${2-$PWD}}"
}

# the repository the hook input <input> runs in, owner/name from the origin of its checkout, as gh takes
# the repository of a command that names none; nothing where that checkout has no origin
gh_self() {
	project_repo "$(input_cwd "$1")"
}

# the directory the gh write <post> runs in: the one its --cwd= names, where it runs elsewhere than the cwd
# of the hook input <input>, else that cwd
gh_cwd() {
	printf '%s\n' "$2" | dir=$(input_cwd "$1") awk "$GH_VALUED"'
	BEGIN {
		dir = ENVIRON["dir"]
	}
	{
		split($0, W, " ")
		for (i = 3; i <= NF; i++)
			if ($i ~ /^--cwd=/)
				dir = substr($i, 7)
			else if (valued(1, $i))
				i++
	}
	END {
		gsub(/\037/, " ", dir)
		print dir
	}'
}

# the branch the repository the gh write <post> targets merges into: the default branch GitHub answers for
# a repository the write names other than the checkout's, asked with the credential the hook input
# <input> carries, else the trunk of the checkout the write runs in (gh_cwd, project_trunk), as gh takes
# the repository of a write that names none
gh_trunk() {
	local repo trunk dir
	repo=$(gh_repo "$2" | awk -F/ 'NF > 1 { print tolower($(NF - 1) "/" $NF) }')
	dir=$(input_cwd "$1")
	case $repo in
	""|'{owner}/{repo}') dir=$(gh_cwd "$1" "$2") ;;
	"$(gh_self "$1" | tr '[:upper:]' '[:lower:]')") ;;
	*) trunk=$(GH_TOKEN=$(gh_token "$1") gh api "repos/$repo" --jq .default_branch 2> /dev/null) || trunk= ;;
	esac
	printf '%s\n' "${trunk:-$(project_trunk "$dir")}"
}

# whether the repository <repo> is the harness's own, by the name its checkout's origin gives
gh_harness() {
	local harness
	harness=$(project_repo "$(harness_root)" | tr '[:upper:]' '[:lower:]')
	[ -n "$harness" ] && [ "$(printf '%s' "${1##*/}" | tr '[:upper:]' '[:lower:]')" = "${harness##*/}" ]
}

# the file <path> the repository <repo> holds on its default branch, asked of GitHub with GH_TOKEN: nothing where
# it holds none, and status 1 where GitHub does not answer
gh_file() {
	local answer
	if answer=$(gh api "repos/$1/contents/$2" -H 'Accept: application/vnd.github.raw+json' 2>&1); then
		printf '%s\n' "$answer"
	else
		[[ $answer == *"(HTTP 404)"* ]]
	fi
}

# the .agents/harness.conf the repository <repo> declares by, as gh_file answers it: its own, or, where it holds
# none and is a project of the workspace (project_named), the one the workspace holds for it
gh_declared() {
	local own path
	own=$(gh_file "$1" .agents/harness.conf) || return
	[ -n "$own" ] || path=$(project_named "$1")
	if [ -n "$path" ]; then
		gh_file "$(project_repo "$(project_root)")" ".agents/projects/$path/harness.conf"
	else
		printf '%s\n' "$own"
	fi
}

# whether the repository <repo> is judged: the judged key of the harness.conf <declared> it holds says yes, or,
# where it has no such key, a line of $HARNESS_JUDGED names it
gh_judged() {
	local judged
	judged=$(project_value judged <<< "$2")
	if [ -n "$judged" ]; then
		[ "$judged" = yes ]
	else
		printf '%s\n' "$HARNESS_JUDGED" | awk -v repo="$1" 'tolower($1) == tolower(repo) { found = 1 } END { exit !found }'
	fi
}

# each workflow run of Claude Code whose journal holds an agent labelled <label>... and whose record says it was
# launched on the repository <owner>/<repo>: a line each, its journal and then, tab separated, what the jq filter
# <fields> prints of that record
workflow_runs() {
	local projects=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects journal run fields
	grep -l "\"label\":\"$1" "$projects"/*/*/subagents/workflows/*/journal.jsonl 2> /dev/null | while IFS= read -r journal; do
		run=$(dirname "$journal")
		# a run a /clear crossed has its journal in the session that launched it, its record in the next
		fields=$(jq -er --arg repo "$2" "select((.args.github? // \"\" | ascii_downcase) == (\$repo | ascii_downcase)) | $3" \
			"${run%/*/subagents/workflows/*}"/*/workflows/"${run##*/}".json 2> /dev/null) || continue
		printf '%s\t%s\n' "$journal" "$fields"
	done
}

# whether the commit <sha> is on the default branch of the repository <repo>, asked with GH_TOKEN
gh_ontrunk() {
	local trunk
	trunk=$(gh api "repos/$1" --jq .default_branch 2> /dev/null)
	case "$(gh api "repos/$1/compare/$trunk...$2" --jq .status 2> /dev/null)" in
	identical|behind) ;;
	*) return 1 ;;
	esac
}

# whether the commit <sha> of the repository <repo> carries the status <context>, agent-review where none is
# given, exiting 2 where GitHub does not answer for its statuses, asked with GH_TOKEN
gh_reviewed() {
	local state
	state=$(gh api "repos/$1/commits/$2/status" --jq ".statuses[] | select(.context == \"${3:-agent-review}\") | .state" 2> /dev/null) ||
		return 2
	[ "$state" = success ]
}

# whether a comment on the commit <sha> of the repository <repo>, by the account that asks, holds a line that names
# <sha> and that the key <key> of the harness.conf <declared> matches, gate where none is given, the line its local
# gate or its suite prints on a pass, asked with GH_TOKEN: a release has no pull request that would hold it. A gate
# key of none asks for no line, and a suite key of none passes no commit
gh_gated() {
	local key=${4:-gate} line login
	line=$(project_value "$key" <<< "$3")
	[ "$line" != none ] || { [ "$key" = gate ]; return; }
	[ -n "$line" ] && login=$(gh api user --jq .login) && [ -n "$login" ] || return 1
	gh api "repos/$1/commits/$2/comments?per_page=100" --paginate --jq ".[] | select(.user.login == \"$login\") | .body" |
		grep -E -- "$line" | grep -qF -- "$2"
}

# the files the pull request <number> of the repository <repo> adds under tools/, .claude/hooks/ or .agents/,
# cases, fixtures and test suites aside, a rename into them from elsewhere among them: a line "<blob> <path>" for
# each, asked with GH_TOKEN
gh_added() {
	gh api "repos/$1/pulls/$2/files?per_page=100" --paginate --jq 'def read:
			test("^(tools|\\.claude/hooks|\\.agents)/") and (test("(^|/)(cases|fixtures|tests)/|\\.cases$|\\.fixture\\.sh$") | not);
		.[] | select((.filename | read) and (.status == "added" or .status == "copied" or
			(.status == "renamed" and (.previous_filename | read | not)))) | "\(.sha) \(.filename)"'
}

# whether the commit <sha> of the repository <repo> has workflow runs and passed every one, exiting 2 where
# it has none and 3 where GitHub does not answer for them, asked with GH_TOKEN. The workflow runs and not
# the check runs: a fine-grained token reads no check run, and a run its concurrency group holds has none yet
gh_passed() {
	local checks
	checks=$(gh api "repos/$1/actions/runs?head_sha=$2&per_page=100" --jq '.workflow_runs[] | .conclusion // "pending"' 2> /dev/null) ||
		return 3
	[ -n "$checks" ] || return 2
	! printf '%s\n' "$checks" | grep -vqxE 'success|skipped|neutral'
}

# the files of a change of the repository <repo> that require a review by review.js, a name a line: where it prints
# none, the change may merge on a proof (gh_proved). <files> names each file of the change, a line each, an added one
# after a + and one removed, or renamed from, after a -.
#
# The files that require it decide a post, a push, a merge, a release or a rewrite:
# - the ones harness_gates lists, and every route under tools/write/;
# - the harness.conf a repository declares its merges by, its own or the one a workspace holds for it;
# - .claude/settings.local.json, which Claude Code reads over the settings and no check holds;
# - what wires the guards: .claude/settings.json and the CLAUDE.md files a session of a project loads. The harness's
#   own repository tracks no CLAUDE.md and its Checks workflow runs wired.sh over the settings, so there it is
#   wired.sh, that workflow, the action it calls and the workflows that publish its release.
#
# A script is not printed where the change also holds its cases: the cases file of its name, for commands.sh and
# project.sh any cases file, for hooks.sh that of wired.sh or settings.sh, and for review.js and new-files.js
# implement-test.cases, which runs them. No cases exempt write.sh, a route, merge-guard.sh or a harness.conf, which
# decide the merge itself, nor the settings, a CLAUDE.md, a workflow or the action, which no cases file runs. Nor do
# they exempt the removal or the rename of any of these files, since later changes to it are no longer matched by
# the names listed here
gh_unproved() {
	local gate cases wiring=".claude/settings.json CLAUDE.md .claude/CLAUDE.md"
	local declared='\.agents/(projects/.+/)?harness\.conf'
	gh_harness "$1" && wiring="tools/checks/wired.sh .github/actions/checks/action.yml
		.github/workflows/checks.yml .github/workflows/release.yml .github/workflows/release-call.yml"
	printf '%s\n' "$2" | grep -E "^[-+]?(tools/write/|$declared$)" | sed 's/^[-+]//'
	for gate in $(harness_gates) $wiring .claude/settings.local.json; do
		if printf '%s\n' "$2" | grep -qxF -- "-$gate"; then
			echo "$gate"
			continue
		fi
		printf '%s\n' "$2" | grep -qxE "\+?${gate//./\\.}" || continue
		case $gate in
		tools/write.sh|tools/checks/merge-guard.sh|.claude/*|.github/*|CLAUDE.md) echo "$gate"; continue ;;
		tools/checks/commands.sh|tools/checks/project.sh) cases='[^/]+' ;;
		tools/checks/hooks.sh) cases='(settings|wired)' ;;
		*.js) cases=implement-test ;;
		*) cases=$(basename "$gate" .sh) ;;
		esac
		printf '%s\n' "$2" | grep -qxE "\+?tools/checks/cases/$cases\.cases" || echo "$gate"
	done
}

# whether the pull request <number> of the repository <repo> merges on a proof in place of review.js
# (CONVENTIONS.md, "Patches and commits"), asked with GH_TOKEN: it changes no file that holds it to a review
# (gh_unproved), and a comment of the account <login> on it names its head <sha>
gh_proved() {
	local files
	files=$(gh api "repos/$1/pulls/$2/files?per_page=100" --paginate \
		--jq '.[] | if .status == "added" then "+" + .filename elif .status == "removed" then "-" + .filename
			else .filename, "-" + (.previous_filename // empty) end') ||
		return 1
	[ -z "$(gh_unproved "$1" "$files")" ] && gh_proof "$@"
}

# whether a comment of the account <login> on the pull request <number> of the repository <repo> names the
# commit <sha>, asked with GH_TOKEN
gh_proof() {
	gh api "repos/$1/issues/$2/comments?per_page=100" --paginate --jq ".[] | select(.user.login == \"$3\") | .body" |
		grep -qF "${4:0:9}"
}

# the repositories <repo> forks, its parent and its network's source, owner/name a line, as GitHub answers
# with the credential the hook input <input> carries
gh_forks() {
	GH_TOKEN=$(gh_token "$2") gh api "repos/$1" --jq '.parent.full_name // empty, .source.full_name // empty' 2> /dev/null |
		tr '[:upper:]' '[:lower:]'
}

# whether the gh write <post> publishes to one of the repositories <repos>, owner/name a line, as gh_self
# names the checkout's, as one that names none or {owner}/{repo} does, or to a repository of that name that forks one
# or that one forks, as gh_forks answers for the hook input <input>: another owner's repository of a
# family name is a project of its own
gh_ours() {
	local repo kin
	repo=$(gh_repo "$1" | awk -F/ 'NF > 1 { print tolower($(NF - 1) "/" $NF) }')
	case $repo in ""|'{owner}/{repo}') return 0 ;; esac
	for kin in $(printf '%s\n' "$2" | tr '[:upper:]' '[:lower:]' | awk -F/ -v name="${repo##*/}" '$NF == name'); do
		[ "$kin" = "$repo" ] && return 0
		{ gh_forks "$repo" "$3"; gh_forks "$kin" "$3"; } | grep -qxF -e "$kin" -e "$repo" && return 0
	done
	return 1
}

# the repositories whose pull requests and issues the session's posts are read for as the checkout's,
# owner/name a line: the checkout's own, the harness's, those the repos key of the project's
# .agents/harness.conf names, the other projects that mount the harness, read in the checkout the hook
# input <input> runs in, and in a workspace those of its projects (project_family)
gh_family() {
	gh_self "$1"
	project_repo "$(harness_root)"
	project_conf repos "$(input_cwd "$1")" | tr ' ' '\n'
	project_family
}

# the repository the gh write <post> publishes to, owner/name in lower case: the one it names, else the origin
# of the checkout it runs in (gh_cwd), the hook input <input>'s or one a cd before it moved to, as gh takes the
# repository of a write that names none
gh_target() {
	local target
	target=$(gh_repo "$1" | awk -F/ 'NF > 1 { print tolower($(NF - 1) "/" $NF) }')
	case $target in
	""|'{owner}/{repo}') target=$(project_repo "$(gh_cwd "$2" "$1")" | tr '[:upper:]' '[:lower:]') ;;
	esac
	printf '%s\n' "$target"
}

# sets GH_CONF to the value of <key> in the .agents/harness.conf of the repository the gh write <post>
# publishes to: read in the checkout the write runs in (gh_cwd) where its origin is that repository
# (gh_target), else in the file its default branch holds as GitHub answers, asked with the credential
# the hook input <input> carries, once a repository; empty where GitHub answers none
declare -A gh_asked
gh_conf() {
	local target dir
	target=$(gh_target "$2" "$1")
	dir=$(gh_cwd "$1" "$2")
	if [ "$(project_repo "$dir" | tr '[:upper:]' '[:lower:]')" = "$target" ]; then
		GH_CONF=$(project_conf "$3" "$dir")
		return
	fi
	[ -n "${gh_asked[$target]+answered}" ] ||
		gh_asked[$target]=$(GH_TOKEN=$(gh_token "$1") gh_declared "$target")
	GH_CONF=$(project_value "$3" <<< "${gh_asked[$target]}")
}

# sets REPLACED to the replaces key of that repository
gh_replaces() {
	gh_conf "$1" "$2" replaces
	REPLACED=$GH_CONF
}

# whether that repository keeps the convention <name> of CONVENTIONS.md, kept where GitHub answers none
gh_keeps() {
	gh_replaces "$1" "$2"
	! project_replaced "$3" <<< "$REPLACED"
}

# the clones LUNATIK_CONSUMERS lists, in its form, whose repositories' names the text of the gh write
# <post> does not carry: none where the write publishes to the origin of one of them, as the checkout it
# runs in names its own where the write names none (gh_target), which an issue filed there names by
# right, else all but those of the owner of the repository the write publishes to where GitHub answers,
# with the token <input> carries, that its visibility is private, which only that owner's people read
gh_private() {
	local target dir repo held=
	target=$(gh_target "$1" "$2")
	for dir in $(printf '%s' "$LUNATIK_CONSUMERS" | tr ':' ' '); do
		repo=$(project_repo "$dir" | tr '[:upper:]' '[:lower:]')
		[ -n "$target" ] && [ "$repo" = "$target" ] && return 0
		[ -n "$target" ] && [ "${repo%%/*}" = "${target%%/*}" ] &&
			[ "$(GH_TOKEN=$(gh_token "$2") gh api "repos/$target" --jq .visibility 2> /dev/null)" = private ] && continue
		held=$held${held:+:}$dir
	done
	printf '%s\n' "$held"
}

# each repository the files <file>... name, owner/name, owner/name#N or a GitHub URL, that GitHub, asked with
# the token the hook input <input> carries, does not answer as public, with its answer: none where the gh
# write <post> publishes to a repository GitHub answers as private, which only its owner's people read; a 404
# is a path, which names no repository that token reads. A JSON file is read as its strings, since its "\n"
# glues an n onto the owner that follows it
gh_hidden() {
	local post=$1 input=$2 token refs ref answer
	shift 2
	refs=$(for f in "$@"; do jq -r '.. | strings' "$f" 2> /dev/null || cat "$f" 2> /dev/null; done |
		grep -oiE '(github(usercontent)?\.com[/:](repos/)?|(^|[^[:alnum:]_./@-]))[[:alnum:]][[:alnum:]-]*/[[:alnum:]._-]+' |
		sed -E 's,^.*github(usercontent)?\.com[/:](repos/)?,,; s,^[^[:alnum:]],,; s,\.+$,,; s,\.git$,,' |
		tr '[:upper:]' '[:lower:]' | sort -u)
	[ -n "$refs" ] || return 0
	token=$(gh_token "$input")
	[ "$(GH_TOKEN=$token gh api "repos/$(gh_target "$post" "$input")" --jq .visibility 2> /dev/null)" = private ] &&
		return 0
	for ref in $refs; do
		answer=$(GH_TOKEN=$token gh api "repos/$ref" --jq .visibility 2>&1)
		case $answer in
		public|*"(HTTP 404)"*) ;;
		private|internal) printf '%s, which GitHub shows as %s\n' "$ref" "$answer" ;;
		*) printf '%s, whose visibility gh api repos/%s does not answer\n' "$ref" "$ref" ;;
		esac
	done
}

# the issue or pull request the gh write <post> targets, by its number, which GH_CANON puts next after the verb of
# gh pr and gh issue however the command names it; nothing when it names none or several
gh_number() {
	printf '%s\n' "$1" | awk '
	$2 == "api" {
		if (match($3, /^repos\/[^\/]+\/[^\/]+\/(issues|pulls)\/[0-9]+/)) {
			s = substr($3, 1, RLENGTH)
			sub(/.*\//, "", s)
			print s
		}
		exit
	}
	$4 ~ /^[0-9]+$/ && $5 !~ /^[^-]/ {
		print $4
	}' | head -n 1
}

# what carries the text of the gh write <post>, a line for each flag that does: "file <path>", "input <path>"
# for the JSON gh api sends whole, "inline" for text on the command line or in the tag a release takes its
# notes from, nothing for a write without text; the flags are the form's, since -F names a file to gh pr,
# gh issue and gh release and a field to gh api, where the text is body, or message for a review's dismissal,
# and a word another option takes as its value is none
gh_body() {
	printf '%s\n' "$1" | awk "$GH_VALUED"'
	function bare(s) {
		gsub(/^["\047\\]+|["\047\\]+$/, "", s)
		return s
	}
	# a gh api field, body=@<file> read from the file when typed, body=<text> otherwise
	function field(v, typed) {
		v = bare(v)
		if (v !~ /^(body|message)=/)
			return
		v = substr(v, index(v, "=") + 1)
		print (typed && v ~ /^@/ ? "file " bare(substr(v, 2)) : "inline")
	}
	{
		split($0, W, " ")
	}
	$2 == "api" {
		for (i = 3; i <= NF; i++)
			if ($i ~ /^(-F|--field|-f|--raw-field)$/)
				field($(++i), $(i - 1) ~ /^(-F|--field)$/)
			else if ($i ~ /^(--field=|--raw-field=)./)
				field(substr($i, $i ~ /^--field=/ ? 9 : 13), $i ~ /^--field=/)
			else if ($i == "--input")
				print "input " bare($(++i))
			else if ($i ~ /^--input=/)
				print "input " bare(substr($i, 9))
			else if (valued(1, $i))
				i++
		next
	}
	{
		for (i = 3; i <= NF; i++)
			if ($i == "-F" || $i == "--body-file")
				print "file " bare($(++i))
			else if ($i ~ /^--body-file=/)
				print "file " bare(substr($i, 13))
			else if ($i == "--notes-file")
				print "file " bare($(++i))
			else if ($i ~ /^--notes-file=/)
				print "file " bare(substr($i, 14))
			else if ($i ~ /^(-b|--body|-n|--notes)$/ || $i ~ /^(--body=|--notes=|--notes-from-tag(=|$))/) {
				print "inline"
				i += valued(1, $i)
			}
			else if (valued(1, $i))
				i++
	}'
}

# every value of the gh api field <name> the write <post> passes, one a line, -f <name>=<value> in any spelling gh
# takes, each read as a word of its own: text inside a quoted word is no field, and neither is the value of another
# option
gh_fields() {
	printf '%s\n' "$1" | awk -v name="$2" "$GH_VALUED"'
	{
		split($0, W, " ")
		for (i = 3; i <= NF; i++)
			if ($i ~ /^(-f|-F|--raw-field|--field)$/ && index($(i + 1), name "=") == 1)
				print substr($(++i), length(name) + 2)
			else if (match($i, /^(--raw-field|--field)=/) && index(substr($i, RLENGTH + 1), name "=") == 1)
				print substr($i, RLENGTH + length(name) + 2)
			else if (valued(1, $i))
				i++
	}'
}

# the first of them
gh_field() {
	gh_fields "$@" | sed -n 1p
}

# the value the gh pr write <post> passes to its option <long>, or to <short>, read past each value: the last,
# which gh keeps of an option given twice
gh_option() {
	printf '%s\n' "$1" | awk -v long="$2" -v short="$3" "$GH_VALUED"'
	{
		split($0, W, " ")
		for (i = 3; i <= NF; i++)
			if ($i == long || $i == short)
				value = $(++i)
			else if (index($i, long "=") == 1)
				value = substr($i, length(long) + 2)
			else if (valued(1, $i))
				i++
		print value
	}'
}

# the title the gh write <post>, as words prints it, gives a pull request, an issue or a release, or the subject
# it gives a merge: the last word gh takes as --title, --subject or -t, which it keeps of an option given
# twice, or gh api as the field its endpoint's resource takes, name for a release and title for the rest. It is
# read as that one word, since among the words commands prints a word of a title, --btf or -s, reads as an
# option, and the endpoint after as its last
gh_title() {
	printf '%s\n' "$1" | awk "$GH_VALUED"'
	{
		split($0, W, " ")
		key = $3 ~ /\/releases(\/[0-9]+)?$/ ? "name" : "title"
		for (i = 3; i <= NF; i++)
			if ($2 == "api" && $i ~ /^(-f|-F|--raw-field|--field)$/ && index($(i + 1), key "=") == 1)
				title = substr($(++i), length(key) + 2)
			else if ($2 == "api" && match($i, /^--(raw-)?field=/) && index(substr($i, RLENGTH + 1), key "=") == 1)
				title = substr($i, RLENGTH + length(key) + 2)
			else if ($2 != "api" && ($i == "--title" || $i == "--subject" || $i == "-t"))
				title = $(++i)
			else if ($2 != "api" && $i ~ /^--(title|subject)=/)
				title = substr($i, index($i, "=") + 1)
			else if (valued(1, $i))
				i++
		gsub(/\037/, " ", title)
		print title
	}'
}

# the base and the head, "<base> <head>", the gh write <post> names: head= and base= or the JSON gh api
# sends, or gh pr's --head and --base, and when it names no base the trunk <trunk>, as gh_trunk reads it,
# else that of this shell's checkout
gh_named() {
	local base head body
	if [ "$(printf '%s' "$1" | awk '{ print $2 }')" = pr ]; then
		base=$(gh_option "$1" --base -B)
		head=$(gh_option "$1" --head -H)
	else
		body=$(gh_body "$1")
		if [ "${body%% *}" = input ]; then
			base=$(jq -r '.base // empty' "${body#* }" 2> /dev/null)
			head=$(jq -r '.head // empty' "${body#* }" 2> /dev/null)
		else
			base=$(gh_field "$1" base)
			head=$(gh_field "$1" head)
		fi
	fi
	printf '%s %s\n' "${base:-${2:-$(project_trunk)}}" "$head"
}

# the base and the head, "<base> <head>", of the pull request the gh write <post> opens or edits: a
# create's those it names; an edit's from GitHub's pulls/<N>, asked in gh_cwd with the credential the hook input
# <input> carries, the base too, since a retarget moves none of its commits, and one onto master after
# its base merged by rebase would read that base's commits, under their old SHAs, as its own; none from
# a lookup that fails, whose error body gh prints where the answer would be
gh_refs() {
	local base head repo number answer gh
	number=$(gh_number "$2")
	if [ -n "$number" ]; then
		repo=$(gh_repo "$2") gh=$(readlink -f "$(command -v gh)")
		answer=$(cd "$(gh_cwd "$1" "$2")" &&
			GH_TOKEN=$(gh_token "$1") "$gh" api "repos/${repo:-{owner\}/{repo\}}/pulls/$number" \
			--jq '.head.sha + " " + .base.ref' 2> /dev/null) || answer=
		read -r head base <<< "$answer"
	else
		read -r base head <<< "$(gh_named "$2" "$(gh_trunk "$1" "$2")")"
	fi
	printf '%s %s\n' "${base:-$(gh_trunk "$1" "$2")}" "$head"
}

# the commit the change from <base> to <head> is read from, then the files it carries, a renamed one by both
# its paths, on one line, each a word the shell reads back whole, which a caller takes with eval,
# read in the checkout <project>; it fails when the checkout cannot read one of them. A stacked pull
# request's change is what its head adds to the branch below it, and read against master it carries
# that branch's too, so the base is the tip GitHub has, in the repository the gh write <post> targets,
# asked with the credential the hook input <input> carries.
# A push through a URL moves no remote-tracking ref, so one fetched before the base was rebased reads a
# change of master as the pull request's own; the remote-tracking ref stands in when GitHub does not
# answer or names a commit this checkout lacks, and the local branch when neither is there
gh_change() {
	local repo ref files
	repo=$(gh_repo "$2")
	ref=$(GH_TOKEN=$(gh_token "$1") gh api "repos/${repo:-{owner\}/{repo\}}/branches/$3" --jq .commit.sha 2> /dev/null)
	git -C "$5" cat-file -e "$ref^{commit}" 2> /dev/null || ref=origin/$3
	git -C "$5" rev-parse -q --verify "$ref^{commit}" > /dev/null || ref=$3
	ref=$(git -C "$5" merge-base "$ref" "$4" 2> /dev/null) || return 1
	mapfile -d '' -t files < <(git -C "$5" diff -z --name-only --no-renames "$ref" "$4")
	printf '%q ' "$ref" "${files[@]}"
	echo
}

# the path <path> as the shell reads it, ~ or a variable at its head expanded: $HOME to this shell's,
# another to the value the command text <command> assigns it
expand() {
	local path=$1 command=$2
	if [[ $path =~ ^\$\{?([A-Za-z_][A-Za-z_0-9]*)\}?(/.*)?$ ]] && [ "${BASH_REMATCH[1]}" != HOME ]; then
		path=$(grep -oE "(^|[^A-Za-z_0-9])${BASH_REMATCH[1]}=[^[:space:];&|)]+" <<< "$command" | head -n 1 |
			sed -E "s/^[^=]*=//; s/[\"']//g")${BASH_REMATCH[2]}
	fi
	case "$path" in
		"~/"*) printf '%s/%s' "$HOME" "${path#\~/}" ;;
		'$HOME/'*|'${HOME}/'*) printf '%s/%s' "$HOME" "${path#*/}" ;;
		*) printf '%s' "$path" ;;
	esac
}

# where a write to each path of stdin lands, one a line: the path as the shell reads it and, for a
# relative one, the path under each directory of <dirs>, those the command changes to, <command> the
# command text that assigns the variables the paths name
landings() {
	local target dir
	while IFS= read -r target; do
		target=$(expand "$target" "$2")
		printf '%s\n' "$target"
		[[ $target == /* ]] || while IFS= read -r dir; do
			[ -z "$dir" ] || printf '%s/%s\n' "$(expand "${dir%/}" "$2")" "$target"
		done <<< "$1"
	done
}

# awk that prints the first line of a shell script that writes to GitHub, one that only quotes a write among them
SCRIPT_WRITE='
# the words of s up to the first |, ; or & outside quotes, each quote dropped and each blank in one read as _
function words(s,   i, c, q, out) {
	for (i = 1; i <= length(s); i++) {
		c = substr(s, i, 1)
		if (q != "" ? c == q : c == "\"" || c == "\047")
			q = q != "" ? "" : c
		else if (q != "")
			out = out (c ~ /[ \t]/ ? "_" : c)
		else if (index("|;&", c))
			break
		else
			out = out c
	}
	return out
}
# whether the words c name a method, and set to other where it is not GET
function method(c,   m) {
	if (!match(c, /(^|[ \t])(-[A-Za-z]*X|--method)[ \t=]*[^ \t=]+/))
		return 0
	m = substr(c, RSTART, RLENGTH)
	sub(/^.*(-[A-Za-z]*X|--method)[ \t=]*/, "", m)
	gsub(/[^A-Za-z$]/, "", m)
	other = toupper(m) != "GET"
	return 1
}
# whether the git push that the words of s follow goes to a path or to a host that is not GitHub; a host the
# shell writes is read as GitHub where the script or the call names it
function elsewhere(s,   n, i, w, name, word) {
	n = split(words(s), word, /[ \t]+/)
	for (i = 1; i <= n; i++)
		# one whose value may be the next word, that names another repository or pushes the submodules to theirs
		if (word[i] ~ /^-[^-]*o|^--(rep|recu)|^--(e|pu|rec)[^=]*$/)
			return 0
		else if (w == "" && word[i] !~ /^-/)
			w = word[i]
	if (tolower(w) ~ /github/ || github && w ~ /[$`]/)
		return 0
	name = "([A-Za-z0-9_.-]|[$][A-Za-z0-9_]+|[$][{][A-Za-z0-9_]+[}])+"
	return w ~ /^((~|\.\.?)?\/|file:\/\/)/ ||
		w ~ ("^((ssh|git|https?)://([^/]*@)?" name "(:" name ")?/|(" name "@)?" name ":/?[^:/])")
}
# a pr, issue or release command of gh that writes, gh api or curl that writes, and a push not shown to go elsewhere
function writes(s,   t, c, repo) {
	# a push passes where its words show another destination: a test runner ships the tree to a machine by one
	for (t = s; match(t, /(^|[^A-Za-z0-9_.-])git([ \t]+(-[Cc][ \t]+[^ \t]+|-[^ \t]+))*[ \t]+push([^A-Za-z0-9_.-]|$)/); ) {
		t = substr(t, RSTART + RLENGTH - 1)
		if (!elsewhere(t))
			return 1
	}
	# gh reads -R before the noun or after it
	repo = "((-R|--repo)[ \t=]*[^ \t]+[ \t]+)*"
	if (s ~ ("(^|[^A-Za-z0-9_.-])gh[ \t]+" repo "(pr|issue|release)[ \t]+" repo \
		"(create|new|edit|merge|review|comment|close|reopen|ready|delete|upload)([^A-Za-z0-9_-]|$)"))
		return 1
	for (t = s; match(t, /(^|[^A-Za-z0-9_.-])gh[ \t]+api[ \t]/); ) {
		t = substr(t, RSTART + RLENGTH)
		c = words(t)
		if (method(c) ? other : c ~ /(^|[ \t])(-[A-Za-z]*[fF]|--field|--raw-field|--input)/ &&
			(mutation || c !~ /(^|[ \t])graphql([ \t]|$)/))
			return 1
	}
	if (!match(s, /(^|[^A-Za-z0-9_.-])curl[ \t]/))
		return 0
	c = words(substr(s, RSTART + RLENGTH))
	return c ~ /api\.github\.com/ &&
		(method(c) && other || c ~ /(^|[ \t])(-[A-Za-z]*[dFT]|--data|--json|--form|--upload-file)/)
}
# drops a backslash ahead of a letter or -, and quotes around those alone, which joins a name they split
function joined(s) {
	while (match(s, /\\[A-Za-z-]/))
		s = substr(s, 1, RSTART - 1) substr(s, RSTART + 1)
	while (match(s, /\047[A-Za-z-]*\047|"[A-Za-z-]*"/))
		s = substr(s, 1, RSTART - 1) substr(s, RSTART + 1, RLENGTH - 2) substr(s, RSTART + RLENGTH)
	return s
}
# Not read: a write on a # line, even one inside a quoted text, which a shell handed the text again may run
function reads(s) {
	return s !~ /^[ \t]*#/ && (writes(s) || writes(joined(s)))
}
{
	n = n ? n : NR
	line = line $0
	tail = tail $0
	comment = line ~ /^[ \t]*#/
	# a \ that ends a comment joins no line to it
	if (!comment && sub(/\\$/, "", line)) {
		sub(/\\$/, "", tail)
		# past a # that may open a comment, or a \ that a \ escapes, the next line may open a command of its own
		if ($0 ~ /#|\\\\$/) {
			hit = hit || reads(tail)
			tail = ""
		}
		next
	}
	if (hit || reads(line) || reads(tail)) {
		print n ": " line
		found = 1
		exit
	}
	line = tail = ""
	n = 0
}
END {
	# a \ may end the last line
	if (!found && (hit || reads(line) || reads(tail))) {
		print n ": " line
		found = 1
	}
	exit !found
}'

# awk that exits 0 where the shell text it reads lies whole in the subset its functions parse, and 1 at the first thing outside it
SCRIPT_SHELL='
function fail() {
	exit 1
}
# the character at i, each line continuation there taken out of s
function at(i) {
	while (substr(s, i, 2) == "\\\n")
		s = substr(s, 1, i - 1) substr(s, i + 2)
	return substr(s, i, 1)
}
function push(type) {
	T[++t] = type
}
# reads the expansion or the bare $ at i, in a double quote where dq is set, and returns where it ends
function expansion(i, dq,   c, j) {
	c = at(i + 1)
	if (c ~ /[A-Za-z_]/) {
		for (j = i + 2; at(j) ~ /[A-Za-z_0-9]/; j++)
			;
		expands = 1
		return j
	}
	if (c ~ /[0-9@*#?]/) {
		expands = 1
		return i + 2
	}
	if (c == "{") {
		for (j = i + 2; at(j) != "" && at(j) != "}"; j++)
			;
		if (at(j) != "}" || substr(s, i + 2, j - i - 2) !~ (dq ? BRACED_DQ : BRACED))
			fail()
		expands = 1
		return j + 1
	}
	if (c != "" && (index("([$!-", c) || !dq && (c == "\047" || c == "\"")))
		fail()
	lit = lit "$"
	return i + 1
}
# reads the double quote whose text starts at i, and returns where it ends
function double(i,   c, e) {
	while ((c = at(i)) != "\"") {
		if (c == "" || c == "`")
			fail()
		if (c == "$")
			i = expansion(i, 1)
		else if (c == "\\") {
			e = substr(s, i + 1, 1)
			lit = lit (index("$`\"\\", e) ? e : "\\" e)
			i += 2
		} else {
			lit = lit c
			i++
		}
	}
	return i + 1
}
# reads the word at i into lit, the text it spells, and quoted, expands and glob, and returns where it ends
function word(i,   c, j, brace) {
	lit = ""
	quoted = expands = glob = 0
	while ((c = at(i)) != "" && !index(" \t\n;&|()<>", c)) {
		if (c == "\047") {
			j = index(substr(s, i + 1), "\047")
			if (!j)
				fail()
			lit = lit substr(s, i + 1, j - 1)
			i += j + 1
			quoted = 1
		} else if (c == "\"") {
			i = double(i + 1)
			quoted = 1
		} else if (c == "$")
			i = expansion(i, 0)
		else if (c == "`" || c == "\\")
			fail()
		else {
			brace = brace || c == "{" || c == "}"
			glob = glob || index("*?[", c)
			lit = lit c
			i++
		}
	}
	# a brace stands alone, around the body of a function
	if (brace && lit != "{" && lit != "}")
		fail()
	return i
}
# a descriptor duplicated or /dev/null leaves no token, <<< leaves one, and a file read as input leaves <
function redirection(i,   c, dup) {
	c = at(i++)
	if (c == "<" && at(i) == "<") {
		if (at(i + 1) != "<")
			fail()
		push("<<<")
		return i + 2
	}
	if (c == ">" && (at(i) == ">" || at(i) == "|"))
		i++
	else if (at(i) == "&") {
		dup = 1
		i++
	}
	while (at(i) == " " || at(i) == "\t")
		i++
	i = word(i)
	if (expands)
		fail()
	if (lit == "/dev/null" || dup && lit ~ /^([0-9]+|-)$/)
		return i
	if (c != "<" || lit == "")
		fail()
	push("<")
	return i
}
function tokens(   i, c, j) {
	i = 1
	while ((c = at(i)) != "") {
		if (c == " " || c == "\t")
			i++
		else if (c == "#") {
			j = index(substr(s, i), "\n")
			i = j ? i + j - 1 : length(s) + 1
		} else if (c == "\n" || c == "(" || c == ")") {
			push(c)
			i++
		} else if (c == ";") {
			j = at(i + 1) == ";" ? (at(i + 2) == "&" ? 3 : 2) : at(i + 1) == "&" ? 2 : 1
			push(substr(s, i, j))
			i += j
		} else if (c == "|") {
			if (at(i + 1) == "&")
				fail()
			j = at(i + 1) == "|" ? 2 : 1
			push(substr(s, i, j))
			i += j
		} else if (c == "&" && at(i + 1) == "&") {
			push("&&")
			i += 2
		} else if (c == "&")
			# a job, or &>, which sh reads as one ahead of a redirection
			fail()
		else if (c == "<" || c == ">")
			i = redirection(i)
		else {
			i = word(i)
			# the digits before a redirection name its descriptor
			if (!quoted && !expands && lit ~ /^[0-9]+$/ && at(i) ~ /[<>]/)
				continue
			push("w")
			V[t] = lit
			Q[t] = quoted
			E[t] = expands
			G[t] = glob
		}
	}
}
# whether the token at p is the word w, written bare
function keyword(w) {
	return T[p] == "w" && !Q[p] && V[p] == w
}
# whether the token at p ends the list that stop names: empty for the text, } for a body, ;; for an arm
function ends(stop) {
	if (stop == "}")
		return keyword("}")
	if (stop == ";;")
		return T[p] == ";;" || T[p] == ";&" || T[p] == ";;&" || keyword("esac")
	return T[p] == stop
}
function newlines() {
	while (T[p] == "\n")
		p++
}
# reads the commands from p up to what ends stop, deep set in the body of a function
function list(stop, deep,   piped, alone) {
	alone = stop == ""
	for (;;) {
		newlines()
		if (ends(stop))
			return
		defined = 0
		command(piped, alone, deep)
		piped = alone = 0
		if (T[p] == "\n" || T[p] == ";") {
			p++
			alone = stop == ""
			continue
		}
		if (ends(stop))
			return
		if (defined || T[p] != "&&" && T[p] != "||" && T[p] != "|")
			fail()
		piped = T[p++] == "|"
		newlines()
		if (ends(stop))
			fail()
	}
}
function command(piped, alone, deep,   A, n, here, input) {
	if (keyword("case")) {
		if (piped)
			fail()
		arms(deep)
		return
	}
	if (T[p] == "w" && T[p + 1] == "(") {
		definition(alone && !piped)
		return
	}
	for (; ; p++) {
		if (T[p] == "w") {
			if (V[p] ~ /^[{}]$/ && !Q[p])
				fail()
			A[++n] = p
		} else if (T[p] == "<")
			input = 1
		else if (T[p] == "<<<") {
			here = 1
			if (T[++p] != "w")
				fail()
		} else
			break
	}
	if (!n)
		fail()
	run(A, 1, n, deep || piped || here, input)
}
# fails unless A[k] to A[n] are a command of the subset: plain bars running a script, input says a file feeds it
function run(A, k, n, plain, input,   name, w, j, stdin) {
	w = A[k]
	name = V[w]
	if (Q[w] || E[w])
		fail()
	if (!input) {
		if (name in PRINTS || name in FUNCTIONS)
			return
		if (name == "printf") {
			w = A[k + 1]
			# -v stores the text, and %n writes a variable
			if (k == n || E[w] || G[w] || V[w] ~ /^-|%[-+ #0-9.*\047hlLjzt]*n/)
				fail()
			return
		}
		if (name == "set") {
			for (j = k + 1; j <= n && V[A[j]] != "--"; j++)
				if (E[A[j]] || V[A[j]] !~ /^([-+][efuvxo]+|errexit|nounset|pipefail|xtrace)$/)
					fail()
			return
		}
	}
	if (!caller || plain)
		fail()
	if (name == "cd" && !input)
		return
	# timeout runs the program of that name, no function
	if (name == "timeout" && k + 1 < n && !E[A[k + 1]] && V[A[k + 1]] ~ /^[0-9]+(\.[0-9]+)?[smhd]?$/ && !(V[A[k + 2]] in FUNCTIONS)) {
		run(A, k + 2, n, plain, input)
		return
	}
	if (name == "bash" || name == "sh") {
		for (j = k + 1; j <= n && !E[A[j]] && V[A[j]] ~ /^-[enuxs]+$/; j++)
			stdin = stdin || V[A[j]] ~ /s/
		# the script is a literal operand, or the file that is the input, which -s reads whatever the operands
		if (stdin || j > n ? input : !E[A[j]] && !G[A[j]] && V[A[j]] !~ /^[-+]/)
			return
		fail()
	}
	# a word with a = ahead of its first / is an assignment, and the command follows it
	if (name !~ /\/.*\.sh$/ || name ~ /^[^\/]*=/ || G[w] || input)
		fail()
}
function definition(alone,   name) {
	name = V[p]
	if (!alone || Q[p] || E[p] || name !~ /^[A-Za-z_][A-Za-z_0-9]*$/ || name in GRANTED || T[p + 2] != ")")
		fail()
	p += 3
	newlines()
	if (!keyword("{"))
		fail()
	p++
	list("}", 1)
	p++
	FUNCTIONS[name]
	defined = 1
}
function arms(deep) {
	p++
	if (T[p++] != "w")
		fail()
	newlines()
	if (!keyword("in"))
		fail()
	p++
	newlines()
	while (!keyword("esac")) {
		if (T[p] == "(")
			p++
		while (T[p] == "w" && T[p + 1] == "|")
			p += 2
		if (T[p] != "w" || T[p + 1] != ")")
			fail()
		p += 2
		list(";;", deep)
		if (!keyword("esac")) {
			p++
			newlines()
		}
	}
	p++
}
{
	s = s $0 "\n"
}
END {
	BRACED = "^([A-Za-z_][A-Za-z_0-9]*|[0-9]+|[@*])(:?-[A-Za-z0-9_.,:=/+@%-]*)?$"
	BRACED_DQ = "^([A-Za-z_][A-Za-z_0-9]*|[0-9]+|[@*])(:?-[A-Za-z0-9_.,:=/+@% -]*)?$"
	split("echo jq grep head tail : true false exit", W, " ")
	for (i in W)
		PRINTS[W[i]] = GRANTED[W[i]] = 1
	split("printf set cd bash sh timeout", W, " ")
	for (i in W)
		GRANTED[W[i]] = 1
	tokens()
	p = 1
	list("", 0)
}'

# whether <script>, and the call and scripts in SCRIPT_TEXTS that run it, are all of the subset, so a quoted write runs nowhere
quoted_only() {
	local text
	awk "$SCRIPT_SHELL" <<< "$1" || return 1
	for text in "${SCRIPT_TEXTS[@]}"; do
		awk -v caller=1 "$SCRIPT_SHELL" <<< "$(command_text "$text")" || return 1
	done
}

# whether git tracks the file <path> under tools/ of a checkout of the harness or of a layer over it, whose
# scripts write to GitHub by design, as tools/write.sh and the routes under tools/write/ do
script_harness() {
	local top
	top=$(git -C "${1%/*}" rev-parse --show-toplevel 2> /dev/null) && [[ $1 == "$top"/tools/* ]] &&
		git -C "$top" ls-files --error-unmatch -- ":(literal)$1" > /dev/null 2>&1 &&
		{ git -C "$top" show :.agents/harness.conf 2> /dev/null | grep -qx layer=yes ||
			git -C "$top" ls-files --error-unmatch -- tools/checks/commands.sh > /dev/null 2>&1; }
}

# refuses, as the guard <guard>, a command of the hook input <input> that runs a shell script file which
# writes to GitHub, where no guard reads the write, naming its line, but a script of the harness
# (script_harness) and one whose writes are each a quoted text that no shell runs (quoted_only). A script is
# read where a shell or a . is given it, a < or a pipe feeds it to one, or a program word that is a path opens
# with a shell's shebang, and each script it runs is read in turn. Of what a pipe feeds a shell, the words of
# the commands ahead of the pipe are read, and each file they name. A script the call writes by a redirection,
# and one a shell is given that is no file yet, is read in the call's own text, where a heredoc or an echo
# holds what it will. One that is there and that the call writes by a program, as cp, mv, tee or sed -i
# (call_writes), by its name or under a directory, is refused. So is one whose name the shell writes, or whose
# directory a cd the guard cannot read leaves unknown, where a shell or a . is given it, or where the program
# word ends in a spelled name that ends in .sh (spelled_script).
# Not read: what a pipe feeds a shell from no file and no word of the call, as curl; a shell past the first
# command of a group or a loop a pipe feeds; a file named ahead of a pipe by a glob or by a variable the call
# does not give a value, or as /dev/stdin; a script that the text a pipe feeds runs, echo 'bash post.sh' |
# bash, or that a script the call makes runs; the text a substitution writes into a -c string, an eval or a
# here-string; a script that another program runs, as find -exec, ssh, python or make; another program word
# the guard cannot read; inside a script, a script it names by a variable or a directory the guard cannot
# read, and one it writes and then runs; one the call makes of a text it does not hold, git show <ref>:post.sh
# > post.sh or cp post.sh new.sh; a program word that is no file yet and that no redirection writes, as one
# tee makes; a write no line shows, "$GH" api or one spread over an array; a push whose host is GitHub only by
# a value the script reads from the environment or a command, by an alias of the ssh configuration or by an
# insteadOf of git's; and the submodules that git's submodule.recurse or push.recurseSubmodules adds to a push
script_guard() {
	local SCRIPT_CALL=$1 SCRIPT_GUARD=$2 SCRIPT_READ=$'\n' SCRIPT_WRITTEN SCRIPT_MOVED SCRIPT_TEXTS=()
	case $(command_words "$SCRIPT_CALL") in
		*sh|*sh[\ \<\;\&\|\)]*|*". "*|*"source "*|*/*) ;;
		*) return 0 ;;
	esac
	script_runs "$SCRIPT_CALL" ""
}

# reads for script_guard each script the commands of the hook input <run> run, where <by> is the script whose
# text <run> holds, or empty for the call
script_runs() {
	local command dir kind word words file SCRIPT_TEXTS=("${SCRIPT_TEXTS[@]}" "$1")
	while IFS= read -r command; do
		dir=${command%%$'\t'*}
		word=${command##*$'\t'}
		kind=${word%%"$US"*}
		word=${word#*"$US"}
		case $kind:$word in
			sh:?*|run:*/*) script_file "$kind" "$word" "$dir" "$2" ;;
			fed:?*)
				# a \n that a printf writes, left as typed, would join the word after it, as in ngh
				words=${word//"$US"/ }
				script_text "${words//\\n/ }" "what a pipe feeds a shell${2:+ in $2}"
				IFS=$US read -ra words <<< "$word"
				for file in "${words[@]}"; do
					script_file fed "$file" "$dir" "$2"
				done ;;
		esac
	done <<< "$(shell_commands "$1" "" "" "$(input_cwd "$1")" "" "" "" 1 "" 1)"
}

# a program word that is a shell script by its spelled name, whatever its directory, as "$D"/post.sh
spelled_script() {
	local name=${1##*/}
	[[ $name == *.sh && $name != *[\$\`*?[]* ]]
}

# reads for script_guard the script <word> that a command of <kind> runs in <dir>, empty where unknown, in the
# text of <by>, empty for the call: sh for a shell or a . , run for a program word, fed for a word ahead of
# a pipe, read where it names a file
script_file() {
	local kind=$1 word=$2 dir=$3 by=$4 path why file script
	[[ $word != "~/"* ]] || word=$HOME${word#\~}
	path=$word
	[[ $path == /* ]] || { [ -n "$dir" ] && path=$dir/$path; } || why="the directory it runs in is unknown"
	[[ $word != *[\$\`*?[]* && $word != "<("* ]] || why="the shell writes its name"
	if [ -n "$why" ]; then
		# a script names its own scripts by its variables, so there such a name is left unread
		[ -z "$by" ] && { [ "$kind" = sh ] || { [ "$kind" = run ] && spelled_script "$word"; }; } || return 0
		echo "$SCRIPT_GUARD: the script $word cannot be read before it runs, $why: the guard reads the command before the shell runs it, so spell the script's path out." >&2
		exit 2
	fi
	path=$(realpath -m -- "$path" 2> /dev/null)
	[ -n "${SCRIPT_WRITTEN+x}" ] ||
		SCRIPT_WRITTEN=$(redirections "$SCRIPT_CALL" |
			while IFS= read -r file; do (cd "$(input_cwd "$SCRIPT_CALL")" 2> /dev/null; realpath -m -- "$file"); done)
	if grep -qxF -- "$path" <<< "$SCRIPT_WRITTEN" || { [ "$kind" = sh ] && [ ! -f "$path" ]; }; then
		# a file that is not there, which a script runs and the call does not write, is one the script may make: its text is
		# read already
		[ -z "$by" ] || grep -qxF -- "$path" <<< "$SCRIPT_WRITTEN" || return 0
		script_text "$(command_text "$SCRIPT_CALL")" "$word, which this command makes,"
		return 0
	fi
	[ -f "$path" ] || return 0
	# a word ahead of a pipe may name a program, whose binary is no script
	[ "$kind" != fed ] || grep -qI . "$path" 2> /dev/null || return 0
	[ "$kind" != run ] || head -c 128 "$path" 2> /dev/null | head -n 1 | grep -qE '^#!.*[/ ](ba|da)?sh( |$)' || return 0
	! script_harness "$path" || return 0
	[ -n "${SCRIPT_MOVED+x}" ] || SCRIPT_MOVED=$(call_writes "$SCRIPT_CALL" programs)
	while IFS= read -r file; do
		[[ -n $file && $path/ == "${file%/}"/* ]] || continue
		echo "$SCRIPT_GUARD: this command writes the script $word by a program, as cp or sed -i, so the guard cannot read what will run: write it in a command of its own." >&2
		exit 2
	done <<< "$SCRIPT_MOVED"
	script=$(tr -d '\0' < "$path")
	script_text "$script" "$word${by:+, which $by runs,}"
	# not again below itself in one directory, so two scripts that run each other end
	[[ $SCRIPT_READ != *$'\n'"$dir $path"$'\n'* ]] || return 0
	local SCRIPT_READ="$SCRIPT_READ$dir $path"$'\n'
	script_runs "$(printf '%s' "$script" | jq -Rsc --arg cwd "${dir:-/dev/null}" '{cwd: $cwd, command: .}')" "$word"
}

# refuses for script_guard the text <script>, named <name>, where a line of it writes to GitHub, unless each write
# is a quoted text that no shell runs
script_text() {
	local github mutation found
	github=$({ grep -v '^[[:space:]]*#' <<< "$1"; command_text "$SCRIPT_CALL"; } | grep -ci github)
	mutation=$(grep -qw mutation <<< "$1" && echo 1)
	found=$(awk -v mutation="$mutation" -v github="$github" "$SCRIPT_WRITE" <<< "$1") || return 0
	! quoted_only "$1" || return 0
	echo "$SCRIPT_GUARD: $2 writes to GitHub where no guard reads it, at line $found" >&2
	echo "$SCRIPT_GUARD: type the write in a command of its own, so the guards read it; the line may only quote the write, which passes where the script and each level that runs it only print or read their words." >&2
	exit 2
}

