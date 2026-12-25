#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by wired.sh and settings.sh, after project.sh, and by bump.sh: what a script declares in its header as
# a hook of Claude Code, which the settings of the project must run.

# the events Claude Code runs a hook at, as its hooks reference lists them (code.claude.com/docs/en/hooks): a
# header that opens with another word declares a hook that nothing runs
hook_events='SessionStart Setup UserPromptSubmit UserPromptExpansion PreSkillShellCommand PreToolUse
PermissionRequest PermissionDenied PostToolUse PostToolUseFailure PostToolBatch Notification MessageDisplay
SubagentStart SubagentStop TaskCreated TaskCompleted Stop StopFailure Interrupt TeammateIdle
InstructionsLoaded ConfigChange CwdChanged DirectoryAdded FileChanged WorktreeCreate WorktreeRemove
PreCompact PostCompact PreModelSwitch PostModelSwitch Elicitation ElicitationResult SessionEnd'

# a jq filter from the command of a hook to what that command runs: the test hook_entry puts ahead of a
# script of a mount taken off
hook_run='sub("^\\[ ! -f \"[^\"]*\" \\] \\|\\| "; "")'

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
# an entry goes once the hook does, or a hook of the name of one of harness_gates, in either directory, and for
# each hook whose header gives "# On failure:" a value other than block, or "# Time limit:" one that is no
# positive whole number; status 1 where it names one. A name that does not end in .sh is a rule's, a skill's or
# an agent's (unlinked.sh)
hook_refused() {
	local name level script why key value takes line status=0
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
	while IFS=$'\t' read -r script _; do
		[ -n "$(hook_declared "$script")" ] || continue
		for key in 'On failure=block=block' 'Time limit=[1-9][0-9]*=a positive whole number of seconds'; do
			IFS='=' read -r name value takes <<< "$key"
			line=$(hook_line "$script" "$name")
			[[ -z $line || $line =~ ^"# $name: "$value$ ]] && continue
			echo "$1: the header of $script says \"$line\", and \"# $name:\" takes $takes"
			status=1
		done
	done < <(hook_scripts "$2")
	return $status
}

# the lines of the header of the script <script> that open with "# <name>:", nothing where it holds none
hook_line() {
	awk -v opening="# $2:" 'NR > 1 && !/^#/ { exit } index($0, opening) == 1' "$1"
}

# the hook the settings run the script <script> as, a JSON object: bash "$CLAUDE_PROJECT_DIR/<script>", handed
# "$CLAUDE_PROJECT_DIR" where <dir> is dir, with onFailure where its header says "# On failure: block" and the
# timeout its "# Time limit: <seconds>" gives, both as hook_refused holds them. A script of a mount that blocks
# on failure runs only where its file is, [ ! -f <script> ] || bash <script>: over an empty mount, or one older
# than the settings, the hook would else refuse each call, the one that fills the mount among them
hook_entry() {
	local command="bash \"\$CLAUDE_PROJECT_DIR/$1\"" failure limit
	[ "$2" != dir ] || command+=' "$CLAUDE_PROJECT_DIR"'
	failure=$(hook_line "$1" 'On failure')
	limit=$(hook_line "$1" 'Time limit')
	[ -z "$failure" ] || case $1 in
		tools/checks/*|.claude/hooks/*) ;;
		*) command="[ ! -f \"\$CLAUDE_PROJECT_DIR/$1\" ] || $command" ;;
	esac
	jq -nc --arg command "$command" --arg failure "${failure##* }" --arg limit "${limit##* }" \
		'{type: "command", command: $command}
		+ if $failure == "" then {} else {onFailure: $failure} end
		+ if $limit == "" then {} else {timeout: ($limit | tonumber)} end'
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

