#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts checkout-behind.cases starts sessions in: behind/,
# one commit behind the trunk its origin/master names, ahead/, which has a commit of its own beside
# that, level/, at its trunk, edited/, behind with a tracked file changed, and feature/, behind on
# a branch other than its trunk. It builds too the projects that mount a harness, whose checkout-behind.sh
# is a copy of the one under test, each behind a trunk that moved its mount: moved/, dirty/ and own/
# mount it at harness, dirty/ with a tracked file of the mount changed and own/ with a commit in it,
# and layer/ and layerdirty/ at layer, a layer over the harness that mounts it in turn, layerdirty/
# with a tracked file of the harness changed. Each mount sits at the commit its project pointed at
# before the trunk moved, and holds nothing of the commit it points at now. <name>.env, beside a
# project, is the BASH_ENV that runs its copy of the script in place of the one a case names.
#
# Usage: bash tools/checks/cases/checkout-behind.fixture.sh <dir>

checks=$(cd "$(dirname "$0")/.." && pwd)
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
for checkout in behind ahead level edited feature; do
	git init -q -b master "$checkout" && echo one > "$checkout/file" && git -C "$checkout" add file &&
		git -C "$checkout" commit -q -m root &&
		git -C "$checkout" commit -q --allow-empty -m next &&
		git -C "$checkout" update-ref refs/remotes/origin/master HEAD || exit 1
done
git -C behind reset -q --hard HEAD~1 && git -C ahead reset -q --hard HEAD~1 &&
	git -C ahead commit -q --allow-empty -m own &&
	git -C edited reset -q --hard HEAD~1 && echo two >> edited/file &&
	git -C feature reset -q --hard HEAD~1 && git -C feature checkout -q -b topic || exit 1

g() { git -c protocol.file.allow=always "$@"; }
here=$PWD

# the harness at its first commit, which holds the scripts under test, and the layer over it
git init -q -b master src/harness && mkdir -p src/harness/tools/checks &&
	cp "$checks/checkout-behind.sh" "$checks/project.sh" src/harness/tools/checks/ &&
	echo harness > src/harness/README && git -C src/harness add . && git -C src/harness commit -q -m scripts || exit 1
git init -q -b master src/layer && mkdir src/layer/.agents && echo layer=yes > src/layer/.agents/harness.conf &&
	git -C src/layer add . && g -C src/layer submodule add -q "$here/src/harness" harness &&
	git -C src/layer commit -q -m layer || exit 1
for project in plain layered; do
	git init -q -b master "origin/$project" || exit 1
done
g -C origin/plain submodule add -q "$here/src/harness" harness && git -C origin/plain commit -q -m project &&
	g -C origin/layered submodule add -q "$here/src/layer" layer && git -C origin/layered commit -q -m project || exit 1

for project in moved dirty own layer layerdirty; do
	origin=plain
	case $project in layer*) origin=layered ;; esac
	git clone -q "origin/$origin" "$project" && g -C "$project" submodule update -q --init --recursive || exit 1
done

# the trunk moves each mount to a commit the clones above do not hold
echo news > src/harness/NEWS && git -C src/harness add NEWS && git -C src/harness commit -q -m news &&
	git -C src/layer/harness pull -q --ff-only && git -C src/layer add harness && git -C src/layer commit -q -m harness &&
	git -C origin/plain/harness pull -q --ff-only && git -C origin/plain add harness && git -C origin/plain commit -q -m harness &&
	git -C origin/layered/layer pull -q --ff-only && git -C origin/layered add layer && git -C origin/layered commit -q -m layer || exit 1
for project in moved dirty own layer layerdirty; do
	git -C "$project" fetch -q origin || exit 1
done

echo two >> dirty/harness/README
git -C own/harness commit -q --allow-empty -m own
echo two >> layerdirty/layer/harness/README

for project in moved dirty own; do
	printf 'unset BASH_ENV\nexec bash %s/%s/harness/tools/checks/checkout-behind.sh "$@"\n' "$here" "$project" > "$project.env"
done
for project in layer layerdirty; do
	printf 'unset BASH_ENV\nexec bash %s/%s/layer/harness/tools/checks/checkout-behind.sh "$@"\n' "$here" "$project" > "$project.env"
done

