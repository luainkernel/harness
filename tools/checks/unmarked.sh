#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names a passage that names nothing of the project, in the project's own AGENTS.md, .agents/rules,
# .agents/skills or tools/checks, the paths where a lesson a session writes into one project's tree
# stays there though it binds every project, and the others run without it. A passage is a bullet or a
# paragraph of a Markdown file, and a script or any other file whole. It names something of the project when
# it carries the project's name, a path of its tree that the harness holds none of, a directory of one,
# as lib/, the name of a file under tools/ or .agents/ that the harness has none of, a path that the
# code, api, tools, unread, generated, vendored, host or own key of its .agents/harness.conf matches,
# or a check that its edit, advisory, commit or range key names (project.sh). AGENTS.md and a path both
# trees hold name nothing of it.
#
# A Markdown passage is read over the lines the change adds, against CHECK_BASE (default HEAD), every
# line where that revision does not resolve, as in the first commit of a repository, and a whole file
# over its text. An edit that leaves its lines with no more letters than those it replaces adds no passage,
# since a cut that takes the project's name out of a passage already there writes no lesson; it counts
# letters alone, so a new passage written over a longer one passes too, and the review reads it. Prints
# `<file>:<line>: unmarked: ...` for each passage that names nothing, and exits 1
# when the change adds one: the others are what is already there, which the audit moves to
# the harness or marks. CHECK_STAGED=1 reads the index and prints the passages the change adds alone,
# which the commit gate fails on, so a file edited after staging is not what is read. A file outside
# those paths, one of the harness's own checkout and tools/checks/copyright-exempt, a list of globs and no
# passage, are skipped silently, so callers can pass any path. Where the project sets the copyright key, the
# <!-- --> line of a Markdown file that holds its SPDX-FileCopyrightText is no passage either (copyright.sh).
# The harness a file is read against is the one its checkout holds, a worktree's own (project_harness), and
# where that holds no checkout the file is not read, which it says on stderr.
#
# pre-commit runs it over the index, on-edit.sh over the lines an edit added, and advisory.sh annotates a
# pull request with the passages already there too.
#
# Heuristic: it fails a commit on a reading of words. A passage that speaks of the project alone has
# to name what makes it so.
#
# Usage: [CHECK_BASE=origin/master] [CHECK_STAGED=1] bash tools/checks/unmarked.sh <file>...

status=0
base=${CHECK_BASE:-HEAD}

. "$(dirname "$(readlink -f "$0")")/added.sh"
. "$(dirname "$(readlink -f "$0")")/project.sh"
harness_repo=$(project_repo "$(harness_root)")
declare -A mounts
scratch=$(mktemp -d)

# the marks of the tree of the project <top>, a line each: the paths it tracks that the harness <mount> holds
# none of, the directories of those with their slash and the names of the files of them under tools/ or
# .agents/
tree() {
	{
		git -C "$2" ls-files -z | tr '\0' '\n' | sed 's/^/H /'
		git -C "$1" ls-files -s -z | tr '\0' '\n' | awk '$1 != 160000 { sub(/^[^\t]*\t/, ""); print "P " $0 }'
	} | awk '
		function add(set, path,   n, parts, dir, i) {
			set[path] = 1
			n = split(path, parts, "/")
			for (i = 1; i < n; i++) { dir = dir parts[i] "/"; set[dir] = 1 }
			if (path ~ /^(tools|\.agents)\//) set[parts[n]] = 1
		}
		$1 == "H" { add(shared, substr($0, 3)); next }
		{ path = substr($0, 3); if (path !~ /^\.claude\// && path != ".agents/harness.conf") add(own, path) }
		END { for (m in own) if (!(m in shared)) print m }'
}

# the file of the marks of the project <top>: those of its tree, a regex of each path key of its
# .agents/harness.conf on a line that opens with R and a tab, and the checks its other keys name
# the lines the change adds to <file>, less those of a hunk that holds no more letters than what it replaces
grown() {
	filediff "$1" ${CHECK_STAGED:+--cached} "$base" | awk '
		function flush(   i) { if (new > old) for (i = 0; i < n; i++) print start + i; new = old = n = 0 }
		/^@@/ { flush(); split($3, h, /[+,]/); start = h[2]; n = h[3] == "" ? 1 : h[3]; hunk = 1; next }
		hunk && /^\+/ { new += gsub(/[A-Za-z]/, "&") }
		hunk && /^-/ { old += gsub(/[A-Za-z]/, "&") }
		END { flush() }'
}

marksfile() {
	local key name
	[ -f "$scratch/${1//\//_}" ] && return
	{
		tree "$1" "${mounts[$1]}"
		for key in code api tools unread generated vendored host own; do
			name=$(project_conf $key "$1")
			[ -z "$name" ] || printf 'R\t%s\n' "$name"
		done
		for key in edit advisory commit range; do
			for name in $(project_conf $key "$1"); do printf '%s\n%s.sh\n' "$name" "$name"; done
		done
	} > "$scratch/${1//\//_}"
}

for file in "$@"; do
	[[ $file =~ (^|/)(AGENTS\.md|\.agents/(rules|skills)/|tools/checks/) ]] || continue
	dir=$(dirname "$file")
	top=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null) || continue
	[ -z "$harness_repo" ] || [ "$(project_repo "$top")" != "$harness_repo" ] || continue
	rel=$(realpath --relative-to="$top" "$file" 2> /dev/null) || continue
	[[ $rel =~ ^(AGENTS\.md|\.agents/(rules|skills)/.+|tools/checks/[^/]+)$ ]] || continue
	[ "$rel" != tools/checks/copyright-exempt ] || continue
	source=$file
	if [ -n "$CHECK_STAGED" ]; then
		source=$scratch/text
		git -C "$top" show ":$rel" > "$source" 2> /dev/null || continue
	fi
	[ -f "$source" ] && grep -Iq . "$source" || continue
	lines=$(added "$file")
	[ "$lines" = all ] || lines=$(grown "$file")
	[ -z "$CHECK_STAGED" ] || [ -n "$lines" ] || continue
	mounts[$top]=${mounts[$top]:-$(project_harness "$top")}
	[ "$top" -ef "${mounts[$top]}" ] && continue
	if [ ! -e "${mounts[$top]}/.git" ]; then
		[ "$unfilled" = "$top" ] || echo "unmarked: ${mounts[$top]#"$top"/} holds no checkout of the harness, so nothing was compared" >&2
		unfilled=$top
		continue
	fi

	marksfile "$top"
	repo=$(project_repo "$top")
	mode=whole
	[[ $file == *.md ]] && mode=passages
	headed=
	[ -z "$(project_conf copyright "$top")" ] || headed=1
	file="$file" awk -v lines="$lines" -v staged="$CHECK_STAGED" -v mode=$mode -v headed="$headed" \
		-v name="$(basename "${repo:-}" | tr '[:upper:]' '[:lower:]')" '
	BEGIN { file = ENVIRON["file"]; all = (lines == "all"); split(lines, a, "\n"); for (i in a) if (a[i] != "") isadded[a[i]] = 1; who = name == "" ? "the project" : name; pattern = name; gsub(/[^a-z0-9]/, "\\\\&", pattern) }
	FILENAME == ARGV[1] { if (substr($0, 1, 2) == "R\t") re[++nre] = substr($0, 3); else mark[$0] = 1; next }
	function marked(t,   n, tok, i, x, r) {
		if (name != "" && tolower(t) ~ ("(^|[^a-z0-9])" pattern "([^a-z0-9]|$)")) return 1
		n = split(t, tok, /[^A-Za-z0-9_.\/-]+/)
		for (i = 1; i <= n; i++) {
			x = tok[i]; sub(/^-+/, "", x); sub(/[.-]+$/, "", x)
			if (x == "") continue
			if (x in mark) return 1
			if (index(x, "/")) for (r = 1; r <= nre; r++) if (x ~ re[r]) return 1
		}
		return 0
	}
	function put(l, n) {
		if (text == "") start = n
		text = text "\n" l
		if (all || n in isadded) { nadded++; addedtext = addedtext "\n" l; if (!first) first = n }
	}
	function flush(   t, letters, line) {
		t = (nadded > 0 && mode == "passages") ? addedtext : text
		letters = gsub(/[A-Za-z]/, "&", t)
		line = nadded > 0 ? first : (mode == "whole" ? 1 : start)
		if (letters >= 3 && !marked(t)) {
			if (nadded > 0) {
				printf "%s:%d: unmarked: this passage names nothing of %s, not its name, a path of its tree or a check of its .agents/harness.conf: it binds every project, so it goes in the harness, or names what makes it the project'\''s\n", file, line, who
				found = 1
			} else if (staged == "")
				printf "%s:%d: unmarked: this passage, already here, names nothing of %s: it moves to the harness or names what makes it the project'\''s\n", file, line, who
		}
		text = addedtext = ""; nadded = first = 0
	}
	mode == "whole" { put($0, FNR); next }
	FNR == 1 && $0 == "---" { frontmatter = 1; next }
	frontmatter { if ($0 == "---") frontmatter = 0; next }
	/^[[:space:]]*(```|~~~)/ { fence = !fence; put($0, FNR); next }
	fence { put($0, FNR); next }
	/^#/ || /^[[:space:]]*$/ || (headed && /^<!-- SPDX-FileCopyrightText: /) { flush(); next }
	/^(\*|-|\+|[0-9]+\.) / { flush() }
	{ put($0, FNR) }
	END { flush(); exit found }' "$scratch/${top//\//_}" - < "$source" || status=1
done
rm -rf "$scratch"
exit $status

