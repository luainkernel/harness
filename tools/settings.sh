#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the hooks of a project's .claude/settings.json, whose list each project repeated by hand until a
# guard the harness added reached it only when someone edited that list, as review-body-guard.sh did in
# v0.2.26 (luainkernel/harness#550). Claude Code reads no include in a settings file, so the one home of
# the list is the header of each script that declares a hook, "# <event> (<tools>) hook:" or "adapter",
# which wired.sh holds the settings to: this writes a hook for each such line of each script of the
# project's tools/checks and .claude/hooks and of its mount's, a script of the mount aside where a layer's
# converging key leaves it to the layer's copy at the events the copy declares, or its omits key names it
# (hook_scripts), as bash "$CLAUDE_PROJECT_DIR/<script>", handed "$CLAUDE_PROJECT_DIR" where the Usage line of
# its header ends in [<checkout>], under the matcher that joins the tools the line names with a |, none where it
# names none, a group for each event and matcher, and then each group of the
# project's .agents/hooks.json, a "hooks" object of the settings' own shape, for a hook no script
# declares. The keys of the settings but "hooks" stay as they are. Run from the root of the project, the
# settings its first argument, default .claude/settings.json, and the mount its second, the path
# project_mount gives where none is named, as wired.sh reads them; the bump of the mount runs it, and
# pre-commit runs it with --check, which names a settings file whose hooks differ from what it writes and
# exits 1, and compares nothing where the checkout holds no settings, as a project of a workspace does,
# whose list is the workspace's. A project that mounts the harness through a layer, whose
# .agents/harness.conf says layer=yes, writes its list through the layer, which this does not read: it says
# so, writes nothing and exits 1, and --check compares nothing. An omits key that names a script it may not leave
# out writes and compares nothing either: it names each and exits 1 (hook_refused).
#
# Usage: bash <mount>/tools/settings.sh [--check] [<settings> [<mount>]]

. "$(dirname "$(readlink -f "$0")")/checks/project.sh"
. "$(dirname "$(readlink -f "$0")")/checks/hooks.sh"

check=
[ "${1:-}" = --check ] && { check=1; shift; }
settings=${1:-.claude/settings.json}
mount=${2-$(project_mount)}
script=${mount:+$mount/}tools/settings.sh

if project_layer "$mount"; then
	echo "settings: $settings is written through the layer at $mount, whose list this does not read"
	[ -n "$check" ] && exit 0
	exit 1
fi

hook_refused settings "$mount" || exit 1

hooks=$(hook_scripts "$mount" | while IFS=$'\t' read -r hook copy; do
	hook_declared "$hook" "$copy" | while IFS=$'\t' read -r event dir tools; do
		printf '%s\t%s\t%s\t%s\n' "$event" "$tools" "$hook" "$dir"
	done
done | jq -Rn --slurpfile own <(cat .agents/hooks.json 2> /dev/null || echo '{}') '
	[inputs | split("\t") | {event: .[0], matcher: (.[1] | split(" ") | map(select(. != "")) | join("|")),
		command: ("bash \"$CLAUDE_PROJECT_DIR/" + .[2] + "\"" + (if .[3] == "dir" then " \"$CLAUDE_PROJECT_DIR\"" else "" end))}]
	| group_by([.event, .matcher])
	| map({event: .[0].event, group: ((if .[0].matcher == "" then {} else {matcher: .[0].matcher} end) +
		{hooks: map({type: "command", command: .command})})})
	| group_by(.event) | map({key: .[0].event, value: map(.group)}) | from_entries
	| reduce ($own[0] | to_entries[]) as $added (.; .[$added.key] += $added.value)') || exit 1

if [ -n "$check" ]; then
	[ -f "$settings" ] || exit 0
	[ "$(jq -S '.hooks // {}' "$settings" 2> /dev/null)" = "$(jq -S . <<< "$hooks")" ] && exit 0
	echo "settings: the hooks of $settings are not the ones $script writes: run bash $script"
	exit 1
fi

mkdir -p "$(dirname "$settings")" || exit 1
{ cat "$settings" 2> /dev/null || echo '{}'; } | jq --argjson hooks "$hooks" '.hooks = $hooks' > "$settings.new" && mv "$settings.new" "$settings" || { rm -f "$settings.new"; exit 1; }

