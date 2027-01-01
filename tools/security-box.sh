#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Runs <command> from the root of <checkout> out of reach of the host, as a security review runs the code of the
# change it judges: with no network, no other process, none of the caller's environment, and no file but the system's
# programs, /etc, the checkout, its history, what this harness's scripts read of their own tree, and the directory
# that --with names. It reads them all and writes only a /tmp of its own. Of the git directory it holds the objects,
# the references and the worktree's own files, and of each configuration, which may hold a credential, no more than
# the repository's format and the URL of origin, which the cases' fixtures read, without its user and password.
#
# Exits with the status of <command>, and with 2, having run nothing, where bwrap (bubblewrap) makes no box here.
# Where the host lets no box be made inside one, the cases that need a box fail in one.
#
# Usage: bash tools/security-box.sh [--with <dir>] <checkout> <command>...

die() {
	echo "security-box: $*" >&2
	exit 2
}

with=()
if [ "${1-}" = --with ]; then
	dir=$(realpath -e -- "${2-}") || exit 2
	with=(--ro-bind "$dir" "$dir")
	shift 2
fi
[ $# -ge 2 ] || die "usage: security-box.sh [--with <dir>] <checkout> <command>..."
# a hook exports GIT_DIR, which every git below would obey over the directory it names
unset $(git rev-parse --local-env-vars)
root=$(git -C "$1" rev-parse --path-format=absolute --show-toplevel) && root=$(realpath -e -- "$root") || exit 2
common=$(git -C "$root" rev-parse --path-format=absolute --git-common-dir) && common=$(realpath -e -- "$common") || exit 2
own=$(git -C "$root" rev-parse --absolute-git-dir) && own=$(realpath -e -- "$own") || exit 2
shift
harness=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
kept='^(core\.repositoryformatversion|extensions\..*|remote\.origin\.url)$'
format=$(git config -f "$common/config" --get-regexp "$kept" |
	sed -E 's#^(remote\.origin\.url [^:/]+://)[^/]*@#\1#' |
	while read -r key value; do printf '[%s]\n\t%s = %s\n' "${key%.*}" "${key##*.}" "$value"; done)

box=(bwrap --unshare-all --die-with-parent --new-session
	--clearenv --setenv PATH /usr/local/bin:/usr/bin:/bin --setenv HOME /tmp/home --setenv LANG C.UTF-8
	--setenv CASES_LIMIT 60
	--dev /dev --proc /proc --ro-bind /usr /usr --ro-bind /etc /etc)
for dir in /bin /sbin /lib /lib32 /lib64; do
	if [ -L "$dir" ]; then
		box+=(--symlink "$(readlink "$dir")" "$dir")
	elif [ -d "$dir" ]; then
		box+=(--ro-bind "$dir" "$dir")
	fi
done
box+=(--tmpfs /tmp --dir /tmp/home)

# adds to the box each of <path>... that exists, read-only
give() {
	local path
	for path; do
		[ ! -e "$path" ] || box+=(--ro-bind "$path" "$path")
	done
}
give "$harness"/{tools,.agents,.claude/hooks,.claude/settings.json}
# the empty tmpfs hides a git directory the checkout holds, and what a box reads of it goes back over it
box+=(--ro-bind "$root" "$root" --tmpfs "$common")
give "$common"/{HEAD,index,objects,refs,packed-refs,reftable,shallow,info}
if [ "$own" != "$common" ]; then
	give "$own"
	# its configurations and its submodules' read empty: a bound /dev/null would not open, and bwrap closes each descriptor
	# a submodule's name is a path the change picks, so only the worktree's own refs and logs are passed over
	while IFS= read -r -d '' file; do
		exec {empty}< /dev/null
		box+=(--ro-bind-data "$empty" "$own/$file")
	done < <(cd "$own" && find . -type f \( -name config -o -name config.worktree \) ! -path './refs/*' ! -path './logs/*' -print0)
fi
box+=(--ro-bind-data 9 "$common/config" --remount-ro "$common" "${with[@]}" --chdir "$root")

"${box[@]}" true 9<<< "$format" || die "bwrap makes no box here: install bubblewrap, and allow it a user namespace"
exec "${box[@]}" "$@" 9<<< "$format"

