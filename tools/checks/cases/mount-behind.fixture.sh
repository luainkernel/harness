#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what mount-behind.cases reads: the checkouts of hook.sh, under
# hooked/, where the trunk of project pins the harness at its release v0.1.0 and that of layered the
# layer at its release v0.2.0, and there
#   bumped     the worktree of project whose HEAD, unlike its trunk, pins the mount a commit ahead
#   unfetched  a copy of project whose trunk pins the mount at a commit the mount does not hold
#   copied     a copy of project whose trunk holds a directory at the mount, and its checkout the mount
# stub/gh answers for GitHub: the newest release of the harness the tag HARNESS_RELEASE names, that of
# the layer the tag LAYER_RELEASE names, none where it is empty, and the comparison of a pin above with a
# tag, v0.0.9 behind it, v0.1.0 and v0.2.0 it, v0.1.1 and v0.2.1 ahead of it, v0.1.2 diverged from it
# and the commit bumped holds at v0.1.1; it fails at every other call, and where SLOW is set it does not
# answer for 30 seconds. run.sh, which a case names as its BASH_ENV, runs in the checkout AT names the
# mount-behind.sh that checkout mounts, or, where SETTINGS is set, reads the matcher of the group of
# its .claude/settings.json that runs it, and prints how that differs from the lines EXPECT holds.
#
# Usage: bash tools/checks/cases/mount-behind.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
cd "$1" || exit 1
dir=$PWD
bash "$cases/hook.sh" "$dir" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
cd hooked || exit 1

for project in project layered; do
	git -C $project update-ref refs/remotes/origin/master HEAD || exit 1
done
pinned=$(git -C project rev-parse HEAD:harness) layered=$(git -C layered rev-parse HEAD:layer)
git -C bumped commit -q --no-verify -m bump harness && bumped=$(git -C bumped rev-parse HEAD:harness) || exit 1
unfetched=1111111111111111111111111111111111111111
cp -r project unfetched && git -C unfetched update-index --cacheinfo "160000,$unfetched,harness" &&
	git -C unfetched commit -q --no-verify -m unfetched && git -C unfetched update-ref refs/remotes/origin/master HEAD || exit 1
cp -r project copied && git -C copied update-index --force-remove harness &&
	git -C copied update-index --add --cacheinfo "100644,$(git -C copied hash-object -w notes.md),harness/notes.md" &&
	git -C copied commit -q --no-verify -m copied && git -C copied update-ref refs/remotes/origin/master HEAD &&
	git -C copied reset -q HEAD~1 || exit 1

mkdir "$dir/stub"
{
	printf '#!/bin/bash\npinned=%s layered=%s bumped=%s unfetched=%s\n' "$pinned" "$layered" "$bumped" "$unfetched"
	cat <<'STUB'
[ -z "$SLOW" ] || exec sleep 30
case $2 in
repos/hooked/harness/releases/latest) [ -n "$HARNESS_RELEASE" ] && json="{\"tag_name\": \"$HARNESS_RELEASE\"}" ;;
repos/hooked/layer/releases/latest) [ -n "$LAYER_RELEASE" ] && json="{\"tag_name\": \"$LAYER_RELEASE\"}" ;;
repos/hooked/harness/compare/"$pinned"...v0.0.9) json='{"status": "behind"}' ;;
repos/hooked/harness/compare/"$pinned"...v0.1.0 | repos/hooked/layer/compare/"$layered"...v0.2.0 | \
	repos/hooked/harness/compare/"$bumped"...v0.1.1) json='{"status": "identical"}' ;;
repos/hooked/harness/compare/"$pinned"...v0.1.1 | repos/hooked/layer/compare/"$layered"...v0.2.1 | \
	repos/hooked/harness/compare/"$unfetched"...v0.1.1) json='{"status": "ahead"}' ;;
repos/hooked/harness/compare/"$pinned"...v0.1.2) json='{"status": "diverged"}' ;;
esac
[ "$1" = api ] && [ "$3" = --jq ] && [ -n "$json" ] && jq -r "$4" <<< "$json"
STUB
} > "$dir/stub/gh" && chmod +x "$dir/stub/gh" || exit 1

cat > "$dir/run.sh" <<'RUN'
unset BASH_ENV
dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$dir/hooked/$AT" || exit 2
export PATH=$dir/stub:$PATH
for mount in layer/harness harness .; do
	[ -f $mount/tools/checks/mount-behind.sh ] && break
done
if [ -n "$SETTINGS" ]; then
	out=$(jq -r '.hooks.SessionStart[] | select(any(.hooks[]; .command | contains("/mount-behind.sh\""))) |
		.matcher // "every start"' .claude/settings.json)
else
	out=$(bash $mount/tools/checks/mount-behind.sh "$PWD" 2>&1) || out+=" status $?"
fi
diff <(printf '%s' "$EXPECT") <(printf '%s' "$out")
exit
RUN

