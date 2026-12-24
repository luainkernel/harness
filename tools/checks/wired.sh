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
# writes, a hook that carries a key but type and command, as async and timeout keep it from blocking, each hook
# a script of tools/checks or .claude/hooks declares in its header, "# <event> (<tools>) hook:" or "adapter",
# that no hook of that event runs as bash "$CLAUDE_PROJECT_DIR/<script>", with no argument but "$CLAUDE_PROJECT_DIR", under
# matchers that take each tool, or each source of a session's start, it names, or every one where it
# names none, a header that declares more than one held at each, each script of .claude/hooks whose
# header declares none, or that declares a word that is no event Claude Code runs a hook at (hooks.sh), each
# of tools/checks whose header opens a line with an event, "# Stop:", and declares none, and each event the
# settings run one of these scripts at that its header does not declare. Run
# from the root of a project that mounts the harness, it reads the scripts of the mount too, the second
# argument, default the path project_mount gives, and, where that is a layer, those of the harness under it
# (project_chain), a script a layer's copy stands for, aside at the events it declares, or the project's omits
# key names (hook_scripts), and each is run as bash "$CLAUDE_PROJECT_DIR/<mount>/<script>": a hook a project's
# settings leave out of what its mounts declare is named there. An omits key that names a script it may not
# leave out is named alone (hook_refused). Exits 1 when it names one, silent otherwise. In the harness's own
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
	(.hooks[]?[]?.hooks[]? | keys - ["type", "command"] | .[] | "carries \(.) on a hook, which keeps it from blocking")' "$settings")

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
		jq -e --arg event "$event" --arg command "bash \"\$CLAUDE_PROJECT_DIR/$script\"" --arg tools "$tools" '
			def takes($t): (.matcher // "") as $m | $m == "" or $m == "*" or
				($t != "*" and (try ($t | test("^(" + $m + ")$")) catch false));
			[.hooks[$event][]? | select(any(.hooks[]?; .type == "command" and
				(.command == $command or .command == $command + " \"$CLAUDE_PROJECT_DIR\"")))] as $runs
			| ($tools | split(" ") | map(select(. != ""))) as $named
			| (if $named == [] then ["*"] else $named end) as $taken
			| ($runs != []) and all($taken[]; . as $t | any($runs[]; takes($t)))' "$settings" > /dev/null ||
			named="$named${named:+$'\n'}does not run $script at $event${tools:+ on $tools}, as its header declares"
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

