#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the projects settings.cases writes the settings of, and beside them
# show.sh, which a case names as its BASH_ENV: as the script ends, it prints the difference between the
# file the case's SHOW names and the one its EXPECT names, as jq reads them, gates.sh, the BASH_ENV of the case that
# reads the settings and the gates of this checkout, and err.sh, the BASH_ENV of a case that reads what jq prints
# on stderr:
#   project  the scripts of a project, one hook of each shape in tools/checks and .claude/hooks, a check no
#            hook runs, and of its mount, mount/, one before Write and Edit and one adapter, with the files
#            expected.json, the settings written for them, full.json, expected.json beside a key of the
#            settings and one of its env, written.json, the same by another key order, stale.json, full.json
#            without the hook of the mount and with one that no script declares, star.json, full.json with the
#            matcher "*" for the hook that names no tool, and moves.json, full.json without the variable the
#            script sets
#   own      one hook and the file .agents/hooks.json, a hook no script declares at an event of the scripts
#            and at another, with the settings expected.json
#   bare     no script and no settings
#   badown   a file of hooks that does not parse and one script, and in project/ bad.json, settings that do not parse
#   spaced   a hook script whose name holds a space, with the settings expected.json
#   twice    a hook that declares two events and ends its Usage line in [<checkout>], with the settings
#            expected.json that runs it at both and first.json that runs it at the first alone
#   order    two hooks whose names the C locale and en_US.UTF-8 order the other way, a-c.sh and ab.sh, with the
#            settings expected.json that runs a-c.sh first, as the C locale does
#   converging  the layers of converging-hooks.sh
#   omits    the projects of omits-hooks.sh
#   exact     a hook of its own, one of its mount and one no script declares, over settings that hold a key, with
#             the file expected.json, the bytes written for them
#   keyed     a layer whose hooks say "# On failure: block", "# Time limit:", both or neither, its own and its
#             mount's, and a copy of one of the mount's that its converging key lists and that says another
#             thing, with the settings expected.json
#   badvalue  a hook of each of the two lines with a value the line does not take
#   hooked/   the checkouts of hook.sh, and in layered/ stale.json, its settings without the hook the layer's
#             .agents/hooks.json declares, and hooked/nokey/, a copy of layered/ whose layer has no converging
#             key and no copy of a hook of the harness, and copies of layered/ whose omits key names a hook of the
#             layer and one of the harness under it, omitted/, a gate that the harness alone holds, gated/, and a
#             name that neither holds, unheld/
# and copy.sh, which a case names as its BASH_ENV to run the copy of the writer that COPY names, and then to
# compare with EXPECT the hooks of the file SHOW names that match ONLY, a line "<event> <matcher> <command>"
# each, its command "no hook" for a group or an event that holds none, and what git status reports changed
#
# Usage: bash tools/checks/cases/settings.fixture.sh <dir>

dir=$1
checkout=$(cd "$(dirname "$0")/../../.." && pwd)
. "$(dirname "$0")/header.sh"
bash "$(dirname "$0")/converging-hooks.sh" "$dir/converging" || exit 1
bash "$(dirname "$0")/omits-hooks.sh" "$dir/omits" || exit 1
bash "$(dirname "$0")/hook.sh" "$dir" || exit 1
jq 'del(.hooks.UserPromptSubmit)' "$dir/hooked/layered/.claude/settings.json" > "$dir/hooked/layered/stale.json" || exit 1
cp -a "$dir/hooked/layered" "$dir/hooked/nokey" && cd "$dir/hooked/nokey" || exit 1
g() { git -c user.name=cases -c user.email=cases@example.invalid "$@"; }
sed -i '/^converging=/d' layer/.agents/harness.conf && g -C layer rm -q tools/checks/push-guard.sh &&
	g -C layer commit -q -a -m 'no key' && g commit -q -a --no-verify -m 'no key' || exit 1
# a copy of layered/ named <name>, whose omits key is <omits>
omitted() {
	cp -a "$dir/hooked/layered" "$dir/hooked/$1" && cd "$dir/hooked/$1" && printf 'omits=%s\n' "$2" >> .agents/harness.conf &&
		g add .agents/harness.conf && g commit -q --no-verify -m omits
}
omitted omitted 'stage-guard.sh layer-guard.sh' && omitted gated rewrite-guard.sh && omitted unheld gone.sh || exit 1
cat > "$dir/copy.sh" <<'COPY'
unset BASH_ENV
bash "$COPY" "$@" || exit
got=$([ -z "${SHOW:-}" ] || jq -r 'def held($none): if . == [] then [$none] else . end;
		.hooks | to_entries[] | .key as $event | (.value | held({hooks: []}))[] | (.matcher // "*") as $matcher |
		(.hooks | held({command: "no hook"}))[] | "\($event) \($matcher) \(.command)"' "$SHOW" | grep -E "$ONLY"
	git status --porcelain --untracked-files=no)
[ "$got" = "${EXPECT:-}" ] || diff <(printf '%s\n' "${EXPECT:-}") <(printf '%s\n' "$got")
exit 0
COPY

mkdir -p "$dir/project/tools/checks" "$dir/project/.claude/hooks" "$dir/project/mount/tools/checks" "$dir/project/mount/.claude/hooks" \
	"$dir/own/tools/checks" "$dir/bare" "$dir/order/tools/checks" "$dir/badown/tools/checks" "$dir/badown/.agents" || exit 1
cd "$dir/project" || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.' > tools/checks/a-guard.sh
header '# PreToolUse (Write and Edit) hook: a guard of a write.' > tools/checks/b-guard.sh
header '# PreToolUse hook: a guard of every call.' > tools/checks/c-guard.sh
header '# SessionStart hook: a check of every start.
# Usage: bash tools/checks/d.sh [<checkout>]' > tools/checks/d.sh
header '# PreToolUse (Bash, Write and Edit) hook: a guard of both.' > tools/checks/f-guard.sh
header '# PreToolUse (Agent and Task) hook: a guard of an agent.' > tools/checks/g-guard.sh
header '# A check no hook runs.' > tools/checks/plain.sh
header '# Stop adapter: reads the reply a turn ends on.' > .claude/hooks/on-x.sh
header '# SessionStart (startup and clear) adapter: a start that is not a compaction.' > .claude/hooks/on-y.sh
header '# PreToolUse (Write and Edit) hook: a guard of a write, the mount'"'"'s.' > mount/tools/checks/e-guard.sh
header '# Stop adapter: reads the reply a turn ends on, the mount'"'"'s.' > mount/.claude/hooks/on-z.sh

# the hooks of a group, a matcher and the scripts it runs
group() {
	local matcher=$1
	shift
	printf '%s\n' "$@" | jq -R --arg matcher "$matcher" -s '{hooks: (split("\n") | map(select(. != "")) |
		map({type: "command", command: ("bash \"$CLAUDE_PROJECT_DIR/" + . + "\"")}))} + if $matcher == "" then {} else {matcher: $matcher} end' |
		jq -c .
}
dirarg() { jq -c '(.. | objects | select(.command? == "bash \"$CLAUDE_PROJECT_DIR/tools/checks/d.sh\"")).command += " \"$CLAUDE_PROJECT_DIR\""'; }
jq -nc --argjson c "$(group '' tools/checks/c-guard.sh)" --argjson g "$(group 'Agent|Task' tools/checks/g-guard.sh)" \
	--argjson a "$(group Bash tools/checks/a-guard.sh)" --argjson f "$(group 'Bash|Write|Edit' tools/checks/f-guard.sh)" \
	--argjson b "$(group 'Write|Edit' tools/checks/b-guard.sh mount/tools/checks/e-guard.sh)" \
	--argjson d "$(group '' tools/checks/d.sh)" --argjson y "$(group 'startup|clear' .claude/hooks/on-y.sh)" \
	--argjson x "$(group '' .claude/hooks/on-x.sh mount/.claude/hooks/on-z.sh)" \
	'{hooks: {PreToolUse: [$c, $g, $a, $f, $b], SessionStart: [$d, $y], Stop: [$x]}}' | dirarg > expected.json
jq '{attribution: {sessionUrl: false}, env: {KEPT: "1"}} + .' expected.json > full.json
jq '.hooks.PreToolUse[4].hooks |= map(select(.command | test("mount/") | not)) | .hooks.Stop[0].hooks += [{type: "command", command: "echo stale"}]' full.json > stale.json
jq '.hooks.PreToolUse[0].matcher = "*"' full.json > star.json
cp full.json written.json

cd "$dir/own" || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.' > tools/checks/a-guard.sh
mkdir .agents
jq -nc '{PreToolUse: [{hooks: [{type: "command", command: "echo before"}]}], Stop: [{hooks: [{type: "command", command: "echo after"}]}]}' > .agents/hooks.json
jq -nc --argjson a "$(cd "$dir/project" && group Bash tools/checks/a-guard.sh)" --slurpfile own .agents/hooks.json \
	'{hooks: {PreToolUse: [$a, $own[0].PreToolUse[0]], Stop: $own[0].Stop}}' > expected.json

mkdir -p "$dir/spaced/tools/checks" && cd "$dir/spaced" || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.' > 'tools/checks/a guard.sh'
jq -nc --argjson a "$(group Bash 'tools/checks/a guard.sh')" '{hooks: {PreToolUse: [$a]}}' > expected.json

mkdir -p "$dir/twice/tools/checks" && cd "$dir/twice" || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.
# PostToolUse (Write and Edit) hook: a reading of what a write left.
# Usage: bash tools/checks/h-guard.sh [<checkout>]' > tools/checks/h-guard.sh
jq -nc '"bash \"$CLAUDE_PROJECT_DIR/tools/checks/h-guard.sh\" \"$CLAUDE_PROJECT_DIR\"" as $command |
	def at($matcher): [{matcher: $matcher, hooks: [{type: "command", command: $command}]}];
	{hooks: {PreToolUse: at("Bash"), PostToolUse: at("Write|Edit")}}' > expected.json
jq 'del(.hooks.PostToolUse)' expected.json > first.json

cd "$dir/order" || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.' > tools/checks/a-c.sh
header '# PreToolUse (Bash) hook: another guard of a shell call.' > tools/checks/ab.sh
jq -nc --argjson g "$(cd "$dir/project" && group Bash tools/checks/a-c.sh tools/checks/ab.sh)" '{hooks: {PreToolUse: [$g]}}' > expected.json

mkdir -p "$dir/exact/tools/checks" "$dir/exact/mount/tools/checks" "$dir/exact/.agents" && cd "$dir/exact" || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.' > tools/checks/a-guard.sh
header '# PreToolUse (Write and Edit) hook: a guard of a write.' > mount/tools/checks/e-guard.sh
jq -nc '{Stop: [{hooks: [{type: "command", command: "echo after"}]}]}' > .agents/hooks.json
printf '{"attribution":{"sessionUrl":false},"hooks":{}}\n' > settings.json
cat > expected.json <<'BYTES'
{
  "attribution": {
    "sessionUrl": false
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash \"$CLAUDE_PROJECT_DIR/tools/checks/a-guard.sh\""
          }
        ]
      },
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "bash \"$CLAUDE_PROJECT_DIR/mount/tools/checks/e-guard.sh\""
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "echo after"
          }
        ]
      }
    ]
  },
  "env": {
    "CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR": "1"
  }
}
BYTES

mkdir -p "$dir/keyed/.agents" && git init -q "$dir/keyed" && cd "$dir/keyed" || exit 1
printf 'layer=yes\nconverging=tools/checks/g-guard.sh\n' > .agents/harness.conf
script tools/checks/a-guard.sh '# PreToolUse (Bash) hook: a guard of a shell call.
# On failure: block
# Time limit: 30'
script tools/checks/d.sh '# SessionStart hook: a check of every start.
# Usage: bash tools/checks/d.sh [<checkout>]
# On failure: block'
script mount/tools/checks/e-guard.sh '# PreToolUse (Write and Edit) hook: a guard of a write.
# On failure: block'
script mount/tools/checks/f-guard.sh '# PreToolUse (Agent) hook: a guard of an agent.
# Time limit: 5'
script mount/.claude/hooks/on-z.sh '# Stop adapter: reads the reply a turn ends on.
# Usage: bash mount/.claude/hooks/on-z.sh [<checkout>]
# On failure: block'
script mount/tools/checks/g-guard.sh '# PreToolUse (Read) hook: a guard of a read.
# On failure: block
# Time limit: 9'
script tools/checks/g-guard.sh '# PreToolUse (Read) hook: the guard of a read the layer keeps.
# Time limit: 3'
jq -n 'def under: "\"$CLAUDE_PROJECT_DIR/\(.)\"";
	def run: "bash " + under;
	def present: . as $script | "[ ! -f " + ($script | under) + " ] || " + ($script | run);
	def group($matcher; $hook): {hooks: [{type: "command"} + $hook]} + if $matcher == "" then {} else {matcher: $matcher} end;
	{hooks: {
		PreToolUse: [
			group("Agent"; {command: ("mount/tools/checks/f-guard.sh" | run), timeout: 5}),
			group("Bash"; {command: ("tools/checks/a-guard.sh" | run), onFailure: "block", timeout: 30}),
			group("Read"; {command: ("tools/checks/g-guard.sh" | run), timeout: 3}),
			group("Write|Edit"; {command: ("mount/tools/checks/e-guard.sh" | present), onFailure: "block"})],
		SessionStart: [group(""; {command: (("tools/checks/d.sh" | run) + " \"$CLAUDE_PROJECT_DIR\""), onFailure: "block"})],
		Stop: [group(""; {command: (("mount/.claude/hooks/on-z.sh" | present) + " \"$CLAUDE_PROJECT_DIR\""), onFailure: "block"})]}}' \
	> expected.json || exit 1

mkdir -p "$dir/badvalue" && cd "$dir/badvalue" || exit 1
script tools/checks/a-guard.sh '# PreToolUse (Bash) hook: a guard of a shell call.
# On failure: allow'
script tools/checks/b-guard.sh '# PreToolUse (Write) hook: a guard of a write.
# Time limit: 0'

# the variable the script sets beside the hooks, in each settings file written by hand above
for settings in "$dir"/{project,own,spaced,twice,order,keyed}/*.json "$dir"/{converging,omits}/*/*.json; do
	jq '.env.CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR = "1"' "$settings" > "$settings.new" && mv "$settings.new" "$settings" || exit 1
done
jq 'del(.env.CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR)' "$dir/project/full.json" > "$dir/project/moves.json" || exit 1

cd "$dir/badown" || exit 1
header '# PreToolUse (Bash) hook: a guard of a shell call.' > tools/checks/a-guard.sh
printf '{not json\n' > .agents/hooks.json
printf '{not json\n' > "$dir/project/bad.json"

echo 'exec 2>&1' > "$dir/err.sh"
echo 'trap "diff expected.json settings.json" EXIT' > "$dir/bytes.sh"
cat > "$dir/show.sh" <<'SHOW'
trap 'diff <(jq -S . "$EXPECT") <(jq -S . "$SHOW")' EXIT
SHOW
printf 'checkout=%q\n' "$checkout" > "$dir/gates.sh"
cat >> "$dir/gates.sh" <<'GATES'
unset BASH_ENV
held() {
	. "$checkout/tools/checks/project.sh"
	diff <({ harness_gates | grep -- '-guard[.]sh$'; echo tools/checks/stage-guard.sh; } | sed 's|.*/||; s|$| block null|' | LC_ALL=C sort) \
		<(jq -r '.hooks[][].hooks[] | select(has("onFailure") or has("timeout")) |
			"\(.command | [scan("[^/\"]+[.]sh")] | last) \(.onFailure) \(.timeout)"' "$checkout/.claude/settings.json" | LC_ALL=C sort)
}
trap held EXIT
GATES

