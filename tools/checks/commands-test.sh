#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Holds each guard that sources tools/checks/commands.sh to refusing the call, exit 2, where its awk
# writes to its standard error, which no case of tools/checks/cases/ can build, since a case runs
# the awk of the host. Each guard reads a call of git commit --fixup, which each passes under the
# awk of the host and on which each runs an awk, under an awk that fails to parse the program with
# status 2, as mawk does, one that fails with status 1, as gawk does, and one that runs the awk of
# the host and writes a warning beside its output. Where mawk is installed, each guard passes the
# call under mawk too, so a program that mawk cannot parse fails the test on a host whose awk is
# gawk, which parses it: the $' of the call has each guard read it through shell_commands, whose
# program is the largest. Each guard also passes, in a UTF-8 locale under the awk of the host, a
# call with a byte that is no UTF-8, which gawk warns of in that locale. A gh that answers nothing
# stands first in PATH.
#
# It also holds the end of a substitution and of a double quote, as shell_commands reads them, to the
# end that the bash of the host gives it. Each case runs under bash and echoes each label Ln in a substitution
# that x takes, past it, or past a double quote. shell_commands then reads the case under the awk of the host,
# and under mawk where it is installed. A case marked same is read as bash runs it: each label inside the
# substitution is read with the $ of a command whose output a command takes, and each other label
# with none. A case marked over is one that the reader is not sure of, or reads more of than bash
# runs: each label that bash prints past the substitution is read with no $, and each other label
# that bash runs is read. A case with a ${ that a blank or a | opens runs only where bash is 5.3 or
# later, which runs it as commands. A case that a bash before 5.2 refuses to parse runs only where
# bash is 5.2 or later: a bash before it scans a $( for its end, where 5.2 parses it as commands
# does (NEWS of bash 5.2, 1.c), and refuses some that 5.2 runs, running no label of them. Each case
# that one of the two skips names, in a third column, the bash it needs, 503 or 502 as major * 100
# + minor, and a case skipped where its column names no bash newer than the host's, or run where it
# names one, fails.
#
# It also holds the place shell_commands prints with a fourth argument, which no check here reads and a
# project that mounts the harness does, to a table of the place each command of a call prints;
# push_read to reading a push longer than a pipe holds where no write to a file succeeds; and the refusal
# script_guard prints of a script that pipes a quoted write into a shell to saying that the line may only
# quote the write. Prints each case that fails and a count, and exits 1 when one fails.
#
# Usage: bash tools/checks/commands-test.sh

dir=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$dir/../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
host=$(command -v awk)
mkdir -p "$scratch/bin" "$scratch/home" "$scratch/away" \
	"$scratch/syntax" "$scratch/status" "$scratch/warning"
printf '#!/bin/sh\necho "awk: line 1: syntax error at or near end of line" >&2\nexit 2\n' > "$scratch/syntax/awk"
printf '#!/bin/sh\necho "awk: cmd. line:1: syntax error" >&2\nexit 1\n' > "$scratch/status/awk"
printf '#!/bin/sh\necho "awk: warning: escape sequence treated as plain" >&2\nexec "%s" "$@"\n' "$host" > "$scratch/warning/awk"
printf '#!/bin/sh\nexit 1\n' > "$scratch/bin/gh"
chmod +x "$scratch"/*/awk "$scratch/bin/gh"
mawk=$(command -v mawk)
[ -z "$mawk" ] || { mkdir "$scratch/mawk" && ln -s "$mawk" "$scratch/mawk/awk"; }
export HOME=$scratch/home PATH=$scratch/bin:$PATH GIT_CONFIG_NOSYSTEM=1 CLAUDE_PROJECT_DIR=$root
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME GH_TOKEN

# the call of <command>, with <fields> beside it, as Claude Code sends it
call() {
	printf '{"session_id":"s",%s"cwd":"%s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s"}}' \
		"$2" "$scratch/away" "$1"
}
# the fields of a subagent's call, for a <guard> that reads no other
subagent() {
	[[ $1 != */scratchpad-guard.sh ]] || echo '"agent_id":"a","scratchpad_dir":"/s",'
}

total=0 failed=0
# the verdict of <guard> on the call in $input, with the awk of <bin> first in PATH, against <status>
check() {
	local got
	total=$((total + 1))
	(cd "$scratch/away" && printf '%s' "$input" | PATH=$2${2:+:}$PATH bash "$1" > /dev/null 2> "$scratch/err")
	got=$?
	[ "$got" = "$3" ] && return
	failed=$((failed + 1))
	echo "commands-test: ${1#"$root"/} under the ${2:+${2##*/} }awk exits $got; wants $3: $(head -c 300 "$scratch/err")"
}

guards=$(cd "$root" && grep -l -E '^\. "\$\(dirname "\$0"\)/(\.\./\.\./tools/checks/)?commands\.sh"' tools/checks/*.sh .claude/hooks/*.sh)
[ -n "$guards" ] || { echo "commands-test: no guard sources commands.sh"; exit 1; }
for guard in $guards; do
	input=$(call "git commit --fixup=HEAD -m \$'x'" "$(subagent "$guard")")
	check "$root/$guard" "" 0
	[ -z "$mawk" ] || check "$root/$guard" "$scratch/mawk" 0
	for awk in syntax status warning; do
		check "$root/$guard" "$scratch/$awk" 2
	done
done
for guard in $guards; do
	input=$(call "git commit -m \$'caf\\\\xe9'" "$(subagent "$guard")")
	LC_ALL=C.UTF-8 check "$root/$guard" "" 0
done

# the labels Ln of the lines on stdin, sorted, joined by a space
labels() {
	grep -o 'L[0-9][0-9]*' | sort -u | tr '\n' ' '
}
# whether each label of <some> is in <all>
among() {
	local label
	for label in $1; do
		[[ " $2 " == *" $label "* ]] || return 1
	done
}
bash_version=$(bash -c 'echo $((BASH_VERSINFO[0] * 100 + BASH_VERSINFO[1]))')
# the case <text>, JSON-escaped, read under the awk of <bin>, against what bash runs of it in
# $scratch/case.sh, as <want> says
ends() {
	local want=$1 text=$2 bin=$3 run inside outside out rin rout
	total=$((total + 1))
	run=$(cd "$scratch/away" && bash "$scratch/case.sh" < /dev/null 2> /dev/null)
	inside=$(printf '%s\n' "$run" | grep '^IN:' | labels)
	outside=$(printf '%s\n' "$run" | grep -v '^IN:' | labels)
	out=$(. "$root/tools/checks/commands.sh" && PATH=$bin${bin:+:}$PATH shell_commands "$(call "$text")" '' 1 2>&1)
	rin=$(printf '%s\n' "$out" | awk -F '\t' '$1 ~ /^[$]/ && $2 ~ /^echo/' | labels)
	rout=$(printf '%s\n' "$out" | awk -F '\t' '$1 == "" && $2 ~ /^echo/' | labels)
	if [ "$want" = same ] && [ "$inside" = "$rin" ] && [ "$outside" = "$rout" ] ||
		[ "$want" = over ] && among "$outside" "$rout" && among "$inside" "$rin $rout"; then
		return
	fi
	failed=$((failed + 1))
	echo "commands-test: ${bin:+${bin##*/} }bash runs [$inside] in and [$outside] past the substitution, and commands reads [$rin] and [$rout], $want: $text"
}
while IFS=$'\t' read -r want text needs; do
	printf '%b\nprintf "%%s\\n" "$x" | sed "s/^/IN:/"\n' "${text//\\\"/\"}" > "$scratch/case.sh"
	skip=
	if [[ $text == *'${'[\ \|]* ]]; then
		[ "$bash_version" -lt 503 ] && skip=503
	elif [ "$bash_version" -lt 502 ] && ! bash -n "$scratch/case.sh" 2> /dev/null; then
		skip=502
	fi
	[ "$bash_version" -lt "${needs:-0}" ] || needs=
	if [ "$skip" != "$needs" ]; then
		total=$((total + 1)) failed=$((failed + 1))
		echo "commands-test: bash $bash_version skips as needing bash [$skip] a case the table says needs [$needs]: $text"
		continue
	fi
	[ -n "$skip" ] && continue
	ends "$want" "$text" ""
	[ -z "$mawk" ] || ends "$want" "$text" "$scratch/mawk"
done <<'CASES'
same	x=$(cat <<EOF\na )\nEOF\necho L1); echo L2
same	x=$(cat <<'EOF'\na )\nEOF\necho L1\n); echo L2
same	x=$(cat <<-EOF\n\ta )\n\tEOF\necho L1); echo L2
same	x=$(cat <<\"E\"OF\na )\nEOF\necho L1); echo L2
same	x=$(cat 2<<EOF\n)\nEOF\necho L1); echo L2
same	x=$(cat <<A; cat <<B\n)\nA\n)\nB\necho L1); echo L2	502
same	x=$(cat <<EOF\nEOF echo L1); echo L2	502
same	x=$(cat <<EOF\nEOF echo L1; echo \")\"\necho L3\n); echo L2	502
same	x=$(cat <<EOF\nEOF echo L1 \")\n)\"\necho L3\n); echo L2	502
same	x=$(case a in a) echo L1;; esac); echo L2
same	x=$(case a in (a) echo L1;; esac); echo L2
same	x=$(case a\nin a) echo L1;; esac); echo L2
same	x=$(case a in a) echo L1; esac); echo L2
same	x=$(case a in a) case b in b) echo L1;; esac;; esac); echo L2
same	x=$(case a in a) echo L1;& b) echo L3;; esac); echo L2
same	x=$(case a in a|esac) echo L1;; esac); echo L2	502
same	x=$(! case a in a) echo L1;; esac); echo L2	502
same	x=$(time -p case a in a) echo L1;; esac); echo L2	502
same	x=$([[ a ]] && case a in a) echo L1;; esac); echo L2
same	x=$(echo L1 # a ) comment\n); echo L2
same	x=$(echo L1 ')' \")\" \\)); echo L2
same	x=$(echo L1 $((1<<2))); echo L2
same	x=$(f() { echo L1; }; f); echo L2
same	x=$( ((1<<2)); echo L1); echo L2
same	x=${ echo L1; }; echo L2	503
same	x=${ echo L1;}; echo L2	503
same	x=${ echo }; echo L1; }; echo L2	503
same	x=${ { echo L1; }; }; echo L2	503
same	x=${ { echo L1; }; echo L3; }; echo L2	503
same	x=${ echo L1; [[ a ]] }; echo L2	503
same	x=${ echo L1; ((1)) }; echo L2	503
same	x=${ function f { :; }; f; echo L1; }; echo L2	503
same	x=${ echo L1 }x; }; echo L2	503
same	x=${ (echo L1) }; echo L2	503
same	x=${ if true; then echo L1; fi }; echo L2	503
same	x=${ case a in a) echo L1;; esac }; echo L2	503
same	x=${ cat <<EOF\n}\nEOF\necho L1; }; echo L2	503
same	x=${ cat <<EOF\nEOF echo L1; }; echo L2	503
same	x=${ echo L1 # a } comment\n}; echo L2	503
same	x=${| REPLY=a; echo L1; }; echo L2	503
over	x=$(cat <<EOF\nEO\\\nF echo L1); echo L2	502
over	x=$( (cat <<EOF\n)\nEOF\necho L1) ); echo L2
over	x=$(echo case; echo L1); echo L2
over	x=$(case a in b|a) echo L1;; *) echo L3;; esac); echo L2
same	: \"${x#\"'\"}\"; echo L1; : \"'\" #\"
same	: \"${x:-\"'\"}\"; echo L1; : \"'\" #\"
same	: \"${x#'\"'}\"; echo L1; : \"'\" #\"
same	: \"${x/\"'\"/a}\"; echo L1; : \"'\" #\"
same	: \"${x,'\"'}\"; echo L1; : \"'\" #\"
same	x=\"${y#'`'}$(echo L1)\"; echo L2
same	false && : \"$${\"; echo L1; : \"}\"
same	bash --posix -c ': \"${x:-'\\''}\"; echo L1'
same	sh -c ': \"${x:-'\\''}\"; echo L1; : \"${y:-'\\''}\"'
same	bash --posix -c 'a=b; : \"${!a:-'\\''}\"; echo L1; : \"${a[1]-'\\''}\"'
over	sh -c ': \"${x:-<(}\"; echo L1; : \")}\"'
over	sh -c ': \"$[\"; echo L1; : \"]\"'
over	sh -c ': \"${x#<(}\"; echo L1'
same	sh -c ': ${z:-\"${a:-'\\''}\"}; echo L1; : \"${b:-'\\''}\"'
same	y=a; : \"${y#'\"'}\"; : '}\"; echo L1'
CASES

# the place shell_commands prints with a fourth argument, which a project that mounts the harness reads:
# the lines of the call of <text> with the fourth argument /s, under the awk of <bin>, with the fifth where
# <option> is w, the sixth where it is m, the third where it is r and the eighth and the tenth where it
# is x, as script_guard does, against <want>. Each line reads as
# [<directory>][<GH_REPO, GIT_DIR or ?>] and the words of its command, a space between them and a # before
# one the shell may write over, the mark of a substitution before it, and a > line as it stands, the
# lines joined by a ; and a space
placed() {
	local want=$1 text=$2 bin=$3 got writes= marks= reads= runs=
	[ "$4" != w ] || writes=1
	[ "$4" != m ] || marks=1
	[ "$4" != r ] || reads=1
	[ "$4" != x ] || runs=1
	total=$((total + 1))
	got=$(. "$root/tools/checks/commands.sh" && PATH=$bin${bin:+:}$PATH shell_commands "$(call "$text")" "" "$reads" /s "$writes" "$marks" "" "$runs" "" "$runs" 2>&1 |
		awk -F '\t' -v writes="$writes" -v us=$'\037' -v rw=$'\036' -v sp=$'\035' '
		{
			f = writes ? 2 : 1
			line = $1 == ">" ? $0 : "[" $f "][" $(f + 1) "]" $(f + 2)
			for (i = f + 3; $1 != ">" && i <= NF; i++)
				line = line " " $i
			gsub(us, " ", line)
			gsub(rw, "#", line)
			gsub(sp, "", line)
			gsub(/\t/, " ", line)
			out = out (NR > 1 ? "; " : "") line
		}
		END { print out }')
	[ "$got" = "$want" ] && return
	failed=$((failed + 1))
	echo "commands-test: ${bin:+${bin##*/} }the place of $text reads $got; wants $want"
}
while IFS=$'\t' read -r want text option; do
	placed "$want" "$text" "" "$option"
	[ -z "$mawk" ] || placed "$want" "$text" "$scratch/mawk" "$option"
done <<'PLACES'
[/s][]git push	git push
[][?]echo ${x#'$('} y; [][?]}" y	echo \"${x#'$('}\" y
[/s][]cd x; [/s/x][]git push	cd x && git push
[/s][]cd x; [/s][]git push	(cd x); git push
[/s][]cd x; [/s/x][]git push	(cd x && git push)
[/s][]cd $W; [][]git push	cd \"$W\"; git push
[/s][]cd $W; [][]cd /t; [/t][]git push	cd \"$W\"; cd /t; git push
[/s][]cd x; [/s/x][?]make; [][?]git push	cd x; make; git push
[/s][]cd x; [/s/x][]cd -; [/s][]git push	cd x; cd -; git push
[/s][]cd -; [][]git push	cd -; git push
[/s][?]cd -P x; [][?]git push	cd -P x && git push
[/s][]pushd x; [/s/x][]git push; [/s/x][]popd; [/s][]git push	pushd x; git push; popd; git push
[/s][]export GH_REPO=o/r; [/s][GH_REPO=o/r]gh pr list	export GH_REPO=o/r; gh pr list
[/s][]export GIT_DIR=g; [/s][GIT_DIR=g]git push	export GIT_DIR=g; git push
[/s][GIT_DIR=g]git push	GIT_DIR=g git push
[][?]git push	x=1 git push
[][?]cat; [][?]git push; [][?]cd x	cat <<E\n$(cd x)\nE\ngit push
[/s][]cat; [/s][]git push	cat <<'E'\n$(cd x)\nE\ngit push
[][?]echo ${ cd x; }; [][?]git push; [][?]cd x	echo ${ cd x; }; git push
[/s][]cd x; [/s][]cat; [/s][]git push	cd x | cat; git push
[/s][]cd x; [/s/x][]git push; [/s][]git push	bash -c 'cd x; git push'; git push
[][?]git push	env -C x git push
[][?]case a in a; [][?]b; [][?]git push; [][?]esac	case a in a|b) git push;; esac
[][?]function f { :; [][?]}; [][?]git push	bash; function f { :; } <<E\ngit push\nE
> f; [/s][]cd x; [/s/x][]echo	cd x && echo > f	w
> f; [/s][]cd x; [/s/x][]git push	(cd x; git push) > f	w
[/s][]git -C x push #$b	git -C x push \"$b\"	m
[/s][?] echo $(date); [][?]$1 date	echo $(date)	r
[/s][?]sh s.sh	env -C x bash s.sh	x
[/s][]run cd; [/s/x][?]sh s.sh	bash <<E; cd x\nbash s.sh\nE	x
[/s][?]run cd; [/s/x][?]run }; [/s/x][?]run cat; [/s/x][?]sh s.sh	{ cd x; } | cat; bash s.sh	x
PLACES

total=$((total + 1))
read_args=$(trap '' XFSZ; ulimit -f 0; . "$dir/commands.sh"
	push_read "--push-option=$(printf '%070000d' 0) origin topic" 2> /dev/null; echo "${PUSH_ARGS[*]}")
[ "$read_args" = "origin topic" ] || {
	failed=$((failed + 1))
	echo "commands-test: push_read of a long push where no file can be written reads '$read_args'; wants 'origin topic'"
}

total=$((total + 1))
printf 'echo "git push origin HEAD" | sh\n' > "$scratch/away/quoted.sh"
said=$(. "$dir/commands.sh"; script_guard "$(call 'bash quoted.sh')" guard 2>&1)
[[ $said == *"may only quote"* ]] || {
	failed=$((failed + 1))
	echo "commands-test: the refusal of a quoted write a shell runs reads '$said'; wants it to say the line may only quote it"
}

echo "commands-test: $((total - failed)) of $total"
[ "$failed" = 0 ]

