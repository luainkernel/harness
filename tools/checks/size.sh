#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Holds each pull request to the lines of code it may add, the pr_limit key of the project's .agents/harness.conf.
# project_added (project.sh) says which lines count, read from where the head forked from the base. With no such
# key it prints nothing and exits 0, whatever the change. The keys are those of the checkout, so a change that
# edits them is held to what it writes there.
#
# With <head>, the change from <base> to it is one pull request and <base> its own base, and GitHub is asked
# nothing: what a pull request about to open (fixup-guard.sh) and its CI run read. With <base> alone, the change to
# the checkout's HEAD may be a stack, read from the pull requests GitHub has open: each whose head is in that
# change is held against its own base, the head of the open pull request of that branch where one is, else <base>,
# and what HEAD holds past the last of them is held as the one still to open. The head of the pull request of the
# branch checked out is HEAD, pushed or not. A fork's branch is the base of none, whatever its name. The sum of a
# stack is never held.
#
# Prints each pull request over the limit, by its number, with its lines and the limit, and exits 1. Exits 2,
# with what is missing, where the limit is no positive integer or has no code key, or one that is no regex, where
# GitHub does not answer or where the checkout lacks a commit or a file it names: none of them is a pass, nor a
# fault of a pull request.
#
# Usage: bash tools/checks/size.sh <base> [<head>]

. "$(dirname "$(readlink -f "$0")")/project.sh"

unknown() {
	echo "size: $*" >&2
	exit 2
}

[ -n "$1" ] && [ $# -le 2 ] || { echo "usage: $0 <base> [<head>]" >&2; exit 2; }
top=$(git rev-parse --show-toplevel) || exit 2
limit=$(project_conf pr_limit "$top")
[ -n "$limit" ] || exit 0
[[ $limit =~ ^[1-9][0-9]*$ ]] || unknown "the pr_limit key of .agents/harness.conf is $limit, and it is a positive integer"
code=$(project_conf code "$top")
[ -n "$code" ] ||
	unknown ".agents/harness.conf sets the pr_limit key and no code key, which names the paths the limit counts"
# bash matches nothing against a regex that does not compile, which would count no line
{ [[ "" =~ $code ]]; } 2> /dev/null
[ $? -ne 2 ] || unknown "the code key of .agents/harness.conf is $code, and it is no extended regex"
status=0

# holds to the limit the change <what>, from where the commit <head> forked from <base> to it
hold() {
	local fork added sum=0
	fork=$(git merge-base "$2" "$3" 2> /dev/null) || unknown "this checkout cannot read $1 from $2: fetch both"
	while IFS=$'\t' read -r -d '' added _; do
		sum=$((sum + added))
	done < <(project_added "$top" "$fork" "$3")
	wait $! || unknown "git cannot read the lines $1 adds"
	[ "$sum" -gt "$limit" ] || return
	echo "size: $1 adds $sum lines of code, and the pr_limit key of .agents/harness.conf allows $limit: split it"
	status=1
}

if [ $# -eq 2 ]; then
	hold "the pull request" "$1" "$2"
	exit $status
fi

head=$(git rev-parse HEAD)
branch=$(git symbolic-ref -q --short HEAD)
below=$(git merge-base "$1" "$head" 2> /dev/null) || unknown "this checkout cannot read HEAD from $1: fetch both"
# the branch of a head last, empty for a fork's
pulls=$(gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --paginate --jq '.[] | [.number, .head.sha, .base.ref,
	if .head.repo.full_name == .base.repo.full_name then .head.ref else "" end] | @tsv' 2> /dev/null) ||
	unknown "GitHub does not answer the open pull requests, so the limit was held over none between $1 and HEAD"

declare -A tip
stack=()
while read -r number sha target ref; do
	[ -n "$number" ] || continue
	[ -z "$ref" ] || [ "$ref" != "$branch" ] || sha=$head
	[ -z "$ref" ] || tip[$ref]=$sha
	git merge-base --is-ancestor "$sha" "$head" 2> /dev/null || continue
	git merge-base --is-ancestor "$sha" "$below" || stack+=("$number $sha $target $ref")
done <<< "$pulls"

opened= past=
for pull in "${stack[@]}"; do
	read -r number sha target ref <<< "$pull"
	hold "#$number" "${tip[$target]:-$1}" "$sha"
	[ "$sha" != "$head" ] || opened=1
	# the nearest to HEAD that the pull request still to open may have as its base
	[ -n "$ref" ] && git merge-base --is-ancestor "$below" "$sha" && below=$sha past=" past #$number"
done
[ -n "$opened" ] || hold "the change$past no open pull request holds" "$below" "$head"
exit $status

