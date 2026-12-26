#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names the shapes of a C function a review passes over: a lock taken at more than one site of one
# function, where the section between is a helper of its own; one buffer freed at more than one site
# of one function, the end and each raise path, where a userdata the collector frees is the shape; a
# function past thirty lines or nested past two blocks, which is more than one job;
# a per-item buffer sized by a maximum, n * LUARCU_MAXKEY, which is packed by each
# item's length; a function that existed at CHECK_BASE and that the diff grows by five lines or
# more, whose new step is a helper of its own; and one condition tested at two sites of one function,
# the bracket of a guard, which is a pair of helpers that mirror; a function that branches more than
# four ways, by its if, for, while and switch, which does several jobs whatever its length; and, in a
# C module of Lua, one that includes lua.h, lauxlib.h or lunatik.h, a loop that searches or classifies
# characters, which the C library or the Lua beside it does. A Lua file is held to the same length,
# depth and branches, counted by its if, elseif, for, while and repeat, and each Lua function the
# change adds or grows past them is named; so is a loop that appends each element of a sequence, which
# table.move or table.concat does, and a local function named after one of Lua's math library. It reads
# line by line: a search a helper makes for the loop, and a loop that appends by another spelling than a
# table.insert alone in `for _, v in ipairs(t) do`, it does not see.
# Takes file paths and reads the functions
# the diff against CHECK_BASE (default HEAD) touches, every function of a file the repository does
# not track; CHECK_ALL=1 reads every function. What the generated and vendored keys of the project's
# .agents/harness.conf name, the build's output and code another project wrote, is not read.
# Annotates, does not fail: a lock retaken after a wait is a shape the reader decides on, and the
# line names where to look. The review answers each line of a function with its jobs listed, and the fixup
# that splits them or the reason they are one, and a line on a loop or a name with the call or why it stays.
#
# Usage: [CHECK_BASE=origin/master] bash tools/checks/function-shape.sh <file.c|file.lua>...

base=${CHECK_BASE:-HEAD}
. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"
generated=$(project_conf generated)
vendored=$(project_conf vendored)
# names of their own: bash sets LINES to the terminal's height after each command a terminal runs
MAXLINES=30 MAXDEPTH=3 MAXBRANCHES=4
branched='%s:%d: %s branches %d ways: each arm is a function, a dispatch a table of its handlers\n'

# each line of the Lua on stdin that does what a call of Lua's library does, as "line message"
luacalls() {
	awk "$lua_awk"'
	{ code = luacode($0) }
	code ~ /^[ \t]*$/ { next }
	head && !body && code ~ ("^[ \t]*table\\.insert\\([^,]+, *" element "\\)[ \t]*$") { body = 1; next }
	head && body && code ~ /^[ \t]*end[ \t]*$/ {
		printf "%d appends a sequence element by element: table.move copies it, table.concat joins its parts\n", head
	}
	{ head = 0; body = 0 }
	code ~ /^[ \t]*for [A-Za-z0-9_]+, *[A-Za-z0-9_]+ in ipairs\(.*\) do[ \t]*$/ {
		element = code; sub(/^[ \t]*for [A-Za-z0-9_]+, */, "", element); sub(/ .*/, "", element); head = NR
	}
	code ~ /^[ \t]*local function (abs|ceil|floor|fmod|max|min|modf|tointeger|ult)[ \t]*\(/ {
		name = code; sub(/^[ \t]*local function /, "", name); sub(/[ \t]*\(.*/, "", name)
		printf "%d %s is math.%s of Lua'"'"'s library\n", NR, name, name
	}'
}

# each top-level function of the Lua on stdin, a named function to the end at column 0, as
# "name start lines depth branches", read past strings, comments and long brackets
luafunctions() {
	awk "$lua_awk"'
	{ code = luacode($0) }
	!infn && (code ~ /^(local[ \t]+)?function[ \t]+[A-Za-z_][A-Za-z0-9_.:]*[ \t]*\(/ ||
	          code ~ /^[A-Za-z_][A-Za-z0-9_.]*[ \t]*=[ \t]*function[ \t]*\(/) {
		if (code ~ /[^A-Za-z0-9_]end[ \t]*$/) next
		name = code; sub(/^(local[ \t]+)?(function[ \t]+)?/, "", name); sub(/[ \t]*[=(].*$/, "", name)
		infn = 1; start = NR; lines = 0; depth = 0; deepest = 0; branches = 0
		next
	}
	infn && code ~ /^end([^A-Za-z0-9_]|$)/ { print name, start, lines, deepest, branches; infn = 0; next }
	infn {
		lines++
		gsub(/[^A-Za-z0-9_]/, " ", code); n = split(code, word, " ")
		for (i = 1; i <= n; i++) {
			if (word[i] ~ /^(if|do|function|repeat)$/) { if (++depth > deepest) deepest = depth }
			else if (word[i] ~ /^(end|until)$/) depth--
			if (word[i] ~ /^(if|elseif|for|while|repeat)$/) branches++
		}
	}'
}

for file in "$@"; do
	[ -n "$generated" ] && [[ $file =~ $generated ]] && continue
	[ -n "$vendored" ] && [[ $file =~ $vendored ]] && continue
	case "$file" in *.c|*.h|*.lua) ;; *) continue ;; esac
	[ -f "$file" ] || continue
	changed=""
	existed=""
	if [ -z "${CHECK_ALL:-}" ] && git -C "$(dirname "$file")" ls-files --error-unmatch ":(literal)$(basename "$file")" >/dev/null 2>&1; then
		changed=$(filediff "$file" "$base" |
			awk '/^@@/ { split($3, p, ","); from = substr(p[1], 2); n = (p[2] == "" ? 1 : p[2]); if (n > 0) print from, n }')
		[ -n "$changed" ] || continue
	fi
	if [[ $file == *.lua ]]; then
		# the functions the file had at the base, which a change grows rather than writes
		[ -z "$changed" ] || existed=$(atbase "$file" | luafunctions)
		luafunctions < "$file" | f="$file" awk -v changed="$changed" -v existed="$existed" -v all="${CHECK_ALL:-}" \
			-v LINES=$MAXLINES -v DEPTH=$MAXDEPTH -v BRANCHES=$MAXBRANCHES -v BRANCHED="$branched" '
		BEGIN {
			f = ENVIRON["f"]
			m = split(existed, rows, "\n")
			for (i = 1; i <= m; i++) { split(rows[i], p, " "); had[p[1]] = 1; oldlines[p[1]] = p[3]; oldbranches[p[1]] = p[5] }
		}
		{
			name = $1; start = $2; lines = $3; deepest = $4; branches = $5
			# untracked, every function; tracked, one the change adds, or grows in length or in branches
			if (!all && changed != "" && (name in had) && lines <= oldlines[name] && branches <= oldbranches[name]) next
			if (lines > LINES)
				printf "%s:%d: %s runs %d lines: more than one job, each a function\n", f, start, name, lines
			if (deepest >= DEPTH)
				printf "%s:%d: %s nests %d blocks deep: a block is a helper\n", f, start, name, deepest
			if (branches > BRANCHES) printf BRANCHED, f, start, name, branches
		}'
		luacalls < "$file" | f="$file" awk -v changed="$changed" '
		BEGIN { f = ENVIRON["f"]; n = split(changed, ranges, "\n") }
		{
			line = $1; added = !n
			for (i = 1; i <= n; i++) { split(ranges[i], p, " "); if (line >= p[1] && line < p[1] + p[2]) added = 1 }
			sub(/^[0-9]+ /, "")
			if (added) printf "%s:%d: %s\n", f, line, $0
		}'
		continue
	fi
	if [ -n "$changed" ]; then
		# the functions the file had at the base and their length, which a change grows rather than writes
		existed=$(atbase "$file" | awk '
			!infn && /^[A-Za-z_].*\(/ && !/;[ \t]*$/ && !/^#/ && !/^\/\*/ { hdr = NR; h = $0; sub(/\(.*/, "", h); sub(/.*[ \t*]/, "", h) }
			!infn && /^\{[ \t]*$/ && hdr && NR - hdr <= 4 { infn = 1; len = 0; next }
			infn && /^\}/ { print h, len; infn = 0; hdr = 0; next }
			infn { len++ }')
	fi
	module=
	! grep -qE '^#include[[:space:]]*[<"](lua|lauxlib|lunatik)\.h[>"]' "$file" || module=1
	f="$file" awk -v changed="$changed" -v existed="$existed" -v module="$module" \
		-v LINES=$MAXLINES -v DEPTH=$MAXDEPTH -v BRANCHES=$MAXBRANCHES -v BRANCHED="$branched" "$c_awk"'
	BEGIN {
		f = ENVIRON["f"]
		n = split(changed, ranges, "\n")
		for (i = 1; i <= n; i++) { split(ranges[i], p, " "); from[i] = p[1]; to[i] = p[1] + p[2] - 1 }
		m = split(existed, names, "\n"); for (i = 1; i <= m; i++) { split(names[i], p, " "); old[p[1]] = p[2] }
		SITES = 2; GROWS = 5
		WORD = "(^|[^A-Za-z0-9_])"
		BRANCH = WORD "(if|for|while|switch|[a-z_]*for_each[a-z_]*)[ \t]*\\("
		LOOP = WORD "(for|while|do)([^A-Za-z0-9_]|$)"
		TEXT = WORD "(is(x?digit|space|alpha|alnum|upper|lower|punct)|str(chr|chrnul|rchr|ncmp|ncasecmp|str|pbrk|tok|tok_r|sep)|sscanf)[ \t]*\\("
	}
	function touched(s, e,   i) {
		if (n == 0) return 1
		for (i = 1; i <= n; i++) if (from[i] <= e && to[i] >= s) return 1
		return 0
	}
	function report(   lock, msg) {
		if (!touched(start, NR)) return
		for (lock in sites) if (sites[lock] >= SITES)
			printf "%s:%d: %s takes %s at %d sites: the section between is a helper of its own\n", f, start, name, lock, sites[lock]
		for (buf in frees) if (frees[buf] >= SITES)
			printf "%s:%d: %s frees %s at %d sites, the end and each raise path: a buffer the collector frees is a userdata\n", f, start, name, buf, frees[buf]
		if (lines > LINES)
			printf "%s:%d: %s runs %d lines: more than one job, each a function\n", f, start, name, lines
		if (maxdepth >= DEPTH)
			printf "%s:%d: %s nests %d blocks deep: a block is a helper\n", f, start, name, maxdepth
		if (branches > BRANCHES) printf BRANCHED, f, start, name, branches
		if (module && walks)
			printf "%s:%d: %s walks a text in a loop: strtoll'"'"'s endptr, strspn or strcspn answers it in C, and a text the Lua beside it reads is split there by a pattern\n", f, start, name
		if (slot != "")
			printf "%s:%d: %s sizes a slot by a maximum (%s): a per-item buffer is packed by each item'"'"'s length\n", f, start, name, slot
		if ((name in old) && lines - old[name] >= GROWS)
			printf "%s:%d: %s grows by %d lines: the step they take is a helper of its own, a guard around a call a pair of helpers that mirror\n", f, start, name, lines - old[name]
		for (cond in conds) if (conds[cond] >= SITES)
			printf "%s:%d: %s tests (%s) at %d sites: the bracket it opens and closes is a pair of helpers that mirror\n", f, start, name, cond, conds[cond]
	}
	!infn && /^[A-Za-z_].*\(/ && !/;[ \t]*$/ && !/^#/ && !/^\/\*/ { hdr = NR; hname = $0; sub(/\(.*/, "", hname); sub(/.*[ \t*]/, "", hname) }
	!infn && /^\{[ \t]*$/ && hdr && NR - hdr <= 4 {
		infn = 1; start = hdr; name = hname; lines = 0; depth = 0; maxdepth = 0; slot = ""
		branches = 0; loop = 0; walks = 0; incomment = 0
		delete sites; delete frees; delete conds
		next
	}
	infn {
		if ($0 ~ /^\}/) { report(); infn = 0; hdr = 0; next }
		lines++
		if ($0 ~ /^[ \t]+if \(.*\)[ \t]*$/) { cond = $0; sub(/^[ \t]+if \(/, "", cond); sub(/\)[ \t]*$/, "", cond); conds[cond]++ }
		code = ccode($0)
		if (code !~ /^[ \t]*#/) branches += gsub(BRANCH, "&", code)
		if (!loop && code ~ LOOP) { loop = 1; level = depth; opened = 0; parens = 0 }
		if (loop && code ~ TEXT) walks = 1
		if (loop) parens += gsub(/\(/, "(", code) - gsub(/\)/, ")", code)
		line = code
		opens = gsub(/\{/, "{", line); closes = gsub(/\}/, "}", line)
		depth += opens; if (depth > maxdepth) maxdepth = depth
		if (loop && depth > level) opened = 1
		depth -= closes
		# a loop ends at the brace that closes it, or at the statement that is its body
		if (loop && depth <= level && (opened || (!parens && code ~ /;[ \t]*$/))) loop = 0
		if (match(line, /(rcu_read_lock|lunatik_lock|spin_lock[a-z_]*|mutex_lock|read_lock|write_lock)\(/))
			sites[substr(line, RSTART, RLENGTH - 1)]++
		if (match(line, /(kfree|kvfree|kfree_sensitive|kvfree_sensitive|lunatik_free|kfree_rcu|kvfree_rcu)\([^,)]+/)) { buf = substr(line, RSTART, RLENGTH); sub(/.*\(/, "", buf); frees[buf]++ }
		if (match(line, /\*[ \t]*[A-Za-z_]*(MAX|BUFFERSIZE)[A-Za-z_]*/) && slot == "") { slot = substr(line, RSTART + 1, RLENGTH - 1); sub(/^[ \t]+/, "", slot) }
	}
	' < "$file"
done
exit 0

