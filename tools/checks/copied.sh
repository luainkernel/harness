#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names a function a change adds or edits in a C file of the project's own tree that spells a run of tokens
# a function of code another project wrote spells, the C the vendored key of its .agents/harness.conf names,
# the Lua of lua/ and luac/ or klibc in luainkernel/lunatik: that code is reused, not copied
# (.agents/rules/code.md). A run is RUN tokens or more,
# comments and literals left out, made of K-token sequences both functions spell and no other C file
# of the tree does: a sequence the tree spells elsewhere is its own idiom, a call of the Lua API or of
# the kernel's, not a copy. A function under a note `based on <function>() @ <path>` follows that
# method on purpose and is not named for the run it shares with it. Where a header of the vendored code
# declares <function>, the function under the note is named whatever it spells, since it can call <function>
# instead of following it. The files checked are those the code key names (project.sh),
# less the tests key's.
#
# Heuristic: it annotates, since a run can be the one way to write a loop. Reads the functions whose lines
# the diff against CHECK_BASE (default HEAD)
# adds, every function of a file the repository does not track; reads nothing where the submodules
# are not checked out or the project names no vendored code. Files outside its scope are skipped silently,
# so callers can pass any path.
#
# Usage: [CHECK_BASE=origin/master] bash tools/checks/copied.sh <file.c|file.h>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

status=0
base=${CHECK_BASE:-HEAD}
K=8
RUN=16

# each function of the files given, or of stdin with none, as
# "file<TAB>function<TAB>first line<TAB>last line<TAB>tokens", a file given under ./ by the rest of its path
functions() {
	awk '
	FNR == 1 { incomment = 0; depth = 0; name = ""; last = ""; called = ""; paren = 0; toks = "" }
	{
		s = $0
		if (incomment) { if (s !~ /\*\//) next; sub(/^([^*]|\*+[^*\/])*\*+\//, "", s); incomment = 0 }
		gsub(/\/\*([^*]|\*+[^*\/])*\*+\//, " ", s)
		if (s ~ /\/\*/) { sub(/\/\*.*$/, "", s); incomment = 1 }
		sub(/\/\/.*$/, "", s)
		if (match(s, /^[ \t]*#[ \t]*define[ \t]+[A-Za-z_][A-Za-z0-9_]*/)) { called = substr(s, RSTART, RLENGTH); sub(/.*[ \t]/, "", called); paren = 0 }
		if (s ~ /^[ \t]*#/) next
		gsub(/"([^"\\]|\\.)*"/, " S ", s); gsub(/\047([^\047\\]|\\.)*\047/, " N ", s)
		while (s != "") {
			if (match(s, /^[ \t]+/)) { s = substr(s, RLENGTH + 1); continue }
			if (match(s, /^[A-Za-z_][A-Za-z0-9_]*/)) { t = substr(s, 1, RLENGTH); if (depth == 0) last = t }
			else if (match(s, /^(0[xX][0-9a-fA-F]+|[0-9]+)[uUlL]*/)) t = "N"
			else if (match(s, /^(>>=|<<=|->|\+\+|--|&&|\|\||==|!=|<=|>=|\+=|-=|\*=|\/=|%=|&=|\|=|\^=|<<|>>)/)) t = substr(s, 1, RLENGTH)
			else { RLENGTH = 1; t = substr(s, 1, 1) }
			s = substr(s, RLENGTH + 1)
			if (depth == 0 && t == "(" && paren++ == 0) called = last
			if (depth == 0 && t == ")") paren--
			if (depth == 0 && t == ";") called = ""
			if (t == "{" && depth++ == 0) { name = called; toks = ""; first = FNR }
			if (depth > 0) toks = toks " " t
			if (t == "}" && --depth == 0) {
				if (name != "") { path = FILENAME; sub(/^\.\//, "", path); print path "\t" name "\t" first "\t" FNR "\t" toks }
				name = ""; called = ""
			}
		}
	}' "$@"
}

copied() {
	local file="$1" lines top forks=() others=()
	lines=$(added "$file")
	[ -n "$lines" ] || return 1
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null) || return 1
	vendored=$(project_conf vendored "$top")
	[ -n "$vendored" ] || return 1
	mapfile -d '' -t forks < <(cd "$top" && git ls-files -z --recurse-submodules '*.c' '*.h' 2> /dev/null | grep -zE "$vendored")
	[ ${#forks[@]} -gt 0 ] || return 1
	while IFS= read -r -d '' other; do
		! [ "$top/$other" -ef "$file" ] && others+=("$top/$other")
	done < <(git -C "$top" ls-files -z '*.[ch]' | grep -zvE "$vendored")

	{
		# ./ keeps a path from being read as name=value, which an operand of awk may be
		(cd "$top" && functions "${forks[@]/#/./}") | sed 's/^/F\t/'
		(cd "$top" && printf '%s\0' "${forks[@]/#/./}" | grep -z '\.h$' | xargs -0r grep -hoE '[A-Za-z_][A-Za-z0-9_]*\)? *\(') |
			sed -E 's/\)? *\($//; s/^/H\t/'
		functions "${others[@]}" | sed 's/^/B\t/'
		functions < "$file" | sed 's/^/T\t/'
	} | src="$file" awk -F '\t' -v K=$K -v RUN=$RUN -v added="$lines" '
	BEGIN {
		src = ENVIRON["src"]
		if (added == "all") every = 1
		else { m = split(added, a, "\n"); for (i = 1; i <= m; i++) mine[a[i]] = 1 }
		while ((getline line < src) > 0) text[++nl] = line
	}
	function touched(first, last,   i) {
		if (every) return 1
		for (i = first; i <= last; i++) if (i in mine) return 1
		return 0
	}
	# a note on one of the three lines above the body names the method the function follows
	function noted(first,   i) {
		for (i = first - 3; i < first; i++) if (i > 0 && match(text[i], /based on [A-Za-z_0-9]+\(\) @ [^ *]+/)) return substr(text[i], RSTART + 9, RLENGTH - 9)
		return ""
	}
	$1 == "H" { declared[$2] = 1; next }
	{
		n = split($6, t, " ")
		if ($1 == "T") { if (touched($4, $5)) { at[++nt] = $4; fn[nt] = $3; note[nt] = noted($4); size[nt] = n; for (i = 1; i <= n; i++) tok[nt, i] = t[i] } next }
		for (i = 1; i + K - 1 <= n; i++) {
			g = t[i]; for (j = i + 1; j < i + K; j++) g = g " " t[j]
			if ($1 == "F") { if (!(g in fork)) fork[g] = $3 "() @ " $2 }
			else back[g] = 1
		}
	}
	END {
		for (x = 1; x <= nt; x++) {
			callee = note[x]; sub(/\(.*/, "", callee)
			if (callee in declared) {
				printf "%s:%d: %s follows %s(), which a header declares: call it, in the frame or with the arguments that make its answer right (.agents/rules/code.md)\n", src, at[x], fn[x], callee
				found = 1
				continue
			}
			delete cov; delete from
			for (i = 1; i + K - 1 <= size[x]; i++) {
				g = tok[x, i]; for (j = i + 1; j < i + K; j++) g = g " " tok[x, j]
				if ((g in fork) && !(g in back)) { from[fork[g]] = 1; for (j = i; j < i + K; j++) cov[fork[g], j] = 1 }
			}
			for (f in from) {
				run = 0; best = 0
				for (i = 1; i <= size[x]; i++) if ((f, i) in cov) { if (++run > best) best = run } else run = 0
				if (best < RUN || f == note[x]) continue
				printf "%s:%d: %s spells %d tokens in a row as %s does; code another project wrote is reused, not copied, and a method followed takes the note `based on %s` (.agents/rules/code.md)\n", src, at[x], fn[x], best, f, f
				found = 1
			}
		}
		exit !found
	}'
}

for file in "$@"; do
	case "$file" in
		*.c|*.h) ;;
		*) continue ;;
	esac
	[ -f "$file" ] || continue
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null) || continue
	path=$(git -C "$(dirname "$file")" rev-parse --show-prefix)${file##*/}
	project_code "$top" "$path" && ! project_has tests "$top" "$path" || continue
	copied "$file" && status=1
done

exit $status

