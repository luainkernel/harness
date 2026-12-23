#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what complexity.cases reads: in init/, a file for each pull
# request of example/project, its added lines on the first and a label it carries on each other one, and
# a gh on stub/ that answers for them as GitHub does, from the copy in state/, through the filter the
# command hands --jq, and names each write in the file writes. GitHub does not answer the pull request
# 404, the labels of 7, or those of 8 once written, and refuses to remove a label of 9. It writes beside
# them lines.sh, which a case names as its BASH_ENV, so that bash reads it before complexity.sh: state/
# is made afresh, what the script prints is set aside and, as it ends, the difference of it and of the
# writes from the lines EXPECT holds is printed, so a case reads `silent` or `status 1` where there is
# none.
#
# Usage: bash tools/checks/cases/complexity.fixture.sh <dir>

cd "$1" || exit 1
mkdir -p init state stub
pull() {
	printf '%s\n' "${@:2}" > "init/$1"
}
pull 1 40 bug
pull 2 41 bug "complexity: medium"
pull 3 150 bug "complexity: small"
pull 4 151 "complexity: large" "complexity: small"
pull 5 1 "complexity: medium" "complexity: a/b"
pull 7 1
pull 8 1
pull 9 1 "complexity: large"
cat > stub/gh <<'STUB'
#!/bin/sh
method=GET
while [ $# -gt 0 ]; do
	case $1 in
		api) ;;
		-X) method=$2; shift ;;
		-q|--jq) filter=$2; shift ;;
		-f) field=$2; shift ;;
		*) url=${1#repos/example/project/} ;;
	esac
	shift
done
number=${url#*/}
number=${number%%/*}
state=state/$number
[ -f "$state" ] || exit 1
[ $method = GET ] || echo "$method $url${field:+ $field}" >> writes
case $method:$url in
	GET:pulls/*) jq -n --argjson added "$(head -n 1 "$state")" '{additions: $added}' | jq -r "$filter" ;;
	GET:issues/7/*) exit 1 ;;
	GET:issues/8/*) grep -q issues/8/ writes && exit 1
		echo '[]' | jq -r "$filter" ;;
	GET:issues/*) tail -n +2 "$state" | jq -R '{name: .}' | jq -s . | jq -r "$filter" ;;
	POST:issues/*) name=${field#labels\[\]=}
		grep -qxF "$name" "$state" || echo "$name" >> "$state" ;;
	DELETE:issues/9/*) exit 1 ;;
	DELETE:issues/*) left=$(jq -Rr --arg gone "${url##*/}" 'select(@uri != $gone)' "$state")
		printf '%s\n' "$left" > "$state" ;;
esac
STUB
chmod +x stub/gh
cat > lines.sh <<'LINES'
cp init/* state/
: > writes
printed=$(mktemp)
exec 3>&1 > "$printed" 2>&1
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") <(cat "$printed" writes); rm -f "$printed"' EXIT
LINES

