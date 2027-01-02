---
name: release
description: Cut a release, of the harness by the push of its tag, or of a project: confirm its milestone, the suite and the CI on the cut commit, write the notes from the commits, draft and publish the release, rebuild the site and close the milestone. Use when asked to cut, draft or publish a release, or for its notes or its announcement.
---

`review-pr/process.md`, *Comments and the verdict*, is the authority for text that goes public; this
card orders the steps, and the project's AGENTS.md names what is its own, where its tree declares the
release, the name a release takes, the suite and the site. `<owner>/<repo>` is the repository the
checkout's origin names. The cut is the commit the maintainer names, or master's tip when he names none,
recorded by its full SHA: every step reads that SHA, never a branch that moves under it.

Steps 1 to 8 are a project's release; a harness's is the section below.

# A release of a harness

A repository of the harness, the public one or a private one that mounts it, releases under semantic
versions of its own, from `v0.1.0`, each tag named `v<major>.<minor>.<patch>`. The push of a tag publishes
the release `<the repository's name> <tag>` of the commit that the tag names: the Release workflow, which calls
`.github/workflows/release-call.yml`, writes its notes from the commits, those whose body says
`BREAKING CHANGE:` first, then the open `severity: high` issues, the contributors and the full changelog, and,
of a private one, the release of the public one it holds.

A session starts it itself, with no order asked, where merged work that no release holds yet stops work of
its own or of another session or project: a branch whose merge needs the mount moved to it, a fix that a
project waits for. Its report names what was stopped.

Where nothing is stopped, a person starts it: a maintainer of the repository asks for the release or for the
bump that needs it, in his own words, and that order covers one release. The session starts none for the end of
a batch of merges, nor for a merge that closes an issue labelled `severity: high` and stops no work: it says
that a release is ready, what it would carry and which `severity: high` issues it closes, at once for one of
those, and goes on with its work.

A patch release's cut is the trunk's tip, the commit the last merge put there, and every project's mount
moves to its tag. A minor release closes the milestone of the planned work it
carries, steps 1 and 7. A private one may ask for more before its tag, as its own skill says.

The workflow publishes only a commit of `master` past the newest release, whose newest Checks run succeeded and
whose `agent-review` status is success, under the next patch, minor or major version. A minor or a major release, a
tag that ends in `.0`, waits for the whole suite of the harness too, which no pull request, bump or patch release
asks: the Release workflow of this repository runs it on the tag and publishes nothing where it fails, and a private
harness whose Actions runs jobs runs its own suite in its `release.yml`, on such a tag alone, in a job that the one
calling `release-call.yml` needs under the condition of `release.yml`'s own. The session pushes the tag, a command
of its own, `<write.sh>` as in step 5:

    bash <write.sh> release-tag <owner>/<repo> <tag> <sha> <file that holds the token>

The route refuses a commit the workflow's gate would, or one that holds no Release workflow, before it leaves a tag;
the suite runs only once the tag is pushed. A tag a person pushes passes the same gate on GitHub, and the message of
an annotated one opens the notes. Where the run refused the commit, the session does what is missing and starts the
same run again, `gh run rerun <run id>`, with no new tag. A run that no rerun passes, of a version that is not the
next one, of a commit that stays refused or whose suite fails, is deleted, `gh run delete <run id>`, since
`merge-guard.sh` refuses every bump to a commit one of whose runs failed. The tag that started it goes too,
`git push origin :refs/tags/<tag>`, only where `gh release view <tag>` shows no published release, since the next
release may take that version.

`gh workflow run release.yml -f version=<tag>` writes the notes of the tip of `master` in a draft and
publishes nothing, to read them before the tag. Nobody publishes that draft, since GitHub then creates the
tag, and the run of that tag fails on the release that exists: the session deletes it once it has read it. A
run by hand that failed is started again, and passes, or is deleted, before the tag, since the gate refuses that
version once it is released.

A harness whose Actions starts no job, as where its organization has no minutes left, is released from the machine.
The cut is a commit with no workflow run, so a run that started no job there, as a Checks run started by hand, is
deleted first, `gh run delete <run id>`. A comment on the cut holds, under the note that an LLM wrote it, the line its
local gate prints on a pass, which the `gate` key of its `.agents/harness.conf` matches and which names the cut by its
full SHA:

    gh api -X POST repos/<owner>/<repo>/commits/<sha>/comments -F body=@<file that holds the note and the line>

Where that key is `none`, no gate runs and its line is not asked. A minor or a major release asks too for the whole
suite, run on the machine over the cut: a comment holds the line it prints on a pass, which the `suite` key matches
and which names the cut by its full SHA, and a key left out or `none` refuses the release.

`tools/release.sh facts` and `notes` write the notes, step 5 below creates the draft, and its `release-publish` route
publishes it. GitHub creates the tag, whose push starts a run of the Release workflow, where that workflow is not
disabled, that fails with no job, and the session deletes that run, `gh run delete <run id>`, before the bumps.

The release ends with the propagate skill, which the session that pushed the tag or published the draft runs in the
same turn that finds the release published: what started the release covers the bumps to it. The report carries the
notes whole, as the release holds them, and what that skill reports.

# 1. The milestone

    gh api "repos/<owner>/<repo>/milestones?state=open" --jq '.[] | [.number, .title, .open_issues] | @tsv'
    gh api "repos/<owner>/<repo>/issues?state=open&milestone=none&labels=severity:%20<level>&per_page=100" \
        --jq '.[] | select(.pull_request | not) | .number'

The release's milestone has no open issue, and the second command prints nothing for `high` nor for
`medium`: every open issue of those severities is in the release or in a later milestone, by the
maintainer's word.

The cut declares the release it is tagged as, read at the cut where the project's AGENTS.md says its
tree declares it (`git show <sha>:<path>`). A cut that declares another release waits on the commit
that bumps it, and the suite of the next step runs on the cut that carries it.

# 2. The suite on the cut

The whole suite runs on the cut, as the project's AGENTS.md says its suite runs. A pull request merged
after the run leaves it standing only when `git diff <tested> <cut>` is that pull request's patch alone,
its `git patch-id` equal to the merged pull request's, and the patch reaches nothing the build, the
install or the suite reads: every file it changes lies under `tools/checks/`, `.agents/`, `.claude/`,
`.github/`, the harness's mount or what the `unread` key of the project's `.agents/harness.conf` names,
or is `AGENTS.md`, or every line it changes elsewhere is a comment or a copyright header, a shebang
only moved and not changed. Anything else runs the suite again on the cut.

# 3. CI on the cut

    bash tools/release-packet.sh <owner>/<repo> <tag> <sha> <token file>

It prints the previous tag, the CI of the cut, not waited for, and what step 4 takes, refuses a tag a
release or a ref carries, and writes nothing to GitHub.

The runs read are the cut's own, not a pull request head's, which passed on a tree the merge then
changed. Every one completed with `success`, or the cut waits, unless the maintainer says to go on
without it, and then the report names the runs still in progress.

# 4. The notes

Written from each commit's own words since the previous release's tag, which the script lists oldest first
with its pull request (`git log` gives a body), under Highlights, Fixes, Before upgrading, Changes to existing APIs, Known
issues and Contributors. Each bullet names the pull request it was read from, `(#N)`, and says what that commit
says, not what its issue's title says.

Known issues lists the open issues the release ships with, read from GitHub and not from memory, each
with what a script meets today. The notes promise nothing to come: not the API freeze, which stays
the project's own rule (Lunatik's `.agents/rules/api.md`), and not the release that fixes a known
issue. Contributors are the authors of the range, which it counts too, with their handles, and the first
contributions with their pull requests. The body ends with the script's `**Full Changelog**` line, and not
with the list of pull requests GitHub generates.

`release-body.sh` reads the notes before they are shown, and `pr-body-guard.sh` runs it on the write.

# 5. The draft

    bash tools/release-packet.sh <owner>/<repo> <tag> <sha> <token file> <notes>
    gh api -X POST repos/<owner>/<repo>/releases --input <notes>.json --jq '[.id, .html_url] | @tsv'

The JSON is written by a command before the POST, since `release-guard.sh` reads it before the POST's
own command runs. A project naming its releases otherwise sets `name` first.

The tag does not exist until the release is published, when GitHub creates it on `target_commitish`:
after the POST, `git ls-remote <url> refs/tags/<tag>` prints nothing, so the draft made no tag.
A draft rewritten after the cut or the notes moved is patched with the whole object the POST sent,
`tag_name` included. The script refuses the draft's tag, so edit `<notes>.json`, and read a moved cut's CI
with `tools/ci-wait.sh`.

The session publishes the draft once the suite and the CI on the cut passed, by the line below, where
`<write.sh>` is the path of `tools/write.sh` the `permissions.allow` rule names:

    bash <write.sh> release-publish <owner>/<repo> <id> <tag> [<order file>] <file that holds the token>

A project's release is published where the maintainer or the project's `AGENTS.md` orders it, and `<order file>`
holds the passage that orders it, copied from the `AGENTS.md` of its default branch or from a message he typed
since its newest release. A repository that declares `judged=yes` in its `.agents/harness.conf`, and is no
harness, takes no order file, and neither does a harness whose Actions starts no job.

Where a production instance runs the release's artifacts, the session reads from the instance itself the commit
it runs and brings it level with the one the release pins, or opens its report with the gap.

The report of the release carries the notes whole.

# 6. The site

A project that publishes a site rebuilds it on the release, as its AGENTS.md says: the workflow that
builds it runs on the `release` event, and its run is read by the cut's SHA. One that failed or was
cancelled, behind a push to master in the same concurrency group, is replaced by a dispatch, which builds
the same site:

    gh api "repos/<owner>/<repo>/actions/workflows/<workflow>/runs?event=release&head_sha=<cut>" \
        --jq '.workflow_runs[] | select(.head_sha == "<cut>") | [.id, .status, .conclusion] | @tsv'
    gh api -X POST repos/<owner>/<repo>/actions/workflows/<workflow>/dispatches -f ref=master

The deployed pages are read for the release they name, not taken from the run's success.

# 7. The milestone closes

    gh api -X PATCH repos/<owner>/<repo>/milestones/<number> -f state=closed

# 8. The announcement

Written only when the maintainer asks, as a prompt he hands on for LinkedIn and, for a Lua project,
lua-l: its facts come from the published notes, the README and the repository's record, each one read;
it promises nothing to come, and the lua-l post is plain text under `[ANN] <the release's name> released`.

