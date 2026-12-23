#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the directory <dir>, the projects settings.cases and wired.cases read an omits key in, each a
# checkout with a hook of its own, checkout-behind.sh, and a mount at mount/ whose hooks are checkout-behind.sh,
# at every start of a session, e-guard.sh, before Write and Edit, push-guard.sh, before Bash, and on-z.sh, at
# Stop, beside plain.sh, a check no hook runs:
#   named   names checkout-behind.sh and on-z.sh, beside a rule and a skill
#   gate    names push-guard.sh, a guard that decides a push
#   gone    names gone.sh, which the mount does not hold
#   plain   names plain.sh
#   path    names ./on-z.sh, a path to a hook the mount holds
#   both    names push-guard.sh, which its mount holds under .claude/hooks too, a hook both-full.json does not run
# Each holds <name>-full.json, the settings that run every hook, and named holds named.json, those without the
# mount's two it names, unnamed.json, named.json without the mount's two guards, which it does not name, and
# lacks-own.json, named.json without the project's own hook.
#
# Usage: bash tools/checks/cases/omits-hooks.sh <dir>

. "$(dirname "$0")/header.sh"

dir=$1

# the project <name> whose omits key is <omits>
project() {
	git init -q "$dir/$1" && cd "$dir/$1" && mkdir .agents && printf 'omits=%s\n' "$2" > .agents/harness.conf &&
		script tools/checks/checkout-behind.sh '# SessionStart hook: the project'"'"'s own start.' &&
		script mount/tools/checks/checkout-behind.sh '# SessionStart hook: a check of every start.' &&
		script mount/tools/checks/e-guard.sh '# PreToolUse (Write and Edit) hook: a guard of a write.' &&
		script mount/tools/checks/push-guard.sh '# PreToolUse (Bash) hook: a guard of a push.' &&
		script mount/tools/checks/plain.sh '# A check no hook runs.' &&
		script mount/.claude/hooks/on-z.sh '# Stop adapter: reads the reply a turn ends on.' &&
		jq -n 'def run($script): {type: "command", command: ("bash \"$CLAUDE_PROJECT_DIR/" + $script + "\"")};
			{hooks: {PreToolUse: [{matcher: "Bash", hooks: [run("mount/tools/checks/push-guard.sh")]},
					{matcher: "Write|Edit", hooks: [run("mount/tools/checks/e-guard.sh")]}],
				SessionStart: [{hooks: [run("tools/checks/checkout-behind.sh"), run("mount/tools/checks/checkout-behind.sh")]}],
				Stop: [{hooks: [run("mount/.claude/hooks/on-z.sh")]}]}}' > "$1-full.json"
}

project named 'c.md review-pr checkout-behind.sh on-z.sh' &&
	jq '.hooks.SessionStart[0].hooks |= .[:1] | del(.hooks.Stop)' named-full.json > named.json &&
	jq 'del(.hooks.PreToolUse)' named.json > unnamed.json &&
	jq 'del(.hooks.SessionStart)' named.json > lacks-own.json &&
	project gate push-guard.sh &&
	project gone gone.sh &&
	project plain plain.sh &&
	project path ./on-z.sh &&
	project both push-guard.sh &&
	script mount/.claude/hooks/push-guard.sh '# PreToolUse (Bash) hook: a hook of the name of a guard.'

