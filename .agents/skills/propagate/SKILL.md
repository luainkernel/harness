---
name: propagate
description: Move each project that mounts the harness, or a layer of it, to a published release, one pull request a project, and report which project waits and for whom. Use when a release of the harness or of a layer was published, when a mount is behind the latest release, or when asked to bump a mount or propagate a release.
---

AGENTS.md, *The harness in a project*, and CONVENTIONS.md, *Patches and commits*, are the authority; this
card orders the steps. The release skill ends a harness's release here, and `mount-behind.sh` names a mount
that stayed behind one. The skill moves what a release already published: what started the
release, an order or the work it stopped, covers the bumps to it.

# 1. The projects

    bash <checkout>/<mount>/tools/mounts.sh <file that holds the token>

It lists each project with the commit its mount points at and how far behind the latest release of what it
mounts it is. The owners it reads are the ones `HARNESS_MOUNTS` and the `repos` key name, and the bumps start
only from a run that lists each owner whole. A repository it says carries no mount holds the harness as a
copy, which no bump moves: it takes a pull request that mounts the harness in its place, the copy bumped first
and alone where it lags the release, so that the mount changes paths alone.

A layer moves before the projects that mount it. Its bump merges, and they wait for a release of the layer
that holds it: the session cuts it where a project's work is stopped for it, as the release skill says, or
where the order for this release named that one too. Otherwise it says that the layer's release is ready, names
each project that waits for it, and goes on with the others.

A bump already open in a project is moved to the new release, its branch, title and body with it, and no
second one opens beside it: the command of section 2 is not run over that project.

# 2. The bump

Each bump is a harness pull request of its project, started by one command from a checkout of the project:

    (cd <project checkout> && bash <checkout>/<mount>/tools/bump.sh <file that holds the token>)

The header of `tools/bump.sh` says what it moves, carries, refuses and names. The session runs the write it
prints, the push of the branch or the project's issue of a failed move. A gate the project's AGENTS.md names
for a bump is named in the `movegate` key of its `.agents/harness.conf`, which the command runs.
A line that says a workflow ran on the last move, which changed nothing the host reads, names a project that does
not ignore a move yet (`.agents/rules/checks.md`): the session files it on that project, where no open
issue of it holds it.

# 3. What a bump breaks

A move the release breaks fails, and its issue is what the session starts from:

* A hook the run names. One the project wired by hand is declared in its `.agents/hooks.json`.
* A test of the project that copies scripts of the mount by a list of its own, which lacks a script the
  release adds. The list takes the script.
* A check the release adds that refuses the project's tree. What it names is fixed, never the check turned
  off; a fix that needs a decision of the project's goes to who merges there, with the bump open as a draft.

A fix that holds at the old release goes to the default branch first, and the command runs again. One that
holds only with the new release goes in the bump: `bump.sh --keep` leaves the worktree of the failed move,
where the session fixes it, runs `settings.sh` again where a hook was declared, commits and pushes the branch.

# 4. The pull request

The body says what the release changes for the project, from its notes, and the tag the mount moves to. Its
reader, as the pr-prep skill runs it, reads it once, `reads: 1` beside the args the skill gives, and a body it
fails is fixed on each point the failure names and posted with `BODY_OK=1`.

It merges as the merged skill's section 0 merges a harness pull request, through `tools/write.sh merge`, on
the project's CI and on the review of the commit it pins; `merge-guard.sh` says what it lacks. Where the move
changes nothing else the host reads, the CI it waits for is the runs of the project's `checks.yml` alone, and
not its build or its suite. Where the
project's AGENTS.md or its own merge rule gives the merge to another person, the pull request stays open and
ready, and the session tells that person.

# 5. The sessions

A session goes on with the harness its checkout holds until it is told, and a branch cut before the bump fails
its commits once the project's checks name a script that its mount does not hold yet. The session that
propagates sends the notice, once a project's bump merges and not at the release, to each session `ListAgents`
shows at work on that project or on one its workspace holds. It names the bump's pull request, and so needs no
issue of its own, and says:

- the bump is merged and the receiver opens no pull request for it, since one session makes every bump;
- at the next break, with no run in flight stopped, since a run reads the scripts of the mount, the receiver
  brings its checkout to the default branch, runs `git submodule update --init --recursive` and rebases its open
  branches;
- what the notes ask of a session, and to whom it reports what breaks.

Where the maintainer orders the notice before the bump merged, it says who makes the bump, and goes again with
the number at the merge.

# 6. Report

The lines `tools/mounts.sh` prints after the last merge, and for each project not at the release, its open
pull request and who merges it, or the layer's release it waits for. It names the sessions told, and those
`ListAgents` shows offline, which are told when they return. A project is done at the release or with
its pull request open: a message that it is behind is neither.
