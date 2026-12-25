#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A guard decides a post, a push, a merge or a rewrite only where .claude/settings.json runs it, and a
# change to that file merges on a proof (gh_proved) only as the Checks workflow runs this over it: an
# edit that adds lines alone, "disableAllHooks", a matcher or "async", turns every guard off. Takes the
# settings, default .claude/settings.json, read from the top of the checkout, and names a file that
# does not parse as a JSON object, one that sets disableAllHooks or an env other than the one settings.sh
# writes, a hook that carries a key but type, command, onFailure and timeout, async among them, which runs it in
# the background, where it refuses no call, an onFailure but block, a timeout that is no positive number, each
# hook a script of tools/checks or .claude/hooks declares in its header, "# <event> (<tools>) hook:" or
# "adapter", that no hook of that event runs as settings.sh writes it (hook_entry), with no argument but
# "$CLAUDE_PROJECT_DIR", under matchers that take each tool, or each source of a session's start, it names, or
# every one where it names none, a header that declares more than one held at each, each such hook whose
# onFailure or timeout is not what the header declares, each script of .claude/hooks whose
# header declares none, or that declares a word that is no event Claude Code runs a hook at (hooks.sh), each
# of tools/checks whose header opens a line with an event, "# Stop:", and declares none, and each event the
# settings run one of these scripts at that its header does not declare. Run
# from the root of a project that mounts the harness, it reads the scripts of the mount too, the second
# argument, default the path project_mount gives, and, where that is a layer, those of the harness under it
# (project_chain), a script a layer's copy stands for, aside at the events it declares, or the project's omits
# key names (hook_scripts), and each is run from "$CLAUDE_PROJECT_DIR/<mount>/<script>": a hook a project's
# settings leave out of what its mounts declare is named there. A hook no header declares, one of the project's
# .agents/hooks.json, may carry onFailure block and a positive timeout. An omits key that names a script it may
# not leave out, and a header value that "# On failure:" or "# Time limit:" does not take, are named alone
# (hook_refused). Exits 1 when it names one, silent otherwise. In the harness's own
# repository gh_proved lists this script, the Checks workflow, its action and the two release workflows in place
# of the settings, which it still lists for a project; .claude/settings.local.json, which nothing checks, it
# lists for both.

. "$(dirname "$(readlink -f "$0")")/project.sh"
. "$(dirname "$(readlink -f "$0")")/hooks.sh"

settings=${1:-.claude/settings.json}
mount=${2-$(project_mount)}
jq -e 'type == "object"' "$settings" > /dev/null 2>&1 || { echo "wired: $settings does not parse as a JSON object"; exit 1; }
hook_refused wired "$mount" || exit 1

named=$(jq -r 'if has("disableAllHooks") then "sets disableAllHooks, which turns every hook off" else empty end,
	if has("env") and .env != {CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR: "1"} then "sets env, which reaches the variables a guard reads, HARNESS_JUDGED among them" else empty end,
	(.hooks[]?[]?.hooks[]? | to_entries[] | .key as $key | .value as $value |
		if $key == "type" or $key == "command" then empty
		elif $key == "onFailure" then select($value != "block") |
			"carries onFailure \($value | tojson) on a hook, and block is the one value accepted"
		elif $key == "timeout" then select($value | type != "number" or . <= 0) |
			"carries timeout \($value | tojson) on a hook, and a positive number of seconds is the value it takes"
		elif $key == "async" or $key == "asyncRewake" then
			"carries \($key) on a hook, the key that runs one in the background, where it refuses no call"
		else "carries \($key) on a hook, a key that no header declares" end)' "$settings")

# whether a line of the header of <script> opens with an event as a declaration does, "# Stop:" or
# "# PreToolUse (Bash) gate:", so that the header reads as a hook's and declares none
opens_with_event() {
	awk 'NR > 1 && !/^#/ { exit } { print }' "$1" | grep -qE "^# (${hook_events//[[:space:]]/|})( \([^)]*\))?( [a-z]+)?:"
}

while IFS=$'\t' read -r script copy; do
	declared=$(hook_declared "$script" "$copy")
	if [ -z "$declared" ]; then
		[[ $script != *.claude/hooks/* ]] && ! opens_with_event "$script" ||
			named="$named${named:+$'\n'}cannot be held to $script, whose header declares no event: write \"# <event> (<tools>) hook:\" in that header"
		continue
	fi
	while IFS=$'\t' read -r event _ tools; do
		if ! [[ " ${hook_events//$'\n'/ } " == *" $event "* ]]; then
			named="$named${named:+$'\n'}cannot run $script at $event, which its header declares and Claude Code runs no hook at"
			continue
		fi
		unrun="does not run $script at $event${tools:+ on $tools}, as its header declares"
		found=$(jq -r --arg event "$event" --arg script "$script" --argjson want "$(hook_entry "$script" -)" \
			--arg tools "$tools" --arg unrun "$unrun" '
			def takes($t): (.matcher // "") as $m | $m == "" or $m == "*" or
				($t != "*" and (try ($t | test("^(" + $m + ")$")) catch false));
			def runs: .type == "command" and
				(.command == $want.command or .command == $want.command + " \"$CLAUDE_PROJECT_DIR\"");
			def held: {onFailure, timeout} | with_entries(select(.value != null));
			[.hooks[$event][]? | select(any(.hooks[]?; runs))] as $runs
			| ($tools | split(" ") | map(select(. != ""))) as $named
			| (if $named == [] then ["*"] else $named end) as $taken
			| (if ($runs != []) and all($taken[]; . as $t | any($runs[]; takes($t))) then empty else $unrun end),
				($runs[].hooks[] | select(runs and held != ($want | held)) |
					"runs \($script) at \($event) with \(held | tojson), and its header declares \($want | held | tojson)")' \
			"$settings") || found=$unrun
		[ -z "$found" ] || named="$named${named:+$'\n'}$found"
	done <<< "$declared"
done < <(hook_scripts "$mount")

while IFS=$'\t' read -r event script; do
	[ ! -f "$script" ] || hook_declared "$script" | cut -f 1 | grep -qxF -- "$event" ||
		named="$named${named:+$'\n'}runs $script at $event, which its header does not declare: write \"# $event (<tools>) hook:\" in that header"
done < <(jq -r '.hooks // {} | to_entries[] | .key as $event | .value[]?.hooks[]?.command // empty |
	capture("\\$CLAUDE_PROJECT_DIR\"?/(?<script>([^\"]*/)?(tools/checks|[.]claude/hooks)/[^/\"]+[.]sh)") |
	"\($event)\t\(.script)"' "$settings" | sort -u)

[ -n "$named" ] || exit 0
printf '%s\n' "$named" | at="wired: $settings " awk '{ print ENVIRON["at"] $0 }'
exit 1

