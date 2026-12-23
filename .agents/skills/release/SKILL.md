---
name: release
description: Cut a release, of a project or of the harness: confirm its milestone, the suite and the CI on the cut commit, write the notes from the commits, draft and publish the release, rebuild the site and close the milestone. Use when asked to cut, draft or publish a release, or for its notes or its announcement.
---

AGENTS.md is the authority, *Patches and commits* for a summary derived from commits and *Comments
and the verdict* for text that goes public; this card orders the steps Lunatik's v5.0 cut
ran, and the project's AGENTS.md names what is its own, where its tree declares the release, the name a
release takes, the suite and the site. `<owner>/<repo>` is the repository the checkout's origin names. The
cut is the commit the maintainer names, or master's tip when he names none, recorded by its full SHA:
every step reads that SHA, never a branch that moves under it.

A repository of the harness, the public one or a private one that mounts it, releases under semantic
versions of its own, from `v0.1.0`, each tag named `v<major>.<minor>.<patch>`; a private one's notes
open with the line that names the public release its mount pins (D258 A, 2026-12-03). A patch release
ends each batch of merges, or goes out at once when a merge must reach the sessions, and every
project's mount moves to its tag (the merged skill, section 5): its cut is the trunk's tip, the commit
the last merge put there, which carries the `agent-review` status `merge-guard.sh` asks of a bump's pin,
and it runs steps 3 to 5 alone. A minor release closes the milestone of the planned work it carries,
and runs steps 1, 3, 4, 5 and 7 (D260 A). The harness declares no release in its tree,
runs no suite on the cut beside its CI and builds no site, so steps 2 and 6 are never its; its notes
read the range from the previous tag, or from the root for the first, and keep the headings of step 4
that have an entry; its release is named `<the repository's name> <tag>`.

# 1. The milestone

    gh api "repos/<owner>/<repo>/milestones?state=open" --jq '.[] | [.number, .title, .open_issues] | @tsv'
    gh api "repos/<owner>/<repo>/issues?state=open&milestone=none&labels=severity:%20<level>&per_page=100" \
        --jq '.[] | select(.pull_request | not) | .number'

The release's milestone has no open issue, and the second command prints nothing for `high` nor for
`medium`: every open issue of those severities is in the release or in a later milestone, by the
maintainer's word.

The cut declares the release it is tagged as, read at the cut where the project's AGENTS.md says its
tree declares it (`git show <sha>:<path>`). A cut that declares another release waits on the commit
that bumps it, as Lunatik's v5.1 did (#1882), and the suite of the next step runs on the cut that
carries it.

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
says, not what its issue's title says: v5.0's first draft worded #1286 from its issue and called
every known issue documented while #1260 was not.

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
`tag_name` included: v5.1's draft, patched with its new `target_commitish` and body alone, came back
named `untagged-…`. The script refuses the draft's tag, so edit `<notes>.json`, and read a moved cut's CI
with `tools/ci-wait.sh`.

The session publishes the draft once the suite and the CI on the cut passed. `release-guard.sh`
refuses a command of the session's that publishes a release, so a project's release takes
`RELEASE_OK=1`, set when the maintainer ordered that release:

    RELEASE_OK=1 gh api -X PATCH repos/<owner>/<repo>/releases/<id> -f tag_name=<tag> -F draft=false -f make_latest=true

A release of the harness, the public one or a private one `HARNESS_JUDGED` names, takes no such mark and
is published through the `release-publish` route of `tools/write.sh`, which runs that write where
`release-guard.sh` passes it, `<write.sh>` the path of it the `permissions.allow` rule names, in the checkout the
session starts in, whichever repository the release is of:

    bash <write.sh> release-publish <owner>/<repo> <id> <tag> <file that holds the token>

A release is not reported delivered while a production instance that its artifacts depend on runs another
commit than the one it pins. The session reads that commit from the instance itself, not from a note,
and brings the instance level, or opens its report with the gap.

The notes go to the maintainer whole, in the message that reports the release. On 2026-11-22 a session
handed him the draft to publish, and he answered "correcao, vc que publica, nao eu".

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

Written only when the maintainer asks, as a prompt he hands on for LinkedIn and for lua-l: its facts
come from the published notes, the README and the repository's own record, each one read, and nowhere
else; it promises nothing to come, as the notes do not, and the lua-l post is plain text under
`[ANN] <the release's name> released`.

