#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what stale-branches.cases reads: a gh on stub/ that answers, only
# with the token cases, for the posting account cases, the branches of a repository of example/ by GraphQL
# and its pull requests by REST, a page a file under data/<name>/, the default branch in data/<name>/default,
# master where there is none. A file that holds the word fail is a page GitHub does not answer, after those
# before it, and a repository with no directory is not answered. It gives a second page only to --paginate,
# and says on stderr that any other call, or one that writes, was made. Beside it, lines.sh, which a case
# names as its BASH_ENV: it sets aside what the script prints, on either stream, and as it ends prints the
# difference from the lines EXPECT holds.
#
# Usage: bash tools/checks/cases/stale-branches.fixture.sh <dir>

cd "$1" || exit 1
echo cases > cred && echo wrong > wrong-cred || exit 1

cat > lines.sh <<'LINES'
unset BASH_ENV
nl=$'\n'
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'exec >&3; diff <(printf %s "${EXPECT:+$EXPECT$nl}") "$printed"; rm -f "$printed"' EXIT
LINES

mkdir -p stub
cat > stub/gh <<'STUB'
#!/bin/bash
[ "$GH_TOKEN" = cases ] || exit 1
data=$(dirname "$0")/../data
call=$* paginate= filter= prev= url=
for arg; do
	case $arg in
	--paginate) paginate=1 ;;
	-X|--method|-F|--field|--input|--raw-field|*mutation*) echo "stub: a write: $call" >&2; exit 1 ;;
	owner=*) owner=${arg#owner=} ;;
	name=*) name=${arg#name=} ;;
	repos/*|user|graphql) url=$arg ;;
	esac
	[ "$prev" = --jq ] && filter=$arg
	[ "$prev" = -f ] && [[ $arg != @(owner|name|query)=* ]] && { echo "stub: a write: $call" >&2; exit 1; }
	prev=$arg
done
case $url in
user) echo '{"login": "cases"}' | jq -r "$filter"; exit ;;
graphql) kind=refs ;;
repos/*/pulls?state=all\&per_page=100) kind=pulls name=${url#repos/} name=${name%/pulls?*} owner=${name%/*} name=${name#*/} ;;
*) echo "stub: an unexpected call: $call" >&2; exit 1 ;;
esac
dir=$data/${name,,}
[ "${owner,,}" = example ] && [ -d "$dir" ] || exit 1
default=$(cat "$dir/default" 2> /dev/null) || default=master
for page in "$dir/$kind".*; do
	[ -e "$page" ] || break
	[ "$(cat "$page")" = fail ] && exit 1
	if [ $kind = refs ]; then
		jq -n --arg repo "example/${name,,}" --arg default "$default" --slurpfile nodes "$page" \
			'{data: {repository: {nameWithOwner: $repo, defaultBranchRef: {name: $default}, refs: {nodes: $nodes[0]}}}}'
	else
		cat "$page"
	fi | jq -r "$filter"
	[ -n "$paginate" ] || break
done
STUB
chmod +x stub/gh

# a branch: <name> <tip> [<date of its last commit>]
ref() {
	printf '{"name": "%s", "target": {"oid": "%s", "committedDate": "%s"}}' "$1" "$2" "${3:-2026-01-01T00:00:00Z}"
}

# a pull request: <number> <open|closed> <merged|unmerged> <head repository, or gone> <head> <tip> <base> <login>
pull() {
	local merged=null repo="{\"full_name\": \"$4\"}"
	[ "$3" != merged ] || merged='"2026-01-01T00:00:00Z"'
	[ "$4" != gone ] || repo=null
	printf '{"number": %s, "state": "%s", "merged_at": %s, "head": {"repo": %s, "ref": "%s", "sha": "%s"}, ' \
		"$1" "$2" "$merged" "$repo" "$5" "$6"
	printf '"base": {"ref": "%s"}, "user": {"login": "%s"}}' "$7" "$8"
}

# a page of <name>'s branches or pull requests: <name> <refs|pulls>.<page> <object>...
page() {
	local IFS=,
	mkdir -p "data/$1"
	printf '[%s]\n' "${*:3}" > "data/$1/$2"
}

# a repository of one page of each: <name> <branches, a ref each> <pull requests, a pull each>
repo() {
	page "$1" refs.1 "$2"
	page "$1" pulls.1 "${@:3}"
}

repo merged "$(ref b 1)" "$(pull 1 closed merged example/merged b 1 master other)"
repo closed "$(ref b 1)" "$(pull 2 closed unmerged example/closed b 1 master cases)"
repo moved "$(ref b 1)" "$(pull 3 closed merged example/moved b 0 master cases)"
repo none "$(ref b 1 2026-01-02T03:04:05Z)"
repo other "$(ref b 1)" "$(pull 4 closed unmerged example/other b 1 master other)"
# the route takes a branch on any closed pull request of it that qualifies, the newest of them
repo earlier "$(ref b 1),$(ref c 2)" \
	"$(pull 6 closed unmerged example/earlier b 1 master other)" \
	"$(pull 5 closed merged example/earlier b 1 master cases)" \
	"$(pull 7 closed merged example/earlier c 2 master cases)" \
	"$(pull 8 closed merged example/earlier c 2 dev cases)"
repo trunk "$(ref trunk 1),$(ref master 2)" \
	"$(pull 9 closed merged example/trunk trunk 1 master cases)" \
	"$(pull 10 closed merged example/trunk master 2 trunk cases)"
echo trunk > data/trunk/default
repo head "$(ref b 1)" \
	"$(pull 11 closed merged example/head b 1 master cases)" \
	"$(pull 12 open unmerged example/head b 1 dev cases)"
repo base "$(ref b 1),$(ref c 2)" \
	"$(pull 13 closed merged example/base b 1 master cases)" \
	"$(pull 14 closed merged example/base c 2 master cases)" \
	"$(pull 15 open unmerged example/base d 3 b cases)" \
	"$(pull 16 open unmerged fork/base e 4 c other)"
repo fork "$(ref b 1),$(ref c 2)" \
	"$(pull 17 open unmerged fork/fork b 3 master other)" \
	"$(pull 18 closed merged fork/fork b 1 master other)" \
	"$(pull 19 closed merged gone b 1 master other)" \
	"$(pull 20 closed merged example/fork c 2 master cases)" \
	"$(pull 21 open unmerged fork/fork c 2 master other)"
repo name "$(ref 'a@b' 1),$(ref 'x/y.z+w_v-1' 2)" \
	"$(pull 22 closed merged example/name 'a@b' 1 master cases)" \
	"$(pull 23 closed merged example/name 'x/y.z+w_v-1' 2 master cases)"
# the deletable first, then the kept
repo order "$(ref a 1 2026-01-02T03:04:05Z),$(ref b 2)" "$(pull 24 closed merged example/order b 2 master cases)"
page paged refs.1 "$(ref b 1)"
page paged refs.2 "$(ref c 2)"
page paged pulls.1 "$(pull 25 closed merged example/paged b 1 master cases)"
page paged pulls.2 "$(pull 26 closed merged example/paged c 2 master cases)"
page midrefs refs.1 "$(ref b 1)"
echo fail > data/midrefs/refs.2
page midrefs pulls.1 "$(pull 27 closed merged example/midrefs b 1 master cases)"
repo midpulls "$(ref b 1),$(ref c 2)" "$(pull 28 closed merged example/midpulls b 1 master cases)"
echo fail > data/midpulls/pulls.2

