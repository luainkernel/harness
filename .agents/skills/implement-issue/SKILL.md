---
name: implement-issue
description: Implement an issue through agents, from the issue to a reviewed pull request. Use when asked to implement an issue with a workflow, or to dispatch an agent to one.
---

AGENTS.md is the authority; `implement.js` beside this card is the workflow that orders the work:

        Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/implement-issue/implement.js',
              args: {issue: <N>, github: '<owner>/<name>', effort: '<effort>', scratch: '<absolute dir>',
                     repo: '<checkout>', mount: '<mount>', notes: '<the session's words>',
                     machine: '<how this machine gets root and gh>'}})

  An issue of a project a workspace mounts beside the harness, one its `projects` key names, is launched
  from the workspace with `repo` the workspace, `project` the project's path in it and `github` the
  project's repository: the agents work in worktrees of the project's repository and the pull request opens
  there.

- The implementer traces the issue, writes the fit and then the smallest shape down before any other, commits and
  pushes what builds as it goes, and drafts the pull request's title and body; it runs nothing on the
  host. Its answer's `smallest`, the shape beside the size of the diff and what each
  mechanism past it buys, goes to the review, and the hand-back of the pull request carries it and its
  `fit`, the rule of the module the change makes hold and what holds each path of the defect's family, with
  the reviewer's own reading, which is not ready while no one shape holds the rule. Its prompt names the rule each step needs and restates none, since every
  agent loads AGENTS.md and the machine's CLAUDE.local.md; what belongs to the machine, a credential or how
  it gets root, stays in the latter, and `machine-leak.sh` keeps it out of the tree.
- Before a launch the session runs `tools/issue-since.sh <N>`, which lists the commits master took since the
  issue was opened that touch the files it names, and reads them against the issue: one a commit already
  answers, the case it says no test covers since added, closes with that commit named, and no agent is
  launched on it. Four issues of the 2026-11-04 batch, each saying a case was missing, reached their
  groomers that way, the cases having landed days after the issues were filed. A groomer's `decline` that
  shows an issue a workflow filed answered, or its premise false, closes it the same way, with the trace
  as its comment and no decision brought to the maintainer, who ordered it so that day.
- The groomer and the implementer open by writing the issue's packet, `tools/issue-packet.sh <N> <base>`,
  into the run's scratch directory and reading it whole: the issue and its comments, what `issue-since.sh`
  says, each file and function the issue names as the base has them, and the case files that name them,
  which an agent gathering them with its own reads pays for on every turn after (luainkernel/harness#509).
  Where gh is absent the agents read the issue by curl, as before; `args.packet` names another script, by
  its absolute path, as review.js's `args.packet` does.
- A launch takes its place under the bound *Launching agents*, below, sets on what a session runs at once,
  where the host's load is the first figure `uptime` prints, which counts what every session runs
  there, and its CPUs those `nproc` counts. Past the bound the launch waits for a run to return, and
  the reply names it as queued. A stop of a run that can still finish takes the reading its agents had
  not yet written down, and the relaunch pays for it again. On 2026-12-04 a
  dozen workflows and several gates of one session took a shared host's load to 60 and 70, cases timed
  out and read as failures of the branches under test, gates ran three times over, and the session
  proposed stopping runs to relaunch them; the maintainer asked "pq vc ta rodando tanta issue em
  paralelo?", "temos que ter um limite do que fazer em paralelo", and of the stop, "nao vamos perder
  trabalho.. vamos aguardar". Run two at a time, and the gates one at a time at a low load, the same
  queue passed every gate on its first run (luainkernel/harness#301).
- Before launching an issue that moves a consumer from a copy of the harness to its mount, the session lists
  the harness commits between the one the copy was taken from and the one the mount pins, with
  `git diff --stat` over them. Where the move carries commits the consumer never ran, the bump of the copy to
  the mount's commit is launched first, alone, and the move after it changes paths alone. A move launched as
  a change of paths carried 95 harness commits, 6.6k lines, which the consumer's suites met all at once
  (2026-12-03).
- `notes` carries what only the session knows: what the maintainer asked for, what was already traced,
  what the issue leaves out. A rule pasted there is a copy of AGENTS.md its next change does not reach.
  A shape of the API the session settled after filing goes into the issue, under an `Update:` line, before the
  launch, and the notes never restate it: the implementer reads both, and where they differ the review
  hands the difference back as a decision.
- `replaces` is the `replaces` key of the project's `.agents/harness.conf` as it spells it, which the
  session copies from it, since the workflow reads no file: where it names `smallest` the review keeps a
  mechanism past the smallest shape with no source, `complexity` the pull request takes no
  `complexity:` label, and `mechanism` nothing keeps the harness apart from the code or splits a change
  in two, as CONVENTIONS.md asks only of a project that keeps it. A project whose key names none, the
  harness's own checkout among them, passes none and keeps every convention.
- `effort` has no default: an agent that names none runs at the session's default (*Launching agents*, below).
- `agents` gives each agent its own model and effort, `{model, effort}` under `groom`, `implement`, `fix`,
  `review`, `build` and `github`. What it leaves out takes `model` and `effort`, the fix the implementer's,
  and the host's and GitHub's agents their definitions, sonnet, since they run and post and judge nothing.
  The verifier runs on opus at high, whatever the launch names.
- A launch that names no profile takes the row of its change as `effort` and `agents`, the groomer's cell
  where the launch runs one: a change to a binding, the core or the compiler takes the second row, its
  tests and documents included, unless its issue is labelled `severity: low`, and a change to the harness
  the third, whatever its label, which `implement.js` runs with no profile named. xhigh is what a launch
  names for one issue:

  | The change | groom | implement | review |
  |---|---|---|---|
  | tests, documents, or an issue labelled `severity: low` | opus, high | opus, high | opus, high |
  | a binding, the core, the compiler | fable, high | opus, high | fable, high |
  | the harness | none | sonnet, high | none, but for what `gh_proved` holds, below |

  An implementer on opus at xhigh averaged 109 requests over a mean context of 232k tokens, one at high
  34 over 115k, in the four weeks luainkernel/harness#6 measured, where the launches took xhigh for the
  harder issues: the table stands once the first ten runs under it are read with `tools/usage.sh`
  against those figures, beside the pull requests merged, the maintainer's comments on each and the
  review's fixups.
- An issue of the harness whose change applies a rule the tree holds to the spellings its cases pin, a
  guard or the parser reading what it missed, runs its implementer and its fix on sonnet at high, and one
  that needs a design, a contract no case pins or more than one mechanism on opus: over
  luainkernel/harness#207, #210 and #212 sonnet took 20 to 40% more requests than opus over #202 and #203,
  at about half the price a token, against the weekly limit the models share (D276). Which of the two an
  issue is the maintainer confirms before it launches on opus, "tem que ser confirmado antes de disparar
  o opus" (D702, 2026-12-20): the session read luainkernel/harness#516 as a design and launched it on
  opus at high alone.
- An issue of the harness launched whole, `inline: false`, names in `build` the run of its own checks, each step
  `.github/workflows/checks.yml` runs, `tools/checks/cases.sh` among them, over the branch against its
  base, so the run carries a mechanical proof, and with no groomer unless the issue carries a design
  nobody settled. It launches with `reviewer: false` too, unless `gh_proved` of `tools/checks/commands.sh`
  holds its change to a review, as CONVENTIONS.md, *Patches and commits*, routes its merge: a guard's
  change with its own cases, and the parser's or `project.sh`'s with any, merge on their proof. A change
  held in some of its files alone is split: those go in a pull request of their own, the only one a reviewer
  reads, and the rest merges on its proof, since luainkernel/harness#736 sent a reviewer 170 files for 12
  lines of two (D747 A, 2026-12-22); `review-body-guard.sh` refuses a launch of `review.js` over a change not
  split so. Its
  pull request opens on the build and the reader, without the `workflow-reviewed` label, and `merge-guard.sh`
  refuses the merge of one whose change reached such a file after all until `review.js` passes it.
- An issue of the harness runs `inline: true` where the launch names no `inline`, on sonnet at high where it
  names no model or effort: the session reads its diff, runs its gates and its reader, and opens and merges its
  pull request itself, through the land workflow (luainkernel/harness#494). Each launch named the three until
  2026-12-22, while the table above gave the harness opus and a reviewer. Another model or effort, a groomer or
  a reviewer is refused unless the launch gives the maintainer's words for it in `confirmed`. The run is the implementer alone: it
  traces the issue, writes the smallest shape down, commits and pushes as it does without `inline`, and returns its answer, the branch, the head it
  pushed, the title and the body it drafted, its `smallest` and its `fit`, with no groomer, review, build,
  pull request or filing, so that no session writes a script of its own per issue with the worktree, the
  commit's author and the push spelled again. Every other argument keeps its meaning, `agents.implement` and
  `ceiling` among them, and a launch that names `agents.groom`, `agents.review` or `agents.build` beside it is
  refused, since none of them runs.
- `ceiling` holds the implementer, a fix and the reviewer to that many tokens of context, and a launch
  names one only to bound a run it expects to outgrow its window, since none is set by default (D272):
  past it `tools/checks/ceiling-guard.sh` leaves the agent only its answer and the calls that write its
  checkpoint, commit and push, and the run launches the same prompt again, for an agent that reads the
  checkpoint first, once and then after each relaunch that pushed a commit (D265, D266). The 120000 of
  D245 rested on a simulation made before any relaunch was measured. Over 25 relaunches from
  2026-12-03, each reoriented in 17 requests and restarted at 66% of the ceiling, and
  `bash tools/usage.sh --ceiling 8 40 --since 2026-12-03`, which reads both from them, gave the
  implementer -18.5M tokens net at 120k and +0.8M at 150k, and the reviewer -6.8M and -0.2M; no agent
  reached 200k.
- A groomer runs only when `agents.groom` names one. An issue is a request, and the groomer asks whether it
  should be done before anyone builds it: it weighs the issue's merit and its approach against the smallest
  shape, and its verdict either settles the API in the issue under `Update:` and lets the implementer
  start (`implement`), or stops the run with another shape for the maintainer to decide on (`reshape`) or
  the reason to build nothing (`decline`). The implementer reads the settled API in its prompt, and the
  session appends it to the issue with the run's other writes. A shape that meets a
  requirement of the issue in part, or otherwise than its words, is a `reshape`: what an issue asks is
  narrowed by the maintainer, and an `Update:` that narrows it in passing reads to the issue's author as
  the requirement met.
- The groomer judges merit before it builds or measures anything: who has the need, read in the tree and in
  the consumers the project's AGENTS.md or the launch's `notes` name, where they name any, and whether that
  consumer's own code, over the API it already holds, meets it, which is a `decline` (AGENTS.md, *Deciding
  what to change*); its answer's `consumer` says so, and a project that names none has its merit judged from
  the tree and the issue.
  That nobody uses a route sets the priority of a limit it carries, never whether the limit is
  documented or whether its issue stays open: "nao usarmos nao eh merito para nao documentar ou nao
  manter em backlog, eh merito apenas para nao priorizarmos". A limit whose premise stands is no
  `decline`: it is written where the API states its contract, the clause among the groomer's shapes,
  and its issue waits in the backlog; a close is for a premise that does not stand. The groomer of
  luainkernel/luaebpf#8, a `__le16`, `__le32` or `__le64` member read in kernel order on a big-endian
  kernel, found it standing and recommended a close, since no host, test or consumer reads such a
  member, and the maintainer had the limit written in `bpf.vmlinux.layout`'s doc instead. The
  session brings a `reshape` with the merit first and, among the options of its decision, the shape that
  changes nothing in this tree whenever the groomer weighed one. #2442's groomer measured the VM for three
  hours, the session brought two decisions on how to build the bound, and the maintainer asked twice what
  the core bought before the issue closed for the embedding's own Lua to do.
- The groomer says, beside each clause of the contract its `Update:` carries, what the clause buys: one that
  only preserves behaviour that stands, or serves only a test fixture, is a decision with its cost among the
  groomer's shapes, a `reshape`, and not a clause a session takes as settled
  (`.agents/rules/shape.md`, *A clause of a contract*). The session that inherits a groomed contract asks the
  same before it recommends: luainkernel/luaebpf#78's groomed clause entered D715 with no word of what it
  bought, and the recommendation kept it.
- A change the pr-prep skill's `conventions.md` splits into two pull requests runs twice on its issue: the
  groomer's `Update:` says so, the first run's implementer commits the first part alone under `#N, which it
  does not close`, and the session launches the second with `base` the first's branch and `notes` naming
  the second part, which the first's notes give; the first review's `differs` on that part is the second
  run's, not a decision.
- `github` has no default: the run reads the issue there and opens the pull request there, and a default
  would write one project's run to the other's tracker. `mount` is where the checkout mounts the harness,
  whose `review.js` the run reads, and under which the prompts name its scripts. `trunk`, default
  `master`, is the branch that repository merges into: the work starts from it and the pull request opens
  on it, unless `base` names another, on which it opens as a draft.
- Each phase does what the project's AGENTS.md asks of its step, the build, the suite, the kernel
  readings and the contract: its prompt says so in a clause and restates none of it, since the groomer,
  the implementer, the fix, the reviewer and the verifier load that file, and the review's build, whose
  agent loads no CLAUDE.md, reads it in its worktree. The groomer runs as `harness-groomer`, the
  implementer and the fix as `harness-implementer`, and the reviewer and the verifier as
  `harness-reviewer`, which `.agents/agents/` defines with the tools their roles use, the Skill tool not
  among them, so a prompt names a skill by its file; each project links the three under `.claude/agents/`.
- `repo` has no default either: the review is read from it when the implementer is done, and a relative
  path then resolves against the session's directory, which may be a worktree removed since or one on
  another branch. #1538's review did not run, its script not found under a worktree the session had removed.
  The implementer and the fix are told it is not theirs to remove.
  The Workflow tool refuses a nested `scriptPath` the session cannot read, and only the nested call says so,
  so a run that reviews calls `review.js` with no arguments before its first agent: `review.js` refuses that
  call before it launches one, and any other error refuses the run, naming the path. A run that passes logs
  `review-pr failed: ... args.github is required`, which is that call answered and no failure. The run on
  luainkernel/luaebpf#121, whose `repo` lay outside the session's directories, spent its implementer's 339k
  tokens before the review was refused (luainkernel/harness#610).
  A run that opens no pull request says why in its result's `why`, a review that did not run among the
  reasons.
- The review is `review.js` of the review-pr skill, run nested over the branch before any pull request
  exists, so a review runs one way whoever launches it. Its build phase is the change's one run of the
  suite and of the examples it touches, in the `harness-host` agent or the one `agents.build.type`
  names, after the reviewer's fixups; where
  `tools/checks/functional.sh` names no file of that tip against the branch's base it runs nothing, and
  the pull request opens on the checks, saying so of each example: a sentence of a guide page on #2231
  went through a whole suite. A failure
  goes to a fix agent with the implementer's checkpoint, and the build runs again, twice at most; the
  fix is not reviewed again, which the hand-back says. A build that fails runs once more at the branch's
  base, a later build compares with that run and does not repeat it, and a fix is handed only the failures
  the base does not have: one whose every failure is the base's gets no fix, and the session reads it. The build answers the kernel it ran on and the line
  the suite printed for each case the implementer names as the change's, and the body names a case that
  skipped there: a skip counts as a pass in the totals, and a reader of #2378 asked which of its cases
  had run and which had skipped, which no part of the run had recorded.
- The review holds the final diff to each requirement the issue states and each point the groomer's
  `Update:` settles, which it is handed, since the session appends it only once the run returns, and
  answers each `met`, with the case that fails without it, or `differs`. The run logs how many differ,
  the review's `requirements` carries each, and the session brings each back to the maintainer as a
  decision before the merge, whose outcome the issue takes under `Update:`: #2378 and #2360 opened
  meeting requirements of #2369 and #2341 otherwise than their words, or in part, which nobody had
  decided until a reader of the two asked.
- The implementer writes, for each test the change adds or changes, the defect it is for as a patch,
  and the build plants each once the suite passed, in a call of its own that the project's
  `crash-guard.sh`, where it has one, reads,
  runs the test's suite and reverts it. The hand-back carries the cases each defect failed; one that
  left its cases passing is a test that does not discriminate, which the session brings back before
  the merge, and one whose patch did not apply is stale, neither of the two: the reviewer, after its
  fixups, and a fix, after its push, write again each patch that no longer applies over the head they
  leave. A defect that removes a crash guard is not written, since its test rests on the message
  it asserts. A requirement the issue states takes a defect that breaks it, not only the mechanism a
  test covers: #2378's case for "nothing on the hook's path sleeps" read no line a sleep prints, and a
  `might_sleep()` planted on that path would have left it passing.
- The pull request opens, in the `harness-github` agent, only on a head that passed with every example
  the change touches run, or loaded where the host cannot drive it, or none where the build ran nothing,
  and on a review that kept no mechanism
  past the smallest shape without its source where the project keeps that convention, and takes the `workflow-reviewed` label from the session where its reviewer ran. Its title and
  its body are the implementer's as the reviewer corrected them against the final diff and a reader with none of the
  change's history passed them, rewritten on its problems where it failed them, the body saying of what it claims of the
  examples and the host did not show, an example only loaded, a mode or a query not run, what the build
  said: each build reads that body against what it ran and answers each such claim as `unmet`. The body
  is drafted before either reads the branch, and #1948 and #1958 opened claiming what the review and the
  build had found untrue, #2255 a `--percpu` run its build had not made. What the build adds goes into the
  body before the reader reads it again, `review.js` with neither phase, and the agent that opens the pull
  request posts the file the reader left, as it stands: `pr-body-guard.sh` holds an agent's post to a
  reader's pass as it holds the session's (#2543). A run that did not pass returns its branch and its last
  build for the session to read.
- `machine` says how this machine gets root and authenticates gh, copied by the session from its
  CLAUDE.local.md: the host's and GitHub's agents load no CLAUDE.md, which keeps the instructions they
  start with to what their job reads, so the prompt is where they learn it.
- Where a push from an agent is refused (`push: false`), the implementer leaves its commits on the
  branch and no review runs: the session pushes, and launches `review.js` over the branch.
- Where gh is absent (`gh: false`), the agents read GitHub through curl and write nothing to it, since no
  guard reads a write through curl: the implementer opens no pull request, and the filing stage leaves
  every entry `unfiled` for the session.
- Before the filing, the verifier reads the premise of each entry of
  `findings_left` in the tree the run leaves, as the project builds it and as the project's AGENTS.md asks:
  one the tree shows false is filed nowhere and comes back as `refuted`, with the line that refutes it,
  which the hand-back carries. #2556 was filed on how upstream Lua converts a float, a value the kernel's
  Lua cannot hold, and its run closed it unbuilt.
- The last stage prepares `findings_left`, what the implementer, the review, each fix and each build run
  again after one leave, as issues: an entry
  opens an issue with its `severity:` label, or goes under an `Update:` line into the open issue it
  names as its home or reports again, never the one the pull request closes, which closes with it: one
  that belongs there opens an issue of its own, and one appended there anyway comes back as `unfiled`.
  Nothing goes to a pull request, and a skip, `skip` in `prepared`, is what the branch fixed after the
  entry was written, a review's commit or a fix's, or a host failure a fix read as fixed by an open pull
  request. What it neither prepared nor skipped comes back as `unfiled`, and the hand-back carries the
  three, since a wrong skip is a finding no issue holds. An entry quotes the contract its severity was
  read against, which the issue carries as a `Contract:` line.
- The run's agents write nothing to GitHub but the pull request: the auto mode classifier refuses a
  workflow agent's write ("External System Writes"), as it refused every label and every groomer's
  `Update:` of #2234's, #2238's and #2240's runs. The run returns `writes`, which the session posts in
  order as soon as it returns, without asking (AGENTS.md, *Deciding what to change*), each read back
  from GitHub: `label`, the `workflow-reviewed` label on the
  pull request, and the `complexity:` label `bash tools/complexity.sh --set <N>` writes where the project
  keeps that convention; `append`, a blank line and the text or the file after the issue's body as GitHub has it
  then, and for an entry the higher of the issue's severity label and the entry's; `create`, an issue with
  the title, the file as its body and `severity: <severity>`, posted with `-R <repository>` of the layer that
  holds the file where it is about a file under a harness mount, which `pr-body-guard.sh` refuses to post to
  the project; `comment`, the text as a comment on the pull
  request, each requirement the review held it to with its verdict, the matrix and the line each case of
  the change printed with the kernel it ran on: the pull request's reader, the issue's author among them,
  reads none of it in the hand-back, and a reader of #2378 asked for the matrix #2369 had asked for.
- The session watches a run with `tools/workflow-watch.sh <run id>` as a Monitor's command, which names
  the agent a quiet run waits on and the last entry of its log. A dead run is resumed as the review-pr
  card says, from `journal.jsonl` and `resumeFromRunId`, after `bash tools/resume-run.sh <run id>`; the
  implementer's checkpoint is
  `<scratch>/issue-<name>-<N>/IMPLEMENT.md`, and the review's its own.
- As the run returns, the session runs `tools/usage.sh` in the directory it started in, over the run's id
  and those of the runs it resumed, and the hand-back carries the lines the tool prints first, one a run,
  its agents, requests and tokens by kind and the pull request it opened: what a change of the harness
  saves is read in those lines.

## Launching agents

What runs a launch and how much of it runs at once.

An agent that works on this tree runs through the Workflow tool, whose `agent()` takes the model and
the reasoning effort, and the maintainer's opt-in to workflows stands here: the Agent tool takes a
model and no effort, so what it launches runs at the default effort whatever was asked. `agent-guard.sh` and `workflow-effort-guard.sh`,
wired before those two tools, hold it. An agent a running workflow waits on is not messaged: the
message resumes a copy of it from its transcript, which runs beside the original in its worktree and on
the host.
`send-guard.sh`, wired before SendMessage, refuses one whose run's journal holds no result for it; what
its report asks for is done outside it, on the host or in an issue, or by stopping the workflow and
relaunching it with notes, but a run that can still finish is waited on. A session runs at most two
workflows and one gate or suite on the host at once, launching none while the host's load is past
its CPUs.

That bound is the host's, and changes no order the maintainer gave: an item he put first is launched
first, and waits at its gate, not in the queue. A limit the session sets itself is written as its own in
the queue, the commitments and the hand-off, and an order of his by his words, quoted: on 2026-12-22 a
session read "one gate at a time" as one item of a repository at a time, noted it as his order, and gave
the places it freed to the queue he had put behind, and he asked "nao entendi pq vc contrariou minha
orientacao de prioridade". A priority he names covers the issues that his words or his planning name, or
the work they serve: an issue is no priority because a milestone holds it, and one his words leave out
waits as a question and is not launched.

A fact that makes a measure or a suite unable to show what it claims, a condition it does not exercise, a
mechanism its traffic bypasses, is fixed or brought to the maintainer before the host or a lab runs one
more cell. The agent that runs it ends its own run there and returns the fact. A session that finds it
while the run goes on launches no further cell and asks him in the same turn whether to stop the run, with
the fact and what each choice costs (`stop-guard.sh`), and it reads a run's checkpoint before the step that
a point of it would void: a benchmark once ran for hours after its own agent had written down that it
measured nothing.

A harness issue's severity is its cost to a project: `high`, a block
with no way around; `medium`, a manual step each time; `low`, met by no run or only by
a deliberate spelling. A high one, one the maintainer names, alone or in a queue he orders done, or
one whose change governs the code the agents write, a rule of `.agents/rules/` for code or the check that holds it, takes the first
place the bound frees, ahead of the queue, and no run that can still finish is stopped to make it
one; of the rest, at most five implement-issue runs of the harness open a pull request a week. Of a
rule for code the maintainer said, on 2026-12-21: "esse tipo de questao entra em fasttrack pq
impacta a geracao de codigo". A finding a review
leaves is filed, not launched. The maintainer, on 2026-12-05: "temos que estabelecer um ponto de corte
para as melhorias de harness.. ja gastamos MT tokens soh com isso nessa semana". On 2026-12-10 a
session stopped a running implement to launch an issue another session had raised to high, then
stopped that one when he set it back to medium, and he said of it: "O pior erro foi interromper o
trabalho no meio desperdiçando o que já tinha sido gasto".

A lesson whose fix is small, a passage, cases or a guard of about 100 lines, is none of those runs: the
session that learned it writes it in the turn that learned it, in the layer that owns it, while it still
holds the evidence, and a larger one is an issue of the queue. A lesson kept in a session's memory or in
a file of one machine reaches nobody else: it acts once it landed and the mount moved.

An issue goes to agents through the implement-issue skill's workflow: a groomer, when the launch names
one, first judges whether and how the issue is to be done, an implementer commits the
change, review-pr's workflow runs over the branch nested, so a review runs one way whoever launches it,
and its build is the one run on the host, in an agent of its own, before the pull request opens; so
does a shape a review proposes, and `implement-guard.sh` refuses a commit of code in the session's
own thread that is not a fixup. An
agent's context is paid for on every turn it takes, so the work that only waits on the host, or only
writes to GitHub, runs in agents `.agents/agents/` defines that load no CLAUDE.md and run on a
smaller model, and a pull request body is read in one that loads none so that it knows nothing of the
change. The implementer's prompt names the rule a step needs and restates
none: every agent loads `AGENTS.md`, and a rule pasted into a prompt is a copy the next change here
does not reach.

