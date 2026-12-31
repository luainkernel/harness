#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The shape rules of .agents/rules/lua.md that a line-based read can find: an
# if/elseif whose branches repeat the same steps, which is a dispatch table or a
# helper; one table of arguments spelled at two call sites, which is declared
# once, named where the change adds or edits one of them against CHECK_BASE; a
# function of more than one statement written inline as a table field,
# which is a named local function; an if that returns nil and a value above a return of what it
# tested, which is one return whose value is the choice; a module a file requires twice, which one local
# holds, as lib/socket and lib/netlink/nl80211 did for each field of a linux.* table they read; an append
# spelled t[#t + 1] = v, which is table.insert; a format the change adds called on a string literal,
# ("..."):format(v), which is string.format; a function or a table of a module the file holds, or of the
# standard library, aliased in a local of its top level in a file of the Lua that runs once on the host,
# which the host key of the project's .agents/harness.conf names, and the change adds against CHECK_BASE,
# since a cache buys nothing in code that runs once; an if over one value whose arms are one assignment each,
# which is `x or d` or one assignment of the choice, named where the change adds it; an if the change adds that
# only clears a local past `x and` a condition that reads it, which is one `and` assignment;
# an if that tests a field of a table's row, if kinds[kind].keyless, or a local that holds one, which the row
# answers with the function that does the step, named where the change adds it;
# a parameter or a local of one letter that the change adds, past the index or the key and value of a for
# and the o of local o = self:new(), which is a word for what it holds, frame in place of f; and
# a block of four lines or more that the change adds against CHECK_BASE and a script beside it
# carries too, which is a module both require.
#
# What each leaves alone: two registrations that share three fields can be two different hooks. A require in
# a long string or a comment is text, and a line's code ends at its comment, found outside the strings
# (comment.sh). No alias is a constant the module exports, a field in capitals, a module taken as
# require("linux.xdp").action or a value computed from a field. An if whose arm does more than assign, that
# returns the default, or that tests more than the value and does not only clear it past `x and` a condition on
# it, is not named; one where a false reaches the value, or nil is told from false, and means something is, and
# is answered with that. A row's field compared, called or indexed is not named, nor one read through a local
# that holds the row; a row that keeps a state and not a kind, runs[id].done, is named, and is answered with
# that. A one letter name already in the file is not named, and a parameter list split over several lines is
# not read, nor an if over a value whose test wraps or whose one line goes on past its end. A format called on a
# variable or on what a call returns is not named, nor one on parentheses that end in either,
# ("%d" .. suffix):format(v).
#
# Heuristic: it nudges at edit time and in review, it does not rewrite. Prints
# one finding per line and exits 1 when there are any; files outside its scope
# are skipped silently, so callers can pass any path.
#
# Usage: [CHECK_BASE=origin/master] bash tools/checks/lua-style.sh <file>...

status=0
base=${CHECK_BASE:-HEAD}

. "$(dirname "$(readlink -f "$0")")/added.sh"
. "$(dirname "$(readlink -f "$0")")/comment.sh"

repeated() {
	local file="$1" lines dir sibling siblings=()
	lines=$(added "$file")
	[ -n "$lines" ] || return 1
	# ./ keeps a relative sibling from being read as name=value, which an operand of awk may be
	dir=$(dirname "$file")
	[[ $dir == /* ]] || dir=./$dir
	for sibling in "$dir"/*.lua; do
		! [ "$sibling" -ef "$file" ] && [ -f "$sibling" ] && siblings+=("$sibling")
	done
	[ ${#siblings[@]} -gt 0 ] || return 1

	file="$file" awk -v lang=lua -v added="$lines" "$comment_awk"'
	BEGIN {
		file = ENVIRON["file"]
		K = 4
		if (added == "all") every = 1
		else { m = split(added, a, "\n"); for (i = 1; i <= m; i++) mine[a[i]] = 1 }
	}
	FNR == 1 { n = 0 }
	{
		s = $0; if (cut = comment(s)) s = substr(s, 1, cut - 1); gsub(/^[[:space:]]+|[[:space:]]+$/, "", s); gsub(/[[:space:]]+/, " ", s)
		if (s == "" || s ~ /^local [A-Za-z_][A-Za-z0-9_]*[[:space:]]*=[[:space:]]*require/) next
		n++; txt[n] = s; at[n] = FNR; new[n] = (FILENAME == "-" && (every || (FNR in mine)))
		if (n < K) next

		# a window of K lines, too short to be more than boilerplate under 12 columns a line
		w = ""; size = 0; fresh = 1
		for (i = n - K + 1; i <= n; i++) { w = w "\n" txt[i]; size += length(txt[i]); if (!new[i]) fresh = 0 }
		if (size < 12 * K) next

		if (FILENAME != "-") { there = FILENAME; sub(/^\.\//, "", there); if (!(w in seen)) seen[w] = there ":" at[n - K + 1]; next }
		if (fresh && (w in seen)) {
			split(seen[w], where, ":")
			if (!(where[1] in told)) {
				printf "%s:%d: repeats %s; a block two scripts share goes in a module beside them (.agents/rules/lua.md)\n", file, at[n - K + 1], seen[w]
				told[where[1]] = 1; found = 1
			}
		}
	}
	END { exit !found }
	' "${siblings[@]}" - < "$file"
}

# what the build generates, code another project wrote and the Lua that runs once on the host, which the
# project's .agents/harness.conf names (project.sh)
. "$(dirname "$(readlink -f "$0")")/project.sh"
generated=$(project_conf generated)
vendored=$(project_conf vendored)
hosted=$(project_conf host)

for file in "$@"; do
	[ -n "$generated" ] && [[ $file =~ $generated ]] && continue
	[ -n "$vendored" ] && [[ $file =~ $vendored ]] && continue
	islua "$file" || continue
	[ -f "$file" ] || continue
	host=0
	[ -n "$hosted" ] && [[ $file =~ $hosted ]] && host=1

	file="$file" awk -v lang=lua -v added="$(added "$file")" -v host=$host "$comment_awk"'
	BEGIN {
		file = ENVIRON["file"]
		if (added == "all") every = 1
		else { m = split(added, a, "\n"); for (i = 1; i <= m; i++) mine[a[i]] = 1 }
		m = split("string table math debug os io utf8 coroutine", a, " "); for (i = 1; i <= m; i++) stdlib[a[i]] = 1
		# the words a ( follows without calling them
		m = split("and do else elseif end if in not or repeat return then until while", a, " "); for (i = 1; i <= m; i++) keywords[a[i]] = 1
		PATH = "[A-Za-z_][A-Za-z0-9_]*([.][A-Za-z_][A-Za-z0-9_]*|\\[[^]]*\\])*"
	}
	function flag(n, why) { printf "%s:%d: %s\n", file, n, why; found = 1 }
	function indent(s) { match(s, /^\t*/); return RLENGTH }
	# the first step a statement takes: the call it makes or the name it assigns
	function head(s) {
		if (s ~ /^[[:space:]]*(if|elseif|else|end|for|while|repeat|until|return|local|break|goto|do)([^A-Za-z0-9_]|$)/) return ""
		if (match(s, /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*([.:][A-Za-z_][A-Za-z0-9_]*)*[[:space:]]*[({"]/)) {
			h = substr(s, RSTART, RLENGTH - 1); gsub(/[[:space:]]/, "", h); return h
		}
		if (match(s, /^[[:space:]]*[A-Za-z_][A-Za-z0-9_.]*[[:space:]]*=[^=]/)) {
			h = substr(s, RSTART, RLENGTH - 1); gsub(/[[:space:]]/, "", h); return h
		}
		return ""
	}
	# branches of the chain at depth d mirror each other when most of their steps coincide
	function compare(d,   i, j, k, n, common, shorter) {
		for (i = 1; i < nb[d]; i++) for (j = i + 1; j <= nb[d]; j++) {
			common = 0; n = (len[d, i] < len[d, j] ? len[d, i] : len[d, j])
			for (k = 1; k <= n; k++) if (step[d, i, k] == step[d, j, k]) common++
			if (common >= 3 && common >= n - 1) {
				flag(start[d], "if/elseif branches repeat the same " common " steps; a dispatch table or a helper (.agents/rules/lua.md)")
				return
			}
		}
	}
	function branch(d) { nb[d]++; len[d, nb[d]] = 0 }
	# the first field a top-level local takes when every value it takes is a field of a module, a constant aside
	function alias(s,   value, a, i, m, f, p, first) {
		if (!match(s, /^local[[:space:]]+[A-Za-z_][A-Za-z0-9_]*([[:space:]]*,[[:space:]]*[A-Za-z_][A-Za-z0-9_]*)*[[:space:]]*=/)) return ""
		value = substr(s, RLENGTH + 1); m = split(value, a, /,/)
		for (i = 1; i <= m; i++) {
			if (!match(a[i], /^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*\.[A-Za-z_][A-Za-z0-9_]*[[:space:]]*$/)) return ""
			f = a[i]; gsub(/[[:space:]]/, "", f); split(f, p, ".")
			if (!((p[1] in modules) || (p[1] in stdlib)) || p[2] ~ /^[A-Z][A-Z0-9_]*$/) return ""
			if (i == 1) first = f
		}
		return m > 1 ? first " and " m - 1 " more" : first
	}
	function fields(t, n,   a, i, m, p) {	# the "key = value" pairs of a table constructor, its own level only
		sub(/^[^{]*\{/, "", t); sub(/\}[^}]*$/, "", t)
		while (gsub(/\{[^{}]*\}/, "", t)) ;
		m = split(t, a, /,/)
		for (i = 1; i <= m; i++) {
			p = a[i]; gsub(/^[[:space:]{]+|[[:space:]}]+$/, "", p); gsub(/[[:space:]]+/, " ", p)
			if (p ~ /^[A-Za-z_][A-Za-z0-9_]* ?= ?[^=]/) { sub(/ ?= ?/, "=", p); pairs[n, p] = 1; count[n]++ }
		}
	}
	# the target a statement assigns, `x`, `f.aborted` or `counts[k]`, or "" for any other statement
	function target(s,   t) {
		if (!match(s, "^[[:space:]]*" PATH "[[:space:]]*=([^=]|$)")) return ""
		match(s, "^[[:space:]]*" PATH); t = substr(s, RSTART, RLENGTH)
		gsub(/[[:space:]]/, "", t); return t
	}
	# the value a test reads when it reads nothing else, `x`, `not x`, `x == nil` or `x ~= nil`, and in
	# absent whether the test holds where it is missing
	function valuetest(s,   missing) {
		missing = sub(/^[[:space:]]*not[[:space:]]+/, "", s)
		if (match(s, /[[:space:]]*(==|~=)[[:space:]]*nil[[:space:]]*$/)) {
			if (missing) return ""
			missing = (substr(s, RSTART, RLENGTH) ~ /==/); s = substr(s, 1, RSTART - 1)
		}
		if (!match(s, "^[[:space:]]*" PATH "[[:space:]]*$")) return ""
		absent = missing; gsub(/[[:space:]]/, "", s); return s
	}
	# whether step only sets the local x to nil or false under a test `x and` a condition that reads x; an `or`
	# outside parentheses is refused, since it may hold where x is false, which `x = x and keep and x` leaves false
	function clears(test, x, step) {
		if (x !~ /^[A-Za-z_][A-Za-z0-9_]*$/ || step !~ ("^" x "[[:space:]]*=[[:space:]]*(nil|false)[[:space:]]*$")) return 0
		gsub(/"([^"\\]|\\.)*"|\047([^\047\\]|\\.)*\047/, "\"\"", test)
		if (!sub("^" x "[[:space:]]+and[[:space:]]+", "", test)) return 0
		if (test !~ ("(^|[^A-Za-z0-9_.:])" x "([^A-Za-z0-9_]|$)")) return 0
		while (gsub(/\([^()]*\)/, "", test)) ;
		return test !~ /(^|[^A-Za-z0-9_])or([^A-Za-z0-9_]|$)/
	}
	# an if over a value whose arms are one assignment each: its default, one target set in both, or a local cleared
	function choice(n, test, first, second, arms, fresh, step,   x) {
		if (first == "" || !fresh) return
		x = valuetest(test)
		if (x == "") {
			if (arms == 1 && clears(test, first, step))
				flag(n, "an if that only clears " first " is " first " = " first " and keep and " first ", keep the negation of its condition, where false reads as nil does (.agents/rules/lua.md)")
			return
		}
		if (arms == 1 && absent && first == x)
			flag(n, "an if that gives " x " its default is " x " = " x " or d, where " x " cannot be false (.agents/rules/lua.md)")
		else if (arms == 2 && second == first)
			flag(n, "an if that sets " first " in each arm is one assignment whose value is the choice, x or d or x and a or b (.agents/rules/lua.md)")
	}
	# the field of a row a condition tests for its truth, `kinds[kind].keyless` or a local that holds one, or ""
	function rowflag(s,   before, after, name) {
		gsub(/"([^"\\]|\\.)*"|\047([^\047\\]|\\.)*\047/, "\"\"", s); s = " " s " "
		while (match(s, /[A-Za-z_][A-Za-z0-9_.]*(\[[A-Za-z_][A-Za-z0-9_.]*\]\.[A-Za-z_][A-Za-z0-9_]*)?/)) {
			name = substr(s, RSTART, RLENGTH); before = substr(s, 1, RSTART - 1); after = substr(s, RSTART + RLENGTH)
			if ((name ~ /\]/ || (name in held_flag)) && before !~ /[]A-Za-z0-9_.:#=~<>+*\/%-][[:space:]]*$/ &&
			    after ~ /^[[:space:]]*(\)|and[^A-Za-z0-9_]|or[^A-Za-z0-9_]|$)/)
				return name ~ /\]/ ? name : held_flag[name]
			s = (name ~ /^(and|or|not)$/ ? " " : "@") after
		}
		return ""
	}
	# an if of one line, as `local n = t[k]; if n then t[k] = n + 1 else t[k] = 1 end`
	function oneline(s, n, fresh,   i, j, test) {
		if (!match(s, /(^|;)[[:space:]]*if[[:space:]]/) || !sub(/[[:space:]]+end$/, "", s)) return 0
		s = substr(s, RSTART + RLENGTH); i = index(s, " then ")
		if (!i) return 0
		test = substr(s, 1, i - 1); s = substr(s, i + 6)
		if (j = index(s, " else ")) choice(n, test, target(substr(s, 1, j - 1)), target(substr(s, j + 6)), 2, fresh)
		else choice(n, test, target(s), "", 1, fresh, s)
		return 1
	}
	# a parameter or a local of one letter in a list of names: a name is a word whatever idiom its file spells
	function short(list, n,   a, i, m, v) {
		m = split(list, a, /,/)
		for (i = 1; i <= m; i++) {
			v = a[i]; gsub(/<[a-z]+>|[[:space:]]/, "", v)
			if (v ~ /^[A-Za-z]$/)
				flag(n, "a parameter or a local named " v "; a name is the word for what it holds, `sock` and not `s` (.agents/rules/lua.md)")
		}
	}
	# the parentheses may close lines below where they open, and those of a call, codec("I4"):format(v), are no literal
	function literalformat(s, n, fresh,   token) {
		gsub(/"([^"\\]|\\.)*"|\047([^\047\\]|\\.)*\047/, "\"\"", s)
		while (match(s, /[A-Za-z_][A-Za-z0-9_]*|""|[^[:space:]]/)) {
			token = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
			if (token == "(") calls[++parens] = (last ~ /^([])]|[A-Za-z_])/ && !(last in keywords))
			# a quote left alone closes a string that a line above opened
			else if (token == ")") literal = !calls[parens--] && last ~ /^["\047]/
			else if (token == "format" && last == ":" && before == ")" && literal && fresh)
				flag(n, "a literal is formatted by string.format, never (\"...\"):format (.agents/rules/lua.md)")
			before = last; last = token
		}
	}
	# the line without the text of its long brackets, an empty literal where each one opens
	function own(s,   out, ends, i) {
		while (s != "") {
			if (inlong) {
				ends = "]" level "]"
				if (!(i = index(s, ends))) break
				s = substr(s, i + length(ends)); inlong = 0
			}
			else if (match(s, /\[=*\[/)) {
				out = out substr(s, 1, RSTART - 1) "\"\""; level = substr(s, RSTART + 1, RLENGTH - 2); inlong = 1
				s = substr(s, RSTART + RLENGTH)
			}
			else return out s
		}
		return out
	}
	{
		code = own($0); if (cut = comment(code)) code = substr(code, 1, cut - 1)
		bare = code
		literalformat(bare, NR, every || (NR in mine))
		while (match(code, /require[[:space:]]*\(?[[:space:]]*"[^"]+"/)) {
			module = substr(code, RSTART, RLENGTH); sub(/^[^"]*"/, "", module); sub(/"$/, "", module)
			if (module in required)
				flag(NR, "requires " module " again, as line " required[module] " does; one local holds the module (.agents/rules/lua.md)")
			else
				required[module] = NR
			code = substr(code, RSTART + RLENGTH)
		}
		line = $0; if (cut = comment(line)) line = substr(line, 1, cut - 1)
		gsub(/"([^"\\]|\\.)*"/, "\"\"", line); gsub(/\047([^\047\\]|\\.)*\047/, "\"\"", line)
		d = indent(line)

		# local f, local function f(a, b), function(a): the names a line declares, of the lines the change adds
		if (every || (NR in mine)) {
			gsub(/"([^"\\]|\\.)*"/, "\"\"", bare); gsub(/\047([^\047\\]|\\.)*\047/, "\"\"", bare)
			if (match(bare, /^[[:space:]]*local[[:space:]]+[^=(]*/) && bare !~ /^[[:space:]]*local[[:space:]]+o[[:space:]]*=[[:space:]]*self:new\(/) {
				names = substr(bare, RSTART, RLENGTH); sub(/^[[:space:]]*local[[:space:]]+(function[[:space:]]+)?/, "", names)
				short(names, NR)
			}
			while (match(bare, /(^|[^A-Za-z0-9_])function[[:space:]]*([A-Za-z_][A-Za-z0-9_]*([.:][A-Za-z_][A-Za-z0-9_]*)*)?[[:space:]]*\([^)]*\)/)) {
				names = substr(bare, RSTART, RLENGTH); sub(/^[^(]*\(/, "", names); sub(/\)$/, "", names)
				short(names, NR); bare = substr(bare, RSTART + RLENGTH)
			}
		}

		if (line ~ /\[[[:space:]]*#[[:space:]]*[A-Za-z_][A-Za-z0-9_.]*[[:space:]]*\+[[:space:]]*1[[:space:]]*\][[:space:]]*=[^=]/)
			flag(NR, "an append is table.insert, never t[#t + 1] = v (.agents/rules/lua.md)")

		# local format = string.format, local alu, jump = insn.alu, insn.jump: a cache of what the module names
		if (match(line, /^local[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=[[:space:]]*require[^A-Za-z0-9_]/)) {
			held = line; sub(/^local[[:space:]]+/, "", held); sub(/[^A-Za-z0-9_].*$/, "", held); modules[held] = 1
		}
		else if (host && (every || (NR in mine)) && (aliased = alias(line)) != "")
			flag(NR, "a top-level local aliases " aliased "; a function of a module is called through the module (.agents/rules/lua.md)")

		# if x == nil then return nil, y end, then return x, ...: one return whose value is the choice
		if (line ~ /^[[:space:]]*$/) ;
		else if (match(line, /^[[:space:]]*if[[:space:]]+(not[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*([[:space:]]*==[[:space:]]*nil)?[[:space:]]+then[[:space:]]*$/)) {
			tested = line; sub(/^[[:space:]]*if[[:space:]]+(not[[:space:]]+)?/, "", tested); sub(/[^A-Za-z0-9_].*$/, "", tested)
			chosen = 1; chose = NR
		}
		else if (chosen == 1 && line ~ /^[[:space:]]*return[[:space:]]+nil[[:space:]]*,/) chosen = 2
		else if (chosen == 2 && line ~ /^[[:space:]]*end[[:space:]]*$/) chosen = 3
		else {
			if (chosen == 3 && line ~ ("^[[:space:]]*return[[:space:]]+" tested "[[:space:]]*,"))
				flag(chose, "an if that returns nil above a return of " tested " is one return whose value is the choice, " tested " and f(v) or v (.agents/rules/lua.md)")
			chosen = 0
		}

		# if not x then x = d end, if x then t = a else t = b end: an if over a value that assigns in its arms
		stmt = code; gsub(/^[[:space:]]+|[[:space:]]+$/, "", stmt)
		# if kinds[kind].keyless then, if indexed then over local indexed = kinds[kind].indexed, until the function ends
		if (code ~ /^(end|local function|function)/) split("", held_flag)
		if (match(stmt, /^local[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=[[:space:]]*[A-Za-z_][A-Za-z0-9_.]*\[[A-Za-z_][A-Za-z0-9_.]*\]\.[A-Za-z_][A-Za-z0-9_]*$/)) {
			field = stmt; sub(/^[^=]*=[[:space:]]*/, "", field)
			name = stmt; sub(/^local[[:space:]]+/, "", name); sub(/[^A-Za-z0-9_].*$/, "", name); held_flag[name] = field
		}
		if ((every || (NR in mine)) && match(stmt, /^(else)?if[[:space:]]/)) {
			test = substr(stmt, RLENGTH + 1); sub(/[[:space:]]then([[:space:]].*)?$/, "", test)
			if ((field = rowflag(test)) != "")
				flag(NR, "an if tests " field "; the row names the function that does its step, and the caller calls it (.agents/rules/lua.md)")
		}
		if (stmt != "") {
			held = 0
			if (ifs) {
				held = 1
				if (NR in mine) ifresh = 1
				if (stmt == "end") { choice(ifstart, iftest, iffirst, ifsecond, ifs, ifresh || every, ifstep); ifs = 0 }
				else if (ifs == 1 && stmt == "else" && iffirst != "") ifs = 2
				else if (ifs == 1 && iffirst == "" && (iffirst = target(stmt)) != "") ifstep = stmt
				else if (ifs == 2 && ifsecond == "" && (ifsecond = target(stmt)) != "") ;
				else { ifs = 0; held = 0 }
			}
			if (!held && !oneline(stmt, NR, every || (NR in mine)) && match(stmt, /^if[[:space:]].*[[:space:]]then$/)) {
				ifs = 1; ifstart = NR; ifresh = every || (NR in mine); iffirst = ifsecond = ""
				iftest = substr(stmt, 4, length(stmt) - 8)
			}
		}

		# a function written as the value of a table field, read at its end: a body of one statement stays
		if (inline && d == inlined && line ~ /^[[:space:]]*end([^A-Za-z0-9_]|$)/) {
			if (NR - inline > 2)
				flag(inline, "a function of more than one statement inline in a table field; a named local function referenced by name (.agents/rules/lua.md)")
			inline = 0
		}
		if (line ~ /[{,][[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=[[:space:]]*function[[:space:]]*\(/ &&
		    line !~ /[^A-Za-z0-9_]end([^A-Za-z0-9_]|$)/) {
			inline = NR; inlined = d
		}

		# the argument table of a call, collected to its closing brace
		if (!intable && match(line, /[A-Za-z0-9_\])][[:space:]]*\(?[[:space:]]*\{/)) {
			intable = 1; tstart = NR; text = substr(line, RSTART + RLENGTH - 1); depthb = 0; tfresh = 0
		}
		else if (intable) text = text "," line
		if (intable) {
			if (every || (NR in mine)) tfresh = 1
			t = (tstart == NR ? text : line)
			depthb += gsub(/\{/, "{", t) - gsub(/\}/, "}", t)
			if (depthb <= 0) {
				nt++; tline[nt] = tstart; tnew[nt] = tfresh; fields(text, nt)
				for (o = 1; o < nt; o++) {
					if (!tnew[nt] && !tnew[o]) continue
					shared = 0
					for (key in pairs) { split(key, kp, SUBSEP); if (kp[1] == nt && ((o, kp[2]) in pairs)) shared++ }
					if (shared >= 3) {
						flag(tstart, "the call on line " tline[o] " spells " shared " of these fields too; declare the table once")
						break
					}
				}
				intable = 0
			}
		}

		# an if/elseif chain, its branches and the steps each one takes
		if (line ~ /^[[:space:]]*if[[:space:]].*[[:space:]]then[[:space:]]*$/) { open[d] = 1; nb[d] = 0; start[d] = NR; branch(d); next }
		if (open[d] && line ~ /^[[:space:]]*(elseif[[:space:]].*[[:space:]]then|else)[[:space:]]*$/) { branch(d); next }
		if (open[d] && line ~ /^[[:space:]]*end[[:space:]]*[),]?[[:space:]]*$/) { compare(d); open[d] = 0; next }
		if (d > 0 && open[d - 1]) {
			h = head(line)
			if (h != "") { b = nb[d - 1]; len[d - 1, b]++; step[d - 1, b, len[d - 1, b]] = h }
		}
	}
	END { exit !found }
	' < "$file" && status=1
	repeated "$file" && status=1
done

exit $status

