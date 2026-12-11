#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Write and Edit) hook: an agent that meets a defect of the harness while it works in a
# project fixes it in the project's own file of the same path, and the fix stays there: the harness never
# gets it, and the project's file never gets the harness's next fix (luainkernel/harness#395). This blocks
# (exit 2) a Write or an Edit of a file of a checkout that mounts the harness when the file is one the mount
# tracks, under tools/, .agents/ or .claude/hooks/, or is a skill directory, an agent or a rule under a
# .agents/ of any depth that bears the name of one of the mount's, and says where the change goes
# (.agents/rules/placement.md). Silent (exit 0) on everything else: a file of another name, one outside
# those paths, one the checkout's .agents/harness.conf names in its own key as the project's own at a path
# of the mount's, a skill or an agent it names in its converging key, a path through a link into the
# mount, and a checkout that mounts no harness, the harness's own, its worktrees and the mount edited
# from a project among them. The checkout is the one the file is in, so a layer's file is read against
# the layer's conf and against the mount the layer carries.

input=$(cat)

. "$(dirname "$(readlink -f "$0")")/project.sh"

# the key of .agents/harness.conf that lists the skills and agents a layer still converges into the mount's:
# luainkernel/harness#359 adds it, and the name it gives it is the one to write here
CONVERGING=converging

file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')
[ -n "$file" ] || exit 0
file=$(readlink -m "$file")
case $file in
	*/tools/*|*/.agents/*|*/.claude/hooks/*) ;;
	*) exit 0 ;;
esac

# a Write may create the directories above its file, so the checkout is the one of the nearest that exists
dir=$(dirname "$file")
while [ ! -d "$dir" ]; do
	dir=$(dirname "$dir")
done
top=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null) || exit 0
rel=${file#"$top"/}

harness=$(project_repo "$(harness_root)")
[ -n "$harness" ] || exit 0

mount=$(git -C "$top" submodule --quiet foreach --recursive 'echo "$displaypath"' 2> /dev/null | while read -r path; do
	[ "$(project_repo "$top/$path")" = "$harness" ] && echo "$path" && break
done)
[ -n "$mount" ] || exit 0

own=$(project_conf own "$top")
[ -z "$own" ] || ! grep -Eq -- "$own" <<< "$rel" || exit 0

held=
[[ ! $rel =~ ^(tools|\.agents|\.claude/hooks)/ ]] || held=$(git -C "$top/$mount" ls-files -- "$rel")
if [[ $rel =~ (^|/)\.agents/(skills|agents|rules)/([^/]+) ]]; then
	kind=${BASH_REMATCH[2]}
	name=${BASH_REMATCH[3]%.md}
	project_conf "$CONVERGING" "$top" | tr ' ' '\n' | grep -qxF "$name" && exit 0
	case $kind in
		skills) name=.agents/skills/$name/ ;;
		*) name=.agents/$kind/$name.md ;;
	esac
	[ -n "$held" ] || held=$(git -C "$top/$mount" ls-files -- "$name" | head -n 1)
fi
[ -n "$held" ] || exit 0

echo "placement-guard: $rel is the harness's: the mount holds $mount/$held, and a file of the project at that name is a copy the next fix of the harness never reaches (AGENTS.md, \"The harness in a project\"). Make the fix in the mount, $mount/$held, as a pull request of $(project_repo "$top/$mount"); a value a shared script reads of this project goes to a key of its .agents/harness.conf, and what speaks of this project alone to its own AGENTS.md, rule, check or skill, under a name the mount does not use: $mount/.agents/rules/placement.md. A skill or an agent a layer still converges is listed under the $CONVERGING key of its .agents/harness.conf, and a file the project keeps its own at a path of the mount's under the own key." >&2
exit 2

