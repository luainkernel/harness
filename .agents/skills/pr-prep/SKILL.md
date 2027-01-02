---
name: pr-prep
description: Prepare a branch for a pull request and draft its title and body, and hold an issue's body to its rules. Use when a branch is ready for a PR, when asked for a PR title and description, or before an issue is opened or edited.
---

Run `commits.md`, "Before opening a pull request" (every item), and `conventions.md` where the project
keeps the harness's conventions, and write the pull request's title and body as `body.md` says.
An issue is opened or its body edited as `issues.md` says.
On top of it:

- A finding whose stimulus is out of contract closes as not a defect (`.agents/rules/kernel.md`,
  "Hazards and refusals").
- When the documentation changed, run what the project's AGENTS.md, "Before opening a pull request",
  asks of it, and read its exit status.
- `bash tools/checks/advisory.sh origin/master HEAD`, the heuristic checks of the harness and those the
  project's `.agents/harness.conf` names over the files and the commits of the branch, and
  `bash tools/checks/author-email.sh origin/master..HEAD` over it after any rebase or
  squash, which signs the result with the checkout's own identity.
- After the maintainer's first review, fixups stay unsquashed until he asks (`commits.md`).
- The hand-back names, for each mechanism the change adds, the smaller shape that was considered
  and why it was not taken; a fix whose smaller shape was never written down is not ready.
- A test that skips on a build without the fix, and the message it says `check_dmesg` reads, go
  through the project's `bash tools/checks/test-harness.sh`, where it has one; and the run with the fix absent is made and its
  failure read, not argued from the header.
- The hand-back says of each example the project's `tools/checks/examples-touched.sh` lists whether it ran
  through its own setup and cleanup, only loaded or was not run, and why.
- A new issue, a comment, a label or a new pull request is posted by one launch of `post.js`, beside this
  card, whose header says each argument, and by no command or script of the session's:

        Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/pr-prep/post.js',
              args: {github: '<owner>/<name>', scratch: '<absolute dir>', repo: '<checkout>', mount: '<mount>',
                     kind: '<the kind of the change>', replaces: '<the replaces key>', issues: '<the issues key>',
                     machine: '<how this machine authenticates gh>',
                     writes: [{action: 'pull', title: '<title>', body: '<text>', branch: '<branch>', head: '<sha>'},
                              {action: 'create', title: '<title>', body: '<text>', severity: '<level>'}]}})

  It has a reader with none of the change's history read a pull request's title and body, and an issue's body
  where `issues` names a file, before it posts them. Its `writes` holds what did not land, with why, and the
  session passes those alone again. The hand-back carries the reader's restatement, in `read`, and the branch
  takes each rewrite `unclear` returns, an empty one removing the comment, and writes a `refused` one again from
  the test.

  This launch and the next name the kind of the change in `kind`, a row of the table of the implement-issue skill,
  and `reason` where the review of that row runs on opus; the body of an issue takes neither.

- A body the session edits is read first by the same reader, the `harness-body-reader` agent, which
  `review.js` runs with neither phase:

        Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/review-pr/review.js',
              args: {pr: <N, or 0 before it opens>, branch: '<branch>', head: '<sha>', base: '<sha>',
                     scratch: '<absolute dir>', repo: '<checkout>', mount: '<mount>',
                     github: '<owner>/<name>', body: '<the text>', title: '<the title>',
                     kind: '<the kind of the change>', replaces: '<the replaces key>', reviewer: false, build: false}})

  Post `read.file` once `read.passed`, under the title `read.title` holds; the hand-back carries the
  reader's restatement of the title and of the body.

  Before it is pushed, the branch takes what the run's `unclear` returns, as above.

  `rules`, a list of absolute paths, names the files of rules the reader reads beside `body.md`, as a
  layer's own, and a rule of theirs fails a title or a body as one of the skill does.

  Where the project's `issues` key names a file, its rules for an issue, the body of an issue the session
  edits is read the same way, in a launch of its own:
  `{pr: 0, branch: '<a name for the text>', scratch, repo, mount, github, body: '<the text>',
  issues: '<the issues key>', replaces: '<the replaces key>', reviewer: false, build: false}`. The reader
  reads it once, as an issue, against `issues.md`, that file and those `rules` names, and no writer
  rewrites it: what it fails, the session rewrites and launches again.

