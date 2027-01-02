#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what write.cases reads: kept/, a checkout of a project that keeps
# every convention, and replaced/, one whose replaces key names merge; and a gh on stub/ that runs the merge
# of a pull request, printing its answer, and fails every other call but the lookup of a harness.conf, which
# for example/replaced replaces merge and for example/kept holds none, so a merge that no lookup of
# merge-guard.sh stopped is sent. It answers too the gate release-tag runs over a repository of example/,
# named by GH_REPO, which the commits 4444 and 6666 alone pass, shows the Release workflow at every commit but
# 6666, and creates the tag v0.2.0 on any.
#
# For delete-branch, deleting/ holds a git that prints its arguments and a gh for example/branches, where every branch
# is at the head of a merged pull request: head is the head of the open #31 too, base the base of the open #32,
# and GitHub does not answer which open pull requests have unread-head as their head or unread-base as their base.
#
# For new-files it answers the head of the pull request <n> of example/new, its number in forty digits, its files,
# and the status alone of new-files on that head: #1 adds a.sh and b.sh, #2 a.sh and c.sh, #3 a.sh with another
# blob, #4 to #7 and #10 one file each, #8 a.sh alone and #9 edits a.sh and adds none. It builds under
# claude/ the runs of the readers, as Claude Code keeps them: one read a.sh and b.sh and passed both, one refused
# d.sh, one refused e.sh and a later one passed it, one passed f.sh and a later one refused it, one of another
# repository passed g.sh, and one whose reader of h.sh answered nothing; the record of the first sits in the
# session after the one that holds its journal. mounted/, unfetched/ and layered/ mount the harness, and
# printed.sh, which a case names as its BASH_ENV, prints matched where the route prints, on either stream, a line
# holding EXPECT.
#
# For agent-review it answers the lookup of the commit <sha> of example/review, that no pull request holds that commit,
# the posting account and the write of the status, and builds under claude/ a run of one reviewer at high effort for
# each commit write.cases names. For release-publish, releasing/ holds what release-guard.fixture.sh writes.
#
# Usage: bash tools/checks/cases/write.fixture.sh <dir>

fixture=$(readlink -f "$0")
cd "$1" && git init -q kept && git init -q replaced && mkdir stub replaced/.agents || exit 1
echo replaces=merge > replaced/.agents/harness.conf
cat > stub/gh <<'STUB' && chmod +x stub/gh || exit 1
#!/bin/sh
# the head of the pull request <n> of example/new
head_of() {
	printf '%040d' "$1"
}
# the blob of the file whose content is <letter>
blob_of() {
	echo "$1" | git hash-object --stdin
}
# the files of #<n>, a <status> <letter of the blob> <name under tools/> each, through the filter of --jq
files() {
	filter=$1
	shift
	while [ $# -ge 3 ]; do
		printf '{"status": "%s", "sha": "%s", "filename": "tools/%s"}\n' "$1" "$(blob_of "$2")" "$3"
		shift 3
	done | jq -s . | jq -r "$filter"
}
case "$*" in
	"api repos/example/new/pulls/"*" --jq .head.sha") n=${2##*/}; head_of "$n"; echo; exit ;;
	"api repos/example/new/pulls/"*"/files?per_page=100 --paginate --jq "*)
		for filter; do :; done
		n=${2#repos/example/new/pulls/}
		case ${n%%/*} in
		1) files "$filter" added a a.sh added b b.sh ;;
		2) files "$filter" added a a.sh added c c.sh ;;
		3) files "$filter" added c a.sh ;;
		4) files "$filter" added d d.sh ;;
		5) files "$filter" added e e.sh ;;
		6) files "$filter" added f f.sh ;;
		7) files "$filter" added g g.sh ;;
		8) files "$filter" added a a.sh ;;
		9) files "$filter" modified a a.sh ;;
		10) files "$filter" added h h.sh ;;
		esac
		exit ;;
	"api -X POST repos/example/new/statuses/"*" -f state=success -f context=new-files -f description="*)
		echo success; exit ;;
esac
case "${GH_REPO-} $*" in
	"example/"*" api repos/{owner}/{repo}/compare/master...5555"*) echo ahead; exit ;;
	"example/"*" api repos/{owner}/{repo}/compare/master..."*) echo behind; exit ;;
	"example/"*" api --paginate repos/{owner}/{repo}/releases?per_page=100 "*) echo v0.1.9; exit ;;
	"example/"*" api repos/{owner}/{repo}/compare/v0.1.9..."*) echo ahead; exit ;;
	"example/"*" api repos/{owner}/{repo}/actions/workflows/checks.yml/runs?head_sha="*) echo 'completed success'; exit ;;
	"example/"*" api repos/{owner}/{repo}/commits/"*"/status?per_page=100 "*) echo success; exit ;;
esac
case "$*" in
	"api repos/example/review/commits/"*"/pulls --jq "*) exit 0 ;;
	"api repos/example/review/commits/"*" --jq "*) n=${2##*/}; printf '%s\ttree-%s\n' "$n" "$n"; exit ;;
	"api user --jq .login") echo cases; exit ;;
	"api -X POST repos/example/review/statuses/"*) echo success; exit ;;
esac
case "$*" in
	"api repos/example/"*"/contents/.github/workflows/release.yml?ref=6666"*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	"api repos/example/"*"/contents/.github/workflows/release.yml?ref="*) ;;
	"api -X POST repos/example/"*"/git/refs -f ref=refs/tags/v0.2.0 -f sha="*) echo refs/tags/v0.2.0 ;;
	"api -X PUT repos/"*/merge" "*) echo '{"merged": true}' ;;
	*" repos/example/replaced/contents/.agents/harness.conf "*) echo replaces=merge ;;
	*" repos/example/kept/contents/.agents/harness.conf "*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
	*) exit 1 ;;
esac
STUB

mkdir deleting && printf '#!/bin/sh\necho "$*"\n' > deleting/git && cat > deleting/gh <<'STUB' &&
#!/bin/sh
tip=4444444444444444444444444444444444444444
case "$*" in
	"api --paginate repos/example/branches/git/matching-refs/heads/"*)
		printf '[{"ref": "refs/heads/%s", "object": {"sha": "%s"}}]\n' "${3##*/}" $tip ;;
	"api user "*) echo cases ;;
	"api -X GET repos/example/branches/pulls -f head=example:"*" -f state=closed "*)
		printf '[{"number": 30, "merged_at": "2026-01-01T00:00:00Z", "user": {"login": "cases"},
			"head": {"repo": {"full_name": "example/branches"}, "ref": "%s", "sha": "%s"}}]\n' "${6#*:}" $tip ;;
	*" -f head=example:head -f state=open "*) echo 31 ;;
	*" -f base=base -f state=open "*) echo 32 ;;
	*" -f head=example:unread-head -f state=open "*|*" -f base=unread-base -f state=open "*) exit 1 ;;
	"api -X GET repos/example/branches/pulls -f "*" -f state=open "*) ;;
	*) exit 1 ;;
esac
STUB
chmod +x deleting/git deleting/gh || exit 1

# the blob of the file whose content is <letter>, as the stub answers it
blob_of() {
	echo "$1" | git hash-object --stdin
}
# <run> <repository> <time> <session of the record> <reader>...: a run of the readers, a <letter of the blob>
# <name under tools/> <verdict> each, none for a reader that answered nothing
run_of() {
	journal=claude/projects/cases/one/subagents/workflows/$1
	mkdir -p "$journal" "claude/projects/cases/$4/workflows" || exit 1
	jq -nc --arg repo "$2" --arg time "$3" '{timestamp: $time, args: {github: $repo}}' \
		> "claude/projects/cases/$4/workflows/$1.json"
	shift 4
	for reader; do
		read -r letter name verdict <<< "$reader"
		label="new-file:$(blob_of "$letter") tools/$name"
		jq -nc --arg id "$name" --arg reads "$label" '{type: "started", agentId: $id, label: $reads}'
		[ -z "$verdict" ] || jq -nc --arg id "$name" --arg verdict "$verdict" \
			'{type: "result", agentId: $id, result: {job: "", guess: "", verdict: $verdict}}'
	done > "$journal/journal.jsonl"
}
run_of wf_1 example/new 2026-01-01T00:00:00Z two 'a a.sh pass' 'b b.sh pass'
run_of wf_2 example/new 2026-01-02T00:00:00Z one 'd d.sh refuse'
run_of wf_3 example/new 2026-01-04T00:00:00Z one 'e e.sh pass'
run_of wf_4 example/new 2026-01-03T00:00:00Z one 'e e.sh refuse'
run_of wf_5 example/new 2026-01-03T00:00:00Z one 'f f.sh pass'
run_of wf_6 example/new 2026-01-04T00:00:00Z one 'f f.sh refuse'
run_of wf_7 example/other 2026-01-05T00:00:00Z one 'g g.sh pass'
run_of wf_8 example/new 2026-01-06T00:00:00Z one 'h h.sh'

# <digit> <replaces> <source> [<commit apart>]: the record of a ready review of the commit of the digit, one
# mechanism kept with that source; that of 6 also holds the basis unsettled, as an older record does
reviewed() {
	local run=wf_r$1 journal=claude/projects/cases/one/subagents/workflows/wf_r$1 tip
	tip=$(printf "%040d" 0 | tr 0 "$1")
	mkdir -p "$journal" claude/projects/cases/one/workflows || exit 1
	jq -nc --arg replaces "$2" '{timestamp: "2026-01-01T00:00:00Z", args: {github: "example/review", replaces: $replaces}}' \
		> "claude/projects/cases/one/workflows/$run.json"
	{
		jq -nc --arg id "$1" '{type: "started", agentId: $id, label: "review:1"}'
		jq -nc --arg id "$1" --arg tip "$tip" --arg source "$3" --arg apart "${4-}" '{type: "result", agentId: $id,
			result: {ready: true, tip: $tip, fit: {whole: true}, apart: [$apart | select(. != "")],
			smallest: {beyond: [{mechanism: "m", source: $source, verdict: "kept"}]}}}'
	} > "$journal/journal.jsonl"
	jq -nc '{type: "assistant", effort: "high"}' > "$journal/agent-$1.jsonl"
}
reviewed 1 '' s
reviewed 2 '' ' '
reviewed 4 smallest ' '
reviewed 3 '' s 'abc tests: a helper'
reviewed 6 '' s
sed -i 's/"verdict":"kept"/&,"basis":"unsettled"/' claude/projects/cases/one/subagents/workflows/wf_r6/journal.jsonl || exit 1
reviewed 5 mechanism s 'abc tests: a helper'

# checkouts that mount the harness, by the name this checkout's origin gives it: mounted/, unfetched/, which holds
# none of the files a reader reads, and layered/, which mounts it through a layer
checkout=$(cd "$(dirname "$fixture")/../../.." && pwd)
. "$checkout/tools/checks/project.sh"
name=$(project_repo "$checkout")
[ -n "$name" ] || exit 1
# <dir> <url>: a checkout whose submodule harness, of the repository <url>, <dir>/harness holds
mounting() {
	git -C "$1/harness" -c user.name=cases -c user.email=cases@example.invalid commit -q --allow-empty -m harness &&
		git -C "$1/harness" remote add origin "$2" &&
		printf '[submodule "harness"]\n\tpath = harness\n\turl = %s\n' "$2" > "$1/.gitmodules" &&
		git -C "$1" add .gitmodules harness 2> /dev/null
}
# <dir>: the files of the pull requests, in the objects of the checkout <dir>
fetched() {
	local letter
	for letter in a b c d e f g h; do
		echo "$letter" | git -C "$1" hash-object -w --stdin > /dev/null || return
	done
}
url=https://github.com/$name.git
git init -q mounted && git init -q mounted/harness && mounting mounted "$url" && cp -r mounted unfetched &&
	fetched mounted || exit 1
git init -q layered && git init -q layered/harness && git init -q layered/harness/harness &&
	mounting layered/harness "$url" && mkdir layered/harness/.agents && echo layer=yes > layered/harness/.agents/harness.conf &&
	mounting layered https://github.com/example/layer.git && fetched layered || exit 1

cat > printed.sh <<'PRINTED'
# write.sh execs the route, so the trap goes in the second bash reached
if [ -z "${REACHED-}" ]; then
	export REACHED=1
else
	unset BASH_ENV
	printed=$(mktemp)
	exec 3>&1 > "$printed" 2>&1
	trap 'exec >&3; ! grep -qF -- "$EXPECT" "$printed" || echo matched; rm -f "$printed"' EXIT
fi
PRINTED

mkdir releasing && bash "$(dirname "$fixture")/release-guard.fixture.sh" releasing || exit 1

