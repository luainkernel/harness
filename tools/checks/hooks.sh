#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by wired.sh and settings.sh, after project.sh: what a script declares in its header as a hook of
# Claude Code, which the settings of the project must run.

# the scripts of the project that may declare a hook, those of tools/checks and .claude/hooks, the
# project's own and then the mount <mount>'s, relative to the root of the project; run from there, in the
# order of the C locale, which the glob would take from the host's otherwise, and settings.sh writes the
# hooks of a group in the order of the scripts. A script of the mount that a layer's converging key lists is
# left to the layer's copy at that path where the copy declares a hook: for a copy deleted, or older than
# the header, the mount's stays, so that no guard is left wired nowhere
hook_scripts() {
	local script copy converging= LC_ALL=C
	project_layer . && converging=$(project_conf converging)
	for script in tools/checks/*.sh .claude/hooks/*.sh ${1:+"$1"/tools/checks/*.sh "$1"/.claude/hooks/*.sh}; do
		[ -f "$script" ] || continue
		copy=${script#"${1:+$1/}"}
		[ "$copy" != "$script" ] && project_listed "" "$converging" "$copy" &&
			[ -f "$copy" ] && [ -n "$(hook_declared "$copy")" ] && continue
		echo "$script"
	done
}

# the events the header of the script <script> declares, a line for each "# <event> (<tools>) hook:" or
# "adapter" of it: the event, the word dir where its Usage line ends in [<checkout>], which the settings hand
# "$CLAUDE_PROJECT_DIR", else a hyphen, and the tools the line names, blank-separated, nothing where it names
# none, as a hook of every tool, a tab between the three; nothing where the header declares none
hook_declared() {
	awk 'NR > 1 && !/^#/ { exit }
		/^# Usage:.*\[<checkout>\]$/ { dir = "dir" }
		match($0, /^# [A-Za-z]+( \([^)]*\))? (hook|adapter)[:,]/) {
			split(substr($0, 3, RLENGTH - 2), w, / \(|\) | /)
			tools = $0 ~ /^# [A-Za-z]+ \(/ ? substr($0, index($0, "(") + 1, index($0, ")") - index($0, "(") - 1) : ""
			gsub(/, | and |\|/, " ", tools)
			event[++n] = w[1]
			named[n] = tools
		}
		END { for (i = 1; i <= n; i++) print event[i] "\t" (dir ? dir : "-") "\t" named[i] }' < "$1"
}

