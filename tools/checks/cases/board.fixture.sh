#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what board.cases reads: a git repository for each board key a case
# runs in, and a gh on stub/ that answers gh api -i graphql as GitHub does for a ProjectV2: its headers,
# an empty line and the body. The token in GH_TOKEN is the credential: fine sends no X-OAuth-Scopes header;
# classic and reader are classic tokens with the scopes project and read:project; noscope answers
# INSUFFICIENT_SCOPES, forbidden FORBIDDEN, limited RATE_LIMITED, revoked HTTP 401, and offline nothing.
# The boards: an-org/1 and a-user/2 are open and writable, an-org/5 is closed, an-org/6 is not writable by
# the account, an-org/7 is one the credential cannot read, an-org/404 is one no number has, and nobody/1
# names no owner.
# It writes beside it lines.sh, which a case names as its BASH_ENV: the output of board.sh is set aside and,
# as it ends, compared with the text EXPECT holds, exit 9 where the two differ, so a case reads the exit
# status and the text. Under NOASK a request the stub got is part of the output.
#
# Usage: bash tools/checks/cases/board.fixture.sh <dir>

cd "$1" || exit 1

# a repository <name> whose .agents/harness.conf holds the line <conf>
project() {
	git init -q "$1" && mkdir "$1/.agents" && printf '%s\n' "$2" > "$1/.agents/harness.conf"
}

project org board=an-org/1
project twin board=an-org/1
project user board=a-user/2
project closed board=an-org/5
project readonly board=an-org/6
project unread board=an-org/7
project absent board=an-org/404
project ownerless board=nobody/1
project none 'repos=an-org/another'
project empty board=
project nonumber board=an-org
project zero board=an-org/0
project word board=an-org/first
project url board=https://github.com/orgs/an-org/projects/1
project file board=an-org/@board

mkdir stub
cat > stub/gh <<'STUB'
#!/bin/bash
: > "${0%/*}/asked"
[ "$1 $2 $3" = "api -i graphql" ] || exit 2
shift 3
while [ $# -gt 1 ]; do
	case $1$2 in
		-fowner=*) owner=${2#owner=} ;;
		-Fnumber=*) number=${2#number=} ;;
		-fquery=*) query=${2#query=} ;;
		*) exit 2 ;;
	esac
	shift 2
done
[[ $query == *'repositoryOwner(login: $owner)'*'projectV2(number: $number) { title closed viewerCanUpdate }'* ]] ||
	exit 2

# the answer of HTTP status <status> and body <body>, gh exiting <exit>
answer() {
	printf 'HTTP/2.0 %s\r\n' "$1"
	printf 'Access-Control-Expose-Headers: ETag, Link, X-OAuth-Scopes, X-Accepted-OAuth-Scopes\r\n'
	[ -z "$scopes" ] || printf 'X-Oauth-Scopes: %s\r\n' "$scopes"
	printf 'Content-Type: application/json; charset=utf-8\r\n\r\n%s' "$2"
	exit "$3"
}
error() {
	answer '200 OK' "{\"errors\":[{\"type\":\"$1\",\"message\":\"refused\"}]}" 1
}
board() {
	answer '200 OK' "{\"data\":{\"repositoryOwner\":{\"projectV2\":{\"title\":\"$1\",\"closed\":$2,\"viewerCanUpdate\":$3}}}}" 0
}

case $GH_TOKEN in
	fine) ;;
	classic) scopes='project, repo' ;;
	reader) scopes='read:project, repo' ;;
	noscope) scopes=repo; error INSUFFICIENT_SCOPES ;;
	forbidden) error FORBIDDEN ;;
	limited) error RATE_LIMITED ;;
	revoked) answer '401 Unauthorized' '{"message":"Bad credentials","status":"401"}' 1 ;;
	offline) exit 1 ;;
	*) exit 2 ;;
esac

case $owner/$number in
	an-org/1) board 'The sprint' false true ;;
	a-user/2) board Tasks false true ;;
	an-org/5) board 'Old sprint' true true ;;
	an-org/6) board 'The sprint' false false ;;
	an-org/7) answer '200 OK' '{"data":{"repositoryOwner":{"projectV2":null}}}' 0 ;;
	an-org/404) answer '200 OK' '{"data":{"repositoryOwner":{"projectV2":null}},"errors":[{"type":"NOT_FOUND","message":"Could not resolve to a ProjectV2 with the number 404."}]}' 1 ;;
	nobody/1) answer '200 OK' '{"data":{"repositoryOwner":null}}' 0 ;;
	*) exit 2 ;;
esac
STUB
chmod +x stub/gh

{
	printf 'asked=%q\n' "$PWD/stub/asked"
	cat <<'LINES'
unset BASH_ENV
rm -f "$asked"
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3
	[ -z "$NOASK" ] || [ ! -e "$asked" ] || echo "gh was asked" >> "$printed"
	[ "$(cat "$printed")" = "$EXPECT" ] || { rm -f "$printed"; exit 9; }
	rm -f "$printed"' EXIT
LINES
} > lines.sh

