#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what mounts.cases reads: a gh on stub/ that answers, only with
# a token that opens with cases, as GitHub would for the harness, named by its checkout's origin, its latest release
# the tag RELEASE names, none where it is empty, on 2222..., three commits behind its trunk, and for
# these repositories of example, each on master, mounting the harness at harness:
#   release   at the release, as is every repository outside example, the checkout's own and those
#             its repos key names where a project runs these cases
#   upper     on main, mounting it at tools/harness under the name shared, by an ssh URL in capitals
#             with no .git, at the release
#   behind    on 1111..., two commits behind the release
#   diverged  on 3333..., which the release does not hold
#   file      with a file where the mount sits
#   other     whose .gitmodules mounts another repository
#   none      with no .gitmodules
#   missing   which cannot be read
# It answers none of them spelled in capitals, so a repository HARNESS_MOUNTS names twice is read
# once or fails. A filter handed to --jq runs over what it prints.
# It writes beside it lines.sh, which a case names as its BASH_ENV, so that bash reads it before
# mounts.sh: the script's output is set aside and, as it ends, the difference from the lines EXPECT
# holds is printed, @harness standing for the harness's name, so the case reads the text of each line, as
# its verdict `silent` or `status 1` where there is no difference; and the superproject of the checkout,
# which no case can give a checkout of its own, is the directory SUPER names (none where it is empty).
# That is project, a git repository on example/project, on master mounting the harness at the release,
# whose repos key names behind and release.
#
# Usage: bash tools/checks/cases/mounts.fixture.sh <dir>

. "$(dirname "$0")/../project.sh"
root=$(harness_root)
harness=$(project_repo "$root")
cd "$1" || exit 1
mkdir -p stub
{
	printf '#!/bin/sh\nharness=%s\n' "$harness"
	cat <<'STUB'
case $GH_TOKEN in cases*) ;; *) exit 1 ;; esac
tip=2222222222222222222222222222222222222222
# the JSON on stdin through the filter the command hands --jq, as gh prints it
filtered() {
	filter="" prev=""
	for arg; do [ "$prev" = --jq ] && filter=$arg; prev=$arg; done
	jq -r "$filter"
}
# the .gitmodules that mounts <url> at <path> under <name>, as the contents endpoint answers it
modules() {
	printf '[submodule "%s"]\n\tpath = %s\n\turl = %s\n' "$1" "$2" "$3" | base64 -w0 | jq -R '{content: .}'
}
lower=$(printf %s "$2" | tr A-Z a-z)
case $lower in repos/example/*) [ "$2" = "$lower" ] || exit 1 ;; esac
json=$(case "$2" in
	*/releases/latest) [ -n "$RELEASE" ] || exit 1; echo "{\"tag_name\": \"$RELEASE\"}" ;;
	*/commits/"$RELEASE") echo "{\"sha\": \"$tip\"}" ;;
	*/compare/$tip...master) echo '{"status": "ahead", "ahead_by": 3}' ;;
	*/compare/1111111111111111111111111111111111111111...$tip) echo '{"status": "ahead", "ahead_by": 2}' ;;
	*/compare/3333333333333333333333333333333333333333...$tip) echo '{"status": "diverged", "ahead_by": 1}' ;;
	repos/example/upper) echo '{"default_branch": "main"}' ;;
	repos/example/upper/contents/.gitmodules?ref=main)
		modules shared tools/harness "git@github.com:$(printf %s "$harness" | tr a-z A-Z)" ;;
	repos/example/upper/contents/tools/harness?ref=main) echo "{\"type\": \"submodule\", \"sha\": \"$tip\"}" ;;
	repos/example/behind/contents/harness?ref=master)
		echo '{"type": "submodule", "sha": "1111111111111111111111111111111111111111"}' ;;
	repos/example/diverged/contents/harness?ref=master)
		echo '{"type": "submodule", "sha": "3333333333333333333333333333333333333333"}' ;;
	repos/example/file/contents/harness?ref=master) echo "{\"type\": \"file\", \"sha\": \"$tip\"}" ;;
	repos/example/other/contents/.gitmodules?ref=master) modules tools tools https://github.com/example/tools ;;
	repos/example/none/contents/.gitmodules?ref=master|repos/example/missing) exit 1 ;;
	*/contents/.gitmodules?ref=master) modules harness harness "https://github.com/$harness.git" ;;
	*/contents/harness?ref=master) echo "{\"type\": \"submodule\", \"sha\": \"$tip\"}" ;;
	repos/*/*/*) exit 1 ;;
	repos/*/*) echo '{"default_branch": "master"}' ;;
	*) exit 1 ;;
esac) || exit 1
printf '%s\n' "$json" | filtered "$@"
STUB
} > stub/gh
chmod +x stub/gh
git init -q project
git -C project remote add origin https://github.com/example/project
mkdir project/.agents
echo 'repos=example/behind example/release' > project/.agents/harness.conf
{
	printf 'harness=%s\nroot=%s\n' "$harness" "$root"
	cat <<'LINES'
git() {
	if [ "${SUPER+set}" ] && [ "$*" = "-C $root rev-parse --show-superproject-working-tree" ]; then
		printf '%s\n' "$SUPER"
	else
		command git "$@"
	fi
}
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "${EXPECT//@harness/$harness}") "$printed"; rm -f "$printed"' EXIT
LINES
} > lines.sh

