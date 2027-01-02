#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what rule-guard.cases reads: a project p whose .claude/rules links
# lua.md, of **/*.lua, and lib.md, of **/lib/** and of its mount harness; a worktree of it at p/scratch/wt
# whose mount is not filled, and one at w, outside it, whose mount is; m, a checkout of the harness, whose
# lua.md .claude/rules/harness-clone links, and mounts, a project that mounts it at harness/ and holds a rule own.md;
# and the transcripts, a session's each and, beside s.jsonl and n.jsonl, an agent's. And r, whose
# .claude/rules links every rule of the harness, with a transcript but-<rule>.jsonl that loaded all the others.
#
# Usage: bash tools/checks/cases/rule-guard.fixture.sh <dir>

harness=$(cd "$(dirname "$0")/../../.." && pwd) && cd "$1" || exit 1

rule() {
	mkdir -p "${1%/*}" && printf -- '---\npaths:\n  - "%s"\n---\n\n# Rule\n' "$2" > "$1"
}

checkout() {
	mkdir -p "$1/.claude/rules" "$1/lib" &&
		ln -s ../../.agents/rules/lua.md "$1/.claude/rules/lua.md" &&
		ln -s ../../harness/.agents/rules/lib.md "$1/.claude/rules/lib.md" &&
		rule "$1/.agents/rules/lua.md" '**/*.lua'
}

checkout p && checkout p/scratch/wt && checkout w || exit 1
rule p/harness/.agents/rules/lib.md '**/lib/**' && rule w/harness/.agents/rules/lib.md '**/lib/**' || exit 1

g() { git -c user.name=cases -c user.email=cases@example.invalid -c protocol.file.allow=always -c core.hooksPath=/dev/null "$@"; }
rule m/.agents/rules/lua.md '**/*.lua' && mkdir -p m/.claude/rules && ln -s ../../.agents/rules m/.claude/rules/harness-clone &&
	g -C m init -q && g -C m add -A && g -C m commit -q -m harness &&
	rule mounts/.claude/rules/own.md '**/*.lua' && g -C mounts init -q && g -C mounts submodule add -q "$PWD/m" harness || exit 1

loaded() {
	jq -nc --arg path "$PWD/$1" '{type: "attachment", attachment: {type: "nested_memory", path: $path}}'
}
call() {
	jq -nc --arg name "$1" --arg key "$2" --arg value "$3$PWD/p/.claude/rules/lua.md" \
		'{type: "assistant", message: {content: [{type: "tool_use", name: $name, input: {($key): $value}}]}}'
}
compacted='{"type":"system","subtype":"compact_boundary"}'
lua=p/.agents/rules/lua.md

mkdir -p r/.claude/rules r/{bin,deb,doc/design,doc/style,lib,openwrt,tests/lib,tools} r/.claude/{agents,hooks,skills/s} \
	r/.agents/skills/s && ln -s "$harness"/.agents/rules/*.md r/.claude/rules/ || exit 1
for rule in r/.claude/rules/*.md; do
	name=${rule##*/}
	for other in r/.claude/rules/*.md; do
		[ $other = $rule ] || loaded $other
	done > but-${name%.md}.jsonl
done
printf '{"type":"user","message":{"role":"user","content":"go"}}\n' > none.jsonl
loaded $lua > loaded.jsonl
{ loaded $lua; loaded p/harness/.agents/rules/lib.md; } > both.jsonl
call Read file_path > read.jsonl
call Bash command 'cat ' > cat.jsonl
{ loaded $lua; echo "$compacted"; } > compacted.jsonl
{ echo "$compacted"; loaded $lua; } > reloaded.jsonl
cp loaded.jsonl s.jsonl && cp none.jsonl n.jsonl &&
	mkdir -p s/subagents/workflows/wf_1 n/subagents &&
	cp none.jsonl s/subagents/workflows/wf_1/agent-bare.jsonl &&
	cp read.jsonl n/subagents/agent-own.jsonl

