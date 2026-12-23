---
name: pr-prep
description: Prepare a branch for a pull request and draft its title and body. Use when a branch is ready for a PR or when asked for a PR title and description.
---

Run `commits.md`, "Before opening a pull request" (every item), and `conventions.md` where the project
keeps the harness's conventions, and write the pull request's title and body as `body.md` says.
On top of it:

- A fix answers a finding a script using the API as documented reaches; one whose stimulus is a
  script out of contract (AGENTS.md, "Deciding what to change") closes as not a defect instead.
- When the documentation changed, run what the project's AGENTS.md, "Before opening a pull request",
  asks of it, and read its exit status.
- `bash tools/checks/pre-commit` covers the trailing blank line on staged files.
- `bash tools/checks/advisory.sh origin/master HEAD`, the heuristic checks of the harness and those the
  project's `.agents/harness.conf` names over the files and the commits of the branch, and
  `bash tools/checks/author-email.sh origin/master..HEAD` over it after any rebase or
  squash, which signs the result with the checkout's own identity.
- Fixup commits stay unsquashed unless squashing was explicitly requested; the maintainer
  reviews them before they are folded.
- The hand-back names, for each mechanism the change adds, the smaller shape that was considered
  and why it was not taken; a fix whose smaller shape was never written down is not ready.
- A refusal's matrix is the resource's, every route from Lua to the lock or the call it protects,
  found by grepping what acquires it, not the entry point's that showed the hang.
- A test that skips on a build without the fix, and the message it says `check_dmesg` reads, go
  through the project's `bash tools/checks/test-harness.sh`, where it has one; and the run with the fix absent is made and its
  failure read, not argued from the header.
- Every example that uses a binding the change touches is run through its own `setup.sh` and
  `cleanup.sh`, and the hand-back says of each whether it ran, only loaded, or was not run, and why;
  the list is the project's `bash tools/checks/examples-touched.sh` over the changed files, taken on the
  branch's base when the change is written, and the body names each, as `body.md` says.
- A body the session posts, opening a pull request or editing one, is read first by a reader with none
  of the change's history, the `harness-body-reader` agent, which `review.js` runs with neither phase:

        Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/review-pr/review.js',
              args: {pr: <N, or 0 before it opens>, branch: '<branch>', head: '<sha>', base: '<sha>',
                     scratch: '<absolute dir>', repo: '<checkout>', mount: '<mount>',
                     github: '<owner>/<name>', body: '<the text>', title: '<the title>',
                     replaces: '<the replaces key>', reviewer: false, build: false}})

  It restates in one line what the title says changes, from the title alone, and in two lines what
  the pull request does and why, from the title and the body, and names each place it cannot follow,
  quoting the words and the rule. What goes out is `read.file`, once `read.passed`, under the title
  `read.title` holds, and the hand-back carries both restatements. `review-body-guard.sh` refuses the launch
  where `pr-body.sh` or `title.sh` fails its `body` or `title`, as the post would. `pr-body-guard.sh` refuses the session's
  post of a body no reader of its workflow runs, or of another session of the checkout within the last
  day, passed, read from the reader's own transcript, the text as it stands, so a body edited after the
  read is read again; one `review.js` returned ready was read already. A change to this skill or to
  `.agents/agents/harness-body-reader.md` runs the reader's cases again before it merges, as `tools/checks.md`
  says of the reader.

  `rules`, a list of absolute paths, names the files of rules the reader reads beside `body.md`, as a
  layer's own, and a rule of theirs fails a title or a body as one of the skill does.

  Where the project's `issues` key names a file, its rules for an issue, the body of an issue the session
  posts is read the same way, in a launch of its own:
  `{pr: 0, branch: '<a name for the text>', scratch, repo, mount, github, body: '<the text>',
  issues: '<the issues key>', reviewer: false, build: false}`. The reader reads it once, as an issue,
  against that file alone, and no writer rewrites it: what it fails, the session rewrites and launches
  again.
- A push, forced or not, is a command of its own, after the rebase before it is read as finished
  in `git status`; chained after one that stopped on a conflict, it publishes the base as the branch.
- After any force-push, re-read the title and body against the branch as it now stands.
- Once open, the pull request of a project that keeps the `complexity` convention takes its label
  from `bash tools/complexity.sh --set <N>`, run again after a push that changes its size
  (`conventions.md`).
- A pull request on another pull request's branch opens as a draft (`-F draft=true`), which GitHub
  will not merge before its base; `stacked-guard.sh` refuses one that does not.

