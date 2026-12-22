#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository rewrite-guard.cases reads. Each branch <b> has the
# head the remote holds, tagged <b>.old, and the head a restack made, tagged <b>.new; origin/<b> is its
# remote-tracking ref where it has one, and <b>-dep a branch based on one of the two heads. <dir>/elsewhere is
# a repository of its own with none of them. The user of the checkout is cases, and mate is another account,
# whose commits the other branches' heads hold, on a trunk origin/master holds one of its commits past. origin
# is <dir>/remote.git, which holds each <b> at <b>.old, but late, which holds a commit of mate past it that the
# checkout lacks, and fetched, which holds one the checkout has; <dir>/empty.git holds nothing. fork fetches
# from empty.git and pushes to remote.git, and two pushes to both.
#
# Usage: bash tools/checks/cases/rewrite-guard.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master . && git commit -q --allow-empty -m root || exit 1
git config user.name cases && git config user.email cases@example.invalid

# a commit with <message> on <parent>, printed
commit() {
	git commit-tree -p "$2" -m "$1" "$(git rev-parse "$2^{tree}")"
}

for b in restacked kept local detached ahead; do
	git tag "$b.old" "$(commit "$b" master)"
	git tag "$b.new" "$(commit "$b rebased" master)"
done

# the restack moved the branch to its new head and rebased the one based on it
git branch restacked restacked.new
git branch restacked-dep "$(commit dep restacked.new)"
git update-ref refs/remotes/origin/restacked restacked.old

# the branch moved and the one based on it did not, checked out in on-kept
git branch kept kept.new
git branch kept-dep "$(commit dep kept.old)"
git update-ref refs/remotes/origin/kept kept.old
git worktree add -q on-kept kept

# the branch still on the head the push replaces, with no remote-tracking ref
git branch local local.old
git branch local-dep "$(commit dep local.old)"

# the worktree detached on a commit based on the head the push replaces, which no branch holds
git branch detached detached.new
git checkout -q --detach "$(commit scratch detached.old)"

# a fixup on the head the remote holds
git branch ahead "$(commit fixup ahead.old)"
git branch ahead-dep "$(commit dep ahead.old)"
git update-ref refs/remotes/origin/ahead ahead.old


# the command "$@" with mate as its committer, and as its author too
committer() {
	GIT_COMMITTER_NAME=mate GIT_COMMITTER_EMAIL=mate@example.invalid "$@"
}
mate() {
	GIT_AUTHOR_NAME=mate GIT_AUTHOR_EMAIL=mate@example.invalid committer "$@"
}

# a commit on <parent> that writes <line> into <file>, with <message>, printed
write() {
	(
		export GIT_INDEX_FILE=$PWD/.git/write
		git read-tree "$1" &&
			git update-index --add --cacheinfo "100644,$(printf '%s\n' "$3" | git hash-object -w --stdin),$2" &&
			git commit-tree -p "$1" -m "$4" "$(git write-tree)"
	)
}

trunk=$(mate write master trunk trunk trunk)
git update-ref refs/remotes/origin/master "$trunk"

# the branch <b>, at <new> in the checkout, its head <old> the one origin and its tracking ref hold
rewrite() {
	git tag "$1.old" "$2" && git branch "$1" "$3" && git update-ref "refs/remotes/origin/$1" "$2"
}

rewrite own "$(write master own 1 own)" "$(write master own 2 own)"
# mate amended the session's commit: its content, its message, its white space alone
rewrite amended "$(committer write master amended mate amended)" "$(write master amended mine amended)"
rewrite reworded "$(committer write master reworded line 'reworded by mate')" "$(write master reworded line reworded)"
rewrite spaced "$(committer write master spaced '  line' spaced)" "$(write master spaced line spaced)"
# a commit of mate that the session had rebased, dropped, and one it rebases onto the trunk
rewrite taken "$(GIT_AUTHOR_NAME=mate GIT_AUTHOR_EMAIL=mate@example.invalid write master taken line taken)" "$(write master taken mine mine)"
rewrite theirs "$(mate write master theirs line theirs)" \
	"$(GIT_AUTHOR_NAME=mate GIT_AUTHOR_EMAIL=mate@example.invalid write "$trunk" theirs line theirs)"

# mate merged the trunk into the branch, which the session then rewrites with no merge: a clean merge, that one
# on the old base, so it drops the trunk's commit too; one that adds a file, and one that resolves a conflict
# by taking the trunk's side, both rebased onto the trunk
merged() {
	mate git commit-tree -p "$1" -p "$trunk" -m "merge the trunk" "$2"
}
mine=$(write master merged line merged)
new=$(write "$trunk" merged line merged)
rewrite merged "$(merged "$mine" "$new^{tree}")" "$(write master merged line2 merged)"
rewrite evil "$(merged "$mine" "$(write "$new" extra line extra)^{tree}")" "$new"
mine=$(write master trunk mine side)
rewrite side "$(merged "$mine" "$trunk^{tree}")" "$(write "$trunk" trunk mine side)"

# mate pushed to the branch after the session fetched it: a commit the checkout lacks, and one it has
rewrite late "$(write master late 1 late)" "$(write master late 2 late)"
rewrite fetched "$(write master fetched 1 fetched)" "$(write master fetched 2 fetched)"
git tag fetched.mate "$(mate write fetched.old more line more)"

git init -q --bare remote.git && git init -q --bare empty.git || exit 1
for b in restacked kept local detached ahead own amended reworded spaced taken theirs merged evil side late; do
	git push -q remote.git "$b.old:refs/heads/$b" || exit 1
done
git push -q remote.git fetched.mate:refs/heads/fetched || exit 1
git -C remote.git update-ref refs/heads/late \
	"$(mate git -C remote.git commit-tree -p refs/heads/late -m more 'refs/heads/late^{tree}')"
git remote add origin "$PWD/remote.git"
git remote add fork "$PWD/empty.git" && git config remote.fork.pushurl "$PWD/remote.git"
git remote add two "$PWD/remote.git" && git config --add remote.two.pushurl "$PWD/remote.git" &&
	git config --add remote.two.pushurl "$PWD/empty.git"
git config url."$PWD/remote.git".insteadOf https://example.invalid/r.git

# a checkout the push is run from that holds none of them
git init -q -b master elsewhere && git -C elsewhere remote add origin "$PWD/empty.git"

# checkouts whose remotes' configuration forces a push: origin a mirror in one, and in the other origin's
# push refspec opening with +, gerrit's mapping a branch with none, a group of both and a remote
# $GIT_DIR/remotes defines
git init -q -b base mirrored && git -C mirrored config remote.origin.mirror true
git init -q -b base forcing
git -C forcing config remote.origin.push '+refs/heads/*:refs/heads/*'
git -C forcing config remote.origin.url "$PWD/empty.git"
git -C forcing config remote.gerrit.push 'refs/heads/*:refs/for/*'
git -C forcing config remotes.both 'gerrit origin'
mkdir forcing/.git/remotes && printf 'URL: ../r.git\nPush: +refs/heads/*:refs/heads/*\n' > forcing/.git/remotes/legacy

