# Working on a project that mounts the harness

The rules every project that mounts this repository keeps, Lunatik and luaebpf among them, for
contributors and for AI coding assistants working on one. Each project carries its own AGENTS.md
beside this file, which points here: this file holds what binds them all, `CONVENTIONS.md` the
conventions Lunatik and luaebpf share beyond it, which a project imports or keeps its own in place
of, and the project's file what speaks of that project alone, its layout, its build and its kernel
rules.

Lunatik runs Lua inside the Linux kernel, and luaebpf compiles Lua to eBPF for it, on a host other
sessions share. A mistake in the kernel does not raise an exception, it panics the machine. One rule
follows from that and outranks everything else in this document:

**Verify, do not assume.** How the kernel behaves is read in its source, not inferred from a
measurement: which CPU a hook runs on is answered by `NF_HOOK`'s callers, and a run on one host
confirms that reading, it does not replace it. Before using a kernel API, read its declaration in
`/usr/src/linux-headers-$(uname -r)/include` and confirm it is exported in `Module.symvers`. A
kernel interface read at runtime rather than linked — a `/sys` or `/proc` path and the format it
returns, the `/dev/lunatik` protocol — is held to the same rule: confirm it against the source
across the supported kernel range (6.6 and later), not from the one kernel you happen to run.
Signatures and formats change between releases. If you have not checked, say so instead of
asserting.

What a text says is not checked either. What an issue, a body or a run's report says that code does, and
a cost a reply weighs against an option, are read at their source in the turn, the code, a probe or the
machine, or are said as unchecked and tip nothing. A cost read on one platform is weighed on each the
project supports. A failure is traced first through the code the session wrote, and one reported from
another build through that build's configuration. A log, a timeline or a quotation is extracted from its
source by a tool, never rebuilt from memory.

## The harness in a project

A project mounts this repository as a git submodule, and every path this file, the rules, the skills
and the scripts name under `tools/`, `.agents/` and `.claude/` is the harness's, under that mount;
the project keeps its own checks, rules and skills at the same paths of its own tree, and no copy of one
of the harness's. A lesson given in a project's session lands in the harness unless it speaks of that
project alone, and `.agents/rules/placement.md` says where each change goes. What a shared script reads of
the project, the header of `tools/checks/project.sh` says, and what the shared workflows do of the
project's own, its build, its suite, its kernel readings and its contract, they do as the project's
AGENTS.md asks.

## Build, install, test

A worktree named for a task may belong to another session on the same machine: read `git worktree list`
before a checkout or a reset there, and never reset a branch checked out elsewhere. A review, or a build of
a branch not your own, runs in a worktree `tools/worktree.sh add` makes for it and `tools/worktree.sh rm`
removes at the end: each one left behind carries a build, and on a full disk the suite measures the
previous install. Set work aside with a commit, never with `git stash`, and compare two revisions with a
worktree or `git show <ref>:<path>`. A session's scratch worktrees live under `scratch/wt/`, since a reboot
clears `/tmp` and every tree it held.

A change the host does not read, a comment, spacing, a document, is not run at all: the suite would
measure what it measured already. `tools/checks/functional.sh <base>` names the files of a change that the
build, the install or the suite reads, and when it names none the change goes out on the checks alone.

### Checks

`tools/checks/` holds the mechanical checks, the harness's here and a project's own in its tree, and
`tools/checks.md` lists the shared ones. What a check, a script or a hook can do on the machine is done
there, not by a session's tokens each time, and a session does by hand only what needs judgment.

### Skills

The recurring workflows are the skills of `.agents/skills/`, and a project's own, its build cycle among
them, live in its tree.

How Claude Code reaches the harness, its imports, its hooks and its settings: `tools/checks.md`,
*Claude Code's wiring*. What runs a launch of agents, how much runs at once, a harness issue's severity
and the route of an issue through agents: the implement-issue skill, *Launching agents*, read before a
launch.

Sessions reach one another by message, never by a text the maintainer pastes. A finding, a request or a
hand-off is an issue of the repository that owns the work, or a comment on the one that covers it, which
the message names: who takes it assigns it and comments `taken`, its pull request closes it, and the
sender reads its state there. A message is answered at its `from`.

## Rules by path

The rules for a kind of file live in `.agents/rules/`, each opening with the paths it governs. Claude Code
loads one when a file it reads or edits matches, and another assistant reads the ones whose paths match the
files it touches.

## Deciding what to change

The passages that govern the code a change writes: `.agents/rules/code.md`, read before code
is written or judged.

An issue states the need, its contract and the API the maintainer settled, the types, names and calls
a script sees, and leaves the code's inner structure to whoever implements it: a sentence that
prescribes a helper, a loop or a step two functions share is read as the spec, and weighed by no one.

Each deliverable that an epic, a phase of one or a design note plans names the maintainer's words or
the issue that asks for it, quoted, and one that names none is a decision brought to him before it
is a line of the plan. An issue of the plan itself, the epic or one of its phases, is not that issue.

* A decision taken with the maintainer is not reversed alone. When the investigation that follows points
  the other way, that is a question to bring back, not a conclusion to announce. Bring the finding, say what it would change, and wait.
* A step the session can take it takes, and a write to GitHub is one: it posts what its work writes, a body,
  a review, a comment, an issue, with no OK of the maintainer's on the text. A step only he can take, a
  command the session's permissions refuse or his own terminal must run, reaches him as a script under
  `/tmp` and the one short line that runs it, `! bash /tmp/<name>.sh` in Claude Code. A write the auto mode
  classifier refuses goes, in the same turn, through a route of `tools/write.sh`. A third party is planned
  only where a tool result shows that the session's own access cannot do it.
* What waits on him is written with his words that give it to him, and holds no other item. A step of
  his that activates a merged change heads each reply, with what stays off, until a tool result shows it
  done; anything else is named once, and again only when it changed or stops work, never once he has it
  in hand.
* A reply is in the language he writes in, and GitHub's text and a commit in English. A short question
  gets its answer first, in plain words and a few lines, with no code, path or number he does not act on.
  A time is in his time zone, labelled, and an estimate of time rests on the pace of merged work of its
  kind, read in the turn, the waits apart. What he asks for is handed over in the reply that reports it,
  in the form his other documents take, whoever owns a broader version of it.
* A question from the maintainer is answered, and the turn takes no step the question opens: what the
  answer recommends is proposed, not done. A message that ends in a question mark is a question whatever
  the text before it directs, and work already ordered goes on.
* A reply says what each `#N` is, another repository's as `owner/repo#N`.
* A session does not stop what it started and runs, a workflow, an agent, a suite, on its own reading: it
  asks the maintainer, and waits for his answer (`tools/checks/stop-guard.sh`).
* A fact the maintainer states is taken as given and acted on, not verified back. A state you assert
  yourself falls under *Verify, do not assume*: read it before writing it. A limit a summary gives as his
  without his words or their source is the session's own.
* A call the conventions here already settle is made, not escalated: decide it, note it in a line, and
  move on. A question is for a genuine fork — where the answer changes the outcome and no rule,
  precedent, or test resolves it.
* "The tree does it" is a fact about the tree, not a reason. A choice is defended by what it buys and
  what it costs; prevalence says whether it is common, never whether it is right, and a tree can be
  wrong in a hundred places. When the only support for a line is a precedent, say so and judge it
  again.
* A need a consumer states is met first in that consumer's own code, over the API it already holds:
  the tree takes it only where that code cannot meet it, traced, and the shape that changes nothing
  here is the first one weighed, before anything is built or measured. That other embeddings carry an
  answer to the same need makes it common, not this tree's.

## Patches and commits

In the pr-prep skill's `commits.md`, read before a commit or a push, before a change is shown or handed
back and before a pull request opens.

## Reviewing a pull request

The process is `.agents/skills/review-pr/process.md`, which the review-pr skill opens with.
