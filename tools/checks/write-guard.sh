#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a route of tools/write.sh gets past the auto mode classifier only as the bare
# command the permissions.allow rule spells. That command is bash <checkout>/tools/write.sh <route>
# <argument>..., the tools/ of the checkout the session starts in, which this guard runs from. This blocks
# (exit 2) any other command that runs a tools/write.sh: one with a pipe, a redirection or another command,
# behind a prefix, an assignment or a cd, by another spelling of its path or from another worktree, and a
# bash -n of it, which only checks its syntax. The refusal prints the bare command to run instead. Silent
# (exit 0) on everything else, a command that only names the script among them. Not read: a script file that
# runs a route, and a script whose name the shell writes from a value the command does not give.

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*write.sh*) ;;
	*) exit 0 ;;
esac

route=$(cd "$(dirname "$0")/.." && pwd)/write.sh
command=$(command_text "$input")
# an operator, an expansion, a comment or a second line
past=$'[;&|<>()$`\n]|[ \t]#'
[[ "$command " == "bash $route "* && ! ${command#"bash $route"} =~ $past ]] && exit 0

# shell_commands prints a line per command: its directory first and, last, its kind and the path of what it
# runs, split by $US
shell_commands "$input" "" "" "$(input_cwd "$input")" "" "" "" 1 "" 1 | awk -F '\t' -v us="$US" "$CANON"'
	{
		split($NF, run, us)
		found += canon(run[2] ~ /^\// ? run[2] : $1 "/" run[2]) ~ /\/tools\/write\.sh$/
	}
	END { exit !found }' || exit 0

bare=$(words "$input" | route=$route awk '$1 ~ /(^|\/)write\.sh$/ { $1 = "bash " ENVIRON["route"]; print }' | tr '\037' ' ')
echo "write-guard: a route gets past the auto mode classifier only bare, as the permissions.allow rule spells it: with no pipe, redirection, other command, prefix, assignment or cd, and from no other copy of write.sh. A route prints only what you read. Run, each in a call of its own:" >&2
printf '%s\n' "${bare:-bash $route <route> <argument>...}" >&2
exit 2

