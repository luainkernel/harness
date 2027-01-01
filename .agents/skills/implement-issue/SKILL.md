---
name: implement-issue
description: Implement an issue through agents, from the issue to a reviewed pull request. Use when asked to implement an issue with a workflow, or to dispatch an agent to one.
---

AGENTS.md is the authority; `implement.js` beside this card is the workflow that orders the work:

        Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/implement-issue/implement.js',
              args: {issue: <N>, github: '<owner>/<name>', kind: '<kind>', scratch: '<absolute dir>',
                     repo: '<checkout>', mount: '<mount>', notes: '<the session's words>',
                     machine: '<how this machine gets root and gh>'}})

  An issue of a project a workspace mounts beside the harness, one its `projects` key names, is launched
  from the workspace with `repo` the workspace, `project` the project's path in it and `github` the
  project's repository: the agents work in worktrees of the project's repository and the pull request opens
  there.

- The hand-back of the pull request carries the implementer's `smallest` and `fit`, with the reviewer's
  reading of the fit. What belongs to the machine, a credential or how it gets root, stays in its
  CLAUDE.local.md, and `machine-leak.sh` keeps it out of the tree.
- Before a launch the session runs `tools/issue-since.sh <N>`, which lists the commits master took since the
  issue was opened that touch the files it names, and reads them against the issue. An issue a commit already
  answers closes with that commit named, and no agent is launched on it; one a workflow filed that a
  groomer's `decline` shows answered, or its premise false, closes the same way, with the trace as its
  comment and no decision brought to the maintainer.
- An issue is launched assigned: one nobody holds is assigned first, to the account the session writes with
  or to whom the project's own rule names, and one another account holds is a decision brought to the
  maintainer, whose order goes in `assigned` (`tools/checks/workflow-effort-guard.sh`).
- `notes` carries what only the session knows: what the maintainer asked for, what was already traced,
  what the issue leaves out. A rule pasted there is a copy of AGENTS.md its next change does not reach.
  The API the maintainer settled after filing goes into the issue, under an `Update:` line, before the
  launch, and the notes never restate it: the implementer reads both, and where they differ the review
  hands the difference back as a decision. A shape the session or the groomer proposes stays out of the issue
  (`.agents/skills/pr-prep/issues.md`).
- `replaces` is the `replaces` key of the project's `.agents/harness.conf` as it spells it, which the
  session copies from it, since the workflow reads no file: where it names `smallest` the review keeps a
  mechanism past the smallest shape with no source, `complexity` the pull request takes no
  `complexity:` label, and `mechanism` nothing keeps the harness apart from the code or splits a change
  in two, as CONVENTIONS.md asks only of a project that keeps it. A project whose key names none, the
  harness's own checkout among them, passes none and keeps every convention.
- A launch of `implement.js`, `review.js` or `post.js` names the kind of its change in `kind`, a row of the
  table below. `tools/checks/workflow-effort-guard.sh` reads it and writes that row into the launch, and each
  agent takes its model and effort from the row, none from a default. A change to the harness takes `harness`,
  whatever it holds, its tests included; in any other project a change of tests alone takes `tests`, whatever
  they test. Where the project's `.agents/harness.conf` sets the key `agents`, a model and an effort, the guard
  writes them in place of the row's. Beyond naming a groomer in `agents.groom`, a launch names `model`, `effort`
  or `agents` only where the maintainer asks for another model or effort than those, or for xhigh on one issue.
  Fable runs only where he asks for it, his words in `confirmed`:

  | kind | The change | groom, only for a design nobody settled | implement | review |
  |---|---|---|---|---|
  | `tests` | tests alone | sonnet, high | sonnet, high | sonnet, high |
  | `mechanical` | a rule settles each edit and nothing behaves otherwise, a fixup of that sort included | none | sonnet, high | sonnet, high |
  | `prototyped` | the design is settled, and a prototype of its core ran and was measured | none | sonnet, high | opus, high |
  | `design` | any other | opus, high | opus, medium | opus, high |
  | `harness` | the harness | none | sonnet, high | sonnet, high, only for what `gh_proved` holds, below |

- A launch that runs an agent on opus says why in `reason`, which the guard shows the maintainer beside the
  model before it starts, and the script refuses one that gives neither it nor `confirmed`.
- On a `mechanical` change, and on a diff that `tools/checks/functional.sh --content` finds to change comments,
  headers and spacing alone, whatever kind its launch names, `review.js` reads the title and the body once and
  its readers run on sonnet, and on such a diff it refuses a reviewer on opus.
- Tests that stand on their own, a new suite, several scenarios or the coverage of code that works already,
  are a sub-issue of the issue that needs them, launched on the first row once the code's branch is pushed,
  with that branch as `base`. The sub-issue names each behaviour the tests hold, and the run proves each test
  on its defect planted. The case that proves a change is written with the change, by its implementer.
- An issue of the harness that needs a design, a contract no case pins or more than one mechanism is a
  candidate for opus, which the maintainer confirms and `confirmed` carries.
- `review.js` holds the reviewer of the harness to the `harness` row, launched by itself too: another model
  than sonnet, or an effort below high, waits for his words in `confirmed`.
- An issue of the harness launched whole, `inline: false`, names in `build` the run of its own checks, each step
  `.github/workflows/checks.yml` runs over the branch against its base, and `tools/checks/cases.sh` over the
  cases files of the guards it changes alone, so the run carries a mechanical proof, and with no groomer unless the issue carries a design
  nobody settled. It launches with `reviewer: false` too, unless `gh_proved` of `tools/checks/commands.sh`
  holds its change to a review, as CONVENTIONS.md, *Patches and commits*, routes its merge: a guard's
  change with its own cases, the parser's or `project.sh`'s with any, and `review.js`'s or `new-files.js`'s
  with `implement-test.cases`, merge on their proof. A change held in some of its files alone is split: those
  go in a pull request of their own, the only one a reviewer reads (`review-body-guard.sh`), and the rest
  merges on its proof. Its pull request opens on the build and the reader, without the `workflow-reviewed`
  label, and `merge-guard.sh` refuses the merge of one whose change reached such a file after all until
  `review.js` passes it.
- An issue of the harness runs `inline` where the launch names none: the run returns the branch it pushed and
  its drafts, and the session reads the diff, runs the gates and the reader, opens the pull request and lands
  it through `land.js`.
- `ceiling` stops the implementer, a fix and the reviewer at that many tokens of context, and a launch names
  one only to bound a run it expects to outgrow its window: none is set by default.
- Outside the harness, a launch whose implementer is not on sonnet, as that of any other change in the table,
  names a groomer in `agents.groom` where the design is open, or says in `settled` where it was settled, an answer
  of the maintainer's, a passage of the issue or a document. `implement.js` refuses one with neither before an
  agent runs, and the session corrects it and launches again, with no question to the maintainer.
- An issue whose parts fall on two rows is a launch a part, the mechanical one first and the other with its branch
  as `base`: one run has one implementer, so the whole issue on opus moves files on opus.
- A `prototyped` launch names its prototype in `prototype`, `{file, measured, leaves_out}`, as a groomer that
  wrote one answers it: `implement.js` refuses one that names none, and `workflow-effort-guard.sh` a `file`
  that does not exist.
- A groomer runs only when `agents.groom` names one, and its `reshape` and `decline` stop the run, as do a new
  name for a script that no words of the maintainer ask for and a consumer whose code it did not read. The session
  brings a `reshape`, or such a stop, with its merit first and, among the options, the shape that changes nothing
  in this tree.
  That nobody uses a route sets the priority of a limit and not its merit: a limit whose premise stands is
  no `decline`, the clause that documents it goes where the API states
  its contract, and its issue stays in the backlog.
- Before it recommends a groomed contract, the session asks what each clause buys
  (`.agents/rules/shape.md`, *A clause of a contract*).
- A change the pr-prep skill's `conventions.md` splits into two pull requests runs twice on its issue: the
  groomer's `update` says so, the first run's implementer commits the first part alone under `#N, which it
  does not close`, and the session launches the second with `base` the first's branch and `notes` naming
  the second part, which the first's notes give, and the first result's `groomed.update` where a groomer ran,
  since no issue carries it; the first review's `differs` on that part is the second run's, not a decision.
- `repo` is the checkout's absolute path, one the session can read. A run that reviews logs
  `review-pr failed: ... args.github is required` from its probe of `review.js`, which is no failure: that
  refusal names what `review.js` answers, and a run is refused before any agent where it does not name all that
  the launched `implement.js` reads, as when it comes from another checkout than `repo`'s mount. A run
  that opens no pull request says why in its result's `why`, and a fix is not reviewed again, which the
  hand-back says.
- Each requirement of the issue that the review answers `differs` goes to the maintainer as a decision before
  the merge, and the issue takes the outcome under `Update:`.
- A comment or a passage its reader did not follow does not keep the pull request from opening: the result's
  `unclear` names each, with what the reader took it to say and the wording it offers. The session settles each
  before the merge, with that wording, an empty one removing the comment, or its own, and pushes the branch.
- The implementer writes, for each test the change adds or changes, the defect it is for as a patch,
  and the build plants each once the suite passed, in a call of its own that the project's
  `crash-guard.sh`, where it has one, reads,
  runs the test's suite and reverts it. The hand-back carries the cases each defect failed; one that
  left its cases passing is a test that does not discriminate, which the session brings back before
  the merge, and one whose patch did not apply is stale, neither of the two: the reviewer, after its
  fixups, and a fix, after its push, write again each patch that no longer applies over the head they
  leave. A defect that can crash or hang the kernel is not written (`.agents/rules/tests.md`): each one's
  `survives` traces why the kernel outlives it, `review.js` refuses a launch with one that says none, and
  the reviewer's `unsafe` names each that its own reading of the source finds can take the host down, which the
  build does not plant. A requirement the issue states takes a defect that breaks it, not only the mechanism a
  test covers.
- The pull request opens only on a head the host run passed and a body the reader passed. Where `push` is
  false the session pushes and launches `review.js` over the branch, with the result's `groomed.update` as
  `update` where a groomer ran, since no issue carries it, and the prototype, where one is named, in `notes`, and
  where `gh` is false it opens the pull request and files what the agents could not.
- `findings_left` is what the run leaves as issues, and the hand-back carries its entries posted, skipped,
  refuted and unfiled, since a wrong skip leaves a finding no issue holds.
- The run posts its writes to GitHub itself, through the pr-prep skill's `post.js`, after the pull request and
  the filing, and `posted` names each with the number it landed on. A write is a `label`, the
  `workflow-reviewed` label on the pull request, and the `complexity:` one where the project keeps that
  convention; an `append`, the file as a comment on the issue, which keeps the higher of its severity label and the
  entry's; a `create`, an issue
  with the title, the file as its body and `severity: <severity>`, linked as `issues.md` of the pr-prep skill
  says where it names an epic or a wait, in the repository of the layer that holds the file where it is about a
  file under a harness mount; or a `comment` on the pull request, one with each requirement the review held it
  to with its verdict, the matrix and the line each case of the change printed with the kernel it ran on, and one
  with each text of `unclear`, for whoever merges: the pull request's reader, the issue's author among them,
  reads none of it in the hand-back.
- What GitHub, the auto mode classifier or a guard refused stays in `writes`, each with its `refusal`, and the
  session posts it through `post.js` as soon as the run returns, without asking (AGENTS.md, *Deciding what to
  change*), each read back from GitHub. One that carries a `number` landed in part, and only what its refusal
  names is left; where the refusal says the agent answered nothing, the session reads GitHub before it posts.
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

An agent that works on this tree runs through the Workflow tool, and the maintainer's opt-in to workflows
stands here. A prompt the session writes names a rule or a skill by its file and restates none of it. An agent
that a workflow waits on is not messaged (`send-guard.sh`): what its report asks for is done outside it, on the
host or in an issue, and a run that cannot finish as launched is stopped, after asking, and relaunched with
notes.

An inline workflow, a launch that carries a `script` and no `scriptPath`, `name` or `resumeFromRunId`, is
written again each time its work comes back, so its launches are counted by repository and function, and
`tools/checks/workflow-repeats.sh` says at a limit what is due. Before writing one, ask whether a script, a
`make` target or a CI job does the work with no model: a workflow is for the part that needs the judgment of a
model, and it calls the script for the rest. At the second time in one repository, look for a saved script or
workflow that does the work. At the third time in one repository, or at the first in a second repository, the
work gets an issue at once, and a security review gets its issue at the second time. The maintainer may ask for
a saved workflow at any time and name its place, with no count. Its place is the lowest layer that every project
which needs it shares: what one project alone needs stays in that project, and moves up when a second needs it.
A project sets other limits in the `repeats` key (`tools/checks/project.sh`).

Nothing is launched while the host's load, the first figure `uptime` prints, which counts what every session
runs there, is past the CPUs `nproc` counts: the launch waits, and the reply names it as queued. One gate or
suite runs on the host at once.

That bound changes no order the maintainer gave: what he put first is launched first. A limit the session sets
itself is written as its own, in the queue, the commitments and the hand-off, and never as his. A priority he
names covers the issues that his words or his planning name, or the work they serve: an issue he left out
waits as a question and is not launched.

A fact that voids a measurement, a condition it does not exercise or a mechanism its traffic bypasses, is
fixed or brought to the maintainer before the host or a lab runs one more cell.

A harness issue's severity is its cost to a project: `high`, a block
with no way around; `medium`, a manual step each time; `low`, met by no run or only by
a deliberate spelling. A high one, one the maintainer names, alone or in a queue he orders done, or
one whose change governs the code the agents write, a rule of `.agents/rules/` for code or the check that holds it,
is launched first, ahead of the queue, and no run that can still finish is stopped for it: what a stopped run
had read and measured is lost, and its relaunch pays for it again. A rule for code goes first because it
decides the code every later run writes. A finding a review leaves is filed, not launched.

The session that works on the harness is the one named `harness`, by its `--name` or its `/rename`. That name
is the whole register, read with `ListAgents`: a session shown `offline`, or not shown, is not registered. It
triages the issues a message hands it (`tools/checks/findings.sh`) and, as it takes up that work and before
each next item of its queue, those `bash tools/checks/findings.sh --untriaged` lists, which hold what no
session sent and no message delivered. Each outcome goes on its issue, so that none is triaged again: queued,
the label `triaged` and a comment with its place; left in the backlog, the label alone; closed, a comment with
its reason. Nothing it writes on an issue names a private repository or the session of one.

A lesson whose fix is small, a passage, cases or a guard of about 100 lines, waits for no run: the
session that learned it writes it in the turn that learned it, in the layer that owns it, while it still
holds the evidence, a guard of it committed under `LESSON_OK=1` (`implement-guard.sh`), and a larger one is
an issue of the queue. A lesson kept in a session's memory or in a file of one machine reaches nobody else:
it acts once it landed and the mount moved.

An issue goes to agents through `implement.js`, so its implementer and its review are not the session's, and so
does a shape a review proposes. What the session corrects itself, in a commit a run wrote or a review reads,
changes at most 20 lines of code: a larger correction is a new shape, whether a review, a reader or the
session proposed it (`implement-guard.sh`).
