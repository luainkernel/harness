#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: refuses a command that would print a secret file; what a command prints stands in the
# session's transcript, so a secret file printed whole is a secret rotated. This blocks (exit 2) a command that names a
# secret file to a program that prints what it reads: a pager or a dumper (cat, head, less, base64 and their kin), a
# search or an editing stream (grep, sed, awk), whose pattern or script is no file, an interpreter
# (python, perl, node), and a jq whose filter names no member, names one that reads as a secret, or
# assigns or deletes one, which prints the input whole, or reads more than the shape of the hosts.yml
# of gh, whose token sits under a member that names no secret. The value of an assignment that awk
# takes is read as the operand of a printer, since the program may open it as a file.
# A grep that prints only counts, names or a status reads the file and passes, as does any other
# program: stat, sha256sum, wc, test and ls read a file without printing it, and curl --cert or
# -H @file hand it to the program that consumes it. A printer inside a command substitution hands its
# output to the command whose words hold it, or that reads it as its input from a here-string or
# from the body of a heredoc. It is blocked where that command prints it: any command whose operand
# holds it, since an echo prints it and ls, test or mkdir print an operand in an error, but the value
# of a header of gh or curl, or of the user or the bearer token of curl, which they send; and any
# command that reads it as its input but gh auth login --with-token, a curl that reads a header or a
# config there, a quiet search and a quiet jq, which take it and print none of it, and read and
# mapfile, which keep it; a shell, an eval and an ssh that run what they read print it too, and so
# does a command of one word inside a substitution, which bash runs as a program or reads as the
# file of a <, and names in an error where no program or no file has that name, and so does the
# word of a redirection that is no here-string and no heredoc, as true < "$(cat <file>)" and
# echo hi > "$(cat <file>)" hold it, whatever the command, since bash names that word in an error
# where it opens no file. That
# command is the one that holds the substitution also inside another substitution, which takes its
# standard output and none of its errors, so an echo there prints it as well, since a pipe or a >&2
# that the reader does not see may send it past the substitution around it. In an
# assignment that leads into a command, the command takes it where fills() says it prints none of
# that variable, as GH_TOKEN=$(cat <file>) gh does, and it is printed otherwise, as env prints it
# and bash prints LC_ALL; the shell keeps it before a special builtin, as :, and a builtin that keeps a
# variable, as declare, where fills() says so; in another word that leads into the command it is printed, as timeout
# prints its duration and sudo its user in an error. Every
# other read is kept, as in a variable, and is blocked beside any command that may print a kept
# value: only a short list prints none, as silent() says, an echo of $(date) among it, so that echo
# passes beside T=$(cat <file>), and in a call that names a variable that bash prints as it assigns
# it, as export LC_ALL=$(cat <file>) does. The commands are read through commands.sh as they
# read, a file a < redirects included, and the remote command of an ssh and the heredoc an ssh hands
# a remote shell are commands too. A relative path is read against the directory its command runs
# in, as shell_commands of commands.sh places it, or against every cd before it where that is
# unknown.
# The session inherits the environment of the shell that started it, where a shell profile may export
# a token, so a command that may print that environment, or a variable of it whose name reads as a
# credential, is blocked as a printer of a secret file is, as inherited() reads it: env that runs no
# command that the reader reads, printenv, set alone, a builtin that declares variables and names
# none, an echo of $GH_TOKEN or of an indirect ${!name}, and a jq filter that names env.
# A program word that commands.sh marks, as "$P" or a shell whose option the shell writes over, names
# a program that the reader does not know, which may be cat or env, so it and its words are read as
# the operands of a printer.
# A call that runs alias or the keyword function, or names BASH_ALIASES, may give any name another
# meaning, and a () after a name defines a function of it, which may be any program where the reader
# looks past that name to a command, as past sudo. There a printer is also read as renamed() says,
# past every other read of it, and it is not quiet. A program that is no printer is still read by its
# name.
# The guard reads no text that the shell runs from its history, which fc -s, a !$ and history -r may
# make of parts, so a call that may run one is refused, whatever it holds: fc but to list, and a
# history turned on, which an expansion as !! needs, as replays() says, or by a SHELLOPTS that the
# call hands a shell. A history that the environment of the session turns on, and an option that the
# shell writes over, as set $flags, are not read.
#
# A secret file is one whose path matches a pattern below or a line of a list tools/checks/secret-paths: of the
# harness, of a layer that mounts it and of the project that mounts either (project.sh), whichever of the three hold
# one. A line that is blank or opens with # is no pattern. A pattern without a / matches the last component
# of a path, one with a / any part of it, a leading ~ any home; * matches any run of characters, / too.
# A path matches as it stands, and as logical() reads it.
# A *, [ or ( that a quote makes a character is no glob where the program takes its word as text, as
# data() says, and there the guard reads only the paths that literal() finds in the word. Every other
# word is read as below, a quoted one too, since its program may glob it or hand it to a shell.
# A word that is one process substitution, <(...) or >(...), with no other ( or ) in it, is a pipe
# to its command, which is read on a line of its own. So where a dumper, grep, egrep, fgrep, jq,
# gojq or jaq reads that word as data, the guard reads only the paths that literal() finds in it.
# Where an option may make the program open the file names that the pipe gives, or run its text as a
# filter, the word is read as any other word is, as substituted() says.
# A glob names the files bash expands it to where the command runs, read as the hook runs, and the
# path it spells where it matches none; one whose files the guard cannot read, as matches() says,
# names a secret file. A variable alone, $f or ${f}, as a word or inside one, in the for that sets it
# over words that hold no expansion, or past the assignments of plain words the call opens with, which
# commands of plain words may stand among, as cd <dir>; F=<path>; sed $F, names the files those words
# name, put in its place in the word, where the call gives it no other value, as bound() reads it, and
# any file elsewhere, as every other expansion does.
# The value of an option that takes a number or a pid, as the -c, --lines or --pid of tail or the -N
# of od, is no file that the command prints, and numbers() leaves unread one that the shell may
# write over where it is certainly such a value, of a program it has a row for. A value that the
# environment of the session holds is not read, so one that the shell splits into the name of a file
# passes, and so does a POSIXLY_CORRECT or a _POSIX2_VERSION it holds.
# The word that an option of grep, egrep or fgrep takes as its value, as -C or --label, is not its
# pattern, nor an operand of its recursive search, where values() reads each option for certain.
# A recursive search, grep -r, rg, ag or ack, reads a directory whole, and names
# one where the directory leads to or into a pattern with a /, as reachable() reads it. No name below
# the directory is read: any directory may hold one that a pattern with no / matches, as x-token.md,
# so that read would refuse every recursive search, which the Grep tool makes with no guard.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# gh keeps its token in the hosts.yml of its directory, ~/.config/gh or $XDG_CONFIG_HOME/gh, where it
# finds no credential store, as gh auth login --help says
HOSTS='/gh/hosts.yml'

PATTERNS="*token*
*.key
*-key.pem
*.credentials*
*.age
$HOSTS
/proc/*/environ"

# the lists of the project's root and of each mount under it, its layer's and the harness's; where nothing mounts the
# harness the root is the harness
root=$(project_root)
while IFS= read -r level; do
	own=$root/$level/tools/checks/secret-paths
	[ -f "$own" ] && listed=$(grep -v '^[[:space:]]*\(#\|$\)' "$own") && PATTERNS=$PATTERNS$'\n'$listed
done < <(echo .; project_chain "$(project_mount)")

cwd=$(printf '%s' "$input" | jq -r '.cwd // "."' 2>/dev/null)
# whether the command holds a control character of ASCII but a tab, a newline and DEL, as a form feed, which python
# reads as a blank and commands.sh as a letter
control=$(printf '%s' "$input" | jq '.tool_input.command // "" | test("[\\x01-\\x08\\x0b-\\x1f]")' 2>/dev/null)

# the number of the files the glob $2 matches in the directory $1, or from / where $1 is empty, and
# each one a line, as bash expands it there with each option that widens a match on, since the
# session's shell may have set it; nothing where a directory of $places, one a line, is none the
# shell can enter, since a cd to it fails and leaves the shell in another, or where a directory that
# bash lists or crosses to match it is one the guard cannot read, which a command under sudo may, or
# where a name holds a newline
globbed() {
	local d f head rest parts j
	while IFS= read -r d; do
		[ -z "$d" ] || { [ -d "$d" ] && [ -x "$d" ]; } || return
	done < <(printf '%s\n' "$places")
	[ -z "$1" ] || cd -- "$1" || return
	shopt -s nullglob dotglob nocaseglob
	local IFS=
	head=${2%%[*?]*}
	d=.
	[[ $head != */* ]] || d=${head%/*}
	rest=${2#"$d"/}
	d=${d:-/}
	# a directory that is not there holds no file, where the guard can search the one above it
	f=$d
	until [ -d "$f" ]; do
		f=$(dirname -- "$f")
	done
	[ -x "$f" ] || return
	[ "$f" = "$d" ] || { echo 0; return; }
	[ -r "$d" ] || return
	IFS=/ read -ra parts < <(printf '%s\n' "$rest")
	for ((j = 1; j < ${#parts[@]}; j++)); do
		IFS=/
		f="${parts[*]:0:j}"
		IFS=
		for f in ${d%/}/$f; do
			[ ! -d "$f" ] || { [ -r "$f" ] && [ -x "$f" ]; } || return
		done
	done
	parts=($2)
	for f in "${parts[@]}"; do
		[[ $f != *$'\n'* ]] || return
	done
	echo "${#parts[@]}"
	printf '%s\n' "${parts[@]}"
}
# the sh that awk runs a command with may drop a function bash exports, so its text is a variable
export GLOBBED
GLOBBED=$(declare -f globbed)

placed=$(shell_commands "$input" "" reads "$(input_cwd "$input")" "" marks)
# the number of the commands that run alias or the keyword function
renames=$(printf '%s\n' "$placed" | cut -f 4 | tr -d "$RW$SPLIT" | grep -c "^\(alias\|function\)\($US\|\$\)")
refused=$(printf '%s' "$placed" | places=$(printf '%s\n' "$placed" | cut -f 1 | sort -u) control=$control patterns=$PATTERNS hosts=$HOSTS call=$(command_text "$input") words=$(command_words "$input") programs=$(shell_commands "$input" | sed "s/$US.*//") renames=$renames setwords=$(printf '%s\n' "$placed" | cut -f 4- | tr -d "$RW$SPLIT" | grep -E "(^|$US)(set|([^$US]*/)?(ba|da|a|k|mk|z)?sh)$US") awk -F '\t' -v dir="${cwd:-.}" -v us="$US" -v rw="$RW" -v sp="$SPLIT" -v home="$HOME" "$CANON"'
# the extended regex of the glob <glob>: * any run, ? one character, a leading ~ any home
function regex(glob,   out, i, c) {
	sub(/^~/, "", glob)
	for (i = 1; i <= length(glob); i++) {
		c = substr(glob, i, 1)
		out = out (c == "*" ? ".*" : c == "?" ? "." : index("\\^$.[]|()+{}", c) ? "\\" c : c)
	}
	return out
}
BEGIN {
	# the commands that keep the output of a substitution in the shell, or print a variable
	keeps = "^(export|declare|typeset|local|readonly|for|select|alias|set|printenv|read|mapfile|readarray)$"
	# a line that assigns where commands.sh reads no assignment: its first word holds an expansion,
	# as T+=$(<command>), T[0]=$(<command>) or the value of T=($(<command>)), or a word of it holds
	# ${T:=<value>}
	assigns = "^[^" us "]*[$`]|\\$\\{[^}]*="
	# the variables that bash prints in a warning where it assigns them a value it cannot use: a
	# locale category, as LC_ALL, the descriptor of its trace and its level of compatibility
	shell = "LC_[A-Za-z_0-9]*|BASH_XTRACEFD|BASH_COMPAT"
	# the variables that bash sets as it runs, as the Shell Variables of its manual list them, $_ and
	# BASH_REMATCH among them, and LINES and COLUMNS, which checkwinsize sets
	ran = "^(_|BASH.*|COMP_.*|READLINE_.*|COPROC|DIRSTACK|EPOCHREALTIME|EPOCHSECONDS|EUID|FUNCNAME|GROUPS|HISTCMD|" \
		"HOSTNAME|HOSTTYPE|LINENO|MACHTYPE|MAPFILE|OLDPWD|OPTARG|OPTIND|OSTYPE|PIPESTATUS|PPID|PWD|RANDOM|" \
		"REPLY|SECONDS|SHELLOPTS|SHLVL|SRANDOM|UID|LINES|COLUMNS)$"
	# the characters of a word that bash assigns as it stands, with no expansion, quote or blank
	plain = "[A-Za-z0-9._~/+@%:,=*?-]"
	# the value of an assignment that bash gives as its text, the quotes aside: plain characters, bare
	# or in one pair of quotes, where nothing inside a quote expands
	word = plain "*|\"" plain "*\"|\047" plain "*\047"
	# the start of a glob: *, ? or [, or the @(, +( or !( of an extended glob, which commands.sh gives
	# as part of one word, as bash reads it where extglob is on; *( and ?( open with a * or a ?
	globs = "[*?[]|[@+!][(]"
	# the programs that print the files their operands name, the pagers aside, which run a shell, as
	# the +! of less does
	dumpers = "cat|tac|nl|head|tail|strings|xxd|od|hexdump|hd|base64|base32|basenc|fold|column|rev|pr|paste|sort|uniq|cut|expand|unexpand|diff|sdiff|dd"
	# the row of each program that numbers() reads, its fields apart by a colon: the short options that
	# take a number, the short options that take no word, and the long names of each of the two
	rows["head"] = "-[qvz]*[cn]:-[qvz]+:bytes|lines:quiet|silent|verbose|zero-terminated"
	rows["tail"] = "-[qvzfF]*[cns]:-[qvzfF]+:bytes|lines|sleep-interval|pid|max-unchanged-stats:" \
		"quiet|silent|verbose|zero-terminated|retry|follow(=(name|descriptor))?"
	rows["cut"] = "-[nsz]*[bcf]:-[nsz]+:bytes|characters|fields"
	rows["od"] = "-[bcdosvx]*[jN]:-[bcdosvx]+:skip-bytes|read-bytes"
	rows["xxd"] = "-[cglos]:-([abdeipru]|ps)" # which takes no cluster of options
	rows["nl"] = "-p*[ilvw]:-p+:line-increment|join-blank-lines|starting-line-number|number-width"
	rows["strings"] = "-[af]*n:-[af]+:bytes"
	rows["hexdump"] = "-[bcCdovx]*[ns]:-[bcCdovx]+:length|skip"
	rows["base64"] = "-d*w:-d+:wrap" # the -i of macOS takes a file
	rows["fold"] = "-[bs]*w:-[bs]+:width"
	rows["column"] = "-[tx]*[clS]:-[tx]+:output-width|table-columns-limit|use-spaces"
	rows["pr"] = "-[adFmrtT]*[lNowW]:-[adFmrtT]+:length|first-line-number|indent|width|page-width|columns"
	rows["sort"] = "-[bcCdfghimMnRrsuVz]*[kS]:-[bcCdfghimMnRrsuVz]+:key|buffer-size|parallel|batch-size"
	rows["uniq"] = "-[cdiu]*[fsw]:-[cdiu]+:skip-fields|skip-chars|check-chars"
	rows["expand"] = "-i*t:-i+:tabs"
	rows["grep"] = rows["egrep"] = rows["fgrep"] = "-[EFGHPRhinorsvwx]*[ABCm]:-[EFGHPRhinorsvwx]+:" \
		"after-context|before-context|context|max-count"
	# the names by which a program text of python or node reaches a shell, a file or a name that it
	# computes with no module loaded, read in lower case, the escape with which node spells a name, the
	# modules that one of known gives as its member, as re.functools, which known does not list, and
	# the modules that node -e gives as globals, as repl, where no quote makes the word a string
	runs = "exec|eval|child_process|getattr|setattr|delattr|getownpropertydescriptor|global|locals|builtin|breakpoint|" \
		"constructor|__|runin|compilefunction|worker|\\\\u|(^|[^a-z0-9_])(this([^a-z0-9_]|$)|file *[(]|" \
		"(vars|codecs|copyreg|enum|functools|bltns)([^a-z0-9_]|$))|(^|[^a-z0-9_.])compile([^a-z0-9_]|$)|" \
		"(^|[^a-z0-9_\"\047])(vm|repl|cluster|inspector|reflect|wasi)([^a-z0-9_\"\047]|$)"
	# the calls by which such a text opens a file, in lower case
	opener = "(createreadstream|readfile(sync)?|read_text|read_bytes|open)"
	# the modules of python that a text may load: none runs a program, lists a directory or opens a file
	# by a call that is no opener, nor finds an object by a name that it is given. So base64, whose main
	# opens a file of sys.argv, functools, whose singledispatch runs an annotation, and string, whose
	# Formatter reads an attribute by its name, are not here, and json is one but for its tool
	known = "(json|sys|re|math|time|datetime|collections|itertools|textwrap|statistics|hashlib)"
	# the members of fs, process and sys that a text may name beside the openers of fs
	members = "fs *[.] *(writefile|appendfile|exists|stat|mkdir)(sync)?|" \
		"process *[.] *(stdin|stdout|stderr|argv|exit|exitcode|version|platform)|" \
		"sys *[.] *(stdin|stdout|stderr|argv|exit|version|maxsize|byteorder)"
	# the call that loads fs in node, and a string that holds no escape
	required = "require *[(] *[\"\047](node:)?fs[\"\047] *[)]"
	string = "(\"[^\"\\\\]*\"|\047[^\047\\\\]*\047)"
	# whether the call may set GH_DEBUG or DEBUG, which make gh print each request with its headers but
	# the Authorization header and the cookies, as operand() reads it. Its words, read as bash joins them
	# past quotes and backslashes and split at each blank, operator and =, may name either, or set a
	# variable by a name that the guard does not read. So the call may set either unless each word is
	# literal, with no $ but the one that opens a command substitution, no backquote, no glob and no
	# brace that expands, as one with a , or a .. does and {owner} does not, and no program is a
	# substitution. It may also set either where a word names, by its last component, as /usr/bin/env
	# does, env, export, a builtin that declares variables, read, mapfile, readarray, getopts, let, an
	# eval, a source, a . or an alias, or holds (( or allexport. So may one that holds printf -v,
	# wait -p, the compgen -V of bash 5.3, set or a shell with a word of options that holds an a, or
	# shopt of expand_aliases. A GH_DEBUG that the environment of the session holds is no word, and is
	# not seen. sets says that the call holds one of those commands that set a variable by a name they
	# may compute, env and the -a that exports aside, which loops reads too, and a . only as the program
	# of a command, as programs lists it, since the . of a jq . or an ls . sets none
	text = ENVIRON["words"]
	debug = text ~ /(^|[^A-Za-z_0-9])((GH_)?DEBUG|allexport|expand_aliases)([^A-Za-z_0-9]|$)|`|\(\(/ ||
		ENVIRON["programs"] ~ /(^|\n)[^\n]*\$/
	gsub(/\$\(/, "(", text) # the $ that opens a command substitution
	m = split(text, cw, "[ ;&|()<>=`]+")
	for (k = 1; k <= m; k++) {
		debug = debug || cw[k] ~ /[$*?[]|\{[^}]*(,|\.\.)/
		flags = flags " " cw[k]
		sub(/.*\//, "", cw[k])
		sets = sets || cw[k] ~ /^(export|declare|typeset|local|readonly|read|mapfile|readarray|getopts|let|eval|source|alias)$/
		calls[cw[k]] = 1
	}
	sets = sets || ENVIRON["programs"] ~ /(^|\n)\.(\n|$)/ || calls["printf"] && flags ~ / -v/ ||
		calls["wait"] && flags ~ / -[A-Za-z]*p/ || calls["compgen"] && flags ~ / -[A-Za-z]*V/
	debug = debug || sets || calls["."] || calls["env"] ||
		(calls["set"] || calls["sh"] || calls["bash"] || calls["dash"]) && flags ~ / -[A-Za-z]*a/
	# whether the call is short enough for the loops below, each of which reads its text again from the
	# start at each step: a longer one is read as the most that it may do
	short = length(ENVIRON["call"]) < 16384
	# what may give the name of a program another meaning, where a printer of that name is renamed():
	# defined[], each name that a () follows in the words of the call, which defines a function of that
	# name; and redefines_any, where it may be any name: the call runs alias or the keyword function, the
	# remote command of an ssh included, as renames counts them, so the word function in a program text or
	# an operand is neither, or it names BASH_ALIASES, or it defines a word that the reader looks past to
	# the command it leads into, so no command holds that name as its program. There the () opens a body,
	# where a call of that name in a program text, as exec() in one of python, does not
	redefines_any = ENVIRON["renames"] > 0 || ENVIRON["words"] ~ /BASH_ALIASES/
	n = split(ENVIRON["words"], defs, / ?[(] ?[)]/)
	for (i = 1; i < n; i++) {
		def = defs[i]
		sub(/.*[ ;&|(){}`]/, "", def)
		defined[def]
		sub(/.*\//, "", def)
		if (def ~ /^(builtin|command|exec|eval|nohup|sudo|env|time|timeout|setsid|nice|taskset|setpriv|xargs|ip|ssh|lunatik-host|(ba|da)?sh|lua[0-9.]*)$/ &&
			defs[i + 1] ~ /^ ?([{(#]|\[\[|(if|for|while|until|case|select)[^A-Za-z0-9_])/)
			redefines_any = 1
	}
	# the call as the tests for a $ before a quote read it, which may spell a name that calls does not
	# hold. An IFS of blanks that opens a command, as a script sets it, spells no name, so it is left out
	dollared = ENVIRON["call"]
	while (short && match(dollared, /(^|(^|[^\\])[\n;&])[ \t]*IFS=\$\047(\\[nt]| )*\047([ \t\n;&]|$)/)) {
		part = substr(dollared, RSTART, RLENGTH)
		sub(/\$\047(\\[nt]| )*\047/, "", part)
		dollared = substr(dollared, 1, RSTART - 1) part substr(dollared, RSTART + RLENGTH)
	}
	# the programs and the words of the shell that set no variable but those of ran and the one of a
	# for, turn on no option of the shell but by a set, and run no text of their words in it
	still = "^(cd|pwd|echo|true|false|:|kill|set|for|while|until|if|fi|done|\\}|" \
		"(.*/)?(ls|cat|head|tail|wc|sort|uniq|cut|tr|nl|grep|egrep|fgrep|jq|sed|awk|find|git|gh|ps|tee|" \
		"mkdir|rm|cp|mv|touch|make|date|dd|od|xxd|strings|hexdump|base64|fold|column|pr|expand|sleep|pgrep))$"
	# whether a command of the call may give node its NODE_OPTIONS by a name that calls does not hold:
	# one that exports a name it may compute, one that runs a file or a text, or a program that a
	# variable names, read as programs lists them, since the let of a program text of node sets none;
	# an alias or a ~, which may name one of these; a text of the history, which fc or an expansion of
	# it runs; a shell that starts with -a or -H; or a set or a shopt that may turn on allexport, by an
	# option that it computes too, where the -a of any command counts as that of a set unless
	# plainsets() says otherwise. A computed option is read twice: as commands.sh splits the words,
	# since a quoted separator or the & of a redirection ends no set, and as text, for a set in a word
	# that commands.sh reads as no command. The match on the text reads a newline as a blank, since one
	# inside a quote ends no set, so a set of literal words that a newline ends is put aside first,
	# where no $ before a quote may spell a set. A newline past a backslash joins two words or, past an
	# escaped backslash and in a comment, ends one, so a \001 stands for each and is read as either, and
	# a call that also holds a $ before a quote is read as one that spells a set there, where an
	# expansion follows in the same command
	rest = dollared
	while (short && rest !~ /\$["\047]/ && sub(/(^|[ \t\n;\047"])set([ \t]+[A-Za-z0-9_.,:=@%\/+-]+)+[ \t]*\n/, " ", rest))
		;
	gsub(/\\\n/, "\001", rest)
	rest = rest " ; " (rest ~ /\$\001*["\047]/ ? ENVIRON["words"] : "")
	gsub(/[ \t\n]+/, " ", rest)
	joined = rest ~ /\001/ && rest ~ /\$\001*["\047][^;&|]*[$`*?[{]/
	gsub(/[\\"\047]/, "", rest)
	exports = joined || ENVIRON["programs"] ~ /(^|\n)([^\n]*\$[^\n]*|~[^\n\/]*|alias|export|declare|typeset|local|eval|source|trap|fc|\.)(\n|$)/ ||
		ENVIRON["words"] ~ /BASH_ALIASES/ || calls["allexport"] || calls["histexpand"] || calls["shopt"] ||
		ENVIRON["setwords"] ~ /(^|[\n\037\/])(set|(ba|da|a|k|mk|z)?sh)(\037[^\n]*)?\037(-[A-Za-z]*[aH]|~[^\n\037\/]*([\n\037]|$))/ ||
		calls["set"] && flags ~ / -[A-Za-z]*a/ && !plainsets() ||
		rest ~ /(^|[^A-Za-z0-9_])s\001*e\001*t[ \t\001][^;&|\n]*[$`*?[{]/ || ENVIRON["setwords"] ~ /(^|[\n\037])set\037([^\n]*([$`*?[{(]|\037~)|~)/
	# whether the variable of a for, or of the assignments the call opens with, holds their words
	# alone, as bound() reads it: where the call sets no variable by a name it may compute, as sets
	# says, nor through a ${! or a trap, which may run before any command, nor by a select, nor an IFS
	# the words of the variable split at; and runs no other shell and no ssh, whose for need not end
	# in this shell and whose variables are their own, no substitution, whose lines follow a for that
	# bash never ends, and holds no () nor function that defines a function, whose body runs where it
	# is called, past the for or inside another. Arithmetic and a coproc assign a number, which only a
	# pattern of digits names
	loops = !sets && !calls["bash"] && !calls["sh"] && !calls["dash"] && !calls["ssh"] && !calls["trap"] &&
		!calls["select"] && !calls["function"] && !calls["IFS"] &&
		ENVIRON["call"] !~ /\$\(|`|[<>]\(|\$\{!|\([ \t]*\)/
	if (loops)
		opening()
	# whether numbers() may leave a word of a program of rows unread: where each command of the call is
	# one of still, a program or a builtin that sets no variable but those of ran and changes no
	# program that a name runs, and no shell reads a text, which has variables of its own. An
	# assignment is no command here, so no word names the variables that split a word, find a program
	# or change what an option takes. A test evaluates the subscript of its -v, so it is not listed.
	# Each ( is one of a $(, since any other may define a function or open arithmetic, which assigns by
	# a name it may compute, as the subscript of a [ does and an expansion ${ of any form but ${name},
	# whose quotes the reader may pair in another way than bash too. An xargs writes over the words of
	# its command. Nor does the call hold a backslash or a $ before a single quote, which may spell any
	# of these, nor a control character, which the reader may take as a letter of a name. The reader
	# drops the word that bash keeps beside some redirections, as the 5 of 5&>x and the n=1 of >&-n=1,
	# so each one is a > or a >> of a plain file, or of the descriptor 1 or 2, that stands apart. Each
	# set opens the call, since a later one may stand in a quote or have words that end past it, and
	# turns on or off the options listed alone, since history expansion, as -H, runs a command that no
	# word spells
	rest = ENVIRON["call"]
	for (nsets = 0; short && sub(/^[ \t\n]*set([ \t]+[-+]([eufx]+|[eufx]*o[ \t]+(pipefail|errexit|nounset|noglob|xtrace)))+[ \t]*(;|\n|&&)/, "", rest); nsets++)
		;
	while (short && sub(/(^|[ \t\n])[12]?(>>?[ \t]*[A-Za-z0-9_.\/][A-Za-z0-9_.\/-]*|>&[12])([ \t\n;|)]|$)/, " ", rest))
		;
	gsub(/\$\{[A-Za-z_0-9]+\}/, "", rest)
	numbered = short && !exports && !calls["bash"] && !calls["sh"] && !calls["dash"] && !calls["ssh"] &&
		!calls["xargs"] && !calls["parallel"] && ENVIRON["control"] == "false" &&
		ENVIRON["words"] !~ /(^|[^A-Za-z0-9_])(IFS|PATH|BASH_CMDS|BASH_ALIASES|posix|POSIXLY_CORRECT|_POSIX2_VERSION)([^A-Za-z0-9_]|$)/ &&
		rest !~ /[<>\\[]|\$\047|\$\{|(^|[^$])\(/
	# whether the call may turn on an option that changes what a glob reaches, as nocaseglob, globstar,
	# dotglob or extglob: it holds shopt, BASHOPTS or a set -o, but not a cluster of set, as set -euo
	# pipefail, or gives a shell a -O or a +O
	globopts = calls["shopt"] || calls["BASHOPTS"] || calls["set"] && flags ~ / -o( |$)/ ||
		(calls["sh"] || calls["bash"]) && flags ~ / [-+][A-Za-z]*O/
	# the commands that bring no file into a directory but the text they read or print, so a glob
	# that another command of the call holds matches as the call runs what it matched as the hook
	# read it, where every other command is one of them or an assignment alone; others counts the rest
	idle = "^(cd|pushd|popd|set|export|ls|pwd|echo|printf|test|\\[|true|false|:|cat|head|tail|wc|sort|uniq|cut|tr|nl|grep|egrep|fgrep|jq)$"
	m = split(ENVIRON["programs"], cw, "\n")
	for (k = 1; k <= m; k++) {
		numbered = numbered && (cw[k] == "" || cw[k] ~ still) && (cw[k] != "set" || --nsets >= 0)
		if (cw[k] !~ /^[A-Za-z_][A-Za-z_0-9]*(\[.*\])?\+?=/ && cw[k] != "") {
			sub(/.*\//, "", cw[k])
			others += cw[k] !~ idle
		}
	}
	n = split(ENVIRON["patterns"], glob, "\n")
	for (p = 1; p <= n; p++) {
		anywhere[p] = index(glob[p], "/") > 0
		re[p] = anywhere[p] ? regex(glob[p]) : "^" regex(tolower(glob[p])) "$"
		fixed[p] = glob[p] # its text before the first * or ?, past a leading ~
		sub(/^~/, "", fixed[p])
		sub(/[*?].*/, "", fixed[p])
		homed[p] = glob[p] ~ /^~\// ? tolower(home fixed[p]) : "" # that text in the home of the session
	}
	hosts = regex(ENVIRON["hosts"])
	# whether an env of the call takes, past its options, a -S that the reader reads as GNU env does,
	# as the words of the command that env runs, where the env of uutils 0.12 reads it as the value of
	# an option and runs no command, so it prints the environment: an abbreviation of --split-string,
	# which clap infers, and a cluster of flags before an S, but the -S, the -vS and the -vvS that it
	# splits, as its process_all_string_arguments reads them
	split_env = ENVIRON["words"] ~ ("(^|[ ;&|(])([^ ;&|()]*/)?env( (-[0iv]*[uCaf]|--[ucaf][-a-z0-9]*) [^ ;&|()]+| -[^ ;&|()]*)* " \
		"(--s(p(l(i(t(-(s(t(r(i(n)?)?)?)?)?)?)?)?)?)?([ =]|$)|-[0iv]*[0i][0iv]*S|-vvvv*S)")
}
# the path <path> as canon() of commands.sh reads it, a relative one read under /
function logical(path) {
	return path ~ /^\// ? canon(path) : substr(canon("/" path), 2)
}
# whether the path <path> names a secret file, as it stands or as logical() reads it
function secret(path) {
	return matched(path) || matched(logical(path))
}
# whether the path <path> matches a pattern
function matched(path,   p, last) {
	last = tolower(path)
	sub(/.*\//, "", last)
	for (p = 1; p <= n; p++)
		if (anywhere[p] ? path ~ re[p] : last ~ re[p])
			return 1
	return 0
}
# whether the word <w> holds an expansion, which may put any text into it, a / and a .. too: a $, a
# backquote, or a brace. A brace is left as text only where each brace of the word is a name alone,
# as {owner}, and the word holds no , and no .., since bash expands only a brace that holds one of
# them, as gh api repos/{owner}/{repo} shows. The \N{...} of a python text names any character, as
# \N{SOLIDUS} names a /
function expands(w,   b) {
	b = w
	gsub(/\{[A-Za-z_]+\}/, "", b) # the braces that are a name alone
	return w ~ /[$`]/ || program ~ /^(python|pypy)/ && w ~ /\\N[{]/ || index(w, "{") && (index(b, "{") || w ~ /,|\.\./)
}
# the secret file the word <w> names, or nothing. A word that holds /proc/ and a component environ
# names one. Where closed says the word is an operand of a printer, the variables alone that bound()
# reads, $f or ${f}, which the word holds, name the files that the words of their fors or of their
# assignments name in their places, one variable at a time, as holding() reads them, but past a
# program that the reader does not know, which may run it as env; and a word that expands() names one
# too, since the expansion may reach any file, and so does a word that holds a glob, as globs reads
# it, where matches() cannot read the files it matches or one of them names one, as literal() reads
# it, or where it matches none and is a secret path as it stands, which the program then opens
function named(w, closed,   k, path) {
	if (w ~ /\/proc\// && w ~ /\/environ([^A-Za-z0-9_]|$)/)
		return w
	if (closed && !unknown && holding(w))
		return through(w, 0)
	if (closed && expands(w))
		return w
	if (closed && w ~ globs) {
		if ((k = matches(w)) < 0 || !k && (secret(w) || w !~ /^[\/~]/ && secret(dir "/" w)))
			return w
		for (; k > 0; k--)
			if ((path = literal(M[k])) != "")
				return path
	}
	return literal(w)
}
# opens the level of the for that W holds, which its done closes: its variable holds there the words
# past its in, each read as named() reads a word, where loops says so of the call, spoiled() does not say so
# of the name, the name is none that bash sets as it runs, as ran lists them, and no word expands,
# as for f in $f does, which named() would read through bound() again
function bind(   i, known) {
	LN[++level] = W[2]
	known = loops && W[3] == "in" && nw > 3 && W[2] ~ /^[A-Za-z_][A-Za-z_0-9]*$/ && W[2] !~ ran && !spoiled(W[2])
	for (i = 4; i <= nw; i++) {
		known = known && !expands(W[i])
		LW[level, i - 3] = W[i]
	}
	LC[level] = nw - 3
	LK[level] = known
}
# closes the innermost level: past it, its variable holds the last word its for set, so the words of
# an outer for of the same name do not stand for it
function unbind(   k) {
	for (k = level - 1; k > 0; k--)
		LK[k] = LK[k] && LN[k] != LN[level]
	level--
}
# the level of the innermost for open that sets the variable the word <w> expands alone, where that
# for holds its words, or 0; where no for open sets it, the = and the name under which opening()
# keeps the words its assignments give it, or 0
function bound(w,   k) {
	gsub(/[${}]/, "", w)
	for (k = level; k > 0; k--)
		if (LN[k] == w)
			return LK[k] ? k : 0
	return ("=" w) in LC ? "=" w : 0
}
# the level, or the = and the name, under which bound() reads the first variable alone that the word
# <w> holds, $f or ${f}, or 0 where it holds none or bound() reads none, as a $f of a name that no
# for or assignment gives a value. Its place in the word stays in RSTART and RLENGTH. A $ that no
# variable alone of the word takes, as a ${f:-x} or a $1, stays in the word, which expands() reads
function holding(w) {
	return match(w, /\$(\{[A-Za-z_][A-Za-z_0-9]*\}|[A-Za-z_][A-Za-z_0-9]*)/) ? bound(substr(w, RSTART, RLENGTH)) : 0
}
# the jth word of the level or the assignments <k>, as it stands where a variable is: the quotes of an
# assigned value aside, which the plain characters of a value hold none of inside
function spelled(k, j,   v) {
	v = LW[k, j]
	gsub(/["\047]/, "", v)
	return v
}
# the secret file, or 1, or nothing, where the reading <mode> says the word <w> names what a program
# must not read: 0 for the secret file that an operand of a printer names, as named() reads it, 1
# for the directory that a recursive search reads whole, as reachable() says it may hold one, and 2
# for the file of a jq, as hostsfile() says it may be one that holds a token. A word that holds a
# variable alone that holding() reads is read with each of its words in its place, one variable at a
# time, and any other is read as it stands, where expands() and, past a variable, a glob make it any
# file
function through(w, mode,   k, j, head, tail, r) {
	if (!unknown && (k = holding(w))) {
		head = substr(w, 1, RSTART - 1)
		tail = substr(w, RSTART + RLENGTH)
		for (j = 1; j <= LC[k]; j++)
			if ((r = through(head spelled(k, j) tail, mode)) != "")
				return r
		return ""
	}
	if (mode == 0)
		return named(w, 1)
	return (mode == 2 ? hostsfile(w) : w ~ globs || expands(w) || reachable(w)) ? 1 : ""
}
# whether a word of the call may give the variable <name> a value beside the words of its for: one
# that assigns it, as assigning() counts them, and a for that bash may read as no keyword, as after
# sudo or an assignment, or in a quote, so that the words of the call hold more fors of the name
# than its text holds where a command starts
function spoiled(name,   t, n) {
	if (assigning(name, ""))
		return 1
	# command_words adds the call once more past a redirection or a %, which would count a for twice,
	# so the call drops its quotes and backslashes here; but where a $ opens a quote, only the commands
	# that command_words adds show a for that the quote holds
	t = ENVIRON["call"]
	if (t ~ /\$["\047]/)
		t = ENVIRON["words"]
	else {
		gsub(/\\\n/, "", t)
		gsub(/[\\"\047]/, "", t)
		gsub(/[ \t\n\r\f\v]+/, " ", t)
	}
	n = gsub("(^|[ ;&|(){}])for " name " in([ ;]|$)", "", t)
	t = ENVIRON["call"]
	return n != gsub("(^|[\n;&|(){}]|(^|[\n;&|(){} \t])(do|then|else|elif|if|while|until|time|!)[ \t])[ \t]*for[ \t\n]+" \
		name "[ \t\n]+in([ \t\n;]|$)", "", t)
}
# the number of the places of the call that may assign the variable <name>, as name=, name+=, name[
# and the ${name:= of a default do, read in its text past its line continuations, which bash joins,
# where a quote or a backslash in the name leaves a word no assignment; where k is given, each that
# assigns a word of plain characters alone, which bash assigns as it stands, in one pair of quotes or
# bare, puts that word into LW[k, ...], quotes and all, which literal() reads past, and counts in LC[k]
function assigning(name, k,   t, n, v) {
	t = ENVIRON["call"]
	gsub(/\\\n/, "", t)
	while (match(t, "(^|[^A-Za-z0-9_$])" name "(\\[|\\+?=|:=)")) {
		n++
		v = substr(t, RSTART + RLENGTH)
		if (k != "" && substr(t, RSTART + RLENGTH - 2, 2) ~ /[A-Za-z0-9_]=/ && match(v, "^(" word ")([ \t\n;&|)]|$)")) {
			LW[k, ++LC[k]] = substr(v, 1, RLENGTH)
			sub(/[ \t\n;&|)]$/, "", LW[k, LC[k]])
		}
		t = v
	}
	return n
}
# reads the statements that the call opens with, each a run of assignments alone ended by a ; or a
# newline, which run in this shell before any condition or subshell, so that a variable
# they assign holds from there on a word that some assignment of the call gives it: opening() keeps
# those words under the = and its name, where the name is none that bash sets as it runs, as ran
# lists them, no for of the name stands in the words of the call, and each place that may assign it,
# as assigning() reads them, assigns a word of plain characters. A run that a command follows is no
# statement, as F=a cat $F, which sets F for cat alone and expands it before. A && may end a run of
# assignments, as F=a && cat $F does, since the assignment runs first and succeeds, but not where
# the call holds a & that is no part of a &&, a >&, a &> or a |&, which may run the list in a
# subshell. A command of plain words with no = may stand among them, as cd <dir>; F=a; cat $F does:
# it expands nothing, so it reads no variable before it is assigned, and it backgrounds nothing. It
# holds no word that opens a compound, which the loop stops at, and a case, a group and a function,
# which no plain word opens, hold a ), a { or a ( before their first command, so no statement the
# loop keeps is a part of a body, and each runs where it stands or nothing runs
function opening(   a, c, amp, run, stmt, rest, n, i, m, name, part, seen) {
	a = "[A-Za-z_][A-Za-z_0-9]*=(" word ")"
	c = "[A-Za-z0-9._~/+@%:,*?-]+"
	rest = ENVIRON["call"]
	amp = rest ~ /(^|[^&>|])&([^&>]|$)/ ? "" : "|&&"
	while (match(rest, "^[ \t\n]*((" a "[ \t]+)*" a "[ \t]*(;|\n" amp ")|" c "([ \t]+" c ")*[ \t]*(;|\n))")) {
		stmt = substr(rest, 1, RLENGTH)
		if (stmt ~ "(^|[ \t\n])(if|for|while|until|select)([ \t;\n]|$)")
			break
		run = run stmt
		rest = substr(rest, RLENGTH + 1)
	}
	n = split(run, part, /[ \t\n;&]+/)
	for (i = 1; i <= n; i++) {
		name = substr(part[i], 1, index(part[i], "=") - 1)
		if (name == "" || name in seen || name ~ ran || ENVIRON["words"] ~ ("(^|[^A-Za-z0-9_])for " name "([^A-Za-z0-9_]|$)"))
			continue
		seen[name] = 1
		m = assigning(name, "=" name)
		if (m != LC["=" name])
			delete LC["=" name]
	}
}
# the program text <w> with each escape that spells a character by its code undone, as \x74, \164,
# \u0074, \u{74} and \U00000074 spell a t, and, for node, <node>, with each backslash gone that it
# drops before a letter. A character past ASCII becomes a -, so the path that holds it stays
# whole, but an octal escape of python past \377 is the byte that b"..." makes of it. any()
# reads each word of python and node so, since literal() alone finds no name that an escape spells. A
# backslash before a newline, a carriage return or both joins the two parts of a string, and
# commands.sh gives that newline as a blank and that return as an r. Unread: \N{...}, which
# expands() reads
function unescaped(w, node,   out, e, base, v, k) {
	gsub(/\\( |\342\200\250|\342\200\251)/, "", w) # U+2028 and U+2029 end a line of node too
	if (ENVIRON["control"] != "false")
		gsub(/\\r ?/, "", w)
	while (match(w, /\\([0-7][0-7]?[0-7]?|x[0-9A-Fa-f][0-9A-Fa-f]|u[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]|u[{][0-9A-Fa-f]+[}]|U000[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f])/)) {
		e = substr(w, RSTART + 1, RLENGTH - 1)
		base = e ~ /^[0-7]/ ? 8 : 16
		if (node && e ~ /^[4-7]..$/) { # node ends an octal escape at \377
			e = substr(e, 1, 2)
			RLENGTH--
		}
		if (base == 16)
			e = substr(e, 2)
		gsub(/[{}]/, "", e)
		v = 0
		for (k = 1; k <= length(e); k++)
			v = v * base + index("0123456789abcdef", tolower(substr(e, k, 1))) - 1
		if (base == 8 && v > 255)
			v = v % 256 > 32 ? v % 256 : 128
		out = out substr(w, 1, RSTART - 1) (v > 127 ? "-" : v > 0 ? sprintf("%c", v) : " ")
		w = substr(w, RSTART + RLENGTH)
	}
	w = out w
	while (node && match(w, /\\[^bfnrtv\n]/))
		w = substr(w, 1, RSTART - 1) substr(w, RSTART + 1)
	return w
}
# the program text <w> with the string literals that stand side by side read as one, as python joins
# them with or without a +, and node with one: the closing quote, the blanks, the +, the prefix of
# the next literal, as b or r, and its opening quote are dropped. any() reads each word of both so,
# past unescaped(), since literal() alone finds no name that parts spell, and reads the text of
# unescaped() too: a newline that ends a statement is a blank here, so a whole name that ends one
# line is joined to a string that opens the next. Unread here: a name put together otherwise, as by
# a variable, a join, a % or a format, or from literals that a parenthesis or a comment parts
function concatenated(w) {
	gsub(/["\047`] *([+] *)?[bBfFrRuU]*["\047`]/, "", w)
	return w
}
# the secret file the word <w> names, read against dir when relative, or nothing: a path is a run of
# the characters a path holds, so an argument, an option value and a string of code each give theirs
function literal(w,   k, part, path) {
	gsub(/[^A-Za-z0-9._~\/+@%:-]+/, " ", w)
	k = split(w, part, " ")
	for (; k > 0; k--) {
		path = part[k]
		if (secret(path) || path !~ /^[\/~]/ && secret(dir "/" path))
			return path
	}
	return ""
}
# whether a / stands inside an extended glob of the word <w>, between its @(, +(, !(, *( or ?( and
# its ). bash 5.3 matches no / there, but the guard does not read how another release splits it
function slashed(w,   i, c, depth) {
	for (i = 1; i <= length(w); i++) {
		c = substr(w, i, 1)
		if (c == "(" && (depth || i > 1 && index("@+!*?", substr(w, i - 1, 1))))
			depth++
		else if (c == ")" && depth)
			depth--
		else if (c == "/" && depth)
			return 1
	}
	return 0
}
# the word <s> in single quotes, which sh reads back as it stands
function quote(s,   n, part, i, out) {
	n = split(s, part, "\047")
	out = "\047" part[1]
	for (i = 2; i <= n; i++)
		out = out "\047\\\047\047" part[i]
	return out "\047"
}
# the number of the files the glob <w> matches where the command runs, each into M[], as globbed()
# reads them, a ~ before a / read as the home of the session, or -1 where the guard cannot read them:
# where a command of the call other than this one, as others counts them, may bring a file into a
# directory, or run the glob elsewhere, as ssh does, before bash expands it; where globopts says an
# option of the call may change it; where it holds a [, which a quote may have made a character
# alone, or a ( or a **, which bash reads as an extended glob or as globstar does where the session
# turned either on; where it opens with the ~ of another home; where it is relative and the place of
# the command is unknown, or a CDPATH may have moved a cd; or where globbed() gives none, or does not
# end in 5 seconds, since a hook that runs past its timeout lets the call through
function matches(w,   cmd, k, line, count) {
	if (globopts || others > (program !~ idle) || w ~ /[[(]|\*\*|^~[^\/]/)
		return -1
	if (w ~ /^~/)
		w = home substr(w, 2)
	else if (w !~ /^\// && (place == "" || ENVIRON["CDPATH"] != ""))
		return -1
	cmd = "timeout 5 bash -c \047eval \"$GLOBBED\" && globbed \"$@\"\047 _ " quote(w ~ /^\// ? "" : place) " " quote(w) " 2> /dev/null"
	count = -1
	if ((cmd | getline line) > 0 && line ~ /^[0-9]+$/) {
		count = line + 0
		for (k = 1; k <= count; k++)
			if ((cmd | getline M[k]) <= 0)
				count = -1
	}
	close(cmd)
	return count
}
# whether a whole read of the directory <path>, read against dir when relative, a ~ as the home of
# the session and the ~ of another user as /, may reach a file that a pattern with a / names: some
# part of it that opens at a / leads to or into the fixed start of the pattern, or, for a pattern
# under a ~, the path leads to that start in the home of the session, each read with no case
function reachable(path,   p, f, r, i) {
	if (path ~ /^~(\/|$)/)
		path = home substr(path, 2)
	else if (path ~ /^~/)
		path = "/" substr(path, index(path "/", "/") + 1)
	else if (path !~ /^\//)
		path = dir "/" path
	path = tolower(canon(path ~ /^\// ? path : "/" path))
	for (p = 1; p <= n; p++)
		if (anywhere[p]) {
			if (homed[p] != "" && index(homed[p], path) == 1)
				return 1
			f = tolower(fixed[p] ~ /^\// ? fixed[p] : "/" fixed[p])
			for (i = 1; i <= length(path); i++)
				if (substr(path, i, 1) == "/" && (index(f, r = substr(path, i)) == 1 || index(r, f) == 1))
					return 1
		}
	return 0
}
# the directory or the file a recursive search reads whole that reachable() says may reach a secret
# file, or nothing: each operand past its pattern, each file a glob of it matches where the command
# runs, and the directory it runs in where it names none but globs that match no file, which a shell
# with nullglob on drops. An operand that expands, but for the variables that through() reads, may be
# any directory, and an empty one stands for the directory it runs in
function recursion(   i, k, none, ended) {
	none = 1
	for (i = 2; i <= nw; i++)
		if (!ended && W[i] == "--" && !(i in aside))
			ended = 1
		else if (!(i in skip) && !(i in aside) && (ended || W[i] !~ /^-./)) {
			k = W[i] ~ globs ? matches(W[i]) : 0
			none = none && W[i] ~ globs && !k
			if (W[i] !~ globs && through(W[i], 1) != "")
				return W[i] == "" ? dir "/" : W[i]
			for (; k > 0; k--)
				if (reachable(M[k]))
					return M[k]
		}
	return none && reachable(dir) ? dir : ""
}
# whether the word W[i] of python or node is its program text: the value of the -c, -e or -p that
# ends its options. Only the options of one letter that take no value, and the -W and -X of python with
# theirs, may stand before it: past the -m of a module, the - of the standard input or a script it is
# an operand, and a module that another option loads may run any call of the text. node reads its
# options past the text too, and in NODE_OPTIONS, which exports says the call may set by another name
function code(i,   k) {
	for (k = 2; k < nw && W[k] ~ /^-([BEIOPRSbdiqsuvx]+|[WX].+)$/; k++)
		;
	return i == k + 1 && (W[k] ~ /^-[BEIOPRSbdiqsuvx]*c$/ ||
		W[k] ~ /^-(p?e|p)$/ && W[i + 1] !~ /^-(-.|[^-])/ && !calls["NODE_OPTIONS"] && !exports)
}
# whether the program text <w> may run a shell, or read a file whose name literal() does not find
# in it. It holds a character past ASCII, since python reads a full-width letter in a name as the
# plain one, or \N{...}, which names a character. It holds a name that runs lists, also where
# unescaped() reads it, or Function, which node runs a string with. It is a text of node, <node>,
# that keyed() reads as reaching a member by a name that it does not write out. It loads a module
# that known does not list, or one of node but fs, or takes a name from json, from sys or from a
# module that anything but spaces parts from its from or its import. Or it names fs, process or sys, but
# for a member that members lists, an opener of fs, or the declaration that gives fs its module
# and nothing more. Or it names module, or a private name, by which a module gives another. Or it
# hands an opener anything but one whole string, the descriptor 0, or a variable that the text
# sets to one whole string and names nowhere else but in an opener. Any other operand may come
# from the standard input, from an argument or from parts that the text joins. Unread: a name that
# a text puts together as concatenated() does not read, and hands to a call that neither runs nor
# opener lists, as type(license) of python takes the names of the files it reads
function computed(w, node,   rest, name, names, plain) {
	split("", names)
	# \N{ is read before tolower(), since \n is a newline
	if (w ~ /[^\t\n -~]/ || w ~ /(^|[^A-Za-z0-9_])Function([^A-Za-z0-9_]|$)/ || w ~ /\\N[{]/ ||
	    node && keyed(w))
		return 1
	plain = tolower(unescaped(w, node))
	w = tolower(w)
	rest = "(^|[^a-z0-9_])(from +(json|sys) +import|_[a-z])"
	if (w ~ runs || plain ~ runs || w ~ rest || plain ~ rest)
		return 1
	gsub("(^|[^a-z0-9_])from +" known " +import([^a-z0-9_]|$)", " ", w)
	if (w ~ /(^|[^a-z0-9_.])from[\t \\]/)
		return 1
	while (match(w, "(^|[^a-z0-9_])import +" known "( *, *" known ")*")) {
		rest = substr(w, RSTART + RLENGTH)
		if (rest !~ /^( *;| +[a-z_]| *$)/ || rest ~ /^ +as /)
			return 1
		w = substr(w, 1, RSTART - 1) " " rest
	}
	if (w !~ ("(const|let|var) +fs *= *" required " *[^;, a-z_]"))
		gsub("(^|[^a-z0-9_])(const|let|var) +fs *= *" required, " ", w)
	gsub(required, " fs", w)
	# a member goes and the characters beside it stay, as the + that joins it to a string
	while (match(w, "(^|[^a-z0-9_])(" members ")([^a-z0-9_]|$)")) {
		rest = substr(w, RSTART, RLENGTH)
		sub(members, " ", rest)
		w = substr(w, 1, RSTART - 1) rest substr(w, RSTART + RLENGTH)
	}
	while (match(w, "(^|[^a-z0-9_])fs *[.] *" opener " *[(]")) {
		rest = substr(w, RSTART, RLENGTH)
		sub(/^.*[.] */, " ", rest)
		w = substr(w, 1, RSTART - 1) rest substr(w, RSTART + RLENGTH)
	}
	if (w ~ /(^|[^a-z0-9_])(import|require|module|fs|process|sys)([^a-z0-9_]|$)/)
		return 1
	while (match(w, opener)) {
		rest = substr(w, RSTART + RLENGTH)
		w = substr(w, 1, RSTART - 1)
		sub(/^ *[(] */, "", rest)
		if (match(rest, /^[a-z_][a-z0-9_]* *[,)]/)) {
			name = substr(rest, 1, RLENGTH - 1)
			sub(/ +$/, "", name)
			names[name] = 1
		}
		else if (!match(rest, "^(" string "|0) *[,)]"))
			return 1
		w = w " " substr(rest, RLENGTH + 1)
	}
	for (name in names) {
		if (!match(w, "(^|[^a-z0-9_.])" name " *= *" string))
			return 1
		rest = substr(w, RSTART + RLENGTH)
		if (rest !~ /^ *(;|$|[a-z_])/ || rest ~ /^ *((if|or|and|in|is|not|for)([^a-z0-9_]|$)|[a-z]+["\047])/)
			return 1
		w = substr(w, 1, RSTART - 1) " " rest
		if (w ~ ("(^|[^a-z0-9_])" name "([^a-z0-9_]|$)"))
			return 1
	}
	return 0
}
# whether the program text <w> of node may reach a member by a name that it does not write out: by a
# key in brackets, after a value or before a :, that is no number and no whole string, or by a quoted
# key with a backslash, which node drops before most letters. A [ that no value stands before opens
# an array, but where a comment may part it from a value. So does a [ past a word that node reserves
# and that is no value, where no . or # makes it the name of a property, past the of of a for whose
# pattern nests no other, and past a let that opens a declaration, as declared() reads it. A let
# before in or instanceof is a name
function keyed(w,   out, at, reserved, loop) {
	reserved = "const|var|return|typeof|void|case|in|new|delete|throw"
	if (w ~ /\\[^"\047]*["\047][ \t\n]*(:|\/[*\/])/ || w ~ ("\\.[ \t\n]*(let|" reserved ")[ \t\n]*[[]"))
		return 1
	# each string becomes one value, \001 or, where it holds a backslash, \002, as node pairs the
	# quotes from the left. That stops at a comment, a regular expression or a template, where a quote
	# may stand for itself
	while (match(w, /["\047\/`]|<!--|-->|#!/)) {
		at = RSTART
		if (!match(substr(w, at), /^("([^"\\]|\\.)*"|\047([^\047\\]|\\.)*\047)/))
			break
		out = out substr(w, 1, at - 1) (index(substr(w, at, RLENGTH), "\\") ? "\002" : "\001")
		w = substr(w, at + RLENGTH)
	}
	w = out w
	gsub(/let[ \t\n]+in(stanceof)?[ \t\n]/, "let 0 in ", w)
	gsub(/\[[ \t\n]*([0-9]+|\001)[ \t\n]*\]/, "0 ", w) # the blank keeps a word that follows apart
	loop = "for[ \t\n]*(await[ \t\n]*)?[(][ \t\n]*(const|let|var)([ \t\n]+[A-Za-z0-9_$]+[ \t\n]+|[ \t\n,]*[[{][A-Za-z0-9_$ \t\n,:.\001]*[]}][ \t\n]*)of"
	while (match(w, "(^|[^A-Za-z0-9_$.#])(" reserved "|" loop ")[ \t\n]*[[]"))
		w = substr(w, 1, RSTART + RLENGTH - 2) ",[" substr(w, RSTART + RLENGTH)
	out = ""
	while (match(w, /(^|[^A-Za-z0-9_$])let[ \t\n]*\[/)) {
		at = RSTART + RLENGTH - 1
		out = out substr(w, 1, at - 1)
		if (!declared(out))
			return 1
		out = out ",["
		w = substr(w, at + 1)
	}
	w = out w
	return w ~ /[^ \t\n(,=:;!&|?+*{<>^~%[-][ \t\n]*\[/ || w ~ /\][ \t\n]*:/ || w ~ /\[/ && w ~ /\/[*\/]|<!--|-->|#!/
}
# whether the let that ends the text <w>, and that a [ follows, opens a declaration. It may be a
# variable, or a member of the global object, and node reads let [ as a declaration only where a
# statement starts: at the start of the text, past a { of no template, past a }, past a ; of no for,
# past the ( of a for, or on a line of its own past a value. A blank stands for that newline
function declared(w,   before) {
	before = w
	sub(/[ \t\n]*let[ \t\n]*$/, "", before)
	if (before ~ /(^|[^$])\{$|[\001\002})\]]$/ || before == "")
		return 1
	if (before ~ /;$/)
		return before !~ /(^|[^A-Za-z0-9_$])for[ \t\n]*(await[ \t\n]*)?\(/
	if (before ~ /(^|[^A-Za-z0-9_$.# \t\n]|[^.# \t\n][ \t\n]+)for[ \t\n]*(await[ \t\n]*)?\($/)
		return 1
	return before ~ /[A-Za-z0-9_$]$/ && before !~ /(^|[^A-Za-z0-9_$])(return|typeof|void|case|in|of|instanceof|new|delete|throw|else|do|default|extends|await|yield)$/
}
# whether the program takes the word W[i] as text, which it neither globs, hands to a shell nor
# changes the directory with: a word that commands.sh marks nothing in, of a program that the reader
# knows, that holds no $ that opens an expansion, no /proc/ and no {}, which find writes a file name
# over, and that is no secret path as it stands, in a call that names no xargs and no parallel,
# which write one over any string that their options name, and that holds no control character and
# no $ before a quote in dollared, which may spell a name that calls does not hold, but where a ), ] or ,
# that no name holds follows the quote, as past the "5$" of a program text.
# Then, for a dumper, each such word; for awk, a separator of -F in the word of its option; for grep,
# an --include= before a -- whose value is a glob of a suffix of a source or of a document, as *.md,
# quoted or not, since bash expands it only to words that open with --include=, which grep reads as
# that option; and for python and node, the program text that is not computed(), and an operand that
# holds no glob, no $ before a quote and between backquotes only a file name of a suffix, since a
# script may glob an operand or hand it to a shell. An option is no such operand, nor is the word past
# a -c, -e, -p, --eval or --print, which may be a program text that code() does not take. A program of
# no line here, as perl, ruby, rg or a pager, may do any of the three
function data(i,   w, rest, j, include) {
	w = rest = W[i]
	gsub(/`[^` ]*[.][A-Za-z0-9]+`/, "", rest)
	for (j = 2; j < i && W[j] != "--"; j++)
		;
	include = j == i && program ~ /grep$/ && w ~ /^--include=\*(\.[A-Za-z0-9]+)*\.(md|sh|lua|c|h|py|js)$/
	if (unknown || ENVIRON["control"] != "false" || dollared ~ /\$[\047"][^]),]/ || calls["xargs"] || calls["parallel"] || i in marked && !include || w ~ /\$[A-Za-z0-9_{(@*#?!$`-]/ || w ~ /\/proc\// || index(w, "{}") || secret(w))
		return 0
	if (program ~ ("^(" dumpers ")$"))
		return 1
	if (program ~ /awk$/)
		return w ~ /^(-F|--field-separator=)./
	if (program ~ /grep$/)
		return include
	return program ~ /^(python[0-9.]*|pypy[0-9.]*|node|nodejs)$/ &&
		(code(i) ? !computed(w, program ~ /^node/) : W[i - 1] !~ /^-([A-Za-z]*[cep]|-eval|-print)$/ && w !~ /^-/ && rest !~ /`/ && w !~ globs && w !~ /[{]|\$[\047"]/)
}
# marks in skip[] each word of a program of rows that the shell may write over and that numeric()
# reads as the value of an option that takes one: an option of the row of the program, spelled
# exactly, with the value in the next word or in its own, alone or last in a cluster of flags. The
# words are read in order, and the reading stops, so that any() reads each word from there, at a
# word that the shell may write over and that is no such value, and at a -- or an option of no row,
# as an abbreviation or a -5
function numbers(   i, w, v, row, apart, attached, bare) {
	split(rows[program], row, ":")
	apart = row[1] (row[3] == "" ? "" : "|--(" row[3] ")")
	attached = row[1] (row[3] == "" ? "" : "|--(" row[3] ")=")
	bare = row[2] (row[4] == "" ? "" : "|--(" row[4] ")")
	for (i = 2; i <= nw; i++) {
		w = W[i]
		if (w ~ ("^(" apart ")$"))
			v = W[++i]
		else if (match(w, "^(" attached ")"))
			v = substr(w, RLENGTH + 1)
		else if (i in marked || w !~ ("^(" bare ")$") && w ~ /^-./)
			return
		else
			continue
		if (i in marked) {
			if (!numeric(v))
				return
			skip[i] = 1
		}
	}
}
# whether the value <v> names no file, whatever it expands to: $$ or $!, the pids that pgrep prints
# for a plain pattern, or one variable, after a sign, that the call gives no value, with no name=,
# name+=, name[ or name:= in its words, past a - which opens an option as --pid=, and no for or
# select of it, and whose name bash does not set as it runs, as ran lists them, and reads as no
# credential, whose value the program would name in its error
function numeric(v,   name) {
	if (v ~ /^\$[$!]$/ || v ~ /^\$\(pgrep( -[fnox]+)* [A-Za-z0-9_.][A-Za-z0-9_.-]*\)$/)
		return 1
	if (v !~ /^[-+]?\$([A-Za-z_][A-Za-z_0-9]*|\{[A-Za-z_][A-Za-z_0-9]*\})$/)
		return 0
	name = v
	gsub(/[^A-Za-z_0-9]/, "", name)
	return name !~ ran && !credential(name) && ENVIRON["words"] !~ \
		("(^|[^A-Za-z0-9_$-])" name "(\\[|\\+?=|:=)|(^|[^A-Za-z0-9_])(for|select) " name "([^A-Za-z0-9_]|$)")
}
# whether each -a of the call is an option of a command that is no set: no set that commands.sh reads
# has one, and the call can run no set that commands.sh does not read. Outside its quotes it holds
# only plain characters, and no quoted string of it expands, so it has no assignment, no expansion, no
# redirection and no function, and no text is put together. And each command is one of still, node or
# python, but no for, which may assign a text that bash evaluates, as the subscript in a value of SECONDS.
# A text in quotes that eval or a shell runs is not plain either, and programs names neither of the two
function plainsets(   n, k, w) {
	for (k in calls)
		if (k ~ /^(eval|env|ssh|lunatik-host|lua.*|[a-z]*sh)$/)
			return 0
	n = split(ENVIRON["programs"], w, "\n")
	for (k = 1; k <= n; k++)
		if (w[k] == "for" || w[k] != "" && w[k] !~ still && w[k] !~ /^([^ ]*\/)?(node|nodejs|python[0-9.]*)$/)
			return 0
	return ENVIRON["call"] ~ /^([A-Za-z0-9_.,:@%\/+~*?;&| \t\n-]|\047[^\047]*\047|"[^"$`\\!]*")*$/ &&
		ENVIRON["setwords"] !~ /\037-[A-Za-z]*a/
}
# whether W[i] is one process substitution that the program reads as data, so that its command is
# judged on its own line alone: a dumper, grep or jq does, where a pager, awk, sed or an interpreter
# may run what it reads. It is not one where the program may open the names that the substitution
# prints, as with the --files0-from of sort, the --from of a grep that is ugrep, or under xargs or
# parallel; where the -f of a jq runs its text as a filter; where the shell may write another word
# into such an option, as a variable, a brace list or a glob that opens the word; where a ( or a )
# inside may mean two substitutions with a text between them; where a quote or a backslash before
# the <, or an escape in a $ quote, may make the < a plain character that opens no substitution; nor
# where a >&- may hide an option from the reader, as in 2>&---files0-from
function substituted(i,   k) {
	if (unknown || !(i in marked) || calls["xargs"] || calls["parallel"] || W[i] !~ /^[<>]\([^()]*\)$/ ||
		program !~ ("^(" dumpers "|[ef]?grep|jq|gojq|jaq)$") ||
		ENVIRON["call"] ~ /[<>]&[^0-9]|[\\"\047][<>]|\$\047[^\047]*\\/)
		return 0
	for (k = 2; k <= nw; k++)
		if (W[k] ~ /^--f/ || program ~ /^(jq|gojq|jaq)$/ && W[k] ~ /^-[A-Za-z]*f/ ||
			(k in marked) && W[k] !~ /^[<>]\([^()]*\)$/ && W[k] ~ /^[-{*?[@+!]|[$`]/)
			return 0
	return 1
}
# the secret file the words W[from..] name, the words skip[] marks aside, each read as named() reads
# it with closed, but a word that value[] marks, which assigned() reads, and one that data() takes as
# text or substituted() as a process substitution, which literal() reads
function any(from, closed,   i, path, u) {
	for (i = from; i <= nw; i++)
		if (!(i in skip) && ((path = i in value ? assigned(value[i]) : data(i) || substituted(i) ? literal(W[i]) : named(W[i], closed)) != "" ||
		    program ~ /^(python[0-9.]*|pypy[0-9.]*|node|nodejs)$/ &&
		    ((path = literal(u = unescaped(W[i], program ~ /^node/))) != "" || (path = literal(concatenated(u))) != "")))
			return path
	return ""
}
# the secret file or the directory, into below, that a printer of another meaning may read, past the
# reads that its name gives it, or nothing. Any word may be an operand that it globs, the pattern of a
# search and the filter of a jq among them, as it stands and as an eval joins it, with no quote and no
# backslash, which takes the newline after it, a blank here. And it may be a recursive search, of the
# directory it runs in too, where search() and jq() leave it no operand: a joined copy is none
function renamed(   i, w, path, under) {
	under = recursion()
	for (i = 2; i <= nw; i++) {
		w = W[i]
		if (gsub(/\\ ?|["\047]/, "", w))
			W[++nw] = w
		if ((path = named(W[i], 1)) != "")
			return path
	}
	split("", skip)
	split("", aside)
	path = under == "" ? recursion() : under
	below = path != ""
	return path
}
# the secret file that the word <a>, an assignment that awk takes or a word that search() marks
# past an option it does not know, may name, or nothing: the program may open the value of an
# assignment as a file, so the value, past the first =, is read as named() reads a closed operand.
# awk decodes the escapes of the value, as \057 for a /, so a value that holds a backslash may name one
function assigned(a) {
	a = substr(a, index(a, "=") + 1)
	return index(a, "\\") ? a : named(a, 1)
}
# marks the pattern or the script of a search aside: the word after -e or -f, or else its first
# operand, a lone - of grep among them, or the word after a -- where no operand stands before it,
# and with it each word before it that values() marks as the value of an option. No operand is the
# pattern, and each is read as a file, where grep has its pattern in the word of the option itself,
# as -e. or -ie., may have it from a prefix of --regexp or --file, as --reg=., or needs none, as
# with the --match of a grep that is ugrep. Returns whether the search prints only counts, names or
# a status, by an option before the -- or among the operands, where grep reads one. awk reads its
# options only before its program, its first operand. There the separator that -F takes is no
# operand and is aside, and the assignment that -v takes is no operand either, and value[] holds it,
# past the option, for assigned(). After the program each word is an operand, and one of the shape
# name=value is an assignment, which value[] holds as well. gawk reads its options as getopt_long
# does, a prefix of a long one and a cluster of short ones too, so past any other option before the
# program, which odd marks, that option and each word after it are read so, the program among them,
# and the option as an assignment
function search(grep,   i, script, first, awk, odd) {
	awk = program ~ /awk$/
	values()
	for (i = 2; i <= nw; i++)
		if (W[i] == "--") {
			first = first ? first : i + 1
			break
		}
		else if (grep && W[i] ~ /^(-[A-Zabcdg-z]*[clLq]|--(count|files-with(out)?-matches?|quiet|silent))$/)
			return 1
		else if ((i + 1) in aside)
			i++
		else if ((!awk || !first) && W[i] ~ /^(-[A-Za-z]*[ef]|--(regexp|file|expression))$/)
			skip[++i] = script = 1
		else if ((!awk || !first) && W[i] ~ /^--(regexp|file|expression)=/)
			script = 1
		else if (grep && W[i] ~ /^(-[EFGHILPRTUVZabchilnoqrsvwxyz0-9]*[ef].|--(reg|fil)|--match$)/)
			script = 1
		else if (awk && !first && W[i] ~ /^(-F|--field-separator)$/)
			skip[++i] = 1
		else if (awk && !first && W[i] ~ /^(-v|--assign)$/) {
			i++
			value[i] = W[i]
		}
		else if (awk && !first && W[i] ~ /^(-v|--assign=)./)
			value[i] = substr(W[i], W[i] ~ /^-v/ ? 3 : 10)
		else if (awk && !first && !odd && W[i] ~ /^-/ && W[i] !~ /^(-F.|--field-separator=)/)
			odd = i
		else if ((W[i] !~ /^-/ || grep && W[i] == "-") && !first)
			first = i
	if (!script && first && !odd)
		skip[first] = 1
	if (!script)
		for (i in aside)
			if (i + 0 < first) # past the pattern it stays read, as the glob of an --exclude
				skip[i] = 1
	for (i = odd ? odd : first + !script; (odd || awk && first) && i <= nw; i++) {
		delete skip[i]
		if (i == odd || W[i] ~ /^[A-Za-z_][A-Za-z0-9_]*=/)
			value[i] = W[i]
	}
	return 0
}
# marks into aside[] each word that an option of grep, egrep or fgrep takes as its value, which moves
# the pattern past it. A wrong reading would take a file for the pattern, so no mark stands unless
# each option before a -- is one that this function names, no word is one that the shell may write
# over, no xargs or parallel adds a word, and the call holds nothing that makes the reader add or drop
# one: a < and its file, an &> or a >&-, or a backslash that a $ before a quote decodes
function values(   i, flag, alone, pair) {
	if (program !~ /^[ef]?grep$/ || calls["xargs"] || calls["parallel"] ||
		ENVIRON["call"] ~ /<[^(]|[<>]&[^0-9]|&>|\$\047[^\047]*\\/)
		return
	for (i in marked)
		return
	flag = "-[EFGHILPRTUVZabchilnoqrsvwxyz]"
	alone = "^(" flag "*([ABCm]?[0-9]+|[ef].+|d(read|recurse|skip)|D(read|skip))?|" \
		"--(after-context|before-context|context|max-count|directories|devices|label|include|exclude|" \
		"exclude-dir|binary-files|colou?r|regexp|file)=.*|" \
		"--(colou?r|line-(buffered|number|regexp)|(with|no)-(filename|messages)|(ignore|no-ignore)-case|" \
		"invert-match|only-matching|text|(extended|perl)-regexp|fixed-strings|word-regexp|" \
		"(dereference-)?recursive|null-data))$"
	# no --context, whose value BSD grep reads after a = alone
	pair = "^((" flag "*[ABCm]|--(after-context|before-context|max-count))" us "[0-9]+|" \
		"(" flag "*d|--directories)" us "(read|recurse|skip)|" \
		"(" flag "*D|--devices)" us "(read|skip)|" \
		"--(include|exclude|exclude-dir|label|binary-files)" us ".*)$"
	for (i = 2; i <= nw && W[i] != "--"; i++)
		if (i < nw && (W[i] us W[i + 1]) ~ pair)
			aside[++i] = 1
		else if (W[i] ~ ("^(" flag "*[ef]|--(regexp|file))$"))
			i++
		else if (W[i] ~ /^-/ && W[i] !~ alone) {
			split("", aside)
			return
		}
}
# whether the search reads each directory it names whole: rg, ag and ack, and grep with -r, -R,
# --recursive, --dereference-recursive or -d recurse before its --, a long option and the value of
# -d also by a prefix that names no other, as getopt_long and the argmatch of grep read --rec and
# -d rec
function recursive(   i, o, v) {
	for (i = 2; i <= nw && (W[i] != "--" || i in aside) && program ~ /grep$/; i++) {
		o = W[i]
		v = sub(/=.*/, "", o) ? substr(W[i], length(o) + 2) : W[i + 1]
		if (W[i] ~ /^-[A-Za-z0-9]*[rR]/ ||
			length(o) > 4 && (index("--recursive", o) == 1 || index("--dereference-recursive", o) == 1) ||
			(o ~ /^-[A-Za-z0-9]*d$/ || length(o) > 3 && index("--directories", o) == 1) &&
			length(v) > 2 && index("recurse", v) == 1)
			return 1
	}
	return program ~ /^(rg|ag|ack)$/
}
# whether the jq filter <filter> prints the input whole, naming no member and no reading of its
# shape, or assigning or deleting one, or names a member that reads as a secret
function whole(filter,   m) {
	m = tolower(filter)
	if (m !~ /\.[a-z_"]|\.\["|(^|[^a-z_])(keys|keys_unsorted|length|type|has|paths)([^a-z_]|$)/ ||
		m ~ /(^|[^=!<>])=($|[^=])|(^|[^a-z_])del\(/)
		return 1
	while (match(m, /\.("|\[")?[a-z_][a-z0-9_-]*/)) {
		if (substr(m, RSTART, RLENGTH) ~ /token|secret|key|pass|cred|private|auth/)
			return 1
		m = substr(m, RSTART + RLENGTH)
	}
	return 0
}
# the secret file a jq prints, or nothing, and into quiet whether it prints none of what it reads:
# its filter is its first operand, past the values its options take
function jq(   i, filter) {
	for (i = 2; i <= nw; i++)
		if (W[i] ~ /^--(arg|argjson|slurpfile|rawfile)$/) {
			skip[i + 1] = 1
			if (W[i] ~ /arg/) # a value, where the others take a file, which stays an operand
				skip[i + 2] = 1
			i += 2
		}
		else if (W[i] ~ /^(-L|--indent)$/)
			skip[++i] = 1
		else if (W[i] !~ /^-/ && !filter)
			skip[filter = i] = 1
	quiet = !whole(W[jqfilter = filter])
	if (quiet && !shape(W[filter]))
		for (i = 2; i <= nw; i++)
			if (!(i in skip) && (substituted(i) ? literal(W[i]) : through(W[i], 2)) != "") {
				quiet = 0
				return W[i]
			}
	return quiet ? "" : any(2, 1)
}
# whether the jq filter <filter>, past its blanks, reads only the shape of the input, or of a member
# that a path of names reaches: keys, keys_unsorted, length, type, has and paths, each a term of a pipe.
# The filter holds no backslash, which opens an interpolation that may read a member in a quoted
# name, and names no error, debug, stderr, input or $__loc__, which may print what they read
function shape(filter) {
	gsub(/[ \t\n]+/, "", filter)
	return filter !~ /\\|error|debug|stderr|input|\$__loc__/ &&
		filter ~ /^((\.|(\.[A-Za-z_][A-Za-z0-9_]*|\."[^"]*"|\.?\["[^"]*"\])+)\|)?(keys|keys_unsorted|length|type|paths|has\("[^"]*"\))(\|(keys|keys_unsorted|length|type|paths|has\("[^"]*"\)))*$/
}
# whether the word <w> may name the hosts.yml of gh, whose token sits under a member of each host, which
# a filter names with no word of a secret: a word that expands() may name it, as
# $GH_CONFIG_DIR/hosts.yml, $XDG_CONFIG_HOME/gh/hosts.yml and "$F" do, and so may a word whose last
# component is hosts.yml or holds a glob that may match it, in any directory, since the guard may not
# know the directory, as after cd "$D", and so may a word where slashed() says so; a glob with a [ or an
# extended glob may match it, any glob where globopts says so, and one of * and ? alone where regex() of
# it matches hosts.yml with no case, since nocaseglob makes bash match so, as HOST?.yml does and *.json
# does not; any other word names it where its path, read against dir when relative and as logical()
# reads it, matches hosts, the pattern of $HOSTS
function hostsfile(w,   last, path) {
	last = w
	sub(/.*\//, "", last)
	if (expands(w) || last == "hosts.yml" || slashed(w) ||
		last ~ globs && (globopts || last ~ /[[(]/ || "hosts.yml" ~ ("^" tolower(regex(last)) "$")))
		return 1
	path = w ~ /^[\/~]/ ? w : dir "/" w
	return logical(path) ~ hosts
}
# whether gh or curl reads standard input as data that it sends, or prints the request, as -v,
# --trace and --libcurl do: a word - or /dev/stdin, which /dev/fd/0 and /proc/<pid>/fd/0 also name,
# one that ends in =, @ or < and either, or holds them before a ;, as -F name=@-;type=<type> does,
# each read past a // or a /., and -T-, but the header or the config of curl that it reads from
# there; into feeds whether it reads standard input where it prints none of it, as gh auth login
# --with-token and that header or config do
function exposes(   i, w) {
	feeds = program == "gh" && W[2] == "auth" && W[3] == "login" && $2 ~ ("(^|" us ")--with-token(" us "|$)")
	for (i = 2; i <= nw; i++)
		if (W[i] ~ /^(-[A-Za-z]*v[A-Za-z]*|--verbose|--trace.*|--libcurl.*)$/)
			return 1
		else if (program == "curl" && (W[i] ~ /^(-H|--header)$/ && W[i + 1] == "@-" ||
			W[i] ~ /^(-K|--config)$/ && W[i + 1] == "-")) {
			feeds = 1
			i++
		}
		else if (program == "curl" && W[i] ~ /^(-H@-|--header=@-|-K-|--config=-)$/)
			feeds = 1
		else {
			for (w = W[i]; gsub(/\/\.\/|\/\/+/, "/", w); ) # a // or a /. names the same file
				;
			if (w ~ /(^|[=@<])(-|\/dev\/stdin|\/dev\/fd\/0|\/proc\/(self|thread-self|\$\$|[0-9]+)\/fd\/0)(;|$)|^-[A-Za-z]*T-$/)
				return 1
		}
	return 0
}
# whether <v>, the key=value that the word <i> gives a -F or a --field of gh api, is text that names
# no file. It is where all three hold: the value past the first = does not open with @, which makes gh
# read a file; the shell expands nothing in the word, which could put an @ there; and <v> does not
# open with a -, since it may then be an option of its own
function typed(i, v) {
	return !(i in marked) && !expands(W[i]) && v !~ /^-|^=?[^=]*=@/
}
# whether the command prints none of a value the shell keeps. Only the commands below do, each where all
# that its entry asks holds, and where its words hold no backquote and no $ but the one that opens a
# command substitution, whose command is read on a line of its own. gh, curl, date and a printf of a
# %(...)T read the environment, so each also asks that the call exports no value, by an export, a
# declare -x or an assignment that leads into a command, as END reads it:
# - gh with a noun of its own that prints no token, as api, or with auth login, with no word env, which
#   its jq reads the environment by, that names no secret file and that exposes() does not say sends its
#   standard input or prints the request;
# - curl with no --variable that imports a variable of the environment, that names no secret file and
#   that exposes() does not say sends its standard input or prints the request;
# - an echo, a printf, true, false and :, a case and the word that ends a compound command, as fi, done,
#   esac and };
# - a date with no -f, which reads dates from a file;
# - a cd to one literal directory, which opens with no -, + or ~, in a call that names no HOME, CDPATH,
#   OLDPWD or DIRSTACK, which another cd, a pushd and a popd read;
# - a builtin that sets variables, whose first operand past its options is a name or an assignment, with
#   no -p, which prints them, no -i, which reads each value as arithmetic, and no -C of mapfile, which
#   runs a command;
# - an alias whose operands each assign;
# - an assignment alone that commands.sh reads as a command, as T+=<value>.
# A secret file that gh or curl names is sent, as /proc/self/environ, which holds each exported value.
# Some words of gh are text that names no file, and are not searched for one: the jq filter, and of gh
# api the template, the raw field and a field that typed() says is text. A word after such an option
# that opens with a - is searched, since it may be an option of its own.
# A subscript that holds a name is arithmetic too, and bash prints the value of that name in its error
# where it is no number, as a[T]=1 and printf -v 'a[T]' do. Any other command may print it, as env,
# set, printenv, cat <<< "$T", gh auth token, an extension of gh, an interpreter, which reads the
# environment, or a shell that runs a string
function silent(   i, v, n) {
	if ($2 ~ /`|\$([^(]|\(\(|$)/)
		return 0
	if (program ~ /^(gh|curl|date)$/ || program == "printf" && $2 ~ /%\(/)
		environ = 1 # silent only where the call exports no value, as END reads it
	if (program ~ /^(gh|curl)$/) {
		for (i = 2; i <= nw; i++) # an option name names no file, as --with-token, but a value may
			if (program == "gh" && (W[i] ~ /^(-q|--jq)(=|$)/ || W[2] == "api" && W[i] ~ /^(-t|--template|-f|--raw-field)(=|$)/)) {
				skip[i] = 1 # a text, which names no file, but a next word that opens with a -
				if (W[i] !~ /=/ && W[i + 1] !~ /^-/)
					skip[++i] = 1
			}
			else if (program == "gh" && W[2] == "api" && match(W[i], /^(-F|--field=)./)) {
				v = substr(W[i], W[i] ~ /^-F/ ? 3 : 9)
				if (typed(i, v))
					skip[i] = 1
			}
			else if (program == "gh" && W[2] == "api" && W[i] ~ /^(-F|--field)$/) {
				skip[i] = 1
				n = i + 1
				if (n <= nw && typed(n, W[n]))
					skip[i = n] = 1
			}
			else if (W[i] ~ /^(--[^=]*|-[A-Za-z0-9#]+)$/)
				skip[i] = 1
		if (any(2, 1) != "") # sends a secret file, as /proc/self/environ, which holds an exported value
			return 0
	}
	if (program == "gh")
		return (W[2] ~ /^(api|issue|pr|repo|release|run|workflow|search|label|gist|secret|variable|cache|project|org|ruleset|status|config|ssh-key|gpg-key|attestation)$/ ||
			W[2] == "auth" && W[3] == "login") && $2 !~ /(^|[^A-Za-z_0-9])env([^A-Za-z_0-9]|$)/ && !exposes()
	if (program == "curl")
		return $2 !~ ("(^|" us ")--variable(=|" us ")%") && !exposes()
	if (program ~ /^(echo|true|false|:|case|esac|fi|done|\})$/ || program == "printf" && $2 !~ ("(^|" us ")-v"))
		return 1
	if (program == "date")
		return $2 !~ ("(^|" us ")(-[A-Za-z]*f|--file)")
	if (program == "cd")
		return nw == 2 && W[2] !~ /^[-+~]/ && ENVIRON["call"] !~ /(^|[^A-Za-z_0-9])(HOME|CDPATH|OLDPWD|DIRSTACK)([^A-Za-z_0-9]|$)/
	if ($2 ~ /\[[^]]*[A-Za-z_]/)
		return 0
	if (program == "printf" || nw == 1 && W[1] ~ /^[A-Za-z_][A-Za-z_0-9]*(\[.*\])?\+?=/)
		return 1
	for (i = 2; i <= nw && W[i] ~ /^-/ && W[i] != "--"; i++)
		if (W[i] ~ /^-[A-Za-z]*p/ && program !~ /^(mapfile|readarray)$/ || W[i] ~ /^-[A-Za-z]*[Ci]/)
			return 0
	i += W[i] == "--"
	if (program == "alias") {
		for (; i <= nw; i++)
			if (W[i] !~ /=/)
				return 0
		return nw > 1
	}
	return program ~ /^(export|declare|typeset|local|readonly|for|read|mapfile|readarray)$/ &&
		W[i] ~ /^[A-Za-z_][A-Za-z_0-9]*(=|$)/
}
# whether the command prints none of its environment, which an assignment that leads into it fills:
# one that silent() passes, but curl, which prints a proxy that it reads there in an error, and a date
# and a printf of a %(...)T, which print the TZ. So gh takes its token there where silent() passes it,
# with a noun that prints no token and no env or $ by which its jq reads the environment; env,
# printenv and set print it whole, and any other program may, as an interpreter or a program that
# runs another command
function private() {
	return silent() && program !~ /^(curl|date)$/ && !(program == "printf" && $2 ~ /%\(/)
}
# the variables of its environment that the command prints none of: none where private() says it
# may print its environment, the four tokens of gh, which gh help environment names, for gh, and any
# for another command that private() passes, since none of them prints a variable of its environment,
# but keeps for the special builtins of POSIX that private() passes, :, export and readonly, and for a
# builtin that keeps a variable, as declare or read. sh, and bash in its POSIX mode, keep an
# assignment before a special builtin in the shell after it, as T=$(cat <file>) :; echo "$T" shows
function fills() {
	return !private() ? "none" : \
		program ~ /^(:|export|readonly|declare|typeset|local|alias|read|mapfile|readarray)$/ ? "keeps" : \
		program == "gh" ? "gh" : "any"
}
# whether a word of the command past its name holds a substitution where the command may print it:
# an operand, as an echo prints it and ls, test or mkdir print an operand in an error, and so each
# word of read and mapfile, which take no assignment. A builtin that declares variables prints each
# but the value of an assignment to a literal name, where no -i or -n reads that value as arithmetic
# or as a name, since bash prints a word that is no name in its error. Where they print no request,
# as gh api does where the call may set GH_DEBUG or DEBUG, as debug says, gh api and curl send the
# value of a header, curl the value of a bearer token, and curl the value
# of a user where a : stands before the substitution, since curl asks for a password and prints the
# user otherwise. Their options are read in order, each taking the next word or the rest of its word
# for its value but the flags held, so a -H that another option takes for its value is no header. A
# substitution in an assignment that leads into the command is no word of it
function operand(   j, k, w, o, v, ended) {
	if (program ~ /^(for|case)$/) # sets its name to each word, or matches its word, and prints none
		return 0
	if (program ~ /^(export|declare|typeset|local|readonly|alias)$/) {
		for (j = 2; j <= nw; j++) {
			w = W[j]
			if (w ~ /^[A-Za-z_][A-Za-z_0-9]*(\[[^]]*\])?\+?=/ && $2 !~ ("(^|" us ")-[A-Za-z]*[in]"))
				w = substr(w, 1, index(w, "=")) # the value of a literal name, which bash assigns and prints none of
			if (w ~ /\$\([^(]|`|\$\{[ \t\n|]/)
				return 1
		}
		return 0
	}
	ended = !((program == "curl" || program == "gh" && W[2] == "api" && !debug) && !exposes()) # reads no option
	for (j = 2; j <= nw; j++) {
		w = v = W[j]
		o = ""
		if (!ended && w == "--")
			ended = 1
		else if (!ended && w ~ /^--[^=]+=/) {
			o = substr(w, 1, index(w, "=") - 1)
			v = substr(w, index(w, "=") + 1)
		}
		else if (!ended && w ~ /^--./) {
			o = w
			v = w ~ /^--(silent|show-error|fail|fail-with-body|location|insecure|include|head|get|compressed|globoff|no-buffer|remote-name|remote-header-name|progress-bar|http1\.1|http2|ipv4|ipv6|netrc|create-dirs|no-progress-meter|paginate|slurp)$/ ? "" : W[++j]
		}
		else if (!ended && w ~ /^-./) {
			for (k = 2; k <= length(w) && index(program == "gh" ? "i" : "#012346aBfgGiIjJklLMnNOpqRsSVZ", substr(w, k, 1)); k++)
				;
			o = "-" substr(w, k, 1)
			v = k > length(w) ? "" : k < length(w) ? substr(w, k + 1) : W[++j]
		}
		if (v ~ /\$\([^(]|`|\$\{[ \t\n|]/ && !(o ~ /^(-H|--header)$/ ||
			program == "curl" && (o == "--oauth2-bearer" || o ~ /^(-u|--user)$/ && v ~ /^[^$`]*:/)))
			return 1
	}
	return 0
}
# whether the command that the mark <m> of a substitution names, as commands.sh prints it, prints
# the output: one that prints the words that hold it, or, after a <, one that reads it as its input
# and neither takes nor keeps it, as an unknown command, or no command that prints a line, as eval,
# a shell or an ssh that runs what it reads; before a =, one whose environment the variable after it
# fills, where fills() names no such variable and keeps none, or bash prints it as it assigns it; and
# a +, which another word that leads into a command holds, as the duration of a timeout, or the word
# of a redirection that is no here-string and no heredoc
function printed(m,   e, name) {
	if (m == "+")
		return 1
	if (e = index(m, "=")) {
		name = substr(m, e + 1)
		e = env[substr(m, 1, e - 1)]
		return name ~ ("^(" shell ")$") || e !~ /^(any|keeps)$/ && !(e == "gh" && name ~ /^(GH|GITHUB)(_ENTERPRISE)?_TOKEN$/)
	}
	return m ~ /^</ ? input[substr(m, 2)] !~ /^(takes|keeps)$/ : words[m] == "prints"
}
# whether that command takes the output and keeps and prints none of it, as one whose environment it
# fills does, which it leaves when it ends, but where fills() says the shell keeps it
function taken(m) {
	return index(m, "=") ? !printed(m) && env[substr(m, 1, index(m, "=") - 1)] != "keeps" : \
		m ~ /^</ ? input[substr(m, 2)] == "takes" : words[m] == "takes"
}
# whether the name <name> reads as the name of a credential, as GH_TOKEN, AWS_SECRET_ACCESS_KEY,
# DB_PASSWORD or GITHUB_PAT do, with no case
function credential(name) {
	return toupper(name) ~ /TOKEN|SECRET|KEY|PASSW|CREDENTIAL|(^|_)(PAT|PASS)(_|$)/
}
# the expansion in the word <w> that may print a credential, or nothing: a variable whose name
# credential() reads as one, as $GH_TOKEN or ${GH_TOKEN:0:4}, and an indirect ${!name}, which expands
# the variable that the value of name names, but a ${name:+word} and a ${name+word}, which expand
# word, and a ${!name*}, a ${!name@}, a ${!name[@]} and a ${!name[*]}, which expand names and keys
function expansion(w,   v) {
	while (match(w, /\$\{?!?[A-Za-z_][A-Za-z_0-9]*/)) {
		v = substr(w, RSTART, RLENGTH)
		w = substr(w, RSTART + RLENGTH)
		if (v ~ /^\$\{!/ ? w !~ /^(\*|@|\[[*@]\])\}/ : credential(substr(v, v ~ /^\$\{/ ? 3 : 2)) && !(v ~ /^\$\{/ && w ~ /^:?\+/))
			return v (v ~ /^\$\{/ ? "}" : "")
	}
	return ""
}
# what of the environment that the session inherits the command may print, or nothing. env runs as
# a line only where the reader reads no command past it, so it prints the environment whole, as env
# -0 does, or runs a command that the reader cannot read, but env --help and env --version; so
# does a word that leads into a command, as sudo or xargs, or an option of command,
# exec or nohup, which opens the line where the reader drops the word before it, as command -p env
# and exec -a x env show, where an env or a printenv stands past it with no command that the reader
# reads. printenv prints each variable where
# it names none, and the one it names, which may be a credential where credential() reads the name
# so or the shell writes it over. set alone prints each variable, and so does a builtin that
# declares variables and names none, but with -f or -F, which print functions, and with -p it prints
# each variable it names. An echo and a printf, but printf -v, print what expansion() names in a
# word that the shell writes over. jq, gojq, jaq and yq, and the --jq of gh, print the environment
# where the filter names env or $ENV
function inherited(   i, w, o, names) {
	if (program ~ /^(env|printenv)$/ && nw == 2 && W[2] ~ /^--(help|version)$/)
		return ""
	if (program == "env")
		return "the environment of the session"
	if (program ~ /^(sudo|doas|timeout|setsid|nice|taskset|setpriv|xargs|nohup|stdbuf|ip|-.*)$/) {
		for (i = 2; i <= nw; i++) {
			w = W[i]
			sub(/.*\//, "", w)
			if (w ~ /^(env|printenv)$/)
				return "the environment of the session"
		}
		return ""
	}
	if (program == "printenv") {
		for (i = 2; i <= nw; i++)
			if (W[i] !~ /^-/ && (names = 1) && (credential(W[i]) || i in marked))
				return "the variable " W[i]
		return names ? "" : "the environment of the session"
	}
	if (program == "set")
		return nw == 1 ? "each variable of the shell" : ""
	if (program ~ /^(export|declare|typeset|readonly|local)$/) {
		for (i = 2; i <= nw && W[i] ~ /^[-+]/ && W[i] != "--"; i++)
			o = o W[i]
		i += W[i] == "--"
		if (i > nw)
			return o ~ /[fF]/ ? "" : "each variable of the shell"
		for (; o ~ /p/ && i <= nw; i++)
			if (credential(W[i]) || i in marked)
				return "the variable " W[i]
		return ""
	}
	if (program == "echo" || program == "printf" && $2 !~ ("(^|" us ")-v"))
		for (i = 2; i <= nw; i++)
			if (i in marked && (w = expansion(W[i])) != "")
				return w
	if (program ~ /^(jq|gojq|jaq|yq|gh)$/)
		for (i = 2; i <= nw; i++) {
			w = program != "gh" ? (i == jqfilter ? W[i] : "") : W[i] ~ /^(-q|--jq)=/ ? substr(W[i], index(W[i], "=") + 1) : W[i - 1] ~ /^(-q|--jq)$/ ? W[i] : ""
			if (w ~ /(^|[^A-Za-z_0-9$.])env([^A-Za-z_0-9]|$)|\$ENV/)
				return "the environment of the session"
		}
	return ""
}
# whether the command may have the shell run a text of its history, which the guard does not read: an fc,
# unless it has an -l and neither an -e nor an -s, which only lists, and a command that turns the history
# on, which an expansion as !! needs: set or a shell by -o history, shopt by -s history, and a shell by
# -i with no -c, which reads its commands with the history on
function replays(   i, n, word, long, options) {
	if (program == "fc") {
		# the options before the first operand, past which a -l is a text of the history to run
		match($2, "^[^" us "]*(" us "-[a-z]+)*")
		options = substr($2, 1, RLENGTH)
		return options !~ (us "-[a-z]*l") || options ~ (us "-[a-z]*[es]")
	}
	if (program == "shopt")
		return $2 ~ ("(^|" us ")-[a-z]*s") && $2 ~ ("(^|" us ")history(" us "|$)")
	if (program !~ /^(set|(ba|z)?sh)$/)
		return 0
	# the words up to the first that is no option, as bash reads them: each o of a cluster takes a word,
	# a lone - ends the options, and a lone + does not
	long = program != "set"
	for (i = 2; i <= nw && W[i] ~ /^[-+]/ && W[i] !~ /^--?$/; i++) {
		word = W[i]
		# a shell reads a name after one dash as a long option only before its first short one
		long = long && word ~ /^--?(rcfile|init-file|debug(ger)?|dump-.*|help|login|no(editing|profile|rc)|posix|pretty-print|restricted|verbose|version)$/
		i += long && word ~ /rcfile|init-file/
		if (long || word ~ /^--/)
			continue
		options = options (word ~ /^-/ ? word : "")
		for (n = gsub(/[oO]/, "", word); n && W[i + 1] !~ /^[-+]/; n--)
			if (W[++i] == "history" && word ~ /^-/)
				return 1
	}
	return options ~ /i/ && options !~ /c/
}
{
	# the directory the command runs in, empty where it is unknown, as shell_commands of commands.sh
	# places it, before the variables it runs with, which dir takes where it is known
	place = $1
	if (place != "")
		dir = place
	$0 = substr($0, length($1) + length($2) + 3)
	# a tab inside a word would end the words, so it reads as a space, but the one before the = that
	# ends the line of a command an assignment leads into
	text = substr($0, length($1) + 2)
	kept = sub(/\t=$/, "", text)
	if (gsub(/\t/, " ", text))
		$0 = $1 "\t" text (kept ? "\t=" : "")
	inner = $1 ~ /^\$/
	mark = substr($1, 2)
	# a word that commands.sh opens with RW, as the shell may write it over, which marked[] holds, and
	# its SPLIT, read past
	nw = split($2, W, us)
	split("", marked)
	for (i = 1; i <= nw; i++)
		if (index(W[i], rw) == 1)
			marked[i] = 1
	gsub(rw, "")
	gsub(sp, "")
	nw = split($2, W, us)
	split("", skip)
	split("", value)
	split("", aside)
	program = W[1]
	sub(/.*\//, "", program)
	if (W[1] == "for") # the keyword, which /usr/bin/for is not
		bind()
	else if (program == "done" && level)
		unbind()
	# a value that the call puts into the environment, which gh, curl and date read
	exported = exported || $3 == "=" || program == "export" ||
		program ~ /^(declare|typeset|local)$/ && $2 ~ ("(^|" us ")-[A-Za-z]*x")
	if (replays())
		replayed = program
	if (program == "cd") {
		target = nw > 1 ? W[2] : "~"
		dir = target ~ /^[\/~]/ ? target : dir "/" target
	}
	path = holds = ""
	quiet = jqfilter = below = 0
	# a program that the reader does not know, as read below, which may run a variable as the program
	unknown = 1 in marked && W[1] !~ /^[A-Za-z_][A-Za-z_0-9]*(\[.*\])?\+?=/
	if (numbered && !unknown && program in rows)
		numbers()
	if (program ~ ("^(" dumpers "|less|more|most|bat|batcat|view)$"))
		path = any(2, 1)
	else if (program ~ /^(grep|egrep|fgrep|rg|ag|ack|sed|awk|gawk|mawk|nawk)$/) {
		path = (quiet = search(program ~ /grep|^rg$|^ag$|^ack$/)) ? "" : any(2, 1)
		if (path == "" && !quiet && recursive())
			below = (path = recursion()) != ""
	}
	else if (program ~ /^(python[0-9.]*|pypy[0-9.]*|perl|ruby|php|node|nodejs|deno|bun)$/)
		path = any(2, 1)
	else if (program ~ /^(jq|gojq|jaq|yq)$/)
		path = jq()
	else if (inner && nw == 1) { # $(< file), which bash reads as $(cat file)
		path = any(1, 1)
		# or $(<word>), which runs the word as a program: either prints the word in an error where it
		# names no file or no program, so the substitutions in it are printed
		holds = "prints"
	}
	else if (program !~ /^(echo|printf)$/)
		holds = program ~ keeps || substr($0, length($1) + 2) ~ assigns ? "keeps" : "takes" # past the mark
	# a printer, which alone but for an echo and a printf leaves holds empty, that the call may give
	# another meaning. It is loud as one that names no secret file is, also where renamed() finds one
	if (path == "" && holds == "" && program !~ /^(echo|printf)$/ && (redefines_any || W[1] in defined)) {
		quiet = 0
		loud = 1
		path = renamed()
	}
	# a program word that commands.sh marks, and that is no assignment, names a program that the reader
	# does not know, as an env whose -S it cannot split or a shell whose options it cannot read, and
	# which may run a word past it as a command. A word before it that the shell splits may move the
	# program, and a marked word may expand to an option, so it may be any program, as cat, an eval or
	# env. So the program word and each word past it are read as the operands of a printer, each word
	# that expands() reads or that holds a glob among them, and a word past it that holds a quote, a
	# backslash or a #, which an eval or an env -S joins with the text around it, may name any file,
	# which named() cannot read from its parts
	for (i = 2; i <= nw && unknown && path == ""; i++)
		if (W[i] ~ /["\047\\#]/)
			path = W[i]
	if (path == "" && unknown)
		path = any(1, 1)
	what = path (below ? ", which may hold a secret file," : ", a secret file,") "\tfile"
	if (path == "" && (path = inherited()) != "")
		what = path "\tenvironment"
	# the class of the command, by what it does with the output of a substitution that its words hold,
	# and with one that it reads as its input, and the variables of its environment that it prints none
	# of, under its number in commands.sh, which counts every line, the lines inside a substitution too
	number++
	env[number] = fills()
	words[number] = operand() ? "prints" : \
		holds != "" ? holds : program ~ /^(echo|printf)$/ ? "takes" : "keeps"
	input[number] = quiet || program ~ /^(gh|curl)$/ && !exposes() && feeds ? "takes" : \
		program ~ /^(read|mapfile|readarray)$/ ? "keeps" : "prints"
	if (path == "") {
		loud = loud || !silent()
		next
	}
	if (refused != "")
		next
	if (!inner || printed(mark))
		refused = program "\t" what
	else if (!taken(mark) && held == "") # kept, as in a variable, and printed where a loud command runs
		held = program "\t" what
}
END {
	if (refused == "" && (loud || environ && exported ||
		ENVIRON["call"] ~ ("(^|[^A-Za-z_0-9])(" shell ")([^A-Za-z_0-9]|$)")))
		refused = held
	if (refused == "" && split_env)
		refused = "env\tthe environment of the session\tenvironment"
	# a SHELLOPTS that an env or an assignment hands a shell may turn its history on with no option in the
	# words of that shell. The value is not read, so any SHELLOPTS= in the call counts: bash only warns of a
	# name in it that it does not know, and still turns on the others
	if (ENVIRON["words"] ~ /SHELLOPTS=/)
		replayed = "SHELLOPTS"
	if (refused == "" && replayed != "")
		refused = replayed "\ta text of its history\thistory"
	if (refused != "")
		print refused
}')

[ -n "$refused" ] || exit 0
IFS=$'\t' read -r program what kind < <(printf '%s\n' "$refused")
{
	if [ "$kind" = history ]; then
		echo "secret-read-guard: $program would have the shell run $what, which the guard does not read and which may print a secret file into the tool's output."
		echo "secret-read-guard: write the command itself, with the history off; fc -l and history list the history and run none of it."
	else
		echo "secret-read-guard: $program would print $what into the tool's output, which stands in the session's transcript."
		if [ "$kind" = file ]; then
			echo "secret-read-guard: read it by name with a filter that leaves the secret out (jq naming the members that are no secret, stat, sha256sum, wc, test, ls), or hand it to the program that consumes it (curl --cert, -H @file); never print it, even to the session's own output."
		else
			echo "secret-read-guard: the session inherits the environment of the shell that started it, where a shell profile may export a token; print a variable by a name that is no credential (printenv HOME), and hand a credential to the program that consumes it (GH_TOKEN=... gh), never print it."
		fi
	fi
} >&2
exit 2

