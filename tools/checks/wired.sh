#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A guard decides a post, a push, a merge or a rewrite only where .claude/settings.json runs it, and a
# change to that file merges on a proof (gh_proved) only as the Checks workflow runs this over it: an
# edit that adds lines alone, "disableAllHooks", a matcher or "async", turns every guard off. Takes the
# settings, default .claude/settings.json, read from the top of the checkout, and names a file that
# does not parse as a JSON object, one that sets disableAllHooks or env, a hook that carries a key but type and
# command, as async and timeout keep it from blocking, and each hook a script of tools/checks or
# .claude/hooks declares in its header, "# <event> (<tools>) hook:" or "adapter", that no hook of that
# event runs as bash "$CLAUDE_PROJECT_DIR/<script>", with no argument but "$CLAUDE_PROJECT_DIR", under
# matchers that take each tool, or each source of a session's start, it names, or every one where it
# names none. Run from the root of a project that mounts the harness, it reads the scripts of the mount
# too, the second argument, default the path project_mount gives, the layer's where the project mounts
# the harness through one, whose own mount stays unread, and each is run as
# bash "$CLAUDE_PROJECT_DIR/<mount>/<script>": a hook a project's settings leave out of what its mount
# declares is named there. Exits 1 when it names one, silent otherwise.

. "$(dirname "$(readlink -f "$0")")/project.sh"

settings=${1:-.claude/settings.json}
mount=${2-$(project_mount)}
jq -e 'type == "object"' "$settings" > /dev/null 2>&1 || { echo "wired: $settings does not parse as a JSON object"; exit 1; }

named=$(jq -r 'if has("disableAllHooks") then "sets disableAllHooks, which turns every hook off" else empty end,
	if has("env") then "sets env, which reaches the variables a guard reads, HARNESS_JUDGED among them" else empty end,
	(.hooks[]?[]?.hooks[]? | keys - ["type", "command"] | .[] | "carries \(.) on a hook, which keeps it from blocking")' "$settings")

for script in tools/checks/*.sh .claude/hooks/*.sh ${mount:+"$mount"/tools/checks/*.sh "$mount"/.claude/hooks/*.sh}; do
	[ -f "$script" ] || continue
	declared=$(awk 'NR > 1 && !/^#/ { exit }
		match($0, /^# [A-Za-z]+( \([^)]*\))? (hook|adapter)[:,]/) {
			split(substr($0, 3, RLENGTH - 2), w, / \(|\) | /)
			tools = $0 ~ /^# [A-Za-z]+ \(/ ? substr($0, index($0, "(") + 1, index($0, ")") - index($0, "(") - 1) : ""
			gsub(/, | and |\|/, " ", tools)
			print w[1] "\t" tools
			exit
		}' "$script")
	[ -n "$declared" ] || continue
	IFS=$'\t' read -r event tools <<< "$declared"
	jq -e --arg event "$event" --arg command "bash \"\$CLAUDE_PROJECT_DIR/$script\"" --arg tools "$tools" '
		def takes($t): (.matcher // "") as $m | $m == "" or $m == "*" or
			($t != "*" and (try ($t | test("^(" + $m + ")$")) catch false));
		[.hooks[$event][]? | select(any(.hooks[]?; .type == "command" and
			(.command == $command or .command == $command + " \"$CLAUDE_PROJECT_DIR\"")))] as $runs
		| ($tools | split(" ") | map(select(. != ""))) as $named
		| (if $named == [] then ["*"] else $named end) as $taken
		| ($runs != []) and all($taken[]; . as $t | any($runs[]; takes($t)))' "$settings" > /dev/null ||
		named="$named${named:+$'\n'}does not run $script at $event${tools:+ on $tools}, as its header declares"
done

[ -n "$named" ] || exit 0
printf '%s\n' "$named" | sed "s|^|wired: $settings |"
exit 1

