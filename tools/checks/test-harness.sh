#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Checks a test script of the project's suite, the paths its tests key of .agents/harness.conf names
# (project.sh), for what it cannot detect: a script run with
# `lunatik run` whose failure to load nothing reads, neither the exit status nor
# the output, so a broken require reports as a pass, a dmesg check alone included;
# a skip on srcversion alone, which proves the loaded
# module is the installed file and not that the file carries the fix, the way
# tests/runtime/self_stop first skipped; and a message the header says
# check_dmesg reads that tests/lib.sh's KTAP_ERRORS does not match, the BUG line
# tests/rcu/entry_release first claimed, before the pattern read it. In a test's Lua
# script, it names a case
# run under a condition, which reports nothing when the condition is false while
# the script's one KTAP line counts it as passed, the way tests/runtime/percpu_object
# ran its failing case only on more than one CPU, as luainkernel/lunatik#1166 found; and a case harness
# taken from a module other than tests.lib, which calls nil once the module holds no
# test: tests/linux/errname reached master taking it from util after luainkernel/lunatik#1550 had moved it,
# in a merge that did not conflict. Heuristic: it nudges a review, it does not rewrite.
# Usage: test-harness.sh <file>...
# Prints each finding as <file>:<line>: <what>; exits 1 when there are
# any. Files outside its scope are skipped silently, so callers can pass
# any path.

. "$(dirname "$(readlink -f "$0")")/project.sh"

rc=0

checkcases() {
	file="$1" awk '
	BEGIN { file = ENVIRON["file"] }
	function indent(s) { match(s, /^\t*/); return RLENGTH }
	{
		line = $0; sub(/--.*$/, "", line); d = indent(line)
		while (n > 0 && line ~ /[^[:space:]]/ && d <= open[n] && line !~ /^[[:space:]]*(else|elseif)([^A-Za-z0-9_]|$)/) n--
		if (line ~ /require[[:space:]]*\(?[[:space:]]*"[^"]*"[[:space:]]*\)?\.test([^A-Za-z0-9_]|$)/ && line !~ /"tests\.lib"/) {
			printf "%s:%d: takes test from a module other than tests.lib, which holds the case harness\n", file, NR
		}
		if (line ~ /^[[:space:]]*if[[:space:]].*[[:space:]]then[[:space:]]*$/) { open[++n] = d; next }
		if (n > 0 && line ~ /^[[:space:]]*test[[:space:]]*\(/) {
			printf "%s:%d: a case run under a condition, which the script'\''s KTAP line counts as passed when it does not run; skip it in the .sh\n", file, NR
		}
	}' < "$1"
}

check() {
	local file="$1" dir top tests path

	case "${file##*/}" in
		lib.sh|run.sh) return 0 ;; # the library and the runners, not tests
		*.lua|*.sh) ;;
		*) return 0 ;;
	esac
	[ -f "$file" ] || return 0
	dir=$(dirname "$file")
	top=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null) || return 0
	tests=$(project_conf tests "$top")
	path=$(git -C "$dir" rev-parse --show-prefix)${file##*/}
	{ [ -n "$tests" ] && [[ $path =~ $tests ]]; } || return 0
	case "$file" in
		*.lua) checkcases "$file"; return ;;
	esac

	finding() { local n; while IFS=: read -r n _; do echo "$file:$n: $1"; done; }

	# covered when the script uses run_script/run_test (tests/lib.sh, which fail
	# on any output), when it tests the output captured with 2>&1 for emptiness,
	# when it asserts the output it expects (grep ... || fail), or when it reads the
	# exit status of the run: each notices a script that failed to load. Matching
	# `file.lua:N:` on top of that is fine, as a dmesg signal; what it cannot do is
	# stand alone.
	if grep -q 'lunatik run' "$file" &&
		! grep -qE '\brun_script\b|\brun_test\b' "$file" &&
		! grep -qE 'lunatik run[^|&#]*(\|\||&&)|if !? *lunatik run' "$file" &&
		! { grep -qE '\[ -[nz] "\$\{?out' "$file" && grep -qE 'lunatik run.*2>&1' "$file"; } &&
		! grep -qE 'grep -q[a-zA-Z]*[[:space:]].*\|\|' "$file"; then
		if grep -qE 'grep -[a-zA-Z]*E?[a-zA-Z]*[[:space:]]*"?.\\\.lua:\[0-9\]' "$file"; then
			grep -n 'lunatik run' "$file" | finding "detects errors by matching \`file.lua:N:\`, which a failed require does not print; check the exit status or any output instead"
		else
			grep -n 'lunatik run' "$file" | finding "runs a script without checking whether it loaded, so a failed load reports a pass. Check the exit status (lunatik run ... || fail), capture the output (2>&1) and treat any as a failure, or use run_script/run_test from tests/lib.sh"
		fi
	fi

	# a skip that compares srcversion proves that the loaded module is the installed file, not that
	# the file carries the fix: a checkout ahead of its install then runs the case against the old
	# module. The proof is a symbol only the fixed build has in /proc/kallsyms, or the message of an
	# inline check read from the module file (grep -aF ... "$(modinfo -n <module>)").
	if grep -q 'srcversion' "$file" && ! grep -qE 'kallsyms|modinfo -n' "$file"; then
		grep -n 'srcversion' "$file" | finding "skips on srcversion alone, which proves that the loaded module is the installed one and not that the file carries the fix; read a symbol in /proc/kallsyms or the message in \$(modinfo -n <module>) as well"
	fi

	# a message the header says check_dmesg reads is one tests/lib.sh's KTAP_ERRORS matches
	local lib pattern
	lib=$(cd "$dir" && while [ ! -f lib.sh ] && [ "$PWD" != "$top" ]; do cd ..; done; [ -f lib.sh ] && echo "$PWD/lib.sh")
	pattern=$(sed -n "s/^KTAP_ERRORS='\(.*\)'$/\1/p" "$lib" 2> /dev/null)
	if [ -n "$pattern" ]; then
		grep -nE '^#.*check_dmesg' "$file" | while IFS=: read -r n claim; do
			grep -oE '\bBUG\b|\bWARNING\b|\bUBSAN\b|Internal error|\boops\b|Unexpected kernel BRK' <<< "$claim" | sort -u | while read -r token; do
				printf '%s:\n' "$token" | grep -qE "$pattern" ||
					finding "says check_dmesg reads \`$token\`, which KTAP_ERRORS in tests/lib.sh does not match: the case proves nothing by it" <<< "$n"
			done
		done
	fi
}

for f in "$@"; do
	findings=$(check "$f")
	[ -n "$findings" ] && { echo "$findings"; rc=1; }
done
exit $rc

