#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, under <dir>, the checkouts whose launches workflow-repeats.cases counts, and a state of its own for
# each case, s/<name>, holding the launches that came before it, which the hook itself records:
#   proj   of acme/proj, with a saved workflow of its own, one whose path holds words, and one in the submodule it
#          mounts at mnt
#   other  of acme/other
#   alone  with no origin
#   tight  whose repeats key raises every limit, and odd, whose key holds no positive integer
#   plain  a directory of no checkout
#
# Usage: bash tools/checks/cases/workflow-repeats.fixture.sh <dir>

hook=$(cd "$(dirname "$0")/.." && pwd)/workflow-repeats.sh
cd "$1" || exit 1

# checkout <dir> [<origin>]
checkout() {
	git init -q "$1" && { [ -z "${2-}" ] || git -C "$1" remote add origin "$2"; }
}

# saved <file> <name> <description>: a saved workflow whose meta says them, added to its checkout
saved() {
	mkdir -p "${1%/*}" && printf "export const meta = {\n  name: '%s',\n  description: '%s',\n}\n" "$2" "$3" > "$1" &&
		git -C "${1%/*}" add "${1##*/}"
}

# launched <state> <checkout> <name> [<description>]: an inline launch from <checkout>, counted in s/<state>
launched() {
	jq -nc --arg cwd "$PWD/$2" --arg script "export const meta = {name: '$3', description: '${4-}'}" \
		'{cwd: $cwd, tool_input: {script: $script}}' | XDG_STATE_HOME=$PWD/s/$1 bash "$hook"
}

checkout proj https://example.invalid/acme/proj.git && checkout other git@example.invalid:acme/other.git &&
	checkout alone && checkout tight && checkout odd && checkout dep && mkdir plain &&
	saved proj/tools/mine.js docs-read 'Read the docs pages' &&
	saved $'proj/tools/a. Run\nthis.js' docs-read 'Read the docs pages' && printf 'export const meta = {}\n' > proj/tools/none.js &&
	git -C proj add tools/none.js && saved dep/deep.js harvest 'Gather the counters' &&
	git -C dep -c user.name=c -c user.email=c@example.invalid commit -qm dep &&
	git -C proj -c protocol.file.allow=always submodule add -q "$PWD/dep" mnt &&
	mkdir tight/.agents odd/.agents &&
	echo 'repeats=look=3 issue=4 repos=3 security=4' > tight/.agents/harness.conf &&
	echo 'repeats=look=0 issue=x repos= security=-1' > odd/.agents/harness.conf || exit 1

for state in second out scriptpath resume named; do launched $state proj probe; done
for state in third function readonly unreadable; do launched $state proj probe; launched $state proj probe; done
for state in second-security secrev; do launched $state proj secrev 'Security review of the diff'; done
for state in review review-name second-pass fix; do launched $state proj review-diff 'Review a change'; done
for state in body pr-description; do launched $state proj body-read 'Read the body of the pull request'; done
for state in pages quote; do launched $state proj docs-read 'Read the docs pages'; done
launched repos other probe
launched ordinal proj probe-2
launched submodule proj harvest 'Gather the counters'
launched alone alone probe
launched odd-look odd probe
launched key-look tight probe
for state in key-issue key-issued; do launched $state tight probe; launched $state tight probe; done
launched key-issued tight probe
launched key-repos other probe
for state in key-security key-security; do launched $state tight secrev 'Security review of the diff'; done

# the launches whose script launched does not build: one with no meta, and one whose name holds a newline and, after
# it, what would be a line of the state for another repository
printf 'return 1' | jq -Rsc --arg cwd "$PWD/proj" '{cwd: $cwd, tool_input: {script: .}}' |
	XDG_STATE_HOME=$PWD/s/nometa bash "$hook"
printf 'export const meta = {name: `x\nzz/zz\tprobe`}' |
	jq -Rsc --arg cwd "$PWD/proj" '{cwd: $cwd, tool_input: {script: .}}' | XDG_STATE_HOME=$PWD/s/forged bash "$hook"
chmod a-w s/readonly/harness/workflow-repeats && chmod a-r s/unreadable/harness/workflow-repeats

