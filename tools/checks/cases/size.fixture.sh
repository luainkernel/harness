#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what size.cases reads: repo/, a repository whose master sets a limit
# of 10 lines of code, a worktree beside it for each branch a case runs on, off/, zero/, word/, nocode/ and
# badcode/, whose harness.conf leaves the limit out, gives it a value that is no positive integer, names no code
# or names it by what is no regex, and a gh on stub/ that answers the open pull requests that the file $PULLS
# holds, through the filter the command hands --jq, and fails where there is no such file. It writes beside them
# lines.sh, which a case names as its BASH_ENV, so that bash reads it before size.sh: what the script prints is
# set aside and, as it ends, the difference of it from the lines EXPECT holds is printed and the exit is 3, so a
# case reads `silent`, `status 1` or `status 2` where there is none.
#
# Usage: bash tools/checks/cases/size.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.com GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.com
mkdir -p stub pulls repo/.agents repo/src
run() {
	git -C repo "$@" > /dev/null 2>&1 || { echo "size.fixture: git $* failed" >&2; exit 1; }
}
# writes <n> lines, each with the word <word>, to the end of the file <path>
lines() {
	mkdir -p "repo/$(dirname "$2")"
	seq -f "$3 %g" "$1" >> "repo/$2"
}
# opens the branch <name> on <base>
branch() {
	run checkout -q -b "$1" "$2"
}
commit() {
	run add -A
	run commit -q -m "$1"
}

run init -q -b master
printf '%s\n' 'pr_limit=10' 'code=^(src|doc)/.*[.][a-z]+$' 'tests=^src/tests/' 'generated=^src/gen/' 'vendored=^src/vendor/' > repo/.agents/harness.conf
lines 40 src/old.c old
commit base

branch exact master; lines 10 src/a.c a; commit exact
branch over master; lines 11 src/a.c a; commit over
# each file that is no code is over the limit alone, and the submodule adds the line past it
branch uncounted exact
for path in src/tests/t.c src/gen/g.c src/vendor/v.c src/notes.md doc/d.c other/x.c; do
	lines 11 "$path" x
done
run add -A
run update-index --add --cacheinfo "160000,$(git -C repo rev-parse HEAD),src/mod.c"
run commit -q -m uncounted
branch moved master; run mv src/old.c src/new.c; lines 10 src/new.c new; commit moved
branch moved-over master; run mv src/old.c src/new.c; lines 11 src/new.c new; commit moved-over
# git lists the file named by a tab first, the renamed one after it and the 11 lines last
branch tabbed master; run mv src/old.c src/new.c; lines 1 $'\t' x; lines 11 src/z.c z; commit tabbed
branch undiffed master; lines 11 src/u.c u; echo '*.c -diff' > repo/.gitattributes; commit undiffed
branch bytes master; lines 11 $'src/\xff.c' b; commit bytes
branch binary exact; printf '\0\n%.0s' {1..11} > repo/src/b.bin; commit binary

# a stack of two within the limit whose sum is over it, and one over the limit on the first
branch low master; lines 6 src/low.c low; commit low
branch top low; lines 6 src/top.c top; commit top
branch heavy low; lines 11 src/heavy.c heavy; commit heavy
# one over the limit below one that removes lines of it, whose sum is within it
branch fat master; lines 11 src/fat.c fat; commit fat
branch thin fat; sed -i 1,5d repo/src/fat.c; commit thin
# a branch with a commit its pull request does not hold yet
branch ahead low; lines 6 src/ahead.c ahead; commit ahead
# a commit whose blob the checkout lacks, as a partial clone does
branch lost master; lines 11 src/lost.c lost; commit lost
lost=$(git -C repo rev-parse lost:src/lost.c) && rm -f "repo/.git/objects/${lost:0:2}/${lost:2}"
# master moved past the fork
run checkout -q master; lines 11 src/later.c later; commit later
for name in exact undiffed low top heavy thin ahead; do
	run worktree add -q "../$name" "$name"
done
for name in off zero word nocode badcode; do
	run worktree add -q --detach "../$name" over
done
sed -i /^pr_limit=/d off/.agents/harness.conf
sed -i s/^pr_limit=.*/pr_limit=0/ zero/.agents/harness.conf
sed -i s/^pr_limit=.*/pr_limit=ten/ word/.agents/harness.conf
sed -i /^code=/d nocode/.agents/harness.conf
sed -i 's/^code=.*/code=^(src/' badcode/.agents/harness.conf

# the open pull request <number> of the branch <head> on the branch <base>, its head at <commit>, of the
# repository <owner>/project
pull() {
	jq -n --argjson number "$1" --arg ref "$2" --arg base "$3" --arg repo "${5:-example}/project" \
		--arg sha "$(git -C repo rev-parse -q --verify "$4^{commit}" || echo "$4")" \
		'{number: $number, head: {ref: $ref, sha: $sha, repo: {full_name: $repo}},
			base: {ref: $base, repo: {full_name: "example/project"}}}'
}
pulls() {
	jq -s . > "pulls/$1"
}
pulls none < /dev/null
{ pull 9 other master exact; pull 2 top low top; pull 1 low master low; } | pulls stack
pull 1 low master low | pulls lower
{ pull 1 low master low; pull 2 top master top; } | pulls flat
{ pull 1 low master low; pull 5 heavy low heavy; } | pulls heavy
{ pull 3 fat master fat; pull 4 thin fat thin; } | pulls fat
pull 7 low master low contributor | pulls fork
pull 8 ahead master low | pulls ahead
{ pull 1 low master dddddddddddddddddddddddddddddddddddddddd; pull 2 top low top; } | pulls unfetched

cat > stub/gh <<STUB
#!/bin/sh
while [ \$# -gt 0 ]; do
	case \$1 in
		--jq) filter=\$2; shift ;;
		*'/pulls?state=open&'*) asked=1 ;;
	esac
	shift
done
[ -n "\$asked" ] && [ -f "$PWD/pulls/\$PULLS" ] || exit 1
jq -r "\$filter" "$PWD/pulls/\$PULLS"
STUB
chmod +x stub/gh
cat > lines.sh <<'LINES'
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'ended=$? status=; exec >&3; diff <(printf "%s${EXPECT:+\n}" "$EXPECT") "$printed" || status=3; rm -f "$printed"; exit ${status:-$ended}' EXIT
LINES

