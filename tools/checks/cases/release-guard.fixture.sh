#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what release-guard.cases reads: the JSON files an --input names,
# own/, a checkout whose origin is the harness, and a gh on stub/ that answers, only
# with the token in key, that the default branch of every repository is master, and for its releases:
# 1 a draft tagged v0.1.2 cut on 1111..., on the trunk, passing its workflow runs; 2 the same draft tagged
# v0.1.3; 3 the same published; 4 the same cut on master, a branch's name; 5 the same cut on 5555...,
# which is ahead of the trunk; 7 on 7777..., one of whose workflow runs failed; 8 on 8888..., which has
# none; 9 a draft tagged v0.1.1, which a ref of the repository holds already; 10 on aaaa..., one of whose
# workflow runs has not ended; 11 on bbbb..., whose workflow runs GitHub refuses; 12 to 14 on cccc..., dddd... and
# eeee..., which have none, and 15 as 8, tagged v0.1.4; 16 and 17 as 8, tagged v0.2.0 and v1.0.0; 18 on ffff... and
# 19 on 6666..., tagged v0.2.0, 20 and 21 as 18, tagged v1.0.0 and v0.1.2, none of them with a workflow run. The newest
# release is v0.1.1. A comment of the account cases on 1111..., 6666..., 7777..., 8888..., eeee... and ffff... holds
# the line of a gate over that commit, one of another account does on cccc..., and that on dddd... names 8888...;
# the comment on 8888... holds the line of a suite over it too, and that on 6666... the one over 8888...; each commit
# but eeee... carries the agent-review status. A repository declares no harness.conf on its default branch but
# layer/harness, a gate and a suite, ungated/harness, a gate of none, unsuited/harness, a gate and a suite of none,
# example/declares, judged=yes, example/undeclares, judged=no, and example/unread, whose lookup fails. A filter handed
# to --jq runs over what it prints. 22 and 23 are drafts as 1, tagged v0.2 and v0.1.2.3, and a PATCH of 1 of
# example/other answers the release published. The AGENTS.md of example/other orders its releases, its newest
# release was published on 2026-12-20, and claude/ holds a transcript with a message typed before that, one typed
# after it and a suggestion accepted after it; each <name>.txt is the passage an order names: agents.txt,
# typed.txt, stale.txt and suggested.txt the words of one of those, invented.txt of none and unnamed.txt a line of
# the AGENTS.md that names no release. example/first has no release, and example/unlisted fails to list its own.
#
# Usage: bash tools/checks/cases/release-guard.fixture.sh <dir>

cd "$1" || exit 1
printf cases > key
# the JSON gh api --input sends, and a checkout of the harness for a write that names no repository
echo '{"tag_name": "v0.1.2", "draft": true}' > draft.json
echo '{"tag_name": "v0.1.2"}' > nodraft.json
echo '{"draft": false}' > publishing.json
git init -q own && git -C own remote add origin https://github.com/luainkernel/harness.git
# the passages an order names, and the messages of the maintainer's that hold them
echo 'A release that a consumer needs is ordered: its session publishes it.' > agents.txt
echo 'publish the release of other' > typed.txt
echo 'publish the first release' > stale.txt
echo 'shall I publish the release?' > suggested.txt
echo 'publish any release you like' > invented.txt
echo 'The suite runs on the cut.' > unnamed.txt
said() {
	jq -nc --arg at "$1" --arg text "$2" --arg source "$3" '{type: "user", entrypoint: "cli", isSidechain: false,
		origin: {kind: "human"}, promptSource: $source, timestamp: $at, cwd: "/", message: {content: $text}}'
}
mkdir -p claude/projects/session
{
	said 2026-12-19T12:00:00.000Z 'publish the first release' typed
	said 2026-12-21T12:00:00.000Z 'ok, publish the release of other' typed
	said 2026-12-21T12:00:00.000Z 'shall I publish the release?' suggestion_accepted
} > claude/projects/session/transcript.jsonl
mkdir -p stub
cat > stub/gh <<'STUB'
#!/bin/sh
[ "$GH_TOKEN" = cases ] || exit 1
# the JSON on stdin through the filter the command hands --jq, as gh prints it
filtered() {
	filter="" prev=""
	for arg; do [ "$prev" = --jq ] && filter=$arg; prev=$arg; done
	jq -r "$filter"
}
release() {
	printf '{"draft": %s, "tag_name": "%s", "target_commitish": "%s"}\n' "$1" "$2" "$3"
}
case "$*" in
	*repos/layer/harness/contents/.agents/harness.conf\ *) printf 'gate=^gates: passed at [0-9a-f]{40}$\nsuite=^suite: passed at [0-9a-f]{40}$\n' ;;
	*repos/unsuited/harness/contents/.agents/harness.conf\ *) printf 'gate=none\nsuite=none\n' ;;
	*repos/ungated/harness/contents/.agents/harness.conf\ *) echo gate=none ;;
	*repos/example/declares/contents/.agents/harness.conf\ *) echo judged=yes ;;
	*repos/example/undeclares/contents/.agents/harness.conf\ *) echo judged=no ;;
	*repos/example/unread/contents/.agents/harness.conf\ *) echo 'gh: Server Error (HTTP 500)' >&2; exit 1 ;;
	*/contents/.agents/harness.conf\ *) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	*repos/example/other/contents/AGENTS.md\ *)
		printf '## Releases\n\nA release that a consumer needs is ordered: its\nsession publishes it.\nThe suite runs on the cut.\n' ;;
	*'repos/example/other/releases?per_page=100'*)
		echo '[{"published_at": null}, {"published_at": "2026-12-20T12:00:00Z"}]' | filtered "$@" ;;
	*'repos/example/first/releases?per_page=100'*) echo '[]' | filtered "$@" ;;
	"api -X PATCH repos/example/other/releases/1 "*)
		echo '{"tag_name": "v0.1.2", "html_url": "https://github.com/example/other/releases/tag/v0.1.2"}' ;;
	*/releases/22\ *) release true v0.2 1111111111111111111111111111111111111111 | filtered "$@" ;;
	*/releases/23\ *) release true v0.1.2.3 1111111111111111111111111111111111111111 | filtered "$@" ;;
	*/releases/1\ *) release true v0.1.2 1111111111111111111111111111111111111111 | filtered "$@" ;;
	*/releases/2\ *) release true v0.1.3 1111111111111111111111111111111111111111 | filtered "$@" ;;
	*/releases/3\ *) release false v0.1.2 1111111111111111111111111111111111111111 | filtered "$@" ;;
	*/releases/4\ *) release true v0.1.2 master | filtered "$@" ;;
	*/releases/5\ *) release true v0.1.2 5555555555555555555555555555555555555555 | filtered "$@" ;;
	*/releases/7\ *) release true v0.1.2 7777777777777777777777777777777777777777 | filtered "$@" ;;
	*/releases/8\ *) release true v0.1.2 8888888888888888888888888888888888888888 | filtered "$@" ;;
	*/releases/9\ *) release true v0.1.1 1111111111111111111111111111111111111111 | filtered "$@" ;;
	*/releases/10\ *) release true v0.1.2 aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa | filtered "$@" ;;
	*/releases/11\ *) release true v0.1.2 bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb | filtered "$@" ;;
	*/releases/12\ *) release true v0.1.2 cccccccccccccccccccccccccccccccccccccccc | filtered "$@" ;;
	*/releases/13\ *) release true v0.1.2 dddddddddddddddddddddddddddddddddddddddd | filtered "$@" ;;
	*/releases/14\ *) release true v0.1.2 eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee | filtered "$@" ;;
	*/releases/15\ *) release true v0.1.4 8888888888888888888888888888888888888888 | filtered "$@" ;;
	*/releases/16\ *) release true v0.2.0 8888888888888888888888888888888888888888 | filtered "$@" ;;
	*/releases/17\ *) release true v1.0.0 8888888888888888888888888888888888888888 | filtered "$@" ;;
	*/releases/18\ *) release true v0.2.0 ffffffffffffffffffffffffffffffffffffffff | filtered "$@" ;;
	*/releases/19\ *) release true v0.2.0 6666666666666666666666666666666666666666 | filtered "$@" ;;
	*/releases/20\ *) release true v1.0.0 ffffffffffffffffffffffffffffffffffffffff | filtered "$@" ;;
	*/releases/21\ *) release true v0.1.2 ffffffffffffffffffffffffffffffffffffffff | filtered "$@" ;;
	*'repos/{owner}/{repo}/releases?per_page=100'*) echo '[{"tag_name": "v0.1.1", "draft": false}]' | filtered "$@" ;;
	*'repos/{owner}/{repo}/compare/v0.1.1...'*) echo '{"status": "ahead"}' | filtered "$@" ;;
	*/commits/eeee*/status\ *) echo '{"statuses": []}' | filtered "$@" ;;
	*/commits/*/status\ *) echo '{"statuses": [{"context": "agent-review", "state": "success"}]}' | filtered "$@" ;;
	api\ user\ *) echo cases ;;
	*/commits/*/comments*) sha=${*#*/commits/} sha=${sha%%/*} login=cases suite=
		case $sha in
		cccc*) login=other ;;
		dddd*) sha=8888888888888888888888888888888888888888 ;;
		8888*) suite=$sha ;;
		6666*) suite=8888888888888888888888888888888888888888 ;;
		esac
		printf '[{"user": {"login": "%s"}, "body": "The local gate:\\n\\ngates: passed at %s%s"}]\n' "$login" "$sha" \
			"${suite:+\\nsuite: passed at $suite}" | filtered "$@" ;;
	*/git/matching-refs/tags/v0.1.1\ *) echo '[{"ref": "refs/tags/v0.1.1"}, {"ref": "refs/tags/v0.1.10"}]' | filtered "$@" ;;
	*/git/matching-refs/tags/*) echo '[]' | filtered "$@" ;;
	api\ repos/*/*\ --jq\ .default_branch) echo master ;;
	*/compare/master...5555*) echo ahead ;;
	*/compare/master...*) echo behind ;;
	*/actions/runs\?head_sha=aaaa*) echo '{"workflow_runs": [{"conclusion": "success"}, {"conclusion": null}]}' | filtered "$@" ;;
	*/actions/runs\?head_sha=bbbb*) exit 1 ;;
	*/actions/runs\?head_sha=7777*) echo '{"workflow_runs": [{"conclusion": "success"}, {"conclusion": "failure"}]}' | filtered "$@" ;;
	*/actions/runs\?head_sha=8888*|*/actions/runs\?head_sha=[cdef]*|*/actions/runs\?head_sha=6666*) echo '{"workflow_runs": []}' | filtered "$@" ;;
	*/actions/runs\?head_sha=*) echo '{"workflow_runs": [{"conclusion": "success"}, {"conclusion": "skipped"}]}' | filtered "$@" ;;
	*) exit 1 ;;
esac
STUB
chmod +x stub/gh

