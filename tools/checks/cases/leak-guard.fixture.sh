#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repositories leak-guard.cases pushes from, each one commit
# past the trunk its origin/master names: leak/, whose commit message names a path in a home directory,
# and clean/, whose message names none; beside them vault/, an empty repository whose name the cases list in
# LUNATIK_CONSUMERS, and auto/, an empty repository that sets push.autoSetupRemote.
# Beside them too the shell scripts the cases run: post.sh, which reads an issue and patches it, read.sh,
# which only reads and names a write in a comment, and one for each other write, exec.sh run by its
# path; outer.sh, enter.sh and sub/run.sh, which run a script with a write, wrap.sh, which runs read.sh and
# the script its argument names, ping.sh and pong.sh, which run each other, outer-old.sh, which runs old.sh, a
# script of no write, delete.sh, view.sh and pr-repo.sh, a gh delete, view and merge with -R or --repo past
# the noun, attached.sh, a merge with the value of -R attached, outer-quoted.sh and pipes.sh, which run
# quoted.sh, the second into a shell, optional.sh, which sources a file that is not there, and prog, a file
# with a NUL byte, as a program's binary holds, and a line of a write; into/, whose post.sh writes nothing;
# quoted.sh, which only quotes a write; the scripts of quoted-forms.sh; own, a link to this checkout of the harness; and mount/, a project
# that mounts a harness at harness/, with a write under its tools/ tracked, one untracked and one untracked
# whose name is a pattern the tracked one matches, which pattern.sh links to, and a write under the project's
# own tools/, which no harness holds; and a"b\tc/, leak/ with post.sh and read.sh under a name that holds a
# double quote and a backslash.
#
# Usage: bash tools/checks/cases/leak-guard.fixture.sh <dir>

harness=$(cd "$(dirname "$0")/../../.." && pwd) || exit 1
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
# <repo> with a root on its trunk and a commit past it under the message <message>
repo() {
	git init -q -b work "$1" && git -C "$1" remote add origin https://github.com/o/r.git &&
		git -C "$1" commit -q --allow-empty -m root &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD &&
		git -C "$1" commit -q --allow-empty -m "$2"
}
# the home directory spelt with an escape, so this file carries none of its own
repo leak $'x: read the key\n\nIt sits in /\x68ome/someone/keys.' || exit 1
repo clean $'x: read the key\n\nIt sits where the argument names.' || exit 1
git init -q vault && git init -q auto && git -C auto config push.autoSetupRemote true

printf 'body=$(gh api repos/o/r/issues/1 --jq .body)\ngh api -X PATCH repos/o/r/issues/1 -F body=@note.md\n' > post.sh
printf '# gh pr create opens one\ngh api --paginate repos/o/r/issues --jq ".[].title" | grep -F x\ngh pr view 1\n' > read.sh
printf 'gh api \\\n\trepos/o/r/issues/1 \\\n\t-X PATCH\n' > continued.sh
printf 'gh api repos/o/r/issues/1/comments -F body=@note.md\n' > field.sh
printf 'gh api -X GET repos/o/r/pulls -f head=a\ngh api graphql -f query="{viewer{login}}"\n' > query.sh
printf 'gh api graphql -f query="mutation{x}"\n' > mutation.sh
printf 'gh -R o/r issue comment 1 --body-file note.md\n' > comment.sh
printf 'curl -s https://api.github.com/repos/o/r\n' > fetch.sh
printf 'curl -sX PATCH https://api.github.com/repos/o/r\n' > curl.sh
printf 'git -C clean push origin HEAD\n' > push.sh
printf '# see the next line \\\ngit push origin HEAD\n' > hidden.sh
printf '# gh api \\\n# git push origin HEAD\n' > commented.sh
printf 'git push -q "$1:work/tree.git" HEAD:refs/runs/one\n' > ship.sh
printf 'git push -q /srv/mirror.git HEAD:refs/runs/one\n' > local.sh
printf '# https://github.com/o/r\ngit push -q -f "me@${VM}:$WORK/tree.git" "$1:refs/runs/$1" ||\n\texit 1\n' > runner.sh
printf 'git push ssh://me@host/srv/tree.git HEAD\n' > ssh.sh
printf 'git push git@github.com:o/r.git HEAD\n' > forge.sh
printf 'git push https://GitHub.com/o/r.git HEAD\n' > url.sh
printf 'H=github.com\ngit push "git@$H:o/r.git" HEAD\n' > host.sh
printf 'u=$(git remote get-url origin)\ngit push "https://$TOKEN@${u#https://}" HEAD\n' > token.sh
printf 'git push "$1" HEAD\n' > remote.sh
printf 'git push "${REMOTE:-origin}" HEAD\n' > default.sh
printf 'git push\n' > bare.sh
printf 'git push /srv/mirror.git HEAD && git push origin HEAD\n' > both.sh
printf 'git push --receive-pack /srv/pack origin HEAD\n' > pack.sh
printf 'git push --receive-pack=/srv/pack origin HEAD\n' > joined.sh
cat > reach.sh <<'SCRIPT'
reach "" env GIT_SSH_COMMAND="ssh $(printf %q "$KEY")" timeout 600 git -C "$1" push -q -f \
	--receive-pack="echo '$R' >&2; git-receive-pack" "$VM:$WORK/x.git" "$c:refs/runs/$c" ||
	exit 1
SCRIPT
printf 'git push /srv/mirror.git HEAD --recurse-submodules=on-demand\n' > submodules.sh
printf 'git push /srv/mirror.git HEAD; gh pr merge 1\n' > after.sh
printf '#!/usr/bin/env bash\ngh pr merge 1 --rebase\n' > exec.sh
mkdir sub && cp post.sh sub/inner.sh || exit 1
printf 'bash inner.sh\n' > sub/run.sh
printf 'cd sub\nbash inner.sh\n' > enter.sh
printf 'bash post.sh\n' > outer.sh
printf 'bash read.sh\nbash "$1"\n' > wrap.sh
printf 'bash pong.sh\n' > ping.sh
printf 'bash ping.sh\n' > pong.sh
printf 'ls\n' > old.sh
mkdir into && cp old.sh into/post.sh || exit 1
printf 'bash old.sh\n' > outer-old.sh
printf 'gh issue -R o/r delete 5\n' > delete.sh
printf 'gh pr --repo=o/r view 1\n' > view.sh
printf 'gh pr --repo=o/r merge 1\n' > pr-repo.sh
printf 'gh -Ro/r pr merge 1\n' > attached.sh
printf '#!ELF\0\ngh pr merge 1\n' > prog && chmod +x prog
printf 'bash quoted.sh\n' > outer-quoted.sh
printf 'bash quoted.sh | bash\n' > pipes.sh
printf '[ ! -f missing.sh ] || . ./missing.sh\n' > optional.sh
cp "$harness/tools/checks/cases/quoted.sh" . && bash "$harness/tools/checks/cases/quoted-forms.sh" || exit 1
cp -r leak 'a"b\tc' && cp post.sh read.sh 'a"b\tc/' || exit 1
ln -s "$harness" own || exit 1
# <repo> with the files <file> tracked
track() {
	git init -q "$1" && git -C "$1" add -- "${@:2}"
}
mkdir -p mount/harness/tools/checks mount/harness/tools/write mount/tools || exit 1
cp post.sh mount/harness/tools/write/post.sh && cp post.sh mount/harness/tools/new.sh && cp post.sh 'mount/harness/tools/write/pos?.sh' &&
	ln -s 'mount/harness/tools/write/pos?.sh' pattern.sh &&
	cp post.sh mount/tools/post.sh && : > mount/harness/tools/checks/commands.sh || exit 1
track mount/harness tools/write/post.sh tools/checks/commands.sh && track mount tools/post.sh
mkdir -p layer/tools layer/.agents && cp post.sh layer/tools/post.sh && cp post.sh layer/tools/new.sh &&
	echo layer=yes > layer/.agents/harness.conf && track layer tools/post.sh .agents/harness.conf || exit 1
mkdir -p untracked/tools untracked/.agents && cp post.sh untracked/tools/post.sh &&
	track untracked tools/post.sh && echo layer=yes > untracked/.agents/harness.conf || exit 1

