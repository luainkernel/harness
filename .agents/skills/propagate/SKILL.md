---
name: propagate
description: Move each project that mounts the harness, or a layer of it, to a published release, one pull request a project, and report which project waits and for whom. Use when a release of the harness or of a layer was published, when a mount is behind the latest release, or when asked to bump a mount or propagate a release.
---

AGENTS.md, *The harness in a project*, and CONVENTIONS.md, *Patches and commits*, are the authority; this
card orders the steps. The release skill ends a harness's release here, and `mount-behind.sh` names a mount
that stayed behind one. The skill moves what a release already published and starts none: the order that
gave the release covers the bumps to it.

# 1. The projects

    bash <checkout>/<mount>/tools/mounts.sh <file that holds the token>

It lists each project with the commit its mount points at and how far behind the latest release of what it
mounts it is. The owners it reads are the ones `HARNESS_MOUNTS` and the `repos` key name, and the bumps start
only from a run that lists each owner whole. A repository it says carries no mount holds the harness as a
copy, which no bump moves: it takes a pull request that mounts the harness in its place, the copy bumped first
and alone where it lags the release, so that the mount changes paths alone.

A layer moves before the projects that mount it. Its bump merges, and they wait for a release of the layer
that holds it, which a person orders as the release skill says, unless the order for this release named that
one too. The session says that the layer's release is ready, names each project that waits for it, and goes on
with the others.

A bump already open in a project is moved to the new release, its branch, title and body with it, and no
second one opens beside it.

# 2. The bump

Each bump is a harness pull request of its project, made in a worktree created for it from the project's
default branch. It carries the mount at the release's tag, the files the scripts below write from it, and
what section 3 has it fix:

    git -C <worktree>/<mount> fetch origin --tags && git -C <worktree>/<mount> checkout <tag>
    git -C <worktree>/<mount> submodule update --init
    git -C <worktree> add <mount>
    (cd <worktree> && bash <harness>/tools/settings.sh && bash <harness>/tools/claude-md.sh && bash <harness>/tools/checks/unlinked.sh --write) && git -C <worktree> add .claude CLAUDE.md

`<harness>` is `<mount>` in a project that mounts the harness itself. In one that mounts a layer, `<mount>` is
the layer's path and `<harness>` the harness's path under it, and the second line moves that one, which would
otherwise stay at the old release. `git -C <worktree> submodule status --recursive` shows both at the
commits the release pins.

The last line writes the project's hooks from the headers of the mount at the release, so the bump carries
the guards the release adds, the imports of its `CLAUDE.md` and the links to the rules and skills it adds,
and `pre-commit` fails the commit of a bump that leaves them out. A project's `Checks` workflow takes the
steps the release adds through the mount's `.github/actions/checks`, which the bump moves with it.

# 3. What a bump breaks

Read before the commit, each fixed in the bump itself:

* A hook wired by hand. `settings.sh` drops, with no word, a hook that no script's header and no
  `.agents/hooks.json` declares. `git -C <worktree> diff --cached .claude/settings.json` shows each command
  that goes: one whose script the release removed is expected, and any other is declared in the project's
  `.agents/hooks.json`, and `settings.sh` runs again.
* A test of the project that copies scripts of the mount by a list of its own, which lacks a script the
  release adds. The gates the project's AGENTS.md names run before the push, and the list takes the script.
* A check the release adds that refuses the project's tree. What it names is fixed, never the check turned
  off; a fix that needs a decision of the project's goes to who merges there, with the bump open as a draft.

# 4. The pull request

The body says what the release changes for the project, from its notes, and the tag the mount moves to. Its
reader, as the pr-prep skill runs it, reads it once, `reads: 1` beside the args the skill gives, and a body it
fails is fixed on each point the failure names and posted with `BODY_OK=1`.

It merges as the merged skill's section 0 merges a harness pull request, through `tools/write.sh merge`, on
the project's CI and on the review of the commit it pins; `merge-guard.sh` says what it lacks. Where the
project's AGENTS.md or its own merge rule gives the merge to another person, the pull request stays open and
ready, and the session tells that person.

A branch cut before the bump fails its commits once the project's checks name a script that its mount does
not hold yet. After a bump merges, the session tells each session that holds an open branch of the project
to rebase it and to run `git submodule update --init --recursive` there.

# 5. Report

The lines `tools/mounts.sh` prints after the last merge, and for each project not at the release, its open
pull request and who merges it, or the layer's release it waits for. A project is done at the release or with
its pull request open: a message that it is behind is neither.
