#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what restack.cases reads: for each stack, a remote <dir>/example/<name>.git,
# a checkout <dir>/<name> of it, and under data/<name>/ what GitHub says of it: open.<page>, the open pull
# requests, and heads.<branch>, the pull requests of a branch. Each commit is tagged in the remote and the
# checkout with its name. A head a force push dropped is on no branch of the remote, so the checkout lacks it.
# Beside them, stub/gh, which answers the two GraphQL queries from data/ and says on stderr that any other
# call, or one that writes, was made; push.sh, which hands each push printed to it to rewrite-guard.sh and
# runs the ones it passes; and lines.sh, which a case names as its BASH_ENV: it runs BEFORE, sets aside what
# the script prints, on either stream, names each commit by its tag, or by its subject and the day it was
# committed, adds what AFTER prints and, as the script ends, prints the difference from the lines EXPECT holds.
#
# Usage: bash tools/checks/cases/restack.fixture.sh <dir>

guard=$(readlink -f "$(dirname "$0")/../rewrite-guard.sh")
cd "$1" || exit 1
top=$PWD
export GIT_CONFIG_GLOBAL=/dev/null GIT_ALLOW_PROTOCOL=file
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid GIT_AUTHOR_DATE='2026-01-01T00:00:00Z'
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid GIT_COMMITTER_DATE='2026-01-01T00:00:00Z'

cat > lines.sh <<'LINES'
unset BASH_ENV
printed=$(mktemp) named=$(mktemp)
here=$PWD
# a case whose setup fails runs nothing, or it could print its lines without what it sets up
( set -e; eval "$BEFORE" ) > /dev/null 2>&1
[ $? -eq 0 ] || exit 9
exec 3>&1 > "$printed" 2>&1
label() {
	local tag
	tag=$(git -C "$here" describe --exact-match --tags "$1" 2> /dev/null) ||
		tag=$(git -C "$here" log -1 --format='%s@%cd' --date=format:%d "$1" 2> /dev/null) || tag=$1
	printf '%s' "$tag"
}
finish() {
	exec >&3 2>&1
	( eval "$AFTER" ) >> "$printed" 2>&1
	while IFS= read -r line; do
		for sha in $(grep -oE '\b[0-9a-f]{7,40}\b' <<< "$line" | awk '{ print length, $0 }' | sort -rn | cut -d' ' -f2); do
			line=${line//"$sha"/"$(label "$sha")"}
		done
		printf '%s\n' "${line//"$here"/.}"
	done < "$printed" > "$named"
	diff <(printf %s "${EXPECT:+$EXPECT$'\n'}") "$named"
	rm -f "$printed" "$named"
}
trap finish EXIT
LINES

cat > push.sh <<PUSH
# runs each push of \$1 that rewrite-guard.sh passes, printing what it says of one it refuses
grep '^git push ' "\$1" | while IFS= read -r push; do
	jq -nc --arg command "\$push" --arg cwd "\$PWD" '{tool_name: "Bash", tool_input: {command: \$command}, cwd: \$cwd}' |
		bash "$guard" && eval "\$push -q" && echo "pushed \${push##*refs/heads/}" | cut -d: -f1
done
PUSH

mkdir -p stub
cat > stub/gh <<'STUB'
#!/bin/bash
data=$(dirname "$0")/../data
call=$* filter= prev= ref= name= paginate=
for arg; do
	case $arg in
	-X|--method|-F|--field|--input|--raw-field|*mutation*) echo "stub: a write: $call" >&2; exit 1 ;;
	--paginate) paginate=1 ;;
	name=*) name=${arg#name=} ;;
	ref=*) ref=${arg#ref=} ;;
	esac
	[ "$prev" = --jq ] && filter=$arg
	prev=$arg
done
[ "$1 $2" = "api graphql" ] || { echo "stub: an unexpected call: $call" >&2; exit 1; }
dir=$data/$name
[ -d "$dir" ] || exit 1
if [ -n "$ref" ]; then
	nodes=$dir/heads.${ref//\//_}
	[ -e "$nodes" ] || nodes=/dev/null
	jq -sn --slurpfile nodes "$nodes" '{data: {repository: {pullRequests: {nodes: $nodes}}}}' | jq -r "$filter"
	exit
fi
for page in "$dir"/open.*; do
	jq -n --slurpfile nodes "$page" \
		'{data: {repository: {defaultBranchRef: {name: "master"}, pullRequests: {nodes: $nodes}}}}' | jq -r "$filter"
	[ -n "$paginate" ] || break
done
STUB
chmod +x stub/gh

# the remote and the work tree the commits of <name> are made in, at master's first commit
begin() {
	name=$1
	mkdir -p "data/$name" example
	git init -q --bare -b master "example/$name.git"
	git init -q -b master "src/$name"
	cd "src/$name" || exit 1
	git config core.hooksPath /dev/null
	git config user.name cases
	git config user.email cases@example.invalid
	git remote add origin "$top/example/$name.git"
	commit root root
	git push -q origin master
}

# a commit that writes <text> into <file>, tagged with the letters and digits of <message>: <message> <file> [<text>]
commit() {
	echo "${3:-$1}" > "$2"
	git add "$2"
	git commit -qm "$1"
	git tag -f "${1//[!a-zA-Z0-9]/}" > /dev/null
}

# <branch> at <ref>, checked out
on() {
	git checkout -q -B "$1" "$2"
}

# pushes each <src>:<dst>, and the tags
publish() {
	local spec
	for spec; do
		git push -q -f origin "${spec%%:*}:refs/heads/${spec#*:}" || exit 1
	done
}

# the checkout, a local branch for each <branch>
end() {
	git push -q origin --tags
	cd "$top" || exit 1
	git clone -q --no-local "example/$name.git" "$name"
	cd "$name" || exit 1
	git config core.hooksPath /dev/null
	git config user.name cases
	git config user.email cases@example.invalid
	git config uploadpack.allowAnySHA1InWant true
	for b; do
		git branch -q --no-track "$b" "origin/$b" 2> /dev/null
	done
	cd "$top" || exit 1
}

# the commit <ref> names in the work tree of $name
oid() {
	git -C "$top/src/$name" rev-parse "$1^{commit}"
}

# an open pull request on the page <page>: <page> <number> <head> <base> [<base before> [<the field naming it>]]
open() {
	local before=
	[ -z "$5" ] || before="{\"${6:-previousRefName}\": \"$5\"}"
	printf '{"number": %s, "headRefName": "%s", "headRefOid": "%s", "baseRefName": "%s", ' "$2" "$3" "$(oid "$3")" "$4"
	printf '"isCrossRepository": false, "timelineItems": {"nodes": [%s]}}\n' "$before"
} >> "$top/data/$name/open.$1"

# a pull request of <branch> whose head is <head>: <branch> <head> <merge commit or none> [<head a force push dropped>...]
had() {
	local branch=$1 head=$2 merge=$3 merged=false commit=null nodes= sha
	shift 3
	[ "$merge" = none ] || { merged=true commit="{\"oid\": \"$(oid "$merge")\"}"; }
	for sha; do
		nodes+=${nodes:+, }"{\"beforeCommit\": {\"oid\": \"$(oid "$sha")\"}}"
		git -C "$top/src/$name" push -q -f origin "$sha:refs/pull/$branch/$sha"
	done
	printf '{"headRefOid": "%s", "isCrossRepository": false, "merged": %s, "mergeCommit": %s, ' "$(oid "$head")" "$merged" "$commit"
	printf '"timelineItems": {"nodes": [%s]}}\n' "$nodes"
} >> "$top/data/$name/heads.$1"

# a stack of three over a merged base: m merged by rebase as M, a retargeted to master, b on a with a fixup,
# c on b; old-copy holds m, which the merge dropped
begin merged
on m master; commit m1 m
on a m; commit a1 a
on b a; commit b1 b; commit 'fixup! b1' b b2
git tag b2
on c b; commit c1 c
on master master; commit up up; commit M m m1
publish master:master a:a b:b c:c m:old-copy
open 1 1 a master m
open 1 2 b a
open 2 3 c b
had m m M
had a a none
had b b none
end a b c old-copy
# which moves every local branch a rebase passes, and the script turns off
git -C merged config rebase.updateRefs true

# a base rewritten with no merge: x took the fixup x2 after y started on x1, and was then force-pushed
begin rewritten
on x master; commit x1 x
on y x; commit y1 y
on x x; commit x2 x
git tag xold
on x master; commit X x x3
publish x:x y:y
open 1 1 x master
open 1 2 y x
had x x none xold
end y

# two pull requests on one base, which took the fixup s2 after t started on it; u started on s2
begin siblings
on s master; commit s1 s
on t s; commit t1 t
on s s; commit s2 s
on u s; commit u1 u
on master master; commit up up
on v master; commit v1 v
publish master:master s:s t:t u:u v:v
open 1 1 s master
open 1 4 v master
open 1 2 t s
open 1 3 u s
had s s none
had t t none
had u u none
end

# a conflict in the middle: master and b write f
begin conflict
on a master; commit a1 a
on b a; commit b1 f theirs
on c b; commit c1 c
on master master; commit up f ours
publish master:master a:a b:b c:c
open 1 1 a master
open 1 2 b a
open 1 3 c b
had a a none
had b b none
had c c none
end a b c

# a bottom on master's head, and a conflict above it: a took the fixup a2, which b writes over
begin late
on a master; commit a1 a
on b a; commit b1 f theirs
on a a; commit a2 f ours
publish a:a b:b
open 1 1 a master
open 1 2 b a
had a a none
had b b none
end

# a base that dropped its commit x2, which y changes, so the old head of y holds the new base and x2
begin dropped
on x master; commit x1 x
on x x; commit x2 f
on y x; commit y1 f theirs
on x x1
publish x:x y:y
open 1 2 y x
had x x1 none x2
end

# a base whose old head cannot be read: x was rewritten and GitHub holds no force push of it; z was
# retargeted from a branch that had no pull request
begin unread
on x master; commit x1 x
on y x; commit y1 y
on x master; commit X x x3
on w master; commit w1 w
on z w; commit z1 z
publish x:x y:y z:z
open 1 1 x master
open 1 2 y x
open 1 4 z master w
had x x none
end y z

# a branch a worktree holds, a pull request from a fork on the base, and one on no open pull request's branch
begin held
on a master; commit a1 a
on b a; commit b1 b
on master master; commit up up
publish master:master a:a b:b
open 1 1 a master
open 1 2 b a
open 1 5 b gone
printf '{"number": 3, "headRefName": "theirs", "headRefOid": "%s", "baseRefName": "a", "isCrossRepository": true, "timelineItems": {"nodes": []}}\n' \
	"$(oid b)" >> "$top/data/$name/open.1"
had a a none
had b b none
end a b
git -C held worktree add -q "$top/held/scratch/wt/b" b

# a base retargeted by GitHub as its branch was deleted, and then master advanced past the restack
begin again
on m master; commit m1 m
on master master; commit M m m1
on a M; commit a1 a
on master master; commit up up
publish master:master a:a
open 1 1 a master m oldBase
had m m1 M
had a a none
end a

# a branch whose patch reached master in another commit, and one on it
begin landed
on a master; commit a1 a
on b a; commit b1 b
on master master; commit up up; commit A a a1
publish master:master a:a b:b
open 1 1 a master
open 1 2 b a
had a a none
had b b none
end a b

# a branch that moves a submodule
git init -q -b master sub && git -C sub -c core.hooksPath=/dev/null commit -q --allow-empty -m v1 || exit 1
begin module
git submodule add -q "$top/sub" sub && git commit -qm module || exit 1
git -C sub -c core.hooksPath=/dev/null commit -q --allow-empty -m v2
on a master; git add sub; git commit -qm a1; git tag a1
git -C "$top/sub" fetch -q "$top/src/$name/sub" HEAD && git -C "$top/sub" reset -q --hard FETCH_HEAD
on master master; git submodule update -q; commit up up
publish master:master a:a
open 1 1 a master
had a a none
end a
git -C module submodule update -q --init

