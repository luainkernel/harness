#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts checkout-behind.cases starts sessions in: behind/,
# one commit behind the trunk its origin/master names, ahead/, which has a commit of its own beside
# that, level/, at its trunk, edited/, behind with a tracked file changed, and feature/, behind on
# a branch other than its trunk. It builds too the projects that mount a harness, whose checkout-behind.sh
# is a copy of the one under test, each behind a trunk that moved its mount: moved/, dirty/ and own/
# mount it at harness, dirty/ with a tracked file of the mount changed and own/ with a commit in it,
# and layer/ and layerdirty/ at layer, a layer over the harness that mounts it in turn, layerdirty/
# with a tracked file of the harness changed. Each mount sits at the commit its project pointed at
# before the trunk moved, and holds nothing of the commit it points at now. <name>.env, beside a
# project, is the BASH_ENV that runs its copy of the script in place of the one a case names.
# And it builds checkouts a session of which launched a run, the transcripts and logs of those sessions
# under claude/: cleared/, a workflow launched before a /clear, whose agents log under the session after
# it; other/, a workflow of another session, written before the transcript of the one that starts, which
# launched none; agent/, a background subagent; caller/, a workflow with an agent labelled land:7; ended/,
# a workflow whose end the session after the /clear holds; dead/, a workflow with no end, whose log was
# last written two hours ago; changed/, a workflow in flight in a checkout with a tracked file changed; and
# lagging/, a workflow in flight in a checkout that mounts harness, its HEAD fast-forwarded and its mount
# not checked out. All but lagging/ are behind their trunk. <name>.run, beside each, is a BASH_ENV that runs
# a copy of the script under test, for lagging/ the one it mounts, with claude/ as CLAUDE_CONFIG_DIR, the
# fixture's path cut from its output and each short hash written SHA; where $ONLY is set it prints the
# output only where the output is $ONLY.
#
# Usage: bash tools/checks/cases/checkout-behind.fixture.sh <dir>

checks=$(cd "$(dirname "$0")/.." && pwd)
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
for checkout in behind ahead level edited feature; do
	git init -q -b master "$checkout" && echo one > "$checkout/file" && git -C "$checkout" add file &&
		git -C "$checkout" commit -q -m root &&
		git -C "$checkout" commit -q --allow-empty -m next &&
		git -C "$checkout" update-ref refs/remotes/origin/master HEAD || exit 1
done
git -C behind reset -q --hard HEAD~1 && git -C ahead reset -q --hard HEAD~1 &&
	git -C ahead commit -q --allow-empty -m own &&
	git -C edited reset -q --hard HEAD~1 && echo two >> edited/file &&
	git -C feature reset -q --hard HEAD~1 && git -C feature checkout -q -b topic || exit 1

g() { git -c protocol.file.allow=always "$@"; }
here=$PWD

# the harness at its first commit, which holds the scripts under test, and the layer over it
git init -q -b master src/harness && mkdir -p src/harness/tools/checks &&
	cp "$checks/checkout-behind.sh" "$checks/project.sh" "$checks/runs.sh" "$checks/reader-runs.sh" src/harness/tools/checks/ &&
	echo harness > src/harness/README && git -C src/harness add . && git -C src/harness commit -q -m scripts || exit 1
git init -q -b master src/layer && mkdir src/layer/.agents && echo layer=yes > src/layer/.agents/harness.conf &&
	git -C src/layer add . && g -C src/layer submodule add -q "$here/src/harness" harness &&
	git -C src/layer commit -q -m layer || exit 1
for project in plain layered; do
	git init -q -b master "origin/$project" || exit 1
done
g -C origin/plain submodule add -q "$here/src/harness" harness && git -C origin/plain commit -q -m project &&
	g -C origin/layered submodule add -q "$here/src/layer" layer && git -C origin/layered commit -q -m project || exit 1

for project in moved dirty own layer layerdirty; do
	origin=plain
	case $project in layer*) origin=layered ;; esac
	git clone -q "origin/$origin" "$project" && g -C "$project" submodule update -q --init --recursive || exit 1
done

# the trunk moves each mount to a commit the clones above do not hold
echo news > src/harness/NEWS && git -C src/harness add NEWS && git -C src/harness commit -q -m news &&
	git -C src/layer/harness pull -q --ff-only && git -C src/layer add harness && git -C src/layer commit -q -m harness &&
	git -C origin/plain/harness pull -q --ff-only && git -C origin/plain add harness && git -C origin/plain commit -q -m harness &&
	git -C origin/layered/layer pull -q --ff-only && git -C origin/layered add layer && git -C origin/layered commit -q -m layer || exit 1
for project in moved dirty own layer layerdirty; do
	git -C "$project" fetch -q origin || exit 1
done

# the checkouts whose sessions launched a run, their script a copy outside any repository, mounted nowhere
mkdir -p script/tools/checks && cp src/harness/tools/checks/* script/tools/checks/ || exit 1
for checkout in cleared other agent caller ended dead; do
	cp -R behind "$checkout" || exit 1
done
cp -R edited changed || exit 1
# a checkout whose mount was checked out before the trunk moved it, and whose HEAD was then fast-forwarded, so that
# HEAD points at a newer commit of the harness than the mount holds
git clone -q origin/plain lagging && git -C lagging reset -q --hard HEAD~1 &&
	g -C lagging submodule update -q --init --recursive && git -C lagging merge -q --ff-only origin/master || exit 1

# the directory Claude Code keeps the transcripts of the sessions of the checkout <dir> in
sessions() {
	local top
	top=$(cd "$1" && pwd -P)
	echo "$here/claude/projects/${top//[^a-zA-Z0-9]/-}"
}
result() {
	jq -nc --arg text "$1" '{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "t", content: $text}]}}'
}
launch() { result "Workflow launched in background. Task ID: $1
Summary: Implement an issue
Run ID: $2"; }
# a log written <ago> under the session <dir> of the run <run>, whose journal names its agent <label>
logs() {
	mkdir -p "$1/subagents/workflows/$2" &&
		echo "{\"type\":\"started\",\"label\":\"$3\"}" > "$1/subagents/workflows/$2/journal.jsonl" &&
		touch -d "$4" "$1/subagents/workflows/$2/journal.jsonl"
}

for checkout in cleared other caller ended dead changed lagging; do
	dir=$(sessions "$checkout") && mkdir -p "$dir" || exit 1
	launch wa1 wf_a > "$dir/one.jsonl"
	logs "$dir/one" wf_a land:7 now
done
dir=$(sessions other)
touch -d '1 minute ago' "$dir/one.jsonl" && result started > "$dir/two.jsonl" || exit 1
dir=$(sessions cleared)
touch -d '1 minute ago' "$dir/one.jsonl" && touch -d '2 hours ago' "$dir/one/subagents/workflows/wf_a/journal.jsonl" &&
	jq -nc '{type: "derived-from", sessions: [{type: "claude_code_session", id: "one", via: "clear"}]}' > "$dir/two.jsonl" &&
	logs "$dir/two" wf_a land:7 now || exit 1
dir=$(sessions ended)
touch -d '1 minute ago' "$dir/one.jsonl" && jq -nc '{type: "queue-operation", operation: "enqueue",
	content: "<task-notification>\n<task-id>wa1</task-id>\n<status>completed</status>\n</task-notification>"}' > "$dir/two.jsonl" || exit 1
touch -d '2 hours ago' "$(sessions dead)"/one/subagents/workflows/wf_a/journal.jsonl || exit 1
dir=$(sessions agent) && mkdir -p "$dir/one/subagents" && echo log > "$dir/one/subagents/agent-ab1.jsonl" &&
	jq -nc '{type: "user", message: {role: "user", content: "launched"}, toolUseResult: {status: "async_launched", agentId: "ab1"}}' \
		> "$dir/one.jsonl" || exit 1

# <name>.run runs <script> over the sessions under claude/
wrapper() {
	cat > "$1.run" <<-end
		unset BASH_ENV
		export CLAUDE_CONFIG_DIR=$here/claude
		out=\$(bash $2 "\$@" | sed "s#$here/##g; s/[0-9a-f]\\{9\\}/SHA/g")
		if [ -z "\${ONLY-}" ]; then printf %s "\$out"; elif [ "\$out" = "\$ONLY" ]; then echo "\$ONLY"; fi
		exit 0
	end
}
for checkout in cleared other agent caller ended dead changed; do
	wrapper "$checkout" "$here/script/tools/checks/checkout-behind.sh"
done
wrapper lagging "$here/lagging/harness/tools/checks/checkout-behind.sh"

echo two >> dirty/harness/README
git -C own/harness commit -q --allow-empty -m own
echo two >> layerdirty/layer/harness/README

for project in moved dirty own; do
	printf 'unset BASH_ENV\nexec bash %s/%s/harness/tools/checks/checkout-behind.sh "$@"\n' "$here" "$project" > "$project.env"
done
for project in layer layerdirty; do
	printf 'unset BASH_ENV\nexec bash %s/%s/layer/harness/tools/checks/checkout-behind.sh "$@"\n' "$here" "$project" > "$project.env"
done

