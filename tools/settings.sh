#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the hooks of a project's .claude/settings.json: in a list each project keeps by hand, a guard the
# harness adds arrives only when someone edits it. Claude Code reads no include in a settings file, so the one
# home of the list is the header of each script that declares a hook, "# <event> (<tools>) hook:" or "adapter",
# which wired.sh holds the settings to: this writes a hook for each such line of each script of the
# project's tools/checks and .claude/hooks, of its mount's and, where the project mounts the harness through a
# layer, of the harness under it (project_chain), a script of a mount aside where the converging key of the
# layer above it leaves it to the layer's copy at the events the copy declares, or the project's omits key
# names it (hook_scripts), as bash "$CLAUDE_PROJECT_DIR/<script>", handed "$CLAUDE_PROJECT_DIR" where the Usage
# line of its header ends in [<checkout>], under the matcher that joins the tools the line names with a |, none
# where it names none, a group for each event and matcher, and then each group of the .agents/hooks.json of the
# project and of each mount, a "hooks" object of the settings' own shape, for a hook no script declares, a
# command of a mount's naming its script under "$CLAUDE_PROJECT_DIR", which is written under the mount's path,
# and one that names none left to the mount's own checkout.
# Beside them it sets CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR in "env", which has Claude Code end each shell
# call back in the directory the session works in, the project's root or the worktree it entered with
# EnterWorktree: a cd that outlived its call left the session in a scratch worktree, which Claude Code then
# refuses to remove. worktree-guard.sh refuses that entry while a run is in flight. The other keys stay as they
# are, and a hook of the settings that no header and no .agents/hooks.json declares is dropped with no word.
# Where the checkout holds the mount it also lists **/.claude/rules/harness-clone/** under claudeMdExcludes,
# beside what the settings list there.
# Run from the root of the project, the settings its first argument, default .claude/settings.json, and the
# mount its second, the path project_mount gives where none is named, as wired.sh reads them; the bump of the
# mount runs it, and pre-commit runs it with --check, which names a settings file that differs from what it
# writes and exits 1, and compares nothing where the checkout holds no settings, as a project of a workspace
# does, whose list is the workspace's. An omits key that names a script it may not leave out writes and compares
# nothing: it names each and exits 1 (hook_refused).
#
# Usage: bash <mount>/tools/settings.sh [--check] [<settings> [<mount>]]

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"
. "$(dirname "$(readlink -f "$0")")/checks/hooks.sh"

check=
[ "${1:-}" = --check ] && { check=1; shift; }
settings=${1:-.claude/settings.json}
mount=${2-$(project_mount)}
script=$(project_chain "$mount" | tail -n 1)
script=${script:+$script/}tools/settings.sh

hook_refused settings "$mount" || exit 1

# without it a session that reads a file of the mount loads the rules the project omits
exclude=
[ ! -d "$mount" ] || exclude='**/.claude/rules/harness-clone/**'

# the hooks no header declares, those of the .agents/hooks.json of the project and of each mount, a command of
# a mount's naming its own script under "$CLAUDE_PROJECT_DIR", which the mount's path follows here; one that
# names none reads the mount's own checkout, as a check of what the mount itself mounts, and stays there: run
# from the root of the project it would read paths the project does not hold
own=$({ echo .; project_chain "$mount"; } | while IFS= read -r level; do
	[ -f "$level/.agents/hooks.json" ] || continue
	under=
	[ "$level" = . ] || under=$level/
	jq -c --arg under "$under" '"(?<dir>CLAUDE_PROJECT_DIR\\}?\"?/)" as $named | if $under == "" then . else
		with_entries(.value |= map(.hooks |= map(if (.command | type) != "string" then . else
			select(.command | test($named)) | .command |= gsub($named; "\(.dir)\($under)") end) | select(.hooks != []))
			| select(.value != [])) end' \
		"$level/.agents/hooks.json" || exit 1
done) || exit 1

hooks=$(hook_scripts "$mount" | while IFS=$'\t' read -r hook copy; do
	hook_declared "$hook" "$copy" | while IFS=$'\t' read -r event dir tools; do
		printf '%s\t%s\t%s\t%s\n' "$event" "$tools" "$hook" "$dir"
	done
done | jq -Rn --slurpfile own <(printf '%s' "$own") '
	[inputs | split("\t") | {event: .[0], matcher: (.[1] | split(" ") | map(select(. != "")) | join("|")),
		command: ("bash \"$CLAUDE_PROJECT_DIR/" + .[2] + "\"" + (if .[3] == "dir" then " \"$CLAUDE_PROJECT_DIR\"" else "" end))}]
	| group_by([.event, .matcher])
	| map({event: .[0].event, group: ((if .[0].matcher == "" then {} else {matcher: .[0].matcher} end) +
		{hooks: map({type: "command", command: .command})})})
	| group_by(.event) | map({key: .[0].event, value: map(.group)}) | from_entries
	| reduce ($own[] | to_entries[]) as $added (.; .[$added.key] += $added.value)') || exit 1

write='.hooks = $hooks | .env.CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR = "1" |
	if $exclude == "" or (.claudeMdExcludes | index($exclude)) then . else .claudeMdExcludes += [$exclude] end'
if [ -n "$check" ]; then
	[ -f "$settings" ] || exit 0
	[ "$(jq --argjson hooks "$hooks" --arg exclude "$exclude" ". == ($write)" "$settings" 2> /dev/null)" = true ] && exit 0
	echo "settings: $settings is not what $script writes: run bash $script"
	exit 1
fi

mkdir -p "$(dirname "$settings")" || exit 1
{ cat "$settings" 2> /dev/null || echo '{}'; } | jq --argjson hooks "$hooks" --arg exclude "$exclude" "$write" > "$settings.new" && mv "$settings.new" "$settings" || { rm -f "$settings.new"; exit 1; }

