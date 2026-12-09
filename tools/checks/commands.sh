#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the command guards: what a tool command runs, read from the raw hook input, which
# embeds the command verbatim.

. "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/project.sh"

# the command field, closed by the first bare quote, escapes undone: a line of its own is a command
command_text() {
	printf '%s' "$1" | awk '
	{ s = (NR > 1 ? s "\n" : "") $0 }
	END {
		if (!match(s, /"command"[ \t]*:[ \t]*"/))
			exit
		for (i = RSTART + RLENGTH; (c = substr(s, i, 1)) != "\"" && c != ""; i++) {
			if (c == "\\") {
				c = substr(s, ++i, 1)
				c = c == "n" ? "\n" : c == "t" ? "\t" : c
			}
			printf "%s", c
		}
	}'
}

# the command field with its line continuations, quotes and backslashes dropped and each run of blanks
# and newlines read as one space: the words joined as the shell joins g''h and g\<newline>h, and split
# as it splits a tab or two spaces, for a guard's cheap match on a gh noun or a git verb; where a $ opens
# a quote, as g$'\x68' and g$"h" spell gh, or a % escapes a character of an endpoint, as in %63omments,
# the commands the parser reads and the files they write follow
command_words() {
	command_text "$1" | sed -e ':a' -e '/\\$/N; s/\\\n//; ta' | tr -d '\\"'\' | tr -s '[:space:]' ' '
	case $1 in
		*"\$'"*|*'$\"'*|*%*) { echo; commands "$1"; redirections "$1"; } | tr -s '[:space:]' ' ' ;;
	esac
}

# what COMMAND_PARSER reads gh's options with, shared by a reader of its words that steps past a value
GH_VALUED='
	# whether the option o of the gh command at i takes the next word as its value, as gh 2.97 defines
	# its short ones: of gh api, those that send or shape the request, and of another, those that carry
	# a text, a ref, the repository, a label, a template or an author, and -a, -c, -m, -p and -r where
	# its verb gives them a value, since another verb reads each as a switch, and so --comment of a close
	# or a reopen, --reason and --duplicate-of of gh issue close, and the long ones of gh pr create and edit
	function valued(i, o,   v) {
		if (W[i + 1] == "api")
			return o ~ /^-([XfFHqtp]|-(method|field|raw-field|header|jq|template|preview|hostname|cache|input))$/
		v = W[i + 1] " " W[i + 2]
		if (v ~ / (close|reopen)$/ && o == "--comment" || v == "issue close" && o ~ /^--(reason|duplicate-of)$/ ||
			v ~ /^pr (create|new)$/ && o ~ /^--(assignee|label|milestone|project|recover|reviewer|template)$/ ||
			v == "pr edit" && o ~ /^--(milestone|(add|remove)-(assignee|label|project|reviewer))$/)
			return 1
		v = v ~ /^pr (create|new)$/ ? "ampr" : v ~ /^issue (create|new)$/ ? "amp" : v ~ / edit$/ ? "m" :
			v == "issue close" ? "cr" : v ~ / (close|reopen)$/ ? "c" : ""
		return o ~ ("^-([ABbFHlnRTt" v "]|-(body|body-file|title|subject|base|head|notes|notes-file|repo))$")
	}'

# the simple commands the command field runs, one a line, split into words as the shell splits them
# and past the words that only lead into a command: an assignment, a keyword, sudo, env, timeout,
# setsid, nice, xargs, ip netns exec, tools/lunatik-host, a shell or a lua given a script; gh with its
# noun and its verb next to it, as gh finds them past the options before them, each short option a
# word of its own and its value the next, and gh api with its endpoint after api, as the path GitHub
# routes. A shell's -c string, an eval, a substitution and a heredoc a shell reads are commands too;
# other quoted text is one word, another heredoc data. With -v redirections=1, the files the
# redirections write instead; with -v assignments=1, each command after the names of the variables it
# runs under, NAME=, its own and those of the shell that reads it, each with its value, NAME=value, where
# -v values=1 is given, a space it holds the unit separator; with -v words=1, a space a word
# holds printed as the unit separator, so each word of a command is a field of its line, and a $NAME
# or ${NAME} outside single quotes read as the value an assignment or an export gave it in a command
# of this shell that surely runs before it, where no other word names it and the shell would split or
# glob it into no other words; with -v texts=1, the words that open with a line --- instead, each as
# printf reads it, a \n escape a newline
COMMAND_PARSER=$GH_VALUED'
	function word(   text) {
		if (w == "" && !quoted)
			return
		if (texts) {
			text = w
			gsub(/\\n/, "\n", text)
			if (text ~ /^---\n/)
				print text
		}
		if (redirect) {
			if (write && redirections)
				print w
			redirect = write = 0
		}
		else if (delim == "?")
			delim = w
		else
			W[++n] = w
		w = ""
		quoted = 0
	}
	# the index past the options from i on, read as the program reads them: a letter the getopt spec s
	# gives a value takes the rest of its word, or else the next word, where :: makes it take only the
	# rest; a long option takes the next word where it opens a name l lists with a :, as getopt_long
	# takes an abbreviation, unless l lists it whole, a switch that opens a longer name
	function options(i, s, l,   k, p) {
		for (; i <= n && W[i] ~ /^-./; i++)
			if (W[i] == "--")
				return i + 1
			else if (W[i] ~ /^--/)
				i += index(" " l, " " substr(W[i], 3)) && !index(" " l " ", " " substr(W[i], 3) " ")
			else
				for (k = 2; k <= length(W[i]); k++)
					if ((p = index(s, substr(W[i], k, 1)))) {
						i += k == length(W[i]) && substr(s, p + 2, 1) != ":"
						break
					}
		return i
	}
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
	# word of its own and its value the next, so -iF=b reads as -i -F b
	function gh_flags(i,   j, k, c, v, m, at, T) {
		for (j = i + 2 + (W[i + 1] != "api"); j <= n; j++)
			if (W[j] !~ /^-./) {
				T[++m] = W[j]
				at = at ? at : m
			}
			else if (W[j] ~ /^--/) {
				T[++m] = W[j]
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
					if (v ~ /^=/) # a value given to an option that takes none, as -i=false
						break
				}
		gh_place(i, W[i + 1] == "api" ? at : 0, T, m)
	}
	# the words T[1] to T[m] after the noun and the verb of the gh command at i, or after its api, with
	# T[at], the one word that is no option of gh api, its endpoint, before them as route spells it
	function gh_place(i, at, T, m,   j, k) {
		k = i + 1 + (W[i + 1] != "api")
		if (at)
			W[++k] = route(T[at])
		for (j = 1; j <= m; j++)
			if (j != at)
				W[++k] = T[j]
		n = k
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
	function join(i,   line) {
		for (line = i <= n ? W[i] : ""; ++i <= n; )
			line = line " " W[i]
		return line
	}
	function nested(s, set,   d, t, h, o, u) {
		d = delim; t = tab; h = shell; o = outer; u = sure
		outer = set
		child++
		parse(s)
		child--
		delim = d; tab = t; shell = h; outer = o; sure = u
	}
	# the variables the words from j on give the shell, as the assignments of a command that runs none or
	# of export, or take from it, as those of unset: each name counted, and each value kept for expand but
	# that of a variable the shell sets itself
	function remember(j, verb,   name) {
		for (; j <= n; j++) {
			name = W[j]
			sub(/=.*/, "", name)
			seen[name]++
			if (verb == "unset" || name ~ "^(_|PWD|OLDPWD|REPLY|MAPFILE|COPROC|OPT(ARG|IND)|S?RANDOM|SECONDS|" \
			    "LINENO|HISTCMD|DIRSTACK|PIPESTATUS|GROUPS|FUNCNAME|PPID|E?UID|SHELLOPTS|BASH[A-Z_]*|EPOCH[A-Z]*)$")
				delete V[name]
			else if (W[j] ~ /^[A-Za-z_][A-Za-z_0-9]*=/)
				V[name] = substr(W[j], length(name) + 2)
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
	# whether the value V keeps for the variable name is the one the shell gives it: remember counted each
	# word that names it, so no command the shell may run elsewhere, later or not at all assigns it, and a
	# bare one the shell splits or globs into no other words
	function known(name, bare) {
		return (name in V) && mentions(name) == seen[name] &&
		    !(bare && (V[name] ~ /[ \t\n*?[]/ || mentions("IFS")))
	}
	# the variable $NAME or ${NAME} a $ at i of s names, bare or in double quotes, its value appended to the
	# word where it is known; returns where its name ends, or i where it appends none
	function expand(s, i, bare,   name, k) {
		if (child || !match(substr(s, i + 1), /^([A-Za-z_][A-Za-z_0-9]*|[{][A-Za-z_][A-Za-z_0-9]*[}])/))
			return i
		k = RLENGTH
		name = substr(s, i + 1, k)
		gsub(/[{}]/, "", name)
		if (!known(name, bare))
			return i
		w = w V[name]
		return i + k
	}
	# prints the command W holds; returns whether it is a shell that reads its commands from stdin
	function command(   i, k, c, v, stdin, noexec, line, set, dash, gitdir) {
		word()
		set = outer
		for (i = 1; i <= n; i++) {
			k = W[i]
			sub(/.*\//, "", k)
			if (W[i] ~ /^[A-Za-z_][A-Za-z_0-9]*=/) {
				v = values ? W[i] : substr(W[i], 1, index(W[i], "="))
				gsub(/[ \n]/, "\037", v)
				set = set v " "
				if (W[i] ~ /^GIT_DIR=/)
					gitdir = substr(W[i], 9)
			}
			else if (W[i] == "-" && dash) # the empty environment env reads
				continue
			else if (k ~ /^(!|\{|if|then|elif|else|do|while|until|lunatik-host|lua[0-9.]*)$/) # a body may run or not
				sure = sure && k !~ /^(if|then|elif|else|do|while|until)$/
			else if (k == "time") # GNU time, whose -p and -- the keyword takes too
				i = options(i + 1, "f:o:", "format: output-file:") - 1
			else if (k == "exec")
				i = options(i + 1, "a:") - 1
			else if (k == "command") {
				for (c = options(i + 1); ++i < c; )
					if (W[i] ~ /^-[^-]*[vV]/) { # it describes the command and runs none
						n = 0
						return 0
					}
				i--
			}
			else if (k == "coproc") # the name it gives stands only before a compound command
				i += W[i + 1] ~ /^[A-Za-z_][A-Za-z_0-9]*$/ && W[i + 2] ~ /^(\{|if|while|until)$/
			else if (k == "sudo")
				i = options(i + 1, "a:C:c:D:g:h:p:R:r:T:t:U:u:", "auth-type: chdir: chroot: close-from: " \
					"command-timeout: group: host: login-class: login other-user: prompt: role: type: user:") - 1
			else if (k == "env") {
				i = options(i + 1, "a:C:f:S:u:", "argv0: chdir: env0-from: file: quoting-style: " \
					"split-string: unset:") - 1
				dash = 1
			}
			else if (k == "timeout")
				i = options(i + 1, "k:s:", "kill-after: signal:") # and the duration
			else if (k == "nice")
				i = options(i + 1, "n:", "adjustment:") - 1
			else if (k == "xargs")
				i = options(i + 1, "a:d:E:e::I:i::L:l::n:P:s:", "arg-file: delimiter: max-args: max-chars: " \
					"max-procs: process-slot-var:") - 1
			else if (k ~ /^(builtin|nohup|setsid)$/)
				i = options(i + 1) - 1
			else if (k == "ip" && W[i + 1] == "netns" && W[i + 2] == "exec")
				i += 3 # and the namespace
			else if (k == "eval") {
				nested(join(i + 1), set)
				split("", V) # what it runs may assign a variable it never names
				return 0
			}
			else if (k ~ /^(ba|da)?sh$/) {
				for (c = stdin = noexec = 0; ++i <= n && W[i] ~ /^[-+]./ && W[i] != "--"; ) {
					c = c || W[i] ~ /^-[^-]*c/
					stdin = stdin || W[i] ~ /^-[^-]*s/
					noexec = noexec || W[i] ~ /^-[^-]*n/
					if (W[i] ~ /^[-+][^-]*[oO]$/)
						i++
				}
				i += i <= n && W[i] == "--"
				if (noexec) { # a syntax check reads the script and runs nothing
					n = 0
					return 0
				}
				line = i <= n ? W[i] : ""
				if (c || stdin || i > n) {
					n = 0
					if (c && line != "")
						nested(line, set)
					piped = set
					return !c
				}
				i-- # the script is the command
			}
			else
				break
		}
		for (c = 1; c < i && W[c] ~ /^[A-Za-z_][A-Za-z_0-9]*=/; c++)
			;
		if (words && sure && !child && c == i && i > n)
			remember(1)
		else if (words && sure && !child && c == i && W[i] ~ /^(export|unset)$/)
			remember(i + 1, W[i])
		else if (i <= n && k ~ /^(source|\.)$/)
			split("", V)
		if (k == "gh" && i <= n) {
			gh_order(i)
			gh_flags(i)
		}
		if (words)
			for (c = i; c <= n; c++)
				gsub(/[ \n]/, "\037", W[c])
		line = join(i)
		if (words && gitdir != "" && k == "git") { # GIT_DIR=<path> git is git --git-dir=<path>
			gsub(/[ \n]/, "\037", gitdir)
			line = W[i] " --git-dir=" gitdir substr(line, length(W[i]) + 1)
		}
		gsub(/\n/, " ", line) # a quoted newline is not a new command
		if (line != "" && !redirections && !texts)
			print (assignments ? set : "") line
		n = 0
		return 0
	}
	# a command substitution, or a process substitution, <(...) or >(...), at i is a command of its own and
	# part of the word; returns where it ends
	function substitution(s, i,   j, depth, paren) {
		if (!(paren = substr(s, i, 1) != "`"))
			j = i + index(substr(s, i + 1), "`")
		else
			for (j = i + 1; j <= length(s); j++)
				if (!(depth += (substr(s, j, 1) == "(") - (substr(s, j, 1) == ")")))
					break
		if (j == i || j > length(s))
			j = length(s)
		Q[++nq] = substr(s, i + 1 + paren, j - i - 1 - paren)
		O[nq] = outer # it runs under the variables of the shell that reads it
		w = w substr(s, i, j - i + 1)
		return j
	}
	# the body of the heredoc whose operator line ends at i, read as commands when a shell on that line
	# reads its stdin; returns where the delimiter line ends
	function heredoc(s, i,   j, line, body) {
		while (i < length(s)) {
			j = index(substr(s, i + 1), "\n")
			line = j ? substr(s, i + 1, j - 1) : substr(s, i + 1)
			i = j ? i + j : length(s)
			if (tab)
				sub(/^\t+/, "", line)
			if (line == delim)
				break
			body = body line "\n"
		}
		if (shell)
			nested(body, piped)
		delim = ""
		shell = 0
		return i
	}
	# the number the digits of base b spell from i of s on, at most m of them; e is where they end
	function number(s, i, b, m,   v, d) {
		for (e = i; e < i + m && (d = index("0123456789abcdef", tolower(substr(s, e, 1)))) && d <= b; e++)
			v = v * b + d - 1
		return v
	}
	# the ANSI-C quote a $ opens at i, its escapes undone but \c, and its text ended at a NUL, as bash
	# ends it; returns where it ends
	function ansi(s, i,   c, k, v, nul) {
		for (i += 2; i <= length(s) && (c = substr(s, i, 1)) != "\047"; i++) {
			if (c == "\\") {
				c = substr(s, ++i, 1)
				k = index("xuU", c)
				v = number(s, i + !!k, k ? 16 : 8, k ? 2 ^ k : 3)
				if (e > i + !!k) {
					nul = nul || !v
					c = sprintf("%c", v)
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
		quoted = 1
		return i
	}
	function parse(s,   i, c, d, j) {
		n = quoted = redirect = shell = 0
		w = delim = ""
		for (i = 1; i <= length(s); i++) {
			c = substr(s, i, 1)
			if (c == "\\") {
				if ((d = substr(s, ++i, 1)) != "\n") {
					w = w d
					quoted = 1
				}
			}
			else if (c == "\047") {
				j = index(substr(s, i + 1), "\047")
				j = j ? j : length(s) - i + 1
				w = w substr(s, i + 1, j - 1)
				i += j
				quoted = 1
			}
			else if (c == "\"") {
				for (i++; i <= length(s) && (d = substr(s, i, 1)) != "\""; i++)
					if (d == "`" || d == "$" && substr(s, i + 1, 1) == "(")
						i = substitution(s, i)
					else if (d == "\\" && index("\"\\$`", substr(s, i + 1, 1)))
						w = w substr(s, ++i, 1)
					else if (d == "$" && words && (j = expand(s, i, 0)) > i)
						i = j
					else
						w = w d
				quoted = 1
			}
			else if (c == "$" && substr(s, i + 1, 1) == "\047")
				i = ansi(s, i)
			else if (c == "$" && substr(s, i + 1, 1) == "\"")
				continue # a locale quote, $"...", reads as the double quote it opens
			else if (c == "$" && substr(s, i + 1, 2) ~ /^[{][ \t\n|]/) { # a bash 5.3 ${ list; } runs in this shell
				redirect = write = 0
				command()
				i++
			}
			else if (c == "`" || index("$<>", c) && substr(s, i + 1, 1) == "(")
				i = substitution(s, i)
			else if (c == "$" && words && (j = expand(s, i, 1)) > i)
				i = j
			else if (c == " " || c == "\t")
				word()
			else if (c == "#" && w == "" && !quoted)
				while (i < length(s) && substr(s, i + 1, 1) != "\n")
					i++
			else if (c == "<" || c == ">" || c == "&" && substr(s, i + 1, 1) == ">") {
				if (w ~ /^[0-9]+$/ && !quoted)
					w = "" # the descriptor the redirection names
				word()
				if (substr(s, i, 3) == "<<<") {
					i += 2
					redirect = 1 # a here-string is data
				}
				else if (substr(s, i, 2) == "<<") {
					tab = substr(s, i + 2, 1) == "-"
					i += 1 + tab
					delim = "?"
				}
				else {
					while (i < length(s) && index("<>&|", substr(s, i + 1, 1)))
						i++
					redirect = 1
					write = c != "<"
				}
			}
			else if (index(";&|()\n", c)) {
				# a command before a pipe, a & or a parenthesis runs in another shell, and one past && or || may not run
				sure = sure && index(";\n", c)
				if (command() && delim != "")
					shell = 1
				if (c == "\n" && delim != "" && delim != "?")
					i = heredoc(s, i)
			}
			else
				w = w c
		}
		command()
	}
	{ text = (NR > 1 ? text "\n" : "") $0 }
	END {
		sure = 1
		parse(text)
		child = 1 # a substitution parsed here runs before the commands after it
		for (q = 1; q <= nq; q++) {
			outer = O[q]
			parse(Q[q])
		}
	}'

commands() {
	command_text "$1" | awk "$COMMAND_PARSER"
}

# the files the command field's redirections write, one a line, with the quotes taken off
redirections() {
	command_text "$1" | awk -v redirections=1 "$COMMAND_PARSER"
}

# the words of the command field that open with a line ---, as printf reads them: a quoted string that
# spans lines or spells them as \n escapes, the front matter of a file the command writes
texts() {
	command_text "$1" | awk -v texts=1 "$COMMAND_PARSER"
}

# the commands the command field runs, each after the names of the variables it runs under, NAME=
assignments() {
	command_text "$1" | awk -v assignments=1 "$COMMAND_PARSER"
}

# words, each command after the variables it runs under as NAME=value, a space a value holds the unit
# separator, so that its lines are words' lines
assigned() {
	command_text "$1" | awk -v assignments=1 -v values=1 -v words=1 "$COMMAND_PARSER"
}

# whether each command of the hook input <input> that the extended regex <run> matches, as words prints it,
# runs under the marker <name>=1, an assignment before it as assigned reads it, its own or one of the shell
# that reads it, the last value given deciding, and one does: the marker in a comment, in an echo, in
# another command's words, after an export or with another value lifts nothing
marked() {
	# -v would read the backslashes in the regex as escapes
	assigned "$3" | run="$2" awk -v name="$1" '
	BEGIN {
		run = ENVIRON["run"]
	}
	{
		match($0, /^([A-Za-z_][A-Za-z_0-9]*=[^ ]* )*/)
		set = " " substr($0, 1, RLENGTH)
		if (substr($0, RLENGTH + 1) !~ run)
			next
		seen = 1
		if (!sub(".* " name "=", "", set) || set !~ /^1 /)
			bare = 1
	}
	END {
		exit !seen || bare
	}'
}

# the commands the command field runs, each word a field: a space a word holds is the unit separator
words() {
	command_text "$1" | awk -v words=1 "$COMMAND_PARSER"
}

# git's global options that take their value in the next word, as handle_options() in git.c reads
# them; --super-prefix is one up to git 2.40
GIT_VALUE_OPTIONS='-C|-c|--git-dir|--work-tree|--namespace|--super-prefix|--config-env|--shallow-file|--attr-source'

# git past its global options, each of those with its word, and -c with its key=value too as commands
# prints it, with the quotes taken off and so with any space it held, which words keeps in one word
GIT_COMMAND="^([^ ]*/)?git( ($GIT_VALUE_OPTIONS) [^ ]+| -c [^ =]+=([^ -][^ ]*( [^ -][^ ]*)*)?| -[^ ]+)*"

# the directory dir a walk over commands, one a line, has reached: each cd or pushd moves it, under it or
# to an absolute path, a space a word of words holds read back
FOLLOW_CD='
	function under(base, path) {
		gsub(/\037/, " ", path)
		return path ~ /^\// ? path : base "/" path
	}
	$1 ~ /^(cd|pushd)$/ && NF > 1 {
		dir = under(dir, $2)
	}'

# each git <verb> among <cmds>, the commands words prints, run from the directory <cwd>: the directory
# it runs in, resolved against every cd before it and its own -C, a tab, and its words past <verb>, the
# first word no global option takes. With a fourth argument, the repository a command names with
# --git-dir or an exported GIT_DIR, or with a GIT_DIR before it, is the directory printed, for a verb that
# reads the repository and no work tree. An empty <verb> takes every git, its words from its verb on. A
# space one of its words holds stays the unit separator
git_words() {
	printf '%s\n' "$1" | awk -v dir="${2:-.}" -v verb="$3" -v run="$GIT_COMMAND${3:+ $3}( |\$)" \
		-v repo="$4" -v valued="^($GIT_VALUE_OPTIONS)\$" "$FOLLOW_CD"'
	$1 == "export" && $2 ~ /^GIT_DIR=/ {
		gitdir = substr($2, 9)
	}
	$0 ~ run {
		d = dir
		g = gitdir
		for (i = 2; $i ~ /^-/; i++)
			if ($i == "-C")
				d = under(d, $++i)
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
		print d "\t" rest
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
# one that took the next word; PUSH_ARGS the words that are no option, the remote and then the refspecs, the
# value of --repo ahead of them; PUSH_UNKNOWN the first long option it does not know, which may take the
# next word. The value of -o is the next word only where -o ends its cluster
push_read() {
	local word name long match value head i n opts=1 repo=
	local -a words
	PUSH_OPTS=() PUSH_ARGS=() PUSH_UNKNOWN=
	read -ra words <<< "$1"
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
			[[ $word == "${head}o" ]] && i=$((i + 1))
		fi
	done
	[ -z "$repo" ] || PUSH_ARGS=("$repo" "${PUSH_ARGS[@]}")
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

# the directory each make install among <cmds> runs in, from the directory <cwd>: resolved against every
# cd before it and its own -C, as git_runs resolves git's
install_dirs() {
	printf '%s\n' "$1" | awk -v dir="$2" -v run="$MAKE_INSTALL" "$FOLLOW_CD"'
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

# the commands the hook input <input> runs, as commands prints them, or as <printer> does, words, with
# each file a gh command reads, a body, notes, the JSON gh api sends or a field's @<file>, spelled as the
# path gh reads it from: under the input's cwd, or the hook's directory when it names none, moved by every
# cd before it as git_runs moves it, and a gh command that runs past a cd ends with --cwd=<directory>, a space
# it holds the unit separator, which gh_cwd reads
gh_commands() {
	local cwd
	cwd=$(printf '%s' "$1" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
	"${2:-commands}" "$1" | awk -v dir="${cwd:-$PWD}" -v start="${cwd:-$PWD}" "$FOLLOW_CD""$GH_VALUED"'
	# the file <path> names, with the quotes gh_body takes off taken off; - is stdin, and a path that opens
	# with ~ stays as written, since the shell expands it unquoted and gh reads it under the directory
	# quoted, which the parser has taken the quotes off of by now
	function at(path) {
		gsub(/^["\047\\]+|["\047\\]+$/, "", path)
		return path == "" || path == "-" || path ~ /^~/ ? path : under(dir, path)
	}
	# the gh api field at <i>, read from a file when it is <name>=@<file>
	function field(i,   j) {
		if (j = index($i, "=@"))
			$i = substr($i, 1, j + 1) at(substr($i, j + 2))
	}
	$1 ~ /^([^ ]*\/)?gh$/ {
		split($0, W, " ")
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
		if (dir != start) {
			d = dir
			gsub(/ /, "\037", d)
			$0 = $0 " --cwd=" d
		}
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
# puts at the end of any other; nothing when it names none
gh_repo() {
	printf '%s\n' "$1" | awk '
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
	END {
		print repo
	}'
}

# the directory the hook input <input> runs in, its cwd, or this shell's where it names none
input_cwd() {
	local cwd
	cwd=$(printf '%s' "$1" | sed -n 's/.*"cwd"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)
	printf '%s\n' "${cwd:-$PWD}"
}

# the repository the hook input <input> runs in, owner/name from the origin of its checkout, as gh takes
# the repository of a command that names none; nothing where that checkout has no origin
gh_self() {
	project_repo "$(input_cwd "$1")"
}

# the directory the gh write <post> runs in: the one a cd before it moved it to, as gh_commands ends it, else
# the cwd of the hook input <input>
gh_cwd() {
	printf '%s\n' "$2" | awk -v dir="$(input_cwd "$1")" "$GH_VALUED"'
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

# whether a line of $HARNESS_JUDGED names the repository <repo>
gh_judged() {
	printf '%s\n' "$HARNESS_JUDGED" | awk -v repo="$1" 'tolower($1) == tolower(repo) { found = 1 } END { exit !found }'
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

# whether the commit <sha> of the repository <repo> carries the agent-review status, exiting 2 where
# GitHub does not answer for its statuses, asked with GH_TOKEN
gh_reviewed() {
	local state
	state=$(gh api "repos/$1/commits/$2/status" --jq '.statuses[] | select(.context == "agent-review") | .state' 2> /dev/null) ||
		return 2
	[ "$state" = success ]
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

# whether the pull request <number> of the repository <repo> changes none of the files that decide whether
# the session posts to GitHub, pushes, merges or rewrites, the guards, what they source or run to read a
# leak or the harness, write.sh, which runs every guarded write, and every route under write/, the settings that wire
# the guards, or in the harness's own repository, whose Checks workflow runs wired.sh over them, that check
# and that workflow, and .claude/settings.local.json, which Claude Code reads over the settings and no
# check holds, unless it changes one with its cases, as a port of a guard and a guard's fix that brings
# the cases it reads right do: a guard with its own cases file, the parser and project.sh with any, and
# never write.sh, a route or merge-guard.sh, which decide the merge itself, the settings or the workflow,
# which no cases file runs, nor one it removes or renames, which leaves the names read here; and a comment
# of the account <login> on it names its head <sha>, the proof it merges on in place of review.js (CONVENTIONS.md,
# "Patches and commits"), asked with GH_TOKEN
gh_proved() {
	local files gate cases wiring=.claude/settings.json
	files=$(gh api "repos/$1/pulls/$2/files?per_page=100" --paginate \
		--jq '.[] | if .status == "added" then "+" + .filename elif .status == "removed" then "-" + .filename
			else .filename, "-" + (.previous_filename // empty) end') ||
		return 1
	gh_harness "$1" && wiring="tools/checks/wired.sh .github/workflows/checks.yml"
	printf '%s\n' "$files" | grep -q '^[-+]\?tools/write/' && return 1
	for gate in tools/checks/{commands,project,harness-mixed,machine-leak}.sh tools/write.sh \
		$wiring .claude/settings.local.json tools/checks/{fixup,leak,merge,pr-body,push,release,review-post,rewrite,stacked}-guard.sh; do
		printf '%s\n' "$files" | grep -qxF -- "-$gate" && return 1
		printf '%s\n' "$files" | grep -qxE "\+?${gate//./\\.}" || continue
		case $gate in
		tools/write.sh|tools/checks/merge-guard.sh|.claude/*|.github/*) return 1 ;;
		tools/checks/commands.sh|tools/checks/project.sh) cases='[^/]+' ;;
		*) cases=$(basename "$gate" .sh) ;;
		esac
		printf '%s\n' "$files" | grep -qxE "\+?tools/checks/cases/$cases\.cases" || return 1
	done
	gh_proof "$@"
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
# owner/name a line: the checkout's own, the harness's and those the repos key of the project's
# .agents/harness.conf names, the other projects that mount the harness, read in the checkout the hook
# input <input> runs in
gh_family() {
	gh_self "$1"
	project_repo "$(harness_root)"
	project_conf repos "$(input_cwd "$1")" | tr ' ' '\n'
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

# the issue or pull request the gh write <post> targets, by its number; nothing when it names none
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
	$4 ~ /^[0-9]+$/ {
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

# the gh api field <name> the write <post> passes, -f <name>=<value> in any spelling gh takes, each read as
# a word of its own: text inside a quoted word is no field, and neither is the value of another option
gh_field() {
	printf '%s\n' "$1" | awk -v name="$2" "$GH_VALUED"'
	{
		split($0, W, " ")
		for (i = 3; i <= NF; i++)
			if ($i ~ /^(-f|-F|--raw-field|--field)$/ && index($(i + 1), name "=") == 1) {
				print substr($(i + 1), length(name) + 2)
				exit
			}
			else if (match($i, /^(--raw-field|--field)=/) && index(substr($i, RLENGTH + 1), name "=") == 1) {
				print substr($i, RLENGTH + length(name) + 2)
				exit
			}
			else if (valued(1, $i))
				i++
	}'
}

# the value the gh pr write <post> passes to its option <long>, or to <short>, read past each value
gh_option() {
	printf '%s\n' "$1" | awk -v long="$2" -v short="$3" "$GH_VALUED"'
	{
		split($0, W, " ")
		for (i = 3; i <= NF; i++)
			if ($i == long || $i == short) {
				print $(i + 1)
				exit
			}
			else if (index($i, long "=") == 1) {
				print substr($i, length(long) + 2)
				exit
			}
			else if (valued(1, $i))
				i++
	}'
}

# the title the gh write <post>, as words prints it, gives a pull request, an issue or a release: the word gh
# takes as --title or -t, or gh api as its title field, or name, a release's. It is read as that one word,
# since among the words commands prints a word of a title, --btf or -s, reads as an option, and the endpoint
# after as its last
gh_title() {
	printf '%s\n' "$1" | awk '
	{
		for (i = 3; i <= NF; i++) {
			if ($2 == "api" && $i ~ /^(-f|-F|--raw-field|--field)$/ && $(i + 1) ~ /^(title|name)=/)
				title = substr($(i + 1), index($(i + 1), "=") + 1)
			else if ($2 == "api" && match($i, /^--(raw-)?field=(title|name)=/))
				title = substr($i, RLENGTH + 1)
			else if ($2 != "api" && ($i == "--title" || $i == "-t"))
				title = $(i + 1)
			else if ($2 != "api" && $i ~ /^--title=/)
				title = substr($i, 9)
			else
				continue
			gsub(/\037/, " ", title)
			print title
			exit
		}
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
# create's those it names; an edit's from GitHub's pulls/<N>, asked with the credential the hook input
# <input> carries, the base too, since a retarget moves none of its commits, and one onto master after
# its base merged by rebase would read that base's commits, under their old SHAs, as its own; none from
# a lookup that fails, whose error body gh prints where the answer would be
gh_refs() {
	local base head repo number answer
	number=$(gh_number "$2")
	if [ -n "$number" ]; then
		repo=$(gh_repo "$2")
		answer=$(GH_TOKEN=$(gh_token "$1") gh api "repos/${repo:-{owner\}/{repo\}}/pulls/$number" \
			--jq '.head.sha + " " + .base.ref' 2> /dev/null) || answer=
		read -r head base <<< "$answer"
	else
		read -r base head <<< "$(gh_named "$2" "$(gh_trunk "$1" "$2")")"
	fi
	printf '%s %s\n' "${base:-$(gh_trunk "$1" "$2")}" "$head"
}

# the commit the change from <base> to <head> is read from, then the files it carries, on one line,
# read in the checkout <project>; it fails when the checkout cannot read one of them. A stacked pull
# request's change is what its head adds to the branch below it, and read against master it carries
# that branch's too, so the base is the tip GitHub has, in the repository the gh write <post> targets,
# asked with the credential the hook input <input> carries.
# A push through a URL moves no remote-tracking ref, so one fetched before the base was rebased reads a
# change of master as the pull request's own; the remote-tracking ref stands in when GitHub does not
# answer or names a commit this checkout lacks, and the local branch when neither is there
gh_change() {
	local repo ref
	repo=$(gh_repo "$2")
	ref=$(GH_TOKEN=$(gh_token "$1") gh api "repos/${repo:-{owner\}/{repo\}}/branches/$3" --jq .commit.sha 2> /dev/null)
	git -C "$5" cat-file -e "$ref^{commit}" 2> /dev/null || ref=origin/$3
	git -C "$5" rev-parse -q --verify "$ref^{commit}" > /dev/null || ref=$3
	ref=$(git -C "$5" merge-base "$ref" "$4" 2> /dev/null) || return 1
	echo "$ref" $(git -C "$5" diff --name-only "$ref" "$4")
}

