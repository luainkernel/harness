# Working on a project that mounts the harness

The rules every project that mounts this repository keeps, Lunatik and luaebpf among them, for
contributors and for AI coding assistants working on one. Each project carries its own AGENTS.md
beside this file, which points here: this file holds what binds them all, `CONVENTIONS.md` the
conventions Lunatik and luaebpf share beyond it, which a project imports or keeps its own in place
of, and the project's file what speaks of that project alone, its layout, its build and its kernel
rules. An issue or a pull request named by its number alone, #N, is luainkernel/lunatik's, where the
history of these conventions up to this repository's first commit stays.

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

## The harness in a project

A project mounts this repository as a git submodule, and every path this file, the rules, the skills
and the scripts name under `tools/`, `.agents/` and `.claude/` is the harness's, under that mount;
the project keeps its own checks, rules and skills at the same paths of its own tree. The mount is
the one way in: a copy of the harness's files, in the project's tree or in another harness it
installs, is a pin no bump moves, and `copies.sh` names one that a commit or a pull request records. A lesson
given in a project's session lands in the harness unless it speaks of that project alone, as `unmarked.sh`
and `unlinked.sh` hold (luainkernel/harness#546). What a
shared script reads of the project it reads from the checkout, its `origin`, the branch `origin`'s
HEAD names and where the mount sits, or from the project's `.agents/harness.conf`, whose keys
`tools/checks/project.sh` reads and says what each is for. What the shared workflows do of the project's own, its build, its suite,
its kernel readings and its contract, they do as the project's AGENTS.md asks: a prompt says so in a
clause and restates none of it, as *Skills* says of a prompt, and the host's agent, which loads no
CLAUDE.md, reads that file in its worktree.

## Build, install, test

A worktree named for a task may belong to another session on the same machine. Check
`git worktree list` and the branch a worktree holds before a checkout or a reset there, and never
reset a branch checked out elsewhere. A review, or a build of a branch not your own, runs in a
worktree created for it (`git worktree add`, then `git submodule update --init`) and removed at the
end, with `rm -rf` and `git worktree prune`, since `git worktree remove` refuses a tree with
submodules. Each one left behind carries a build on the disk every session shares, and a build that
stops halfway on a full disk leaves the previous install in place for the suite to measure:
`tools/checks/disk.sh` fails below a free-space threshold and names the largest worktrees. A `git checkout` carries what is
uncommitted onto the new HEAD, where an edit made against the old base reads as a change to the new
one: switch branches in a tree with nothing pending, or read the other branch in a worktree of its
own. `git stash` has no place here at all: the stack belongs to the repository and not to the
worktree, so `stash@{0}` is usually another session's work and the pop that follows spreads its
conflicts over your tree. Set work aside with a commit, and compare two revisions with a worktree or
`git show <ref>:<path>`. A session's scratch worktrees live under `scratch/wt/`, since a
reboot clears `/tmp` and every tree it held.

A change the host does not read, a comment, spacing, a document, is not run at all: the suite would
measure what it measured already. `tools/checks/functional.sh <base>` names the files of a change that the
build, the install or the suite reads, and when it names none the change goes out on the checks alone.

A tree with a conflict pending (`git status` showing `UU`) is not a test subject: a suite run over a
half-applied rebase or cherry-pick measures neither side. Resolve and commit, then build.

### Checks

`tools/checks/` holds the mechanical checks, the harness's here and a project's own in its tree, and
`tools/checks.md` says what each shared one reads, the mistake it is for and the guard it backs.
What a check, a script or a hook can do on the machine is done there, not by a session's tokens each
time, and a session does by hand only what needs judgment: "isso deveria ser uma regra geral nossa.. o
maximo que puder ser automatizado do lado da maquina com checks, scripts, hooks, etc sem gastar tokens,
melhor". The status a session wrote by hand is `tools/status-render.sh`'s since luainkernel/harness#369.

### Skills

`.agents/skills/` packages the recurring workflows — the review of a pull request, its preparation, an
issue implemented through agents, a merge, a release — as agent skills in the open `SKILL.md` format
([agentskills.io](https://agentskills.io)), discovered by any compatible assistant. Each one
defers to this file as the authority and orders the steps; none replaces reading it. A project's own,
its build cycle among them, live in its tree.

How Claude Code reaches the harness, its imports, its hooks and its settings: `tools/checks.md`,
*Claude Code's wiring*. What runs a launch of agents, how much runs at once, a harness issue's severity
and the route of an issue through agents: the implement-issue skill, *Launching agents*, read before a
launch.

Sessions reach one another by message, never by a text the maintainer pastes. A session is
addressed by its `--name` or `/rename`, which `/clear` keeps, so a project's session takes its name;
one on another machine is listed only over Remote Control: `remoteControlAtStartup` turns it on as a
process starts, `/remote-control` after; `/clear` starts none. A message is answered at its `from`,
and a peer missing from ListAgents is looked for among the rows listed before he is asked.

## Rules by path

The rules for a kind of file live in `.agents/rules/`, each opening with the paths it governs, and Claude
Code loads one when a file it reads or edits matches, through `.claude/rules`, which links there. Another
assistant reads the ones whose paths match the files it touches.

## Deciding what to change

The passages that govern the code a change writes: `.agents/rules/code.md`, read before code
is written or judged.

An issue states the need, its contract and the API the maintainer settled, the types, names and calls
a script sees, and leaves the code's inner structure to whoever implements it: a sentence that
prescribes a helper, a loop or a step two functions share is read as the spec, and weighed by no one.

Each deliverable that an epic, a phase of one or a design note plans names the maintainer's words or
the issue that asks for it, quoted, and one that names none is a decision brought to him before it
is a line of the plan. An issue of the plan itself, the epic or one of its phases, is not that
issue: the design notes of the Lua to eBPF compiler made phase 6 compile the SNI parser of
`examples/filter` whole, and phase 5 build strings for it, a goal that only #879 and #880, the
issues of those two phases, asked for, and that the plan carried for two months, until the
maintainer read it: "isso foi um escape grave de dimensao" (#2567).

* A decision taken with the maintainer is not reversed alone. When the investigation that follows points
  the other way, that is a question to bring back, not a conclusion to announce. Bring the finding, say what it would change, and wait.
* A step the session can take it takes. One only the maintainer can, a command the session's
  permissions refuse or his own terminal must run, reaches him as a script the session writes under
  `/tmp` and the one short line that runs it, `! bash /tmp/<name>.sh` in Claude Code: a command spelled
  out in the reply is one he copies by hand, and the terminal wraps it where the copy breaks.
  `tools/checks/handoff.sh` names a reply that hands him one. A write to GitHub is not such a step, nor
  a question: the session posts what its work writes, a body, a review, a comment, an issue, with no
  OK of his on the text, and what an implement-issue run returns, its label, the groomer's `Update:`
  and its issues, as the run returns. He ordered those posted always, "e sempre grave", and every post
  on 2026-11-27, "nao precisa mais me pedir autorizacao para postar". One the auto mode classifier
  refuses takes, in the same turn, a route it passes, a route of `tools/write.sh`, and only that
  script's grant is his, once (`tools/checks/handoff.sh`). `tools/checks/settled.sh` names a decision
  that asks whether to post one.
* A question from the maintainer is answered, and the turn takes no step the question opens: what the
  answer recommends is proposed with its decision, not done; `.claude/hooks/on-prompt.sh` reminds a
  turn that reads a question. A message that ends in a question mark is a question whatever the text
  before it directs: "...; entendido?" asks whether the order was understood, and the turn says what it
  would do and waits for the go. Work already ordered, by him or by a convention, goes on: a question
  about it takes the step it finds ready.
* A session does not stop, kill or interrupt what it started and runs, a workflow, an agent, a suite,
  on its own reading: it asks the maintainer, naming what runs, what it has done, what stopping it
  loses and what goes on if it is left, and waits for his answer. A message of his that it reads as an
  order to stop is confirmed the same way, unless it names the run and says to stop it: "SEMPRE antes
  de interromper algo confirme comigo" (luainkernel/harness#518, `tools/checks/stop-guard.sh`).
* A fact the maintainer states is taken as given and acted on, not verified back: "#736 is merged"
  ends a question rather than opening one, and re-arguing the point it settles spends the exchange
  on what is already decided. A state you assert yourself is the other way round, and *Verify, do not
  assume* governs it: read it before writing it.
* A call the conventions here already settle is made, not escalated: decide it, note it in a line, and
  move on. A question is for a genuine fork — where the answer changes the outcome and no rule,
  precedent, or test resolves it. Asking whether to add a comment the tree's macros never carry spends
  the maintainer on a call this document already made.
* "The tree does it" is a fact about the tree, not a reason. A choice is defended by what it buys and
  what it costs; prevalence says whether it is common, never whether it is right, and a tree can be
  wrong in a hundred places. When the only support for a line is a precedent, say so and judge it
  again.
* A need a consumer states is met first in that consumer's own code, over the API it already holds:
  the tree takes it only where that code cannot meet it, traced, and the shape that changes nothing
  here is the first one weighed, before anything is built or measured. That other embeddings carry an
  answer to the same need makes it common, not this tree's.
* What the work runs on, a host, a lab or a service, is done by the session with the access it holds,
  as far as that access reaches, and it reads what the access reaches, in its memory and the files
  that memory names, before a design or an option plans a third party, a person, a host's administrator
  or a vendor. A text names one only for a step that a tool result of the turn shows the access cannot
  take, and says what failed; an option rejected "because it depends on a third party" stands only with
  that same result. An ask of a third party goes where that party reads it, or reaches the maintainer
  as his step with the channel named: an issue of our own that names no addressee is no ask, and a
  reply that reports it as made reports an ask nobody read. A session recommended that the
  administrator of the test machines revert them through the hypervisor, rejected the other option for
  an interface and a credential "that we do not know today", filed the ask as an issue of its own
  repository and reported it made, holding root on those machines all along: "Erro grosseiro, isso
  deve entrar na fila do harness dos seus erros" (luainkernel/harness#618, `tools/checks/own-access.sh`).

## Patches and commits

In the pr-prep skill's `commits.md`, read before a commit or a push.

## Reviewing your own change

In the pr-prep skill's `commits.md`, read before a change is shown or handed back.

## Before opening a pull request

In the pr-prep skill's `commits.md`, read before a pull request opens.

## Reviewing a pull request

The process is `.agents/skills/review-pr/process.md`, which the review-pr skill opens with.
