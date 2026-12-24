#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The comment rules of .agents/rules/comments.md read over C, Lua
# and shell alike: a comment describes the present, not the history; a release it
# names is the range the code serves, above the entry it applies to; it says why
# the code is what it is, not what would happen if something changed; inside code
# it is one line; and it does not push the line past the tree's width. In C, an
# internal static inline helper and a function's signature line carry none; in all
# three, no comment names the file or function that reads a value. A comment above
# an internal function-like macro, a predicate among them, is named too: the rule
# allows the one reason its name and expansion cannot give. What each arm of it reads is the commit
# body's to say. In C and Lua, one statement carries one comment, above it or on its line. The file
# header, LDoc blocks and doc-only comments are outside the rules; so are the
# unindented notes between Lua functions, and a shell script's narrative, which
# the Tests rules ask for. A braceless if and the line under it are one statement, and a comment opens at the
# first opener outside the strings of its line (comment.sh).
#
# A comment on a condition that says what it tests is a predicate not named yet, which no read of the line
# tells from one that gives the branch its reason, so the review reads each.
#
# Heuristic: it nudges at edit time and in review, it does not rewrite. Prints
# one finding per line and exits 1 when there are any; files outside its scope
# are skipped silently, so callers can pass any path.
#
# Usage: bash tools/checks/comment-style.sh <file>...

status=0
# what the build generates, which the project's .agents/harness.conf names (project.sh)
. "$(dirname "$(readlink -f "$0")")/project.sh"
generated=$(project_conf generated)
. "$(dirname "$(readlink -f "$0")")/comment.sh"

for file in "$@"; do
	[ -n "$generated" ] && [[ $file =~ $generated ]] && continue
	case "$file" in
		*.c|*.h) lang=c; width=110 ;;
		*.lua) lang=lua; width=120 ;;
		*.sh) lang=sh; width=120 ;;
		*)
			[[ ${file##*/} != *.* ]] || continue
			first=$(head -n 1 "$file" 2> /dev/null)
			if [[ $first =~ ^#!.*[/\ ]lua ]]; then
				lang=lua
			elif [[ $first =~ ^#!.*[/\ ](ba)?sh(\ |$) ]]; then
				lang=sh
			else
				continue
			fi
			width=120 ;;
	esac
	[ -f "$file" ] || continue

	file="$file" awk -v lang="$lang" -v width="$width" "$comment_awk"'
	BEGIN { file = ENVIRON["file"] }
	function flag(n, why) { printf "%s:%d: %s\n", file, n, why; found = 1 }
	function text(s,    at) {
		# the comment on this line, lowercased, or "" when the line carries none
		if (!(at = comment(s))) return ""
		if (lang == "c") {
			if (s ~ /\/\*\*\*/) return ""	# LDoc block
			s = substr(s, at)
			if (match(s, /^\/\*.*\*\//)) return tolower(substr(s, 3, RLENGTH - 4))
			return tolower(substr(s, 3))
		}
		if (lang == "lua") {
			if (s ~ /^[[:space:]]*---/ || s ~ /^[[:space:]]*--[[:space:]]*@/) return ""	# LDoc
			return tolower(substr(s, at + 2))
		}
		if (s ~ /^#!/) return ""
		return tolower(substr(s, at + 1))
	}
	function whole(s) {	# the line is a comment and nothing else
		if (lang == "c") return s ~ /^[[:space:]]*(\/\*|\*|\/\/)/
		if (lang == "lua") return s ~ /^([[:space:]]*--|#!)/
		return s ~ /^[[:space:]]*#/
	}
	function incode() { return lang == "c" ? depth > 0 : seen_code }
	{
		line = $0
		t = text(line)

		# where we are: inside a function body (C: brace depth) or past the header (Lua, sh)
		if (lang == "c") {
			code = line; gsub(/"([^"\\]|\\.)*"/, "", code); gsub(/\/\*.*\*\//, "", code); sub(/\/\/.*$/, "", code)
			if (!inblock) { n = gsub(/\{/, "{", code); m = gsub(/\}/, "}", code) } else { n = 0; m = 0 }
		}
		if (t == "" && !whole(line) && line !~ /^[[:space:]]*$/) seen_code = 1

		release = "(^|[^a-z0-9])(v[0-9]+\\.[0-9]+|(linux|kernel) [0-9]+\\.[0-9]+)"
		if (t != "") {
			# the header before the first code line may tell the story a test guards against
			history = "(^|[^a-z])(no longer|used to|previously|formerly|any ?more|under the old)([^a-z]|$)"
			change = "(^|[^a-z])(turned|became|renamed|replaced|removed|dropped|moved|introduced|added|changed)([^a-z]|$)"
			counterfactual = "(cannot|can.t|could not|couldn.t) [a-z ]*(afterwards|later)|would (have|otherwise)"
			if (incode() && t ~ history)
				flag(NR, "describes the history, not the present (AGENTS.md: no \"no longer\", \"used to\")")
			if (incode() && t ~ release && t ~ change)
				flag(NR, "a release and what changed in it is the history; say the range the line serves, \"v6.11 and later: ...\"")
			if (incode() && t ~ counterfactual)
				flag(NR, "says what would happen if something changed; say why the code is what it is")
			reader = "(read|used|called|consumed) by (the )?([a-z0-9_./-]*\\.(lua|sh|c|h)|[a-z0-9_]+\\(\\))"
			if (seen_code && t ~ reader)
				flag(NR, "names who reads it; the reader is the code, and the list rots with the next one")
			if (!whole(line) && length(line) > width)
				flag(NR, "trailing comment past " width " columns; one reason, and if it still does not fit, on its own line above the code, not cut until it fits")
			else if (whole(line) && (lang == "c" ? depth > 0 : line ~ /^[[:space:]]/) && length(line) > width)
				flag(NR, "a comment line past " width " columns inside code; one reason, in words that fit the line")
		}

		# one comment per statement
		if (lang == "c" || lang == "lua") {
			trailing = t != "" && !whole(line)
			# a braceless if and the line under it are one statement
			if (trailing && (lone == NR - 1 || braceless == NR - 1) && incode())
				flag(NR, "two comments on one statement, above it and on its line; one reason, at the site that needs it")
			cond = "^[[:space:]]*(\\}[[:space:]]*)?(else[[:space:]]+)?(if|while)[[:space:]]*\\("
			braceless = lang == "c" && line ~ cond && line !~ /[{;][[:space:]]*$/ && lone == NR - 1 ? NR : 0
			lone = whole(line) && t != "" && (lang == "lua" || line ~ /\*\/[[:space:]]*$/) && line !~ /\*\*/ ? NR : 0
		}

		# a release named above the opening of a table belongs above the entry it applies to
		if (line ~ /^[[:space:]]*$/) versioned = 0
		else if (whole(line)) { if (t ~ release) versioned = NR }
		else {
			if (versioned && line ~ /=[[:space:]]*\{[[:space:]]*$/)
				flag(versioned, "a release named above a table; put each range above the entry it applies to")
			versioned = 0
		}

		# a comment on a function signature, or above an internal static inline helper, which carries none
		if (lang == "c") {
			if (line ~ /^\{/ && signed)
				flag(NR - 1, "a comment on a signature line: the reason for a call goes on the call, and the function has its name")
			attribute = "(^|[^a-z_])(noinline|notrace|__always_inline|__used|__weak|__cold|__attribute__)([^a-z_]|$)"
			signed = line ~ /^[A-Za-z_].*\)[[:space:]]*\/\*.*\*\/[[:space:]]*$/ && line !~ attribute
			if (whole(line) && line ~ /\/\*/) { cstart = NR; cdoc = line ~ /\/\*\*/ }
			if (whole(line) && line ~ /\*\//) cend = NR
			if (line ~ /^static inline / && cend == NR - 1 && !cdoc)
				flag(cstart, "a comment above an internal static inline helper: the name says what it does, the commit body why")
			if (line ~ /^#define [a-z][a-z0-9_]*\(/ && cend == NR - 1 && cstart > 1 && !cdoc)
				flag(cstart, "a comment above an internal helper macro: one reason its name and expansion cannot give, never what it does; how it reads the state goes in the commit body")
		}

		# a comment of more than one line inside code (the header and doc blocks are skipped)
		if (lang == "c") {
			if (!inblock && line ~ /\/\*/ && line !~ /\*\// && line !~ /\/\*\*\*/) { inblock = 1; start = NR; doc = 0 }
			else if (inblock && line ~ /\*\//) {
				if (depth > 0 && NR > start)
					flag(start, (NR - start + 1) " comment lines inside a function; one line carrying the reason")
				inblock = 0
			}
			if (!inblock) depth += n - m
		}
		else if (lang == "lua" && whole(line) && t != "" && line ~ /^[[:space:]]/) {	# indented, so inside a function
			if (run == 0) runstart = NR
			run++
		}
		else {
			if (run > 1 && incode()) flag(runstart, run " comment lines inside code; one line carrying the reason")
			run = 0
		}
	}
	END {
		if (run > 1 && incode()) flag(runstart, run " comment lines inside code; one line carrying the reason")
		exit !found
	}
	' < "$file" && status=1
done

exit $status

