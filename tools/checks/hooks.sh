#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by wired.sh and settings.sh, after project.sh: what a script declares in its header as a hook of
# Claude Code, which the settings of the project must run.

# the events Claude Code runs a hook at, as its hooks reference lists them (code.claude.com/docs/en/hooks,
# read 2026-12-23): a header that opens with another word declares a hook that nothing runs
hook_events='SessionStart Setup UserPromptSubmit UserPromptExpansion PreSkillShellCommand PreToolUse
PermissionRequest PermissionDenied PostToolUse PostToolUseFailure PostToolBatch Notification MessageDisplay
SubagentStart SubagentStop TaskCreated TaskCompleted Stop StopFailure Interrupt TeammateIdle
InstructionsLoaded ConfigChange CwdChanged DirectoryAdded FileChanged WorktreeCreate WorktreeRemove
PreCompact PostCompact PreModelSwitch PostModelSwitch Elicitation ElicitationResult SessionEnd'

# the scripts of a project that may declare a hook, those of tools/checks and .claude/hooks, a line
# "<script><tab><copy>" each: the project's own and then those of each mount it loads (project_chain),
# <mount> and, where that is a layer, its harness, relative to the root of the project; run from there, in
# the order of the C locale, which the glob would take from the host's otherwise, and settings.sh writes the
# hooks of a group in the order of the scripts. A script of a mount that the converging key of the layer above
# it lists, the project's own tree where it is that layer, is left to the layer's copy at that path for the
# events the copy declares, which <copy> names (hook_declared): a script the copy declares every event of is
# not listed, and for a copy deleted, or older than the header, the mount's stays, so that no guard is left
# wired nowhere. A script of a mount that the project's omits key names is left out too, hook_refused having
# refused the names it may not be
hook_scripts() {
	local above=. level script path converging omits LC_ALL=C
	omits=$(project_conf omits)
	for script in tools/checks/*.sh .claude/hooks/*.sh; do
		[ ! -f "$script" ] || printf '%s\t\n' "$script"
	done
	while IFS= read -r level; do
		converging=
		project_layer "$above" && converging=$(project_conf converging "$above")
		for script in "$level"/tools/checks/*.sh "$level"/.claude/hooks/*.sh; do
			[ -f "$script" ] || continue
			project_listed "" "$omits" "${script##*/}" && continue
			path=${script#"$level"/}
			if project_listed "" "$converging" "$path" && [ -f "$above/$path" ] && [ -n "$(hook_declared "$above/$path")" ]; then
				[ -z "$(hook_declared "$script" "$above/$path")" ] || printf '%s\t%s\n' "$script" "$above/$path"
			else
				printf '%s\t\n' "$script"
			fi
		done
		above=$level
	done < <(project_chain "$1")
}

# a line, after "<caller>: ", for each script the omits key names that hook_scripts may not leave out, one that
# is no hook of the mount <mount> or of the harness under it (project_chain), a path to one among them, so that
# an entry goes once the hook does, or a hook of the name of one of harness_gates, in either directory; status 1
# where it names one. A name that does not end in .sh is a rule's or a skill's (unlinked.sh)
hook_refused() {
	local name level script why status=0
	local -a names
	read -ra names <<< "$(project_conf omits)"
	for name in "${names[@]}"; do
		[[ $name == *.sh ]] || continue
		why="which is no hook of the mount"
		while IFS= read -r level; do
			for script in "$level"/tools/checks/"$name" "$level"/.claude/hooks/"$name"; do
				[[ $name != */* && -f $script ]] && [ -n "$(hook_declared "$script")" ] || continue
				harness_gates | grep -qxF "tools/checks/$name" || continue 3
				why="a guard that stays wired, since it decides a post, a push, a merge or a rewrite"
			done
		done < <(project_chain "$2")
		echo "$1: the omits key of .agents/harness.conf names $name, $why"
		status=1
	done
	return $status
}

# the events the header of the script <script> declares, a line for each "# <event> (<tools>) hook:" or
# "adapter" of it: the event, the word dir where its Usage line ends in [<checkout>], which the settings hand
# "$CLAUDE_PROJECT_DIR", else a hyphen, and the tools the line names, blank-separated, nothing where it names
# none, as a hook of every tool, a tab between the three; nothing where the header declares none. Of the
# events the script <copy> declares, where one is named, none is printed
hook_declared() {
	local covered=
	[ -z "${2:-}" ] || covered=$(hook_declared "$2" | cut -f 1 | tr '\n' ' ')
	awk -v covered=" $covered" 'NR > 1 && !/^#/ { exit }
		/^# Usage:.*\[<checkout>\]$/ { dir = "dir" }
		match($0, /^# [A-Za-z]+( \([^)]*\))? (hook|adapter)[:,]/) {
			split(substr($0, 3, RLENGTH - 2), w, / \(|\) | /)
			tools = $0 ~ /^# [A-Za-z]+ \(/ ? substr($0, index($0, "(") + 1, index($0, ")") - index($0, "(") - 1) : ""
			gsub(/, | and |\|/, " ", tools)
			event[++n] = w[1]
			named[n] = tools
		}
		END { for (i = 1; i <= n; i++) if (!index(covered, " " event[i] " ")) print event[i] "\t" (dir ? dir : "-") "\t" named[i] }' < "$1"
}

