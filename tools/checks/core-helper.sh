#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names a sequence of calls a change adds to a C or a Lua file of the project's own tree that the same
# file, another of the tree or one of a repository beside it already spells: the sequence is one helper.
# For C it goes in the header the helper key of the project's .agents/harness.conf names (project.sh) when
# its calls are the core's: in luainkernel/lunatik, lua_pushnil, the errno's name and return 2, written in
# each binding, are one lunatik_pushfail.
# A line is read for its shape, the calls it makes and what it returns, with the
# arguments and the name an assignment stores into left out, but the constants a Lua call names, which say
# what the step does, so the same steps
# over different values read as one sequence: three lines of a function in a row, 30 characters or more
# of shape, two of them calls; the line that names a Lua function counts as one, so a body of two lines
# is read where another function of its name spells it, and the fields of a table constructor are values and no steps,
# but for the body of a function one holds. The files read, and those a sequence is compared with,
# are those the code key names, less its generated, vendored and tests keys, and the files of one
# language alone. The repositories beside a tree are its submodules, the project that mounts this
# harness and that project's submodules and projects, each read by its own keys, the harness and another
# checkout of the tree's own repository left out: a tree checked out alone, as in its CI, has none.
#
# Heuristic: it nudges at edit time and in review, it does not rewrite. Reads the
# lines the diff against CHECK_BASE (default HEAD) adds, every line of a file the
# repository does not track; prints one finding per line and exits 1 when there
# are any, each answered with the helper or with the reason the calls are the sequence of the kernel's API,
# as two encryptions that set up one request each. A file the change creates and has not staged is read
# beside the others it is handed with. A step repeated on one line alone, and Lua outside a function, it does
# not see.
# Files outside its scope are skipped silently, so callers can pass any path.
#
# Usage: [CHECK_BASE=origin/master] bash tools/checks/core-helper.sh <file.c|file.h|file.lua>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

status=0
base=${CHECK_BASE:-HEAD}

# the language <file> is written in, c or lua; fails for any other
language() {
	case "$1" in
		*.c|*.h) echo c ;;
		*) islua "$1" && echo lua ;;
	esac
}

# the paths of the checkout <top> that are of <lang>, each NUL ended
written() {
	if [ "$2" = c ]; then
		git -C "$1" ls-files -z '*.[ch]'
	else
		git -C "$1" ls-files -z '*.lua'
		git -C "$1" grep -zlE '^#!.*[/ ]lua' -- ':(exclude,glob)**/*.*'
	fi
}

# the files of <lang> the checkout <top> tracks that are the project's own, each NUL ended, as project_code and the
# tests key read them, with each key read once
sources() {
	local code generated vendored tests
	code=$(project_conf code "$1"); generated=$(project_conf generated "$1")
	vendored=$(project_conf vendored "$1"); tests=$(project_conf tests "$1")
	written "$1" "$2" | grep -zE -- "${code:-^$}" | grep -zvE -- "${generated:-^$}" |
		grep -zvE -- "${vendored:-^$}" | grep -zvE -- "${tests:-^$}"
}

# the submodules of the checkout <top> that are checked out, a path a line
mounted() {
	local path
	git -C "$1" ls-files -s | sed -n 's/^160000 [^\t]*\t//p' | while IFS= read -r path; do
		[ ! -e "$1/$path/.git" ] || printf '%s\n' "$1/$path"
	done
}

# the checkouts beside <top> a sequence is compared with, a path a line
beside() {
	local top=$1 root repo other path harness
	root=$(project_root); harness=$(harness_root); repo=$(project_repo "$top")
	{
		mounted "$top"
		printf '%s\n' "$root"
		mounted "$root"
		for path in $(project_projects); do printf '%s\n' "$root/$path"; done
	} | sort -u | while IFS= read -r other; do
		[ -e "$other/.git" ] && ! [ "$other" -ef "$top" ] && ! [ "$other" -ef "$harness" ] || continue
		# a layer over the harness and the harness of another mount are no code of a project
		! [ -f "$other/tools/checks/project.sh" ] && ! project_layer "$other" || continue
		[ -z "$repo" ] || [ "$(project_repo "$other")" != "$repo" ] || continue
		printf '%s\n' "$other"
	done
}

repeated() {
	local file="$1" lang lines top others=() other tree listed
	lines=$(added "$file")
	[ -n "$lines" ] || return 1
	lang=$(language "$file")
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null) || return 1
	# the same for every file of one language and one tree, so each is listed once
	listed=$list/$lang.$(printf '%s' "$top" | cksum | tr ' ' .)
	[ -f "$listed" ] || while IFS= read -r tree; do
		sources "$tree" "$lang" | while IFS= read -r -d '' other; do
			[ ! -f "$tree/$other" ] || printf '%s\0' "$tree/$other"
		done
	done < <(printf '%s\n' "$top"; beside "$top") > "$listed"
	while IFS= read -r -d '' other; do
		[ "$other" -ef "$file" ] || others+=("$other")
	done < "$listed"
	# a file the change creates and has not staged is read beside the others it passes
	for other in "${unstaged[@]}"; do
		! [ "$other" -ef "$file" ] && [ "$(language "$other")" = "$lang" ] || continue
		# ./ keeps a relative one from being read as name=value, which an operand of awk may be
		[[ $other == /* ]] || other=./$other
		others+=("$other")
	done

	file="$file" top="$top/" header="$(project_conf helper "$top")" awk -v added="$lines" -v lang="$lang" "$lua_awk"'
	BEGIN {
		file = ENVIRON["file"]; top = ENVIRON["top"]; header = ENVIRON["header"]
		K = 3; Q = "\047"
		if (added == "all") every = 1
		else { m = split(added, a, "\n"); for (i = 1; i <= m; i++) mine[a[i]] = 1 }
		where = (lang == "c" && header != "" ? ", in " header " when its calls are the core'"'"'s" : "")
		rule = (lang == "c" ? ".agents/rules/c.md, Helpers" : ".agents/rules/lua.md")
	}
	# the constants among the arguments of a Lua call, which say what the step does and not over which value
	function constants(s,   out) {
		while (match(s, /[A-Za-z_][A-Za-z0-9_.]*/)) {
			if (substr(s, RSTART, RLENGTH) ~ /(^|\.)[A-Z][A-Z0-9_]+$/) out = out (out == "" ? "" : ", ") substr(s, RSTART, RLENGTH)
			s = substr(s, RSTART + RLENGTH)
		}
		return out
	}
	function shape(s,   from, past, kept) {
		sub(/\\$/, "", s)
		gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(/[ \t]+/, " ", s)
		while (match(s, /\([^()]*\)/)) {
			# read before constants(), whose match sets RSTART and RLENGTH again
			from = RSTART; past = RSTART + RLENGTH
			kept = (lang == "lua" ? constants(substr(s, from + 1, past - from - 2)) : "")
			s = substr(s, 1, from - 1) "\001" kept "\002" substr(s, past)
		}
		gsub(/\001/, "(", s); gsub(/\002/, ")", s)
		if (lang == "lua") sub(/^(local )?[A-Za-z_][A-Za-z0-9_.]*( ?<[a-z]+>)?(, ?[A-Za-z_][A-Za-z0-9_.]*( ?<[a-z]+>)?)* ?= /, "_ = ", s)
		else sub(/^[A-Za-z_][A-Za-z0-9_ *]*[A-Za-z0-9_] ?= /, "_ = ", s)
		sub(/ ?\{$/, "", s)
		return s
	}
	function named(s) { return s ~ /^(local )?function [A-Za-z_]/ }
	function calls(s,   t, name) {
		if (named(s)) return 0
		t = s
		while (match(t, /[A-Za-z_][A-Za-z0-9_]*\(/)) {
			name = substr(t, RSTART, RLENGTH - 1)
			if (name !~ /^(if|for|while|switch|return|sizeof|unlikely|likely|and|or|not|function|elseif|until|in)$/) return 1
			t = substr(t, RSTART + RLENGTH)
		}
		return 0
	}
	# the code of a line of C, its comments out and its strings emptied
	function ccode(s) {
		if (incomment) { if (s !~ /\*\//) return ""; sub(/^.*\*\//, "", s); incomment = 0 }
		gsub(/\/\*([^*]|\*+[^*\/])*\*+\//, "", s)
		if (s ~ /\/\*/) { sub(/\/\*.*$/, "", s); incomment = 1 }
		gsub(/"([^"\\]|\\.)*"/, "\"\"", s); gsub(Q "([^" Q "\\\\]|\\\\.)" Q, Q Q, s)
		return s
	}
	# whether the line of Lua opens inside a table constructor, and no function the constructor holds; follows
	# what the line opens and closes, a brace or a block, whose word a for and a while spell do and an if then
	function field(s,   was, word) {
		was = nest ~ /t$/
		while (match(s, /[{}]|[A-Za-z_][A-Za-z0-9_]*/)) {
			word = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
			if (word == "{") nest = nest "t"
			else if (word ~ /^(function|do|if|repeat)$/) nest = nest "b"
			else if (word ~ /^(\}|end|until)$/) sub(/.$/, "", nest)
		}
		return was
	}
	# whether the line is in a function body, whose brace is open in C and whose end in Lua stands at column 0
	function inside(s,   was) {
		was = depth > 0
		if (lang == "c") depth += gsub(/\{/, "{", s) - gsub(/\}/, "}", s)
		else if (depth) { if (s ~ /^end([^A-Za-z0-9_]|$)/) depth = was = 0 }
		else if (s ~ /^[^ \t].*[^A-Za-z0-9_]function[^A-Za-z0-9_(]*[A-Za-z0-9_.:]*[ \t]*\([^()]*\)[ \t]*$/ ||
		         s ~ /^function[ \t]+[A-Za-z0-9_.:]+[ \t]*\([^()]*\)[ \t]*$/) depth = 1
		return was
	}
	# reports the sequence w at the line <line>, the <i>th of the file, unless it goes on from the one before
	function report(w, line, i, there,   p) {
		split(there, p, ":")
		if (!((p[1], w) in told) && !(p[1] in last && i - last[p[1]] < K)) {
			printf "%s:%d: spells %s as %s does; a sequence two places spell is one helper%s (%s)\n", file, line, w, there, where, rule
			told[p[1], w] = 1; found = 1
		}
		last[p[1]] = i
	}
	FNR == 1 { n = 0; incomment = 0; inlong = 0; depth = 0; nest = ""; own = FILENAME == "-" }
	{
		s = (lang == "c" ? ccode($0) : luacode($0))
		if (s ~ /^[ \t]*$/) next
		infield = lang == "lua" && field(s)
		# a sequence lives in a function body: a line at file scope ends the one before it
		if (!inside(s)) {
			n = 0
			# the line that names a Lua function opens its sequence: two short bodies under one name are one function
			if (lang != "lua" || !depth || !named(s)) next
		}

		if (infield) next
		s = shape(s)
		if (lang == "c" ? s ~ /^(|\{|\}|\};|\} while \(\)|else|do|break;|default:|case .*:|\*.*|#.*)$/ :
		                  s ~ /^(|[{}(),;]+|end[),;]*|else|do|then|repeat|break|return)$/) next
		n++; txt[n] = s; at[n] = FNR; new[n] = own && (every || (FNR in mine))
		if (n < K) next

		# a window of K lines, two of them calls, not one call repeated, and long enough not to be boilerplate
		w = ""; size = 0; fresh = 1; c = 0; same = 1
		for (i = n - K + 1; i <= n; i++) {
			w = w (w == "" ? "" : " | ") txt[i]; size += length(txt[i]); c += calls(txt[i])
			if (!new[i]) fresh = 0
			if (txt[i] != txt[n]) same = 0
		}
		if (size < 30 || c < 2 || same) next

		if (own) { windows++; seq[windows] = w; line[windows] = at[n - K + 1]; isnew[windows] = fresh; places[w] = places[w] " " windows; next }
		there = FILENAME; sub(/^\.\//, "", there); if (index(there, top) == 1) there = substr(there, length(top) + 1)
		if (!(w in seen)) seen[w] = there ":" at[n - K + 1]
	}
	# the window of the file that spells what the <j>th does and shares no line with it, an earlier one or
	# one that was there before the change; 0 for none
	function twin(j,   p, m, i, k) {
		m = split(places[seq[j]], p, " ")
		for (i = 1; i <= m; i++) {
			k = p[i] + 0
			if ((k < j && line[j] - line[k] >= K) || (k > j && !isnew[k] && line[k] - line[j] >= K)) return k
		}
		return 0
	}
	END {
		for (j = 1; j <= windows; j++) {
			if (!isnew[j]) continue
			if (seq[j] in seen) report(seq[j], line[j], line[j], seen[seq[j]])
			else if (k = twin(j)) report(seq[j], line[j], line[j], "line:" line[k])
		}
		exit !found
	}
	' "${others[@]}" - < "$file"
}

list=$(mktemp -d) || exit 1
trap 'rm -rf "$list"' EXIT
targets=()
for file in "$@"; do
	[ -f "$file" ] && language "$file" > /dev/null || continue
	# the path in the tree, so that a checkout under a directory named lib is not all in scope
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null) || continue
	path=$(git -C "$(dirname "$file")" rev-parse --show-prefix)${file##*/}
	project_code "$top" "$path" && ! project_has tests "$top" "$path" && targets+=("$file")
done
unstaged=()
for file in "${targets[@]}"; do
	git -C "$(dirname "$file")" ls-files --error-unmatch ":(literal)$(basename "$file")" > /dev/null 2>&1 || unstaged+=("$file")
done
for file in "${targets[@]}"; do
	repeated "$file" && status=1
done

exit $status

