# Additional tools

Each GitHub tool here reads the repository the checkout's `origin` names, and `issues.sh`,
`issue-since.sh`, `issue-packet.sh` and `pr-status.sh` another one `LUNATIK_REPO` names.
A command below that ends with `<token file>` takes there the file that holds the token of `gh`.
`/dev/null` there leaves `gh` its own login.

## ci-wait.sh

Waits until the CI of a commit ends, every workflow run and every check run completed, prints the check
runs with their conclusions, and exits 0 where each passed as `checks/merge-guard.sh` reads a pass (the
merged skill, section 0). A workflow run that started no job fails it too, and a commit with no workflow run
and no check run after six polls exits 3. With `--once` it reads once, prints a run not ended as pending and waits
for nothing.

```sh
bash tools/ci-wait.sh luainkernel/harness 039dbbecfc400e53109a404bd9e4cdb5c71e12be <token file>    # success Convention checks
bash tools/ci-wait.sh --once luainkernel/harness 039dbbecfc400e53109a404bd9e4cdb5c71e12be <token file>
```

## bump.sh

Moves the mount of the checkout it runs in, the harness's or a layer's, to the latest release of what it
mounts, in a worktree of its own, as far as a commit on the branch `bump_<mount>_<tag>` that passed the
project's gate of a move, and prints the push; on a failure it keeps the log and prints the write of the
project's issue. It writes nothing to GitHub. Its header says what it reads and refuses.

```sh
bash harness/tools/bump.sh <token file>
# bump: example/project moves harness from bef08be49 to v0.2.0 on bump_harness_v0.2.0; push it, as a command of its own:
# git -C <checkout> push origin bump_harness_v0.2.0
bash layer/harness/tools/bump.sh <token file>    # behind a layer: moves layer/
bash harness/tools/bump.sh --keep <token file>   # keeps the worktree of a failed move, to fix it by hand
```

## checks-index.sh

Writes the index of `tools/checks.md`: a line for each script of `tools/checks/` and `.claude/hooks/`, under the
event it is a hook of, with the first sentence of its header. Run from the root of the harness, after a script
is added, renamed or removed or the opening of its header changes; `pre-commit` refuses the commit otherwise.

```sh
bash tools/checks-index.sh            # tools/checks.md holds a line for each script
bash tools/checks-index.sh --check    # checks-index: the index of tools/checks.md is not what tools/checks-index.sh writes: run bash tools/checks-index.sh
```

## claude-md.sh

Writes the `CLAUDE.md` of a project that mounts the harness: the imports of the mount's `AGENTS.md`, unless
the project's `omits` key names it, of its `CONVENTIONS.md`, unless its `replaces` key names `conventions`, and
of the project's own `AGENTS.md`, and nothing else. Run from the project's root by the bump of the mount, which stages the file with it; with
`--check`, which `pre-commit` runs, it names a file that is not those imports and exits 1. The file keeps its
blank lines and its comments of a line, as a copyright line. In a project behind a layer the mount is the
harness's path under the layer's.

```sh
bash harness/tools/claude-md.sh            # CLAUDE.md imports harness/AGENTS.md, harness/CONVENTIONS.md and AGENTS.md
bash harness/tools/claude-md.sh --check    # claude-md: CLAUDE.md is not the imports harness/tools/claude-md.sh writes: run bash harness/tools/claude-md.sh
```

## complexity.sh

Prints the `complexity:` label each pull request carries, by the lines it adds: up to 40 `small`, up to
150 `medium`, past that `large`. The maintainer picks what he reviews by it, the small first. With `--set`
it writes that label in place of each other `complexity:` one and names what it replaced, writes nothing
where the pull request carries that one alone, and exits 1 where GitHub does not answer a read or the labels
read back are not that one alone.

```sh
bash tools/complexity.sh 2340 <token file>          # complexity: medium
bash tools/complexity.sh --set 2340 <token file>    # complexity: medium, replacing complexity: small
```

## issues.sh

Reports the issues an epic tracks as GitHub has them: the epic and each issue whose body says it
is part of it, its state, and the pull requests whose body names it, with what each body does to
it. It flags an open issue a merged pull request names, and a merged pull request tied to an issue
in the words `pr-body.sh` reads that closes none.

```sh
bash tools/issues.sh 657 <token file>     # the fsnotify epic and its phases
bash tools/issues.sh 1001 <token file>    # one issue and the pull requests that name it
```

## issue-packet.sh

Prints what a groomer and an implementer read of an issue before they judge it: its body and comments,
what `issue-since.sh` says of it, each file it names as the base has it, each function it names whole where
the base defines it, and the case files, under a `tests/` or a `cases/` directory, that name one of them.
The implement-issue workflow writes it into the run's scratch directory for both agents.

```sh
bash tools/issue-packet.sh 1895 origin/master <token file>    # lib/luaset.c whole, and the luaebpf case that names it
```

## issue-since.sh

Lists the commits master took since an issue was opened that touch the files the issue names, so an
issue the tree answered after it was filed is read as answered before an agent is launched on it. The
implement-issue skill runs it before each launch; the commits are read, not obeyed.

```sh
bash tools/issue-since.sh 2131 <token file>    # names 097d27e13, which added the case the issue asks for
```

## mounts.sh

Lists each repository that mounts the harness or a layer of it, the checkout's own, or the layer's where
the project mounts the harness through one, those the `repos` key of its `.agents/harness.conf` names and
those a line of `HARNESS_MOUNTS` names, an owner alone standing for each repository of it that mounts the
harness or a layer, with the commit its mount points at and how far behind the latest release of what it
mounts it is, and names one that carries no mount: the bumps the propagate skill opens.
It counts the commits of the trunk past that release too, which the next release carries.

```sh
bash harness/tools/mounts.sh <token file>
# mounts: luainkernel/harness's master is ahead of v0.1.0 by 3, which the next release carries
# mounts: luainkernel/lunatik harness at 26f6db9, behind luainkernel/harness's release v0.1.0 by 1
```

## oops.sh

Captures the last kernel oops before a reboot takes it away: the `dmesg` block, the instructions
around the faulting one in the installed module, and the processes left in D state.

```sh
tools/oops.sh > scratch/oops-$(date +%F).txt
```

A saved dump, `journalctl -k -b -1 -o cat` after the reboot where the journal is persistent,
is read the same way: `tools/oops.sh <dump>`.

## prereboot.sh

Saves what a reboot erases into `scratch/reboot-<time>/` of the checkout, for every session on the
host: the last oops, the Lunatik modules loaded with what holds them and the build they came from,
the processes in D state, and the files each session keeps under `/tmp`. The session that asks for
a reboot runs it first.

```sh
bash tools/prereboot.sh
```

## pr-status.sh

Reports the open pull requests as GitHub has them: base and mergeability, commits and unsquashed
fixups, size, CI conclusion and labels. `--ready` keeps the ones reviewed by a workflow, green on
CI, a skipped job aside, with no fixup pending, mergeable, on the default branch, not a draft and
not on hold.

```sh
bash tools/pr-status.sh <token file>            # every open pull request
bash tools/pr-status.sh --ready <token file>    # what a maintainer can pick up
bash tools/pr-status.sh 814 822 <token file>    # these ones
```

## prs-render.sh

Writes the list of the session's pull requests that wait on the maintainer, `prs.txt` in its directory,
from GitHub at each run: what can be read now, what cannot yet and why, and what he approved and waits. The
session writes only `prs-items.txt` beside it, which names its pull requests, in the order to read them, with
a title and what he should know. A run prints on stderr each open pull request of the account that no session's
`prs-items.txt` names, for the session that opened it to add. `tools/checks/prs-reply.sh` holds a reply to the list.
`tools/checks/prs-render-cases.sh` holds what it prints and writes to the file it was proved on.

```sh
bash tools/prs-render.sh /tmp/session-harness <token file>    # writes /tmp/session-harness/prs.txt
```

## release.sh

The steps of the release of a harness, which `.github/workflows/release-call.yml` runs once a tag is pushed:
`gate` passes the version next after the newest release on a commit of master past it, whose newest Checks run and
`agent-review` status passed,
`next` checks that version and that the commit is past the newest release, for `checks/release-guard.sh` where no
workflow runs, `facts` prints as JSON what the notes take from GitHub and `notes` renders them with git-cliff and
`cliff.toml`.
Its header says what each reads and refuses.

```sh
bash tools/release.sh gate v0.2.36 3f51849abd9c44126363734d26b5b1f965962a1c
# release: v0.2.36 may be cut on 3f51849abd9c44126363734d26b5b1f965962a1c
bash tools/release.sh facts 3f51849abd9c44126363734d26b5b1f965962a1c <token file> > facts.json    # or no file, where gh has its login
bash tools/release.sh notes v0.2.36 3f51849abd9c44126363734d26b5b1f965962a1c facts.json    # needs git-cliff on the PATH
```

## release-packet.sh

Makes the reads a release takes before its draft, in one call, writing nothing to GitHub: the previous release's
tag, the CI of the cut as `ci-wait.sh --once` reads it, the commits of the range with their pull requests, their
authors and the `Full Changelog` line. It refuses a tag a release or a ref carries. Given the notes, it writes the
JSON of the draft beside them and prints its path. Its header says what it reads and refuses.

```sh
bash tools/release-packet.sh luainkernel/harness v0.2.32 3011f076509cb109a0abb24dfe38b0c6fa00e30a <token file> notes.md
# previous tag: v0.2.31
# ...
# **Full Changelog**: https://github.com/luainkernel/harness/compare/v0.2.31...v0.2.32
# notes.md.json
```

## resume-run.sh

Makes a workflow run of this checkout resumable from the session that runs it. The Workflow tool resumes
a run with `resumeFromRunId` only from the journal kept under the id of the session that resumes it,
`<project>/<session>/subagents/workflows/<run>/` and `<project>/<session>/workflows/<run>.json` under
`~/.claude/projects`, and a `/clear`, a compaction and a restart each give the session a new id, so a run
stopped before one was refused with "The journal for workflow run ... is not on disk". The script copies
the newest journal of the run and the newest record of its script the sessions of the project directory hold
into the session's own, the session being the `CLAUDE_CODE_SESSION_ID` of the Bash tool's environment and
the project directory the one its transcript sits in, so a run another checkout launched, whose sessions sit
in another project directory, is refused, exit 2, as is one no session kept. Where the session holds
both already it copies and prints nothing. The layout is the one Claude Code 2.1.346 writes on the host
that proved it, which no source of Claude Code confirms. `tools/checks/cases/resume-run.cases` holds its
exits and its copy over the project directories its fixture writes.

```sh
bash tools/resume-run.sh wf_fe988b09-8b6    # resume-run: wf_fe988b09-8b6 copied into the session ..., to resume it with resumeFromRunId
```

## restack.sh

Moves an open pull request, and each one stacked on it, onto the present head of its base, in a worktree of
its own, each branch keeping the commits above the old head of its base. It prints the chain, whether each
patch is the same, the local branches that keep a commit the pushes drop and the pushes, which it does not
make. A conflict stops it and the next run goes on from it. Its header says what it reads and refuses.

```sh
bash tools/restack.sh luainkernel/lunatik 2906 <token file>
bash tools/restack.sh luainkernel/lunatik 2906 2906=<old head> <token file>    # where it cannot read one
```

## retry.sh

Runs a command that reaches the network until it succeeds, a given number of times a given number of
seconds apart, so a CI job outlasts a mirror or a download that stops answering for a few minutes.

```sh
bash tools/retry.sh 5 90 sudo apt-get install -yq sparse
```

## settings.sh

Writes the hooks of a project's `.claude/settings.json` from the headers of the scripts under its
`tools/checks` and `.claude/hooks` and its mount's, those of a layer and of the harness under it where it
mounts the harness through one, a layer's converging copy in place of the harness's and a script of a mount
the `omits` key names left out, each `# <event> (<tools>) hook:` or `adapter`, and then the hooks of each
`.agents/hooks.json` of those trees, a `hooks` object of the settings' own shape for a command no script
declares, one of a mount's that names no script under `"$CLAUDE_PROJECT_DIR"` left to the mount's own checkout.
It sets `CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR` in `env` too, so that a `cd` ends with its shell call. The
other keys of the settings stay. Run from the project's root by the bump of the mount, which stages the settings
with it; with `--check`, which `pre-commit` runs, it names settings that differ and exits 1.
Its header says what it writes.

```sh
bash harness/tools/settings.sh            # .claude/settings.json holds the hooks of harness/ and of the project
bash harness/tools/settings.sh --check    # settings: .claude/settings.json is not what harness/tools/settings.sh writes: run bash harness/tools/settings.sh
bash layer/harness/tools/settings.sh      # behind a layer at layer/: the hooks of the project, of layer/ and of layer/harness/
```

## stale-branches.sh

Lists the branches a merge left on GitHub, in one call, writing nothing: a line for each branch `write.sh
delete-branch` would take, with the number of its pull request and whether it merged or closed, then, as
kept, a branch pushed past the head of its last pull request, one with none, with the date of its last commit, one whose
closed pull request another account opened and one whose name the route does not take. The default branch and
the head or base of an open pull request are left out. Its header says what it reads.

```sh
bash tools/stale-branches.sh luainkernel/lunatik luainkernel/luaebpf <token file>
# luainkernel/lunatik add_mac_getter: #388 merged
# luainkernel/lunatik claude_alloc_order: kept, pushed past the head of #825
```

## decisions-render.sh

Renders the decisions that wait on the maintainer, `decisions.txt` in the directory of the session, from
the items the session keeps in `decisions-items.txt` there: for each decision its question, what it is
about, why it matters, its kind with what reaching the defect takes and who uses the path, why it stopped,
its options in the order they are shown, the recommended one first and lettered `A)`, which `decisions.txt`
shows as `D<n>A)`, and why that one beats each other. The header, the rules above and under each question,
the indent, the wrap at 78 columns, the blank lines between the parts and the options, and the line
`Recomendo D<n>A, porque sobre B ...`, whose ID and letter are the item's, are the script's. An item
that carries `answered: <the answer>` moves, with its answer, to `decisions-respondidas.txt` in the same
directory and out of the items. An item that breaks the layout is named and nothing is written, and so is one
`tools/checks/decision.sh` names, which the script runs over the 🔎 line, the options and the
recommendation it would write, an item no reader read among them. A decision whose reader left an objection
is written with it and with the session's answer, the item's `checked` line, under its recommendation.
It writes `decisions.sum` beside `decisions.txt`, the sums of that file and of its items, which
`tools/checks/session-files.sh` reads to name a `decisions.txt` written by hand.
What the script writes around the items is in Portuguese, or in English where the machine's environment sets
`HARNESS_LANG=en`.
`tools/checks/decisions-render-cases.sh` holds what it prints and writes to the file it was proved on.

```sh
bash tools/decisions-render.sh /tmp/session-harness    # writes /tmp/session-harness/decisions.txt
```

## decision-packet.sh

Gathers what the reader of a decision reads before the decision reaches the maintainer: the item of
`decisions-items.txt` as it stands and what GitHub says of it, in `read/` under the session's directory, and
prints the launch of `decision-read.js`, which runs one `harness-decision-reader` agent a decision. It writes
no packet of a decision that is not due one: a decision is read once, and once more only where its question,
its options or an `over` line changed. The header
of `decision-read.sh` says how the reader's answer is read.

```sh
bash tools/decision-packet.sh /tmp/session-harness D19 ~/lunatik <token file>    # prints the Workflow launch
```

## triage.sh

Names each open issue that lacks its milestone, its parent, its severity, its complexity or the label
`triaged`, then the count, and exits 1 where it names one. An epic needs no parent, and the `exempt` key of
a repository's `.agents/harness.conf` names the labels that need no milestone and no parent. `--packet`
writes what the agents of the triage skill read, `--set` writes the placements a run returned into the
fields that an issue lacks, and `--estimates` reads the cost of each closed issue against its complexity
label. Each form takes the repositories to read, by default the one of the checkout.

```sh
bash tools/triage.sh                                        # untriaged: 0
bash tools/triage.sh --packet scratch/triage owner/a owner/b
bash tools/triage.sh --set placements.json owner/a owner/b
bash tools/usage.sh --issues | bash tools/triage.sh --estimates
```

## usage.sh

Measures where the tokens go, from the transcripts and the run records Claude Code keeps for the
sessions started in the directory it runs in: by kind of run, by role, model and effort, the first
request of each agent type, the requests that wrote the cache again with what each waited on, and the
pull requests the runs opened. It prints sums and counts, never a transcript's text. Beside the tokens it
prints what they weigh in US dollars at the API's prices, from the table at the top of the script, each
request's input, cache write, cache read and output at its model's price, a cache write at the price of
its 5 minutes or its hour where the request carries the split and at the 5 minute price, counted apart,
where it carries the sum only; a model the table leaves out weighs nothing and is named. Given runs, it
prints a line for each first, the one an implement-issue run's hand-back carries. Given `--agents` with
runs, it prints under each run's line a row for each of its agents, with its label, type, models and effort,
requests, tokens by kind and their weight, and whether the last attempt of the run ran it, took its result
from the journal (`replayed`) or paid it again (`lost`), with a total of each where a run holds more than one.
Given `--reviews`, it prints instead the outcome of each review run of the window, whether it returned ready
and how many findings and fixups it had, and their sums by repository and role. Given `--issues`, it
prints instead one tab separated line for each issue that a run of the window names in its args, `github`
and `issue`: the issue, the count of its runs, their tokens and their weight. That cost is of the agents
of the runs, and not of the session that launched them, and `triage.sh --estimates` reads it. Given `--session`, it
prints instead the header of a session's spend: its tokens since the start of the project's week,
its own thread apart from the runs it launched, over the sessions its `/clear`s chain, beside the share of
the week's ceiling and of the week gone, read from the keys `week` and `cap` of `.agents/harness.conf`,
and the week's total at the pace so far, with the weighed figure beside it. `cap` is in millions of tokens
until the project sets `limit`, the weighed dollars the weekly limit equals, read once from the percentage
`/usage` shows against what the script weighs for the same window, and `limit_date`, the day it was read:
`cap` is then the percent of the weekly limit the harness may spend, and the shares are of that limit; a
project with no `limit` gets no share of one, since no local source carries it. The percentage counts the whole
account and a run of the script reads the sessions of the directory it starts in, so what `limit` is read
against is the sum over every directory the account worked in. The header is in Portuguese, or in
English where the machine's environment sets `HARNESS_LANG=en`. Given `--context`, it prints instead what the context of a
request holds, for the sessions and for the agents apart: how much of what the requests read is tool
output, a rule loaded by a path match, the files loaded at the start, the conversation and the rest, which
is the system prompt, the tool definitions and the other attachments. A transcript keeps the total of a
request and not its parts: what the model wrote, the thinking it keeps among it whose text no transcript
holds, is counted by its output tokens as the conversation, and the rest is read from the bytes the lines
of the conversation before the request carry and split in their proportion; over three sessions the
bytes of a token ran from 2.4 to 3.1 between the tenth and the ninetieth percentile of the requests, so a
share is read to within that, and the first request of a transcript is split before the snapshot that
holds its tool definitions. With `--session` it reads that session's
transcripts, over its `/clear`s, in the window of `--since` and `--until` where given. `tools/checks/usage-cases.sh`
holds what it prints over a fixture of transcripts to the tables it was proved on.

```sh
bash tools/usage.sh --since 2026-11-27    # every run and session since that day
bash tools/usage.sh wf_fe988b09-8b6       # a run, its line first
bash tools/usage.sh --agents wf_fe988b09-8b6              # what each agent of the run cost, and in which attempt
bash tools/usage.sh --reviews --since 2026-12-11          # how the reviews of the window went
bash tools/usage.sh --issues --since 2026-12-11           # what each issue cost in the window
bash tools/usage.sh --session "$id"       # the session's spend this week, against the ceiling
bash tools/usage.sh --context --session "$id" --since 2026-12-11   # what its requests read since that day
```

## watchdog.sh

Runs a Lunatik script and stops it if the host loses the connectivity it had before the run,
the loopback or the default route's gateway; a script that cuts the machine off cannot be
stopped by hand afterwards.

```sh
sudo bash tools/watchdog.sh examples/ifquarantine/control
sudo LUNATIK_WATCHDOG_GRACE=10 bash tools/watchdog.sh examples/filter/sni --context=softirq --percpu
sudo bash tools/watchdog.sh examples/echod/daemon spawn  # a script that returns a thread body
```

## worktree.sh

Makes a worktree with its submodules filled, or removes one, each in one call. A name with no slash is
`scratch/wt/<name>` of the main checkout; a path is absolute. `add` prints the path alone, detached at the
ref or on the new branch it is given; `rm` refuses a worktree that holds uncommitted work unless `--force`
follows the name. Its header says what it reads and refuses.

```sh
bash tools/worktree.sh add w2440 origin/master               # <main checkout>/scratch/wt/w2440
bash tools/worktree.sh add fix origin/master fix-leak        # on a new branch
bash tools/worktree.sh rm w2440
# worktree: <main checkout>/scratch/wt/w2440 holds uncommitted work, which --force removes:
# ?? notes.txt
```

## write.sh

Runs a guarded write through its route, the script of that name under `write/`, which runs it where its
guard passes it, under the one `permissions.allow` rule that names `write.sh`; a route it does not list
is refused.

- `agent-review` sets the `agent-review` status `checks/merge-guard.sh` reads on a commit, and only
  where the record of a review passed it: the newest review of it, or of a commit of its tree, that
  `review.js` ran at `high` effort or above returned it ready, or, past the newest such review of its
  pull request, it changes at most 20 lines and a comment names it, or, for a commit a merge put on the
  trunk, the pull request it merged was reviewed so or merged on its proof (the merged skill, sections
  0 and 5).
- `new-files` sets the `new-files` status on the head of a pull request, which `checks/merge-guard.sh`
  asks where the repository says `newfiles=yes`, and only where a run of `new-files.js`, a reader for each
  file it adds, read every one and refused none; with no such run it prints the call that launches one.
- `merge` merges a pull request by rebase, its head named, only where `checks/merge-guard.sh` passes
  the merge from the directory it runs in, which leaves to the project's own rule a merge from a project
  that replaces the merge convention into a repository that replaces it too, and prints GitHub's answer,
  whose `sha` is the commit the merge put on the trunk (the merged skill, sections 0 and 5).
- `delete-branch` deletes a merged branch on GitHub, or the branch of a pull request the posting
  account opened and closed unmerged, and only where its tip is the head the pull request merged or
  closed with and no open pull request has it as its head or its base (the merged skill, section 4).
- `release-publish` publishes a draft release of a judged repository, or of a harness whose Actions starts no
  job, under its tag, made the latest, only where `checks/release-guard.sh` passes the write, and prints the tag
  and the release's page (the release skill, step 5).
- `release-tag` creates the tag that publishes a harness's release, on a commit of master, only where
  the commit holds the Release workflow and `release.sh gate` passes it, and prints the gate's line and the ref
  (the release skill, "A release of a harness").

```sh
bash tools/write.sh agent-review luainkernel/harness 1fdae56 <token file>    # agent-review: 1fdae56ae: review.js: ready, wf_1a941637-11a at high
bash tools/write.sh new-files <owner>/<repo> <N> <token file>    # new-files: <head>: new-files.js: <n> read, none refused, <run>
bash tools/write.sh merge luainkernel/harness 35 d743e120753d332e8be73475bd1119fb9f077f8a <token file>
# {"sha":"81daee218441d11a3140c796004901311f52985e","merged":true,"message":"Pull Request successfully merged"}
bash tools/write.sh delete-branch luainkernel/lunatik checks-held-edit-repo <token file>
# delete-branch: luainkernel/lunatik checks-held-edit-repo deleted at <tip>, the head #2440 merged with
bash tools/write.sh release-publish luainkernel/harness 468060877 v0.1.1 <token file>
# release-guard: the release 468060877 of luainkernel/harness is no draft. ...
bash tools/write.sh release-tag luainkernel/harness v0.2.36 3f51849abd9c44126363734d26b5b1f965962a1c <token file>
# release-tag: GitHub shows no .github/workflows/release.yml at 3f51849abd9c44126363734d26b5b1f965962a1c, whose tag would publish nothing
```

