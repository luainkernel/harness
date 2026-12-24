#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what release.cases reads: public/, a harness with a lightweight tag
# v0.1.0, an annotated v0.2.0 and a commit past them; repo/, a checkout whose branches one to directory each
# mount it, or not, as their names say; gitconfig, which reads public/ for the harness's URL, and unread, a
# directory that is none; the files of facts that notes takes; config, the path of the cliff.toml of the
# harness; lines.sh, which a case names as its BASH_ENV and which prints the difference of what the script
# printed, on either stream, git's own errors left out and a JSON alone made compact, from the lines EXPECT
# holds; a git-cliff on stub/ that prints its arguments, that cliff.toml's path reading harness/cliff.toml, the
# first run of notes as a context and the second after the context it reads; and a gh on stub/ that answers a GET
# through the filter the command hands --jq. RELEASED names the published releases, after a draft v9.0.0. The
# gate's answers hang on the commit: 1 and 2 pass, behind master and identical to it, 3 is ahead, 4 diverged, 5
# has no Checks run, 6 one in progress, 7 one whose newest failed, 8 no agent-review status, 9 one that failed,
# a, b and c are not answered for the place, the runs and the statuses, and of the release v1.2.10 d is behind and
# e identical to it. FAIL names a part of the facts GitHub does not answer for.
#
# Usage: bash tools/checks/cases/release.fixture.sh <dir>

config=$(cd "$(dirname "$0")/../../.." && pwd)/cliff.toml
cd "$1" || exit 1
echo "$config" > config
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=Cases GIT_COMMITTER_EMAIL=cases@example.invalid
export GIT_AUTHOR_DATE='2026-01-01T00:00:00Z' GIT_COMMITTER_DATE='2026-01-01T00:00:00Z'

git init -q -b master public && git -C public commit -q --allow-empty -m first && git -C public tag v0.1.0 &&
	git -C public commit -q --allow-empty -m second && git -C public tag -a v0.2.0 -m annotated &&
	git -C public commit -q --allow-empty -m third || exit 1
git init -q -b master repo && cd repo || exit 1

# the .gitmodules that mounts the repository <url> at <path>
modules() {
	printf '[submodule "mount"]\n\tpath = %s\n\turl = %s\n' "$2" "$1" > .gitmodules
	git add .gitmodules
}
# commits, as the branch <branch>, the gitlink of the public harness's <rev> at luainkernel/
pin() {
	git update-index --add --cacheinfo "160000,$(git -C ../public rev-parse "$2^{commit}"),luainkernel" &&
		git commit -q -m "mount $2" && git branch "$1"
}
modules https://github.com/luainkernel/harness.git luainkernel
pin one v0.1.0 && pin two v0.2.0 && pin three v0.1.0 && pin unreleased master || exit 1
modules https://github.com/example/other.git luainkernel
git commit -q -m "another submodule" && git branch other || exit 1
git rm -q --cached .gitmodules luainkernel && git commit -q -m "no mount" && git branch none || exit 1
modules git@github.com:LuaInKernel/Harness mnt/harness
git update-index --add --cacheinfo "160000,$(git -C ../public rev-parse 'v0.2.0^{commit}'),mnt/harness" &&
	git commit -q -m "mount elsewhere" && git branch elsewhere || exit 1
git update-index --force-remove mnt/harness && mkdir -p mnt/harness && echo a > mnt/harness/file &&
	git add mnt/harness/file && git commit -q -m "a directory" && git branch directory || exit 1
cd .. || exit 1

# the URL of the harness read in <dir>
instead() {
	printf '[url "%s"]\n\tinsteadOf = https://github.com/luainkernel/harness.git\n' "$1"
}
instead "$PWD/public" > gitconfig
instead "$PWD/nothing" > unread
echo '{"previous": "v0.1.0"}' > later.json
echo '{"previous": ""}' > first.json
echo '[changelog]' > repo/cliff.toml

cat > lines.sh <<'LINES'
unset BASH_ENV
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'exec >&3; out=$(jq -c . "$printed" 2> /dev/null) || out=$(grep -vE "^(fatal|error|Please|and the repository)|^$" "$printed")
	diff <(printf "%s\n" "$EXPECT") <(printf "%s\n" "$out"); rm -f "$printed"' EXIT
LINES

mkdir stub
cat > stub/git-cliff <<'STUB'
#!/bin/bash
# the path --config names, where it is the cliff.toml of the harness, reads as harness/cliff.toml
[ "$(realpath "$3")" != "$(cat "${0%/*}/../config")" ] || set -- "${@:1:2}" harness/cliff.toml "${@:4}"
args=$*
case $args in
*--from-context*) jq -c .; echo "rendered with: $args" ;;
*) printf '[{"args": "%s"}]\n' "$args" ;;
esac
STUB

cat > stub/gh <<'STUB'
#!/bin/bash
for arg; do
	case $arg in
	-X|--method|-f|-F|--field|--raw-field|--input) echo "stub: a write: $*" >&2; exit 1 ;;
	esac
	[ "$prev" = --jq ] && filter=$arg
	[[ $arg == repos/* ]] && url=$arg
	prev=$arg
done
sha=${url##*[=/.]}
[[ $url == */status\?* ]] && sha=${url#*/commits/} && sha=${sha%%/*}
[[ $url == */runs\?* ]] && sha=${url#*head_sha=} && sha=${sha%%&*}
case $url in
'repos/{owner}/{repo}/compare/master...a'*) exit 1 ;;
'repos/{owner}/{repo}/compare/master...2'*) json='{"status": "identical"}' ;;
'repos/{owner}/{repo}/compare/master...3'*) json='{"status": "ahead"}' ;;
'repos/{owner}/{repo}/compare/master...4'*) json='{"status": "diverged"}' ;;
'repos/{owner}/{repo}/compare/master...'*) json='{"status": "behind"}' ;;
'repos/{owner}/{repo}/compare/v1.2.10...d'*) json='{"status": "behind"}' ;;
'repos/{owner}/{repo}/compare/v1.2.10...e'*) json='{"status": "identical"}' ;;
'repos/{owner}/{repo}/compare/v'*) json='{"status": "ahead"}' ;;
'repos/{owner}/{repo}/releases?per_page=100') [ "$FAIL" != releases ] || exit 1
	json=$(jq -nc '[{tag_name: "v9.0.0", draft: true}, ($ARGS.positional[] | {tag_name: ., draft: false})]' --args $RELEASED) ;;
'repos/{owner}/{repo}/actions/workflows/checks.yml/runs?head_sha='*)
	case $sha in
	b*) exit 1 ;;
	5*) json='{"workflow_runs": []}' ;;
	6*) json='{"workflow_runs": [{"status": "in_progress", "conclusion": null, "created_at": "2026-01-02T00:00:00Z"}]}' ;;
	7*) json='{"workflow_runs": [{"status": "completed", "conclusion": "success", "created_at": "2026-01-02T00:00:00Z"},
		{"status": "completed", "conclusion": "failure", "created_at": "2026-01-03T00:00:00Z"}]}' ;;
	*) json='{"workflow_runs": [{"status": "completed", "conclusion": "failure", "created_at": "2026-01-02T00:00:00Z"},
		{"status": "completed", "conclusion": "success", "created_at": "2026-01-03T00:00:00Z"}]}' ;;
	esac ;;
'repos/{owner}/{repo}/commits/'*/status\?*)
	case $sha in
	c*) exit 1 ;;
	8*) json='{"statuses": [{"context": "another", "state": "success"}]}' ;;
	9*) json='{"statuses": [{"context": "agent-review", "state": "failure"}]}' ;;
	*) json='{"statuses": [{"context": "agent-review", "state": "success"}, {"context": "another", "state": "failure"}]}' ;;
	esac ;;
'repos/{owner}/{repo}') [ "$FAIL" != repository ] || exit 1
	json='{"full_name": "example/harness"}' ;;
repos/example/harness/compare/v[0-9]*...*'?per_page=100') [ "$FAIL" != commits ] || exit 1
	json='{"commits": [{"commit": {"author": {"name": "A"}}, "author": {"login": "a"}},
		{"commit": {"author": {"name": "B"}}, "author": {"login": "b"}},
		{"commit": {"author": {"name": "B again"}}, "author": {"login": "b"}},
		{"commit": {"author": {"name": "C"}}, "author": null}]}' ;;
repos/example/harness/commits\?sha=*) json='[{"commit": {"author": {"name": "A"}}, "author": {"login": "a"}}]' ;;
'repos/example/harness/issues?state=open&labels=severity:%20high&per_page=100') [ "$FAIL" != issues ] || exit 1
	json='[{"number": 7, "title": "a $(id) `b`"}, {"number": 8, "title": "d", "pull_request": {}}]' ;;
*) echo "stub: no answer for $url" >&2; exit 1 ;;
esac
jq -r "$filter" <<< "$json"
STUB
chmod +x stub/gh stub/git-cliff

