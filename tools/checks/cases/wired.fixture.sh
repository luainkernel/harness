#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, the scripts whose headers wired.cases reads: a-guard.sh, a hook
# before Bash, b-guard.sh, one before Write and Edit, c-guard.sh, one before every tool, d.sh, one at every
# start of a session, plain.sh, a check no hook runs, .claude/hooks/on-x.sh, an adapter at Stop, and
# .claude/hooks/on-y.sh, one at a start and after a clear, and under converging/ the layers of
# converging-hooks.sh, and spaced/, a hook script whose name holds a space, undeclared/, hooks of
# .claude/hooks that declare no event, checkonly/, a check that declares none, opens/, one whose header opens a line with an event, runs/, scripts
# the settings run at an event no header declares, and twice/, a hook that
# declares two events, under omits/ the projects of omits-hooks.sh, events/, a hook at each event the
# harness's scripts declare, and misspelled/, hooks of tools/checks and .claude/hooks at a word that is no
# event, keyed/, hooks that say what a failure and a wait do, with the settings that run them as settings.sh writes
# them and, for each of its other files, those settings with one thing changed, and badvalue/, hooks whose two
# lines hold a value they do not take. Under hooked/ are the checkouts of hook.sh, and in hooked/layered/ unwired.json, its settings without
# stage-guard.sh, a hook of the harness under the layer, and copy.sh, which a case names as its BASH_ENV to
# run the copy of the check that COPY names.
# Beside them a|&.json, a settings file that sets env, and named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/wired.fixture.sh <dir>

. "$(dirname "$0")/header.sh"
bash "$(dirname "$0")/converging-hooks.sh" "$1/converging" || exit 1
bash "$(dirname "$0")/omits-hooks.sh" "$1/omits" || exit 1
bash "$(dirname "$0")/hook.sh" "$1" || exit 1
jq 'del(.hooks.PreToolUse[].hooks[] | select(.command | test("/stage-guard\\.sh")))' "$1/hooked/layered/.claude/settings.json" \
	> "$1/hooked/layered/unwired.json" || exit 1
printf 'unset BASH_ENV\nexec bash "$COPY" "$@"\n' > "$1/copy.sh" || exit 1
cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" && mkdir -p tools/checks .claude/hooks mount/tools/checks mount/.claude/hooks || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.' > tools/checks/a-guard.sh
header '# PreToolUse (Write and Edit) hook: a guard of a write.' > tools/checks/b-guard.sh
header '# PreToolUse hook: a guard of every call.' > tools/checks/c-guard.sh
header '# SessionStart hook: a check of every start.' > tools/checks/d.sh
header '# A check no hook runs.' > tools/checks/plain.sh
header '# Stop adapter: reads the reply a turn ends on.' > .claude/hooks/on-x.sh
header '# SessionStart (startup and clear) adapter: a start that is not a compaction.' > .claude/hooks/on-y.sh
header '# PreToolUse (Write and Edit) hook: a guard of a write, the mount'"'"'s.' > mount/tools/checks/e-guard.sh
header '# Stop adapter: reads the reply a turn ends on, the mount'"'"'s.' > mount/.claude/hooks/on-z.sh

# spaced/, whose one hook is a script whose name holds a space, and settings that run no hook
mkdir -p spaced/tools/checks && header '# PreToolUse (Bash) hook: a guard of a shell call.' > 'spaced/tools/checks/a guard.sh' &&
	echo '{"hooks":{}}' > spaced/none.json || exit 1

# undeclared/, whose adapter has a line the reader does not match and whose mount's has none
mkdir -p undeclared/.claude/hooks undeclared/mount/.claude/hooks &&
	header '# Stop adapter - reads the reply a turn ends on.' > undeclared/.claude/hooks/on-q.sh &&
	header '# Reads the reply a turn ends on.' > undeclared/mount/.claude/hooks/on-r.sh &&
	echo '{"hooks":{}}' > undeclared/none.json || exit 1
mkdir -p checkonly/tools/checks && header '# A check no hook runs.' > checkonly/tools/checks/plain.sh &&
	echo '{"hooks":{}}' > checkonly/none.json || exit 1

# opens/, a check whose header opens a line with an event and declares none, and one whose sentence starts so
mkdir -p opens/tools/checks && header '# PreToolUse (Bash) gate: a guard of a shell call.' > opens/tools/checks/o-gate.sh &&
	header '# Stop reads no event here: a check no hook runs.' > opens/tools/checks/plain.sh &&
	echo '{"hooks":{}}' > opens/none.json || exit 1

# runs/, a hook at Stop and a check that is none, the project's and the mount's, and settings that run at an
# event no header declares the check, the hook, the mount's check and a script the tree does not hold
mkdir -p runs/tools/checks runs/.claude/hooks runs/mount/tools/checks &&
	header '# Stop adapter: reads the reply a turn ends on.' > runs/.claude/hooks/on-s.sh &&
	header '# A check no hook runs.' | tee runs/tools/checks/plain.sh > runs/mount/tools/checks/plain.sh || exit 1
# the settings that run on-s.sh at Stop and <script> at <event>
also() {
	jq -nc --arg event "$1" --arg script "$2" 'def run($s): [{hooks: [{type: "command", command: "bash \"$CLAUDE_PROJECT_DIR/\($s)\""}]}];
		{hooks: {Stop: run(".claude/hooks/on-s.sh"), ($event): run($script)}}'
}
also PreToolUse tools/checks/plain.sh > runs/check.json
also SubagentStop .claude/hooks/on-s.sh > runs/second.json
also PreToolUse mount/tools/checks/plain.sh > runs/mounted.json
also PreToolUse tools/checks/gone.sh > runs/absent.json

# twice/, one hook at two events, and settings that run the first, the second, both and the second on fewer tools
mkdir -p twice/tools/checks && header '# PreToolUse (Bash) hook: a guard of a shell call.
# PostToolUse (Write and Edit) hook: a reading of what a write left.' > twice/tools/checks/h-guard.sh || exit 1
# the hooks of <event> that run h-guard.sh under <matcher>
at() {
	jq -nc --arg event "$1" --arg matcher "$2" '{($event): [{matcher: $matcher,
		hooks: [{type: "command", command: "bash \"$CLAUDE_PROJECT_DIR/tools/checks/h-guard.sh\""}]}]}'
}
jq -nc --argjson a "$(at PreToolUse Bash)" '{hooks: $a}' > twice/first.json
jq -nc --argjson b "$(at PostToolUse 'Write|Edit')" '{hooks: $b}' > twice/second.json
jq -nc --argjson a "$(at PreToolUse Bash)" --argjson b "$(at PostToolUse 'Write|Edit')" '{hooks: ($a + $b)}' > twice/both.json
jq -nc --argjson a "$(at PreToolUse Bash)" --argjson b "$(at PostToolUse Write)" '{hooks: ($a + $b)}' > twice/narrow.json

# keyed/, a-guard.sh, the project's, which blocks on failure and has a limit, and of its mount e-guard.sh, which
# blocks on failure, and f-guard.sh, which has a limit alone
mkdir keyed && cd keyed || exit 1
script tools/checks/a-guard.sh '# PreToolUse (Bash) hook: a guard of a shell call.
# On failure: block
# Time limit: 30'
script mount/tools/checks/e-guard.sh '# PreToolUse (Write and Edit) hook: a guard of a write.
# On failure: block'
script mount/tools/checks/f-guard.sh '# PreToolUse (Agent) hook: a guard of an agent.
# Time limit: 5'
jq -n 'def under: "\"$CLAUDE_PROJECT_DIR/\(.)\"";
	def group($matcher; $hook): {matcher: $matcher, hooks: [{type: "command"} + $hook]};
	"mount/tools/checks/e-guard.sh" as $e |
	{hooks: {PreToolUse: [
		group("Bash"; {command: ("bash " + ("tools/checks/a-guard.sh" | under)), onFailure: "block", timeout: 30}),
		group("Write|Edit"; {command: ("[ ! -f " + ($e | under) + " ] || bash " + ($e | under)), onFailure: "block"}),
		group("Agent"; {command: ("bash " + ("mount/tools/checks/f-guard.sh" | under)), timeout: 5})]}}' > good.json || exit 1
# <file>.json is good.json changed by <filter>, where a, e and f are the hooks of the three scripts and own a hook
# no header declares, at an event of its own
while IFS=$'\t' read -r file filter; do
	jq "def a: .hooks.PreToolUse[0].hooks[0]; def e: .hooks.PreToolUse[1].hooks[0]; def f: .hooks.PreToolUse[2].hooks[0];
		def own(keys): .hooks.PostToolUse = [{hooks: [{type: \"command\", command: \"echo own\"} + keys]}];
		$filter" good.json > "$file.json" || exit 1
done <<'CHANGES'
dirarg	e.command += " \"$CLAUDE_PROJECT_DIR\""
plain	e.command |= sub("^\\[.*\\|\\| "; "")
tested	e.command |= sub("e-guard[.]sh\" \\]"; "gone.sh\" ]")
true	e.command += " || true"
unnegated	e.command |= sub("\\[ ! -f"; "[ -f")
unfailed	del(a.onFailure)
unlimited	del(a.timeout)
longer	a.timeout = 31
doubled	.hooks.PreToolUse += [{matcher: "Bash", hooks: [a | del(.onFailure)]}]
allow	e.onFailure = "allow"
rewake	a.asyncRewake = true
behind	f.command = "[ ! -f \"$CLAUDE_PROJECT_DIR/mount/tools/checks/f-guard.sh\" ] || " + f.command
moved	.hooks.Stop = [{hooks: [e]}]
own	own({onFailure: "block", timeout: 0.5})
ownfailure	own({onFailure: "allow"})
ownzero	own({timeout: 0})
owntext	own({timeout: "5"})
ownonce	own({once: true})
CHANGES
cd .. || exit 1

mkdir badvalue && cd badvalue || exit 1
script tools/checks/a-guard.sh '# PreToolUse (Bash) hook: a guard of a shell call.
# On failure: allow'
script tools/checks/b-guard.sh '# PreToolUse (Write) hook: a guard of a write.
# Time limit: 0'
script tools/checks/c-guard.sh '# PreToolUse (Agent) hook: a guard of an agent.
# Time limit: 1.5'
echo '{"hooks":{}}' > none.json && cd .. || exit 1

# an event, a matcher, a script and whether the hook is handed "$CLAUDE_PROJECT_DIR", a tab apart
entries=$(printf '%s\t%s\t%s\t%s\n' \
	PreToolUse Bash tools/checks/a-guard.sh '' \
	PreToolUse 'Write|Edit' tools/checks/b-guard.sh '' \
	PreToolUse '*' tools/checks/c-guard.sh '' \
	PreToolUse 'Write|Edit' mount/tools/checks/e-guard.sh '' \
	Stop '' .claude/hooks/on-x.sh y \
	Stop '' mount/.claude/hooks/on-z.sh y \
	SessionStart '' tools/checks/d.sh y \
	SessionStart 'startup|clear' .claude/hooks/on-y.sh '')
# the settings that wire every script but <omit>
settings() {
	printf '%s\n' "$entries" | jq -Rnc --arg omit "$1" '[inputs | split("\t") | select(.[2] != $omit)] | group_by(.[0]) |
		map({key: .[0][0], value: map({matcher: .[1], hooks: [{type: "command", command: ("bash \"$CLAUDE_PROJECT_DIR/" + .[2] + "\"" +
			(if .[3] == "" then "" else " \"$CLAUDE_PROJECT_DIR\"" end))}]} | if .matcher == "" then del(.matcher) else . end)}) |
		from_entries | {hooks: .}'
}
settings '' > full.json
settings mount/tools/checks/e-guard.sh > no-guard.json
settings mount/.claude/hooks/on-z.sh > no-adapter.json
jq -c '(.hooks.PreToolUse[] | select(.hooks[0].command | test("mount/"))).matcher = "Write"' full.json > narrow.json
# m=n/, a mount whose name awk reads as an assignment, which holds a hook full.json wires nowhere
mkdir -p 'm=n/tools/checks' && header '# PreToolUse (Bash) hook: a guard of a shell call.' > 'm=n/tools/checks/f-guard.sh' || exit 1

printf '{"env":{}}\n' > 'a|&.json'
# full.json with the env settings.sh writes, with a variable a guard reads beside it, and with the variable off
jq '.env.CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR = "1"' full.json > kept.json &&
	jq '.env.HARNESS_JUDGED = "o/r"' kept.json > widened.json &&
	jq '.env.CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR = "0"' kept.json > off.json || exit 1

# events/, a hook at each event the harness's scripts declare, and settings that run them
mkdir -p events/tools/checks || exit 1
list=
for event in PreToolUse PostToolUse PostToolBatch SessionStart Stop UserPromptSubmit; do
	header "# $event hook: a guard of the event." > "events/tools/checks/$event.sh"
	list+="$event"$'\t'"tools/checks/$event.sh"$'\n'
done
printf '%s' "$list" | jq -Rnc '[inputs | split("\t") | {key: .[0], value: [{hooks: [{type: "command",
	command: ("bash \"$CLAUDE_PROJECT_DIR/" + .[1] + "\"")}]}]}] | {hooks: from_entries}' > events/all.json || exit 1

# misspelled/, a hook of each directory whose line opens with a word that is no event
mkdir -p misspelled/tools/checks misspelled/.claude/hooks &&
	header '# PreTooluse (Bash) hook: a guard of a shell call.' > misspelled/tools/checks/m-guard.sh &&
	header '# Stopp adapter: reads the reply a turn ends on.' > misspelled/.claude/hooks/on-m.sh &&
	echo '{"hooks":{}}' > misspelled/none.json || exit 1

