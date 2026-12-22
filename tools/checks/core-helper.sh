#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names a sequence of calls a change adds to a C file of the project's own tree that another C file of
# the tree already spells: the sequence is one helper, in the header the helper key of the project's
# .agents/harness.conf names (project.sh) when its calls are the core's. luainkernel/lunatik#1584 wrote
# lua_pushnil, the errno's name and return 2 in luasocket_pushfail while #1595 wrote the same three
# lines in lualinux.c and luasignal.c, and the maintainer asked for lunatik_pushfail.
# A line is read for its shape, the calls it makes and what it returns, with the
# arguments and the name an assignment stores into left out, so the same steps
# over different values read as one sequence. The files read, and those a sequence is compared with,
# are those the code key names, less its generated, vendored and tests keys.
#
# Heuristic: it nudges at edit time and in review, it does not rewrite. Reads the
# lines the diff against CHECK_BASE (default HEAD) adds, every line of a file the
# repository does not track; prints one finding per line and exits 1 when there
# are any. Files outside its scope are skipped silently, so callers can pass any path.
#
# Usage: [CHECK_BASE=origin/master] bash tools/checks/core-helper.sh <file.c|file.h>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/added.sh"

status=0
base=${CHECK_BASE:-HEAD}

# the C files the checkout <top> tracks that are the project's own, each NUL ended, as project_code and the
# tests key read them, with each key read once
sources() {
	local code generated vendored tests
	code=$(project_conf code "$1"); generated=$(project_conf generated "$1")
	vendored=$(project_conf vendored "$1"); tests=$(project_conf tests "$1")
	git -C "$1" ls-files -z '*.[ch]' | grep -zE -- "${code:-^$}" | grep -zvE -- "${generated:-^$}" |
		grep -zvE -- "${vendored:-^$}" | grep -zvE -- "${tests:-^$}"
}

repeated() {
	local file="$1" lines top others=() other
	lines=$(added "$file")
	[ -n "$lines" ] || return 1
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null) || return 1
	while IFS= read -r -d '' other; do
		! [ "$top/$other" -ef "$file" ] && others+=("$top/$other")
	done < <(sources "$top")
	# a file the change creates and has not staged is read beside the others it passes
	for other in "${targets[@]}"; do
		! [ "$other" -ef "$file" ] && ! git -C "$(dirname "$other")" ls-files --error-unmatch ":(literal)$(basename "$other")" > /dev/null 2>&1 || continue
		# ./ keeps a relative one from being read as name=value, which an operand of awk may be
		[[ $other == /* ]] || other=./$other
		others+=("$other")
	done

	file="$file" top="$top/" header="$(project_conf helper "$top")" awk -v added="$lines" '
	BEGIN {
		file = ENVIRON["file"]; top = ENVIRON["top"]; header = ENVIRON["header"]
		K = 3; Q = "\047"
		if (added == "all") every = 1
		else { m = split(added, a, "\n"); for (i = 1; i <= m; i++) mine[a[i]] = 1 }
		where = (header == "" ? "" : ", in " header " when its calls are the core'"'"'s")
	}
	function shape(s) {
		sub(/\\$/, "", s)
		gsub(/^[ \t]+|[ \t]+$/, "", s); gsub(/[ \t]+/, " ", s)
		while (gsub(/\([^()]*\)/, "\001", s)) ;
		gsub(/\001/, "()", s)
		sub(/^[A-Za-z_][A-Za-z0-9_ *]*[A-Za-z0-9_] ?= /, "_ = ", s)
		sub(/ ?\{$/, "", s)
		return s
	}
	function calls(s,   t, n, name) {
		t = s; n = 0
		while (match(t, /[A-Za-z_][A-Za-z0-9_]*\(\)/)) {
			name = substr(t, RSTART, RLENGTH - 2)
			if (name !~ /^(if|for|while|switch|return|sizeof|unlikely|likely)$/) { n++; break }
			t = substr(t, RSTART + RLENGTH)
		}
		return n
	}
	FNR == 1 { n = 0; incomment = 0; depth = 0 }
	{
		s = $0
		if (incomment) { if (s !~ /\*\//) next; sub(/^.*\*\//, "", s); incomment = 0 }
		gsub(/\/\*([^*]|\*+[^*\/])*\*+\//, "", s)
		if (s ~ /\/\*/) { sub(/\/\*.*$/, "", s); incomment = 1 }
		gsub(/"([^"\\]|\\.)*"/, "\"\"", s); gsub(Q "([^" Q "\\\\]|\\\\.)" Q, Q Q, s)

		# a sequence lives in a function body: a line at file scope ends the one before it
		inbody = depth > 0
		depth += gsub(/\{/, "{", s) - gsub(/\}/, "}", s)
		if (!inbody) { n = 0; next }

		s = shape(s)
		if (s ~ /^(|\{|\}|\};|\} while \(\)|else|do|break;|default:|case .*:|\*.*|#.*)$/) next
		n++; txt[n] = s; at[n] = FNR; new[n] = (FILENAME == "-" && (every || (FNR in mine)))
		if (n < K) next

		# a window of K lines, two of them calls, not one call repeated, and long enough not to be boilerplate
		w = ""; size = 0; fresh = 1; c = 0; same = 1
		for (i = n - K + 1; i <= n; i++) {
			w = w (w == "" ? "" : " | ") txt[i]; size += length(txt[i]); c += calls(txt[i])
			if (!new[i]) fresh = 0
			if (txt[i] != txt[n]) same = 0
		}
		if (size < 30 || c < 2 || same) next

		there = FILENAME; sub(/^\.\//, "", there); if (index(there, top) == 1) there = substr(there, length(top) + 1); there = there ":" at[n - K + 1]
		# one finding for a run of overlapping windows that repeats the same place
		if (fresh && (w in seen)) {
			split(seen[w], p, ":")
			if (!((p[1], w) in told) && !(p[1] in last && at[n - K + 1] - last[p[1]] < K)) {
				printf "%s:%d: spells %s as %s does; a sequence two places spell is one helper%s (.agents/rules/c.md, Helpers)\n", file, at[n - K + 1], w, seen[w], where
				told[p[1], w] = 1; found = 1
			}
			last[p[1]] = at[n - K + 1]
		}
		else if (FILENAME != "-" && !(w in seen)) seen[w] = there
	}
	END { exit !found }
	' "${others[@]}" - < "$file"
}

targets=()
for file in "$@"; do
	case "$file" in
		*.c|*.h) ;;
		*) continue ;;
	esac
	[ -f "$file" ] || continue
	# the path in the tree, so that a checkout under a directory named lib is not all in scope
	top=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2> /dev/null) || continue
	path=$(git -C "$(dirname "$file")" rev-parse --show-prefix)${file##*/}
	project_code "$top" "$path" && ! project_has tests "$top" "$path" && targets+=("$file")
done
for file in "${targets[@]}"; do
	repeated "$file" && status=1
done

exit $status


