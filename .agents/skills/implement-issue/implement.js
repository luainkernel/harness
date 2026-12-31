/*
* SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// An issue implemented, reviewed, run once on the host and opened as a pull request, as one workflow:
// an implementer that traces the issue and commits what builds, review.js over the branch as a nested
// workflow, whose build phase is the one run of the suite, the examples the change touches and the
// defect each new test is for, a fix of what that run fails, and the opening of the pull request on
// the head that passed. The host runs in an agent of its own, so the implementer's context never
// waits on a suite. A groomer, when the launch names one, judges the issue's merit and approach first:
// it settles the API, which the run holds the change to and writes to no issue, and lets the implementer
// start, or stops the run with the shape it would take instead, the reason to take none, a new name for a
// script that no words of the maintainer ask for, or a consumer whose code it did not read.
//
// Usage: Workflow({scriptPath: '.agents/skills/implement-issue/implement.js', args: {...}})
//   issue       the issue to implement
//   github      the repository on GitHub, owner/name, where the issue is and the pull request opens;
//               required, since a run on one project's issue writes to that project alone
//   effort      the reasoning effort of every agent agents does not name, the GitHub's, the host's and
//               the verifier's aside; required, since an agent that names none runs at the session's
//               default, but for an issue of the harness, high by default. Outside the harness, an
//               implementer on opus takes medium for high, where agents.implement names no effort
//   scratch     an absolute directory for worktrees and the checkpoints
//   trunk       the branch the repository merges into, default master
//   base        the branch the work starts from and the pull request targets, default trunk
//   branch      the branch the implementer creates, default one it names for the change
//   notes       what the launching session adds for the implementer and the reviewer, in its own words
//   focus       what the review is for, in the maintainer's words, default none
//   model       the model of every agent agents does not name, the GitHub's and the host's aside,
//               and of the verifier, which runs at high; default opus, and sonnet for an issue of the
//               harness, a github whose name is harness
//   agents      {model, effort} per agent, under groom, implement, fix, review, build and github, over
//               model and effort; fix defaults to implement's model at effort, github to haiku at high, and
//               build to its agent's definition, on sonnet. agents.build is handed to review.js as it is, and
//               may also hold type, the agent the build runs in. groom runs a groomer before the implementer,
//               only when named
//   push        false where a push from an agent is refused on this machine: the implementer leaves
//               its commits on the branch, and no review runs
//   repo        the checkout's absolute path, where review.js is read and its phases work; required, since
//               a relative path resolves against the session's directory when the review starts. A run that
//               reviews is refused before any agent launches where it cannot nest review.js from there, or where that
//               review.js does not name every answer this script reads, as one older than this script may not
//   mount       where the checkout mounts the harness, relative to its top, default its top, as a tree
//               that carries the harness there does; the harness's scripts below are read under it
//   project     the path, relative to repo's top, of a project repo mounts beside the harness as a workspace
//               does, under the projects key of its .agents/harness.conf (tools/checks/project.sh), whose
//               issue this is, and github that project's repository: the agents work in worktrees of that
//               submodule's repository and read the harness's scripts under the mount of repo, since a tree
//               of the project carries none, and the review reads the branch there
//   machine     how this machine gets root and authenticates gh, for the agents that load no
//               CLAUDE.local.md, the host's and GitHub's; the launching session copies it from there
//   gh          false where gh is absent: the agents write nothing to GitHub, and the pull request and
//               the filing are the session's
//   packet      the script that writes the issue's packet, which the groomer and the implementer read
//               first, default tools/issue-packet.sh of the harness, as review.js takes its own packet
//   build       what the host runs in place of the suite and the examples, review.js's own argument:
//               a change whose done criteria are a run of its own tool spells that run here
//   reviewer    false to run the review's build and its reader without its reviewer, review.js's own
//               argument, as an issue of the harness launches where its change reaches no file that
//               merge-guard.sh holds to a review (CONVENTIONS.md, "Patches and commits")
//   ceiling     the tokens of context past which tools/checks/ceiling-guard.sh stops the implementer, a
//               fix and the reviewer, review.js's own argument too: the agent closes its checkpoint and
//               returns, and the same prompt is launched again for one that reads it first; default
//               none, since no ceiling saved anything net
//   inline      true to run the implementer alone: the run returns its answer, the branch, the head it pushed, the
//               title and body it drafted, its smallest and its fit, before any review, build, pull request or
//               filing, for a session that reads the diff, runs the gates and opens the pull request itself;
//               every other argument keeps its meaning, and agents.groom, agents.review and agents.build,
//               none of which runs, refuse the launch; default true for an issue of the harness, which
//               false runs whole
//   confirmed   the maintainer's words that ask, for an issue of the harness, for another model or effort of its
//               implementer or its fix, for a groomer or for a reviewer; a launch of any of them without his words
//               is refused before an agent runs, and review.js is handed them for its own refusal
//   settled     where the design was settled, an answer of the maintainer's, a passage of the issue or a document,
//               which the result carries; outside the harness, a launch whose implementer is not on sonnet and
//               that gives neither it nor agents.groom is refused before an agent runs
//   mechanical  the part of the issue that is mechanical, a move, a rename, a removal or a bump, and the launch on
//               sonnet that takes it, or why the issue has none; the implementer is told it and the result carries
//               it. Outside the harness, a launch whose implementer is not on sonnet and that does not give it is
//               refused before an agent runs
//   prototype   {file, measured, leaves_out}, a prototype of the change's core as a groomer answers it: its
//               absolute path, what was measured with it and what it leaves out, which the implementer and the
//               reviewer are told. Outside the harness, a launch with its implementer on sonnet and its reviewer on
//               another model that names none is refused before an agent runs
//   assigned    the maintainer's words that order this launch where the issue is already assigned to another
//               account and not to the session's; workflow-effort-guard.sh refuses such a launch without them
//   replaces    the replaces key of the project's .agents/harness.conf as it spells it, review.js's own
//               argument too; default none. Where it names smallest, a mechanism past the smallest shape
//               needs no source to stay, complexity, the pull request takes no label, and mechanism,
//               nothing keeps the harness apart from the code or splits a change in two
//
// What a phase does of the project's own, its build, its suite, its kernel readings and its contract, it
// does as the project's AGENTS.md asks, which the groomer, the implementer, the fix and the verifier load:
// the prompts restate none of it.
//
// It returns the implementer's answer, the review's, the last host run's build, the pull request, or why it
// opened none, unclear, each comment or passage its reader did not follow, which stops no pull request and is
// settled before its merge, each entry of findings_left the filing prepared, any entry left unfiled, and each one
// the tree refuted, with its trace. One agent posts the run's labels, comments and filed entries to GitHub: posted
// names each with the number it landed on, and writes holds what is left to the session, each with its refusal.
// findings_left holds what the implementer, the review, each fix and each build run again after one left,
// but for what the tree refuted: the indexes of prepared count in it.

export const meta = {
  name: 'implement-issue',
  description: 'Implement an issue, review it, run it once on the host, and open its pull request',
  phases: [{ title: 'Groom' }, { title: 'Implement' }, { title: 'Fix' }, { title: 'Open' }, { title: 'Verify' }, { title: 'File' },
    { title: 'Post' }],
}

const a = args || {}
// an issue of the harness, whose repository carries that name in every layer
const harness = /\/harness$/.test(a.github)
for (const key of ['issue', 'github', ...(harness ? [] : ['effort']), 'scratch', 'repo'])
  if (!a[key]) throw new Error(`implement-issue: args.${key} is required`)
const inline = a.inline ?? harness
for (const key of ['groom', 'review', 'build'])
  if (inline && (a.agents || {})[key])
    throw new Error(`implement-issue: args.agents.${key} is refused with args.inline, the default on the harness, which runs no ${key}`)

const trunk = a.trunk || 'master'
const base = a.base || trunk
// the harness's scripts, under the mount in an agent's worktree, or in repo's where the worktree is a project's
const H = a.project ? `${a.repo}/${a.mount ? `${a.mount}/` : ''}` : a.mount ? `${a.mount}/` : ''
// the harness's own files, in the checkout
const HARNESS = a.project ? H : `${a.repo}/${H}`
// the checkout of the repository under change, the project's submodule where a project is named
const TREE = a.project ? `${a.repo}/${a.project}` : a.repo
// whose worktree an agent works in, where that is not the checkout's own repository
const OF = a.project ? ` of the repository of \`${TREE}\`` : ''
const effort = a.effort || (harness ? 'high' : undefined)
const model = a.model || (harness ? 'sonnet' : 'opus')
// an agent's model and effort: its own under agents, else the fallback, else its definition's
const role = (name, fallback = { model, effort }) => {
  const own = { ...fallback, ...((a.agents || {})[name] || {}) }
  return { ...(own.model ? { model: own.model } : {}), ...(own.effort ? { effort: own.effort } : {}) }
}
// an issue of code, which opus at high marks
const code = !harness && effort === 'high' && /opus/.test(role('implement').model)
const implementer = role('implement', { model, effort: code ? 'medium' : effort })
// the launch's effort, so the fix does not take the implementer's medium
const fixer = role('fix', { model: implementer.model, effort })
const reviewer = role('review')
const githubber = role('github', { model: 'haiku', effort: 'high' })
// the maintainer's profile for the harness, which a rule in the card alone did not hold: any other run of
// one of its issues is refused before an agent launches, unless the launch gives his words for it
const beyond = !harness ? [] : [
  ...Object.entries({ implementer, ...(inline ? {} : { fix: fixer }) })
    .filter(([, own]) => !/sonnet/.test(own.model) || own.effort !== 'high')
    .map(([name, own]) => `its ${name} on ${own.model} at ${own.effort}`),
  ...((a.agents || {}).groom ? ['a groomer'] : []),
  ...(inline || a.reviewer === false ? [] : ['a reviewer']),
]
if (beyond.length && !(typeof a.confirmed === 'string' && a.confirmed.trim()))
  throw new Error(`implement-issue: an issue of the harness runs its implementer alone, on sonnet at high; ${beyond.join(' and ')} waits for the maintainer, whose words go in args.confirmed`)
if (beyond.length) log(`the maintainer confirmed ${beyond.join(' and ')}: ${a.confirmed}`)
// outside the harness, an implementer on another model than sonnet needs a groomer or the place its design was
// settled: with neither, it would settle the design itself and the result would not say so
if (!harness && !/sonnet/.test(implementer.model) && !(a.agents || {}).groom
    && !(typeof a.settled === 'string' && a.settled.trim()))
  throw new Error('implement-issue: this launch neither names a groomer nor says where the design was settled: name one in args.agents.groom where the design is open, or say in args.settled where it was settled, an answer of the maintainer\'s, a passage of the issue or a document')
// one run has one implementer, so a launch that takes the model of its hardest part gives it the mechanical one too
if (!harness && !/sonnet/.test(implementer.model) && !(typeof a.mechanical === 'string' && a.mechanical.trim()))
  throw new Error('implement-issue: this launch does not say which part of the issue is mechanical, a move, a rename, a removal or a bump, which a launch of its own implements on sonnet: launch that part apart and name it and its launch in args.mechanical, or say there why the issue has none')
// whether the file exists is workflow-effort-guard.sh's to read, since this script reads none
const named = ['file', 'measured', 'leaves_out'].every(key => typeof a.prototype?.[key] === 'string' && a.prototype[key].trim())
const sonnetAlone = !harness && /sonnet/.test(implementer.model) && !/sonnet/.test(reviewer.model)
if (!named && (a.prototype || sonnetAlone))
  throw new Error('implement-issue: args.prototype is {file, measured, leaves_out}, the absolute path of the prototype of the core, what was measured with it and what it leaves out, and a launch with its implementer on sonnet beside a reviewer on another model names it: pass it where a prototype ran, or else take the row of the change in .agents/skills/implement-issue/SKILL.md')
// the repositories that share the harness share no numbering, so the directory carries the repository's name
const unit = `issue-${a.github.split('/')[1]}-${a.issue}`
const groomCheckpoint = `${a.scratch}/${unit}/GROOM.md`
const checkpoint = `${a.scratch}/${unit}/IMPLEMENT.md`
const bodyFile = `${a.scratch}/${unit}/pull-request.md`
const issuePacket = `${a.scratch}/${unit}/issue-packet.txt`
// the agents of a session share its scratchpad, where two files of one name overwrite each other
const OWN_FILES = `Write every script, message and other file you hand to a command under ${a.scratch}/${unit}/, never in the scratchpad your system prompt names, which every agent of the session shares.`
const REVIEW = `${HARNESS}.agents/skills/review-pr/review.js`
const MACHINE = a.machine ? `THIS MACHINE: ${a.machine}\n` : ''
const FIXES = 2
// what this script reads of a nested review's two answers, itself or through the review's unready, each of which
// review.js names in its refusal of a launch with no github
const READS = {
  reviewer: ['apart', 'body', 'coverage', 'findings', 'findings_left', 'requirements', 'tip', 'title'],
  build: ['cases', 'clean', 'examples', 'fail', 'failed', 'head', 'introduced', 'kernel', 'loaded', 'notes',
    'skipped', 'totals', 'unmet'],
}
// where gh is absent curl reads GitHub and writes nothing to it, since no guard reads a write through curl
const github = a.gh === false
  ? `curl against https://api.github.com with \`Authorization: Bearer $GH_TOKEN\`, as \`${HARNESS}.agents/skills/review-pr/SKILL.md\` spells it, to read only`
  : `\`gh api\`, as \`${HARNESS}.agents/skills/review-pr/SKILL.md\` spells it`
const PUSH = a.push === false
  ? 'Push nothing: the session that launched this workflow pushes the branch.'
  : 'Push each commit as a command of its own, as you make it.'
const DRAFT = base === trunk ? '' : ' It opens as a draft (`-F draft=true`), which GitHub will not merge before its base.'
// the packet's script reads GitHub through gh, so a launch where gh is absent leaves the agents their own reads
const PACKET = a.gh === false ? '' : `
PACKET: in your worktree, write the packet the machine gathers for the issue, and read it whole before anything
else: \`bash ${a.packet || `${H}tools/issue-packet.sh`} ${a.issue} origin/${base} > ${issuePacket}\`. It carries
the issue's body and comments, what ${H}tools/issue-since.sh says of it, each file and function it names as the
base has them and the case files that name them, so open a file beyond it only for what it does not show.
`
const keeps = (name) => !(a.replaces || '').split(/\s+/).includes(name)
// ceiling-guard.sh reads the ceiling and the checkpoint on this line of the prompt, which a launch with
// no ceiling leaves out
const CEILING = (file) => !a.ceiling ? '' : `
CONTEXT CEILING: ${a.ceiling} tokens, checkpoint ${file}
Past that context ${H}tools/checks/ceiling-guard.sh refuses every call but your answer, one that names the
checkpoint and git: write in the checkpoint where you are, the worktree and what is left, commit what is done and
push it as this prompt says, and answer with ceiling true and the rest as far as it stands; an agent launched in
your place reads the checkpoint first.
`
// an agent the ceiling stopped is launched again on its prompt, which reads the checkpoint first: once, and
// again after each relaunch that pushed a commit
const ceiled = async (prompt, file, options) => {
  let answer = await agent(prompt + CEILING(file), options), last
  for (let n = 2; answer?.ceiling && (n === 2 || answer.head !== last); n++) {
    last = answer.head
    answer = await agent(prompt + CEILING(file), { ...options, label: `${options.label}:${n}` })
  }
  if (!answer?.ceiling)
    return answer
  log(`${options.label} stopped at the ceiling with no commit since its last launch; the session reads ${file}`)
  return null
}

const GROOM = `
You groom issue #${a.issue} of ${a.github} before anyone implements it, in a worktree${OF} of your own under ${a.scratch}/
at \`origin/${base}\` as fetched now, removed when you are done. GitHub is read through its REST API,
${github}, and you write nothing to it.
${a.notes ? '\nFROM THE SESSION THAT LAUNCHED THIS: ' + a.notes + '\n' : ''}
CHECKPOINT: ${groomCheckpoint} is your memory across a death. If it exists, read it first and continue from
it. Append a line per step as you take it, and your answer before you return.
${OWN_FILES}
You hold the issue to its contract as the project's AGENTS.md asks.
${PACKET}
An issue is a request, not a decision to implement it. Judge it before you shape it:
1. Its merit, before you build or measure anything: who has the need, read in the tree and in the
   consumers the project's AGENTS.md or the notes above name, where they name any, and how their code meets
   it today; where a consumer has it, the shape that changes nothing in this tree, the consumer's own code
   over the API it already holds, and whether it meets the need, which makes the verdict decline
   (AGENTS.md, "Deciding what to change"); whether its contract holds against the
   documentation of what it calls and the contract the project's AGENTS.md states; and what leaving it undone costs. That nobody
   uses the route sets the issue's priority and not its merit (${H}.agents/skills/implement-issue/SKILL.md, on the groomer): a limit whose premise
   stands is no decline, and the clause that documents it is among its shapes. An experiment, a
   build or a measurement is for a shape whose merit stands. A prototype of the core that you write is left
   under ${a.scratch}/${unit}/, outside your worktree, and answered in prototype. A private clone is named in
   nothing the run publishes.
2. Its approach: the rule of the module the issue lands in that a fix makes hold, and the paths of the
   defect's family the module has, so that no shape holds one path and leaves the rest to another issue
   (${H}.agents/skills/review-pr/process.md, on a fix read against its module); then the smallest shape that
   meets the need, written first, beside the one the issue proposes and
   the alternatives, each with what it buys and what it costs, the comparison starting where the project's
   AGENTS.md, "Deciding what to change", starts it. An API that puts a decision, a walk or a refusal in a
   C module that Lua calls is weighed against the shape that leaves it to the Lua caller over the module's
   calls (${H}.agents/rules/code.md), and that shape, where it meets the need, is the first of your shapes.
   Read what the issue asks to be researched, in the
   sources it names and on the web, and name what you read.${keeps('mechanism') ? ` A shape ${H}.agents/skills/pr-prep/conventions.md splits into two
   pull requests is two, the first in this run and the second in a run stacked on its branch, which the
   \`update\` says.` : ''}
   An API of variants that differ only by a datum, a constructor for each map type, is weighed as the
   table that holds the datum, and that shape, where it meets the need, is the first of your shapes
   (${H}.agents/rules/code.md).
3. Your verdict. implement settles, in \`update\`, which the run holds the change to and writes to no issue, the
   contract and whatever format the issue leaves open, and leaves helpers and loops to the implementer
   (${H}.agents/skills/pr-prep/issues.md, the solution rule). It meets every requirement the issue states, and
   the text says of each, quoted, how: a shape that meets one in part, or otherwise than its words, is a
   reshape, since what an issue asks is narrowed by the maintainer and not by your \`update\`. reshape is a shape
   other than the issue's, which the maintainer decides on; decline is the reason to build nothing. Either stops the run.
   Each clause of the contract you write into \`update\` says what it buys, beside it: one that only
   preserves behaviour that stands, or serves only a test fixture, is no clause but a decision with its
   cost, weighed in your shapes, and the verdict is reshape while it stands
   (${H}.agents/rules/shape.md, on a clause of a contract).
`

const GROOMING = (groomed) => `
THE GROOMER judged the issue worth implementing and settled its API, which the issue does not carry, so it
stands here: ${JSON.stringify(groomed.update)}. Its
reading of the shapes, for your step 2, and what it read:
${JSON.stringify({ shapes: groomed.shapes, sources: groomed.sources }, null, 2)}
`

const LEAVE = `goes in findings_left with a body that can be filed as it stands${keeps('solution') ? `, with
no fix, which an issue leaves to whoever implements it` : ''}, its severity the label
${H}.agents/skills/review-pr/process.md "Findings" names, read against the contract the entry quotes, and its
home the open issue it belongs to, where one exists; nothing is left in prose alone.`

const IMPLEMENT = `
You implement issue #${a.issue} of ${a.github}, in a worktree${OF} of your own under ${a.scratch}/ on
${a.branch ? `the branch \`${a.branch}\`` : 'a branch named for the change'}, started from \`origin/${base}\` as
fetched now. GitHub is read through its REST API, ${github}.
${a.notes ? '\nFROM THE SESSION THAT LAUNCHED THIS: ' + a.notes + '\n' : ''}
${a.mechanical ? 'THE MECHANICAL PART of the issue, not yours where another launch is named for it: ' + a.mechanical + '\n' : ''}CHECKPOINT: ${checkpoint} is your memory across a death (${H}.agents/skills/pr-prep/commits.md, "Patches and commits", on work an
agent does for a workflow). If it exists, read it first and continue from it. Append a line per step as
you take it, what you read, decided, committed and measured, and your answer before you return.
${OWN_FILES}
You read the kernel, build, test and hold the change to its contract as the project's AGENTS.md asks.
${PACKET}
1. Read the issue and its comments, and the code and the sources they name; a cause is traced before it
   is written down (AGENTS.md, "Verify, do not assume"), and the comparison is read where the project's
   AGENTS.md, "Deciding what to change", asks it. An issue whose stimulus is out of the contract the
   project's AGENTS.md states closes as not a defect, with no pull request.
2. Read the module the change lands in whole and write its fit in the checkpoint before any shape: the rule
   of it the change makes hold, one invariant in a line, and each path of the defect's family with what will
   hold it. A mechanism per path, or a path left to a later issue, holds no rule: the shape is the smallest that
   holds it on every path, or the offer refused where no such shape exists
   (${H}.agents/skills/review-pr/process.md, on a fix read against its module). Your answer's fit is that
   reading of your diff. Then write the smallest shape that makes the defect unreachable, or meets the
   need, in the checkpoint
   before any other, and take a larger one, a helper or a loop the issue prescribes included, which is a
   shape to weigh and not the spec, only where ${keeps('smallest') ? `${H}.agents/rules/shape.md` : 'the project\'s AGENTS.md'} keeps one. Your
   answer's smallest carries that shape beside the diff, and names what each mechanism past it buys${keeps('smallest') ? ` with
   its source; the review keeps none without one` : ''}.
   Variants that differ only by a datum are written as the table that holds it, a row for each and no copy of
   the code (${H}.agents/rules/code.md); a part of your change that adds one more copy extends the table.
3. Commit as "Patches and commits" asks: one change per commit,${keeps('mechanism') ? ' the harness apart from the code,' : ''} tests
   wired and described, each doc where its reader looks.${keeps('mechanism') ? ` A change ${H}.agents/skills/pr-prep/conventions.md splits
   into two pull requests commits the first alone on this branch, and your notes name the second's part,
   which the session launches as a run stacked on it.` : ''} The project's build is clean on every commit.
   ${PUSH}
4. For each test of the project's suite the change adds or changes, write the defect it is for, the mechanism it
   covers disabled, and for each requirement of the issue a test is to prove, the defect that breaks the
   requirement itself, a \`might_sleep()\` on a path the issue says sleeps nowhere, which never sleeps in
   atomic context and prints what a sleep there would only where the kernel sets CONFIG_DEBUG_ATOMIC_SLEEP:
   where it does not, no case can fail on the defect, and the requirement is said unproved on that kernel
   (${H}.agents/rules/tests.md). It reports once per HZ across the kernel, so its fails names the cases of the
   suite that reach the path before the requirement's own, any of which the report may land in, and the
   suite failing on it proves the requirement. Each is a patch over the head: edit the tree, see that
   the project's build takes it,
   \`git diff > ${a.scratch}/${unit}/defect<n>.patch\`, then \`git apply -R\` of that patch.
   A defect that removes a crash guard is not written, since its test rests on the message it asserts.
   Your answer's defects names each patch, the requirement it breaks where it breaks one, the suite that
   runs the test and the cases it should fail: the build plants each after one reload and runs that whole
   suite, never the test alone. A requirement no case of the suite can fail on is said in your notes, and
   not proved by a case of something else. Your answer's cases names each case the change adds or changes,
   as the test prints it, with its suite and the requirement of the issue it proves. A scenario no
   requirement asks for is not written: it goes in findings_left.
5. Run "Before opening a pull request" with the pr-prep skill, which you read at
   \`${HARNESS}.agents/skills/pr-prep/SKILL.md\`, except what needs the host: the suite and
   the examples run once, after the review, in an agent of their own, and a failure comes back to a fix.
   Run no install, reload, suite or example yourself. List the examples the project's
   tools/checks/examples-touched.sh names over the changed files, where it has one.
6. Draft the pull request's title and body as \`${HARNESS}.agents/skills/pr-prep/body.md\` says,
   into your answer; ${H}tools/checks/title.sh
   passes the title and the subjects of your commits, ${H}tools/checks/pr-body.sh passes the body over the
   changed files, and the body carries \`Closes #${a.issue}\` on a line of its
   own${keeps('mechanism') ? `, or \`#${a.issue}, which it does not close\` where it is the first of a change split in two,` : ','} and
   names each example as run:
   the pull request opens only on a head the host run passed, and says of an example the host only loaded,
   and of what the body claims of one and the host did not show, what the build said. Open nothing.
7. Remove your worktree (\`(cd ${TREE} && bash ${H}tools/worktree.sh rm <tree>)\`) once the branch is pushed:
   the later phases work in their own. The checkout at \`${a.repo}\` is not yours to remove: the review is read
   from it.

What you leave, a defect found on the way that is not this change's or a cell of the matrix no test covers,
${LEAVE}
`

const FIX = (failed, head) => `
You fix what the host run of issue #${a.issue}'s branch failed, on \`${head}\`${a.project ? `, in a worktree${OF}` : ''}. Read ${checkpoint} first: the
implementer's memory of the change. You read the journal and build as the project's AGENTS.md asks.
${OWN_FILES}
The run reported:
${JSON.stringify(failed, null, 2)}

Trace the failure before you change anything (AGENTS.md, "Verify, do not assume"): the test's prints, the
errno, the journal window around the run (${H}tools/journal.sh). A failure the change causes is fixed in the
commit that introduced it,
\`git commit --fixup\` folded at once with \`git rebase -i --autosquash ${implemented.base}\`, since the pull
request opens squashed, the project's build clean, and pushed with \`--force-with-lease\`; one it does not cause, a host process or a test already
failing on ${trunk}, is said as such with its evidence and the open issue that reports it, and fixes nothing. Run no install, reload, suite or
example: the host run that follows is another agent's. Append what you traced and committed to the checkpoint,
and remove the worktree you worked in once the fix is pushed, never the checkout at \`${a.repo}\`, which the host run
that follows is read from.${(implemented.defects || []).length ? `

The host run plants each defect below over your pushed head, and a fix over a line one carries leaves it unable
to apply, so before you remove the worktree run \`git apply --check <patch>\` of each over that head; one that no
longer applies you write again at the same path, carrying the defect the old patch carries: edit the tree, see
that the project's build takes it, \`git diff > <patch>\`, then \`git apply -R <patch>\`, each a call of its own.
Note each one written again in the checkpoint.
${JSON.stringify(implemented.defects, null, 2)}` : ''}

What you find past the failure and do not fix, in the change or beside it,
${LEAVE}
`

// what a host run adds to the body, from its records: empty when they hold nothing, and the review's read stands
const ADDED = (impl, unrelated, loaded, skipped, unmet, unproved, kernel) => `${unrelated.length ? `, with one
sentence added to its last paragraph naming the failure a host run showed and the change does not cause, and the
issue that reports it, from this record:
${JSON.stringify(unrelated)}` : ''}${loaded.length ? `, and with its sentence on the examples saying of each
example of this record that the host only loaded it, or could not run it, and why, in the record's words:
${JSON.stringify(loaded)}` : ''}${unmet.length ? `, and with its sentence on the examples saying of each
claim of this record that the host did not show it, and why, in the record's words:
${JSON.stringify(unmet)}` : ''}${skipped && (impl.examples || []).length ? `, and with its sentence on the examples
saying that the host ran none of them, since ${H}tools/checks/functional.sh names no file of the change it reads` : ''}${unproved.length ? `,
and with a sentence in its last paragraph naming each case of the change the host skipped, and why, from this
record of what the suite printed on ${kernel}:
${JSON.stringify(unproved)}` : ''}`

const COMPOSE = (impl, head, body, added) => `
The pull request of issue #${a.issue} opens with the body below${added}:
${JSON.stringify(body)}

Write the result with your Write tool to exactly ${bodyFile}, run ${H}tools/checks/pr-body.sh over it and the files
\`git diff --name-only ${impl.base}...${head}\` lists, and rewrite what it names in the sentences you added. Write
nothing to GitHub: a reader with none of the change's history reads the text before another agent posts it.
Your answer's body is the text the file holds.
`

const OPEN = (impl, head, file) => `
${MACHINE}Open a pull request on ${a.github} from the branch \`${impl.branch}\` against \`${base}\`, whose head is
\`${head}\`; push the branch first if GitHub's tip of it is not that SHA.${DRAFT} Title: ${JSON.stringify(impl.title)}
A pull request GitHub already has for the branch is that one, read with
\`gh api "repos/${a.github}/pulls?head=${a.github.split('/')[0]}:${impl.branch}&state=open"\`, and is not opened twice.

Its body is the file ${file}, which a reader with none of the change's history passed: change nothing in it, since
pr-body-guard.sh refuses a text no reader passed, and pass that path spelled out in the command that opens the pull
request (\`-F body=@${file}\`): the guards before a shell call read the file the command names, and refuse a path
a shell variable holds. Label nothing: a later agent does${keeps('complexity') ? `, and your answer carries as complexity the label
\`bash ${H}tools/complexity.sh <number>\` prints` : ''}. Your answer is the pull request's number; a write refused goes in
notes, word for word.
`

const FILE = (entries, source, findings, fixes) => `
${MACHINE}Prepare what the implementation of issue #${a.issue} and its review left, as issues of ${a.github},
for another agent to post: you write nothing to GitHub, and read it through \`gh api\` alone. No entry goes to a
pull request: the issues endpoint answers for a pull request too, and \`gh api repos/${a.github}/issues/<n>\` carries a \`pull_request\` field when <n> is one.

An entry was written before the run went on, so what the branch did since is read before it is filed. An
entry a finding of the review below fixed with a commit, or a fix below traced and committed, is skipped, and
one the branch fixes in part is cut to the part it leaves. A failure a fix read as not caused by the change and
fixed by an open pull request is skipped too. A skipped entry is held by that pull request, or by #${source}.

Entries that report one defect, the implementer's and the review's or those of builds that fail on it again,
are one: prepare the fullest once and name every index it stands for. For each other entry:
- write its text with your Write tool to exactly ${a.scratch}/${unit}/entry<index>.md and run
  ${H}tools/checks/machine-leak.sh and ${H}tools/checks/untraced.sh over it, and
  ${H}tools/checks/solution.sh over one that opens an issue; a line any of them names is rewritten;
- an entry whose body carries \`Decision:\` or \`Decision D<n>:\`, or whose home is an epic (a title that starts with \`Epic:\`),
  opens an issue of its own, whatever it reports, and its body ends with \`Part of #<home>.\` when it has a
  home;
- no entry goes to #${a.issue}, which the pull request of this change closes, whoever opens it, and what is
  appended to it closes unread with it: one that belongs there opens an issue of its own, whose body ends with
  \`Found while implementing #${a.issue}.\`;
- an entry whose home is an open issue is appended to that issue: its file holds the comment posted
  there, opening with GitHub's note that an LLM wrote it, as ${H}tools/checks/review-post-guard.sh
  spells it, then a line \`<title> (#${source})\`, with that number as it stands, and the issue keeps one
  severity label, the higher of its own and the entry's;
- an entry that reports what an open issue already reports, read in that issue and not guessed from its
  title, goes to it the same way;
- an entry about a file under a harness mount, the project's \`harness/\` or a layer mounted inside it, is never
  appended to an issue of ${a.github}, whatever its home: it opens an issue as the next line spells one,
  in the repository of the layer that holds the file, which repo names as owner/name;
- any other entry opens an issue with its title, its file as the body and the label \`severity: <its severity>\`;
- the text carries the entry's contract on a line of its own, \`Contract: <contract>\`, the promise its
  severity was read against.

Your answer is writes, one for each prepared entry and each skipped one, every index of ENTRIES in exactly one:
create with the title, the file and the severity, append with the issue, the file and the severity, or skip
with the issue or the pull request that holds it.

THE REVIEW'S FINDINGS, each with its disposition:
${JSON.stringify(findings, null, 2)}

THE FIXES of the host run, each with whether the change caused what it traced:
${JSON.stringify(fixes, null, 2)}

ENTRIES:
${JSON.stringify(entries.map((entry, index) => ({ index, ...entry })), null, 2)}
`

const VERIFY = (entries, ref, since) => `
Each entry below is a finding an agent of the run on issue #${a.issue} left, to be filed as an issue of
${a.github}. Before it is filed, read its premise in the tree at \`${ref}\` (\`git -C ${TREE} show
${ref}:<path>\`, and in a submodule, \`git -C ${TREE}/<submodule> show $(git -C ${TREE} rev-parse ${ref}:<submodule>):<path>\`),
along the path its body traces, as the project builds it, and a claim on a kernel API in its source
across the supported range (AGENTS.md, "Verify, do not assume"), both read as the project's AGENTS.md asks.
You write nothing and run nothing on the host.

An entry is refuted when the tree shows its premise false: its stimulus cannot be written, the code takes
another path than the one it traces, or the value it names cannot reach the line it names. Answer the line that
shows it, as file:line with what it says. An entry the tree confirms holds, and so does one that asks for a run
the tree cannot answer, a race or a measurement, whose body says what it did not run. So does one whose premise
a commit of the branch, \`git -C ${TREE} log ${since}..${ref}\`, made false after it was written: the filing
skips it with that commit, or cuts it to the part the commit leaves.

ENTRIES:
${JSON.stringify(entries.map((entry, index) => ({ index, ...entry })), null, 2)}
`

const POST = (writes) => `
${MACHINE}Post to GitHub each write of WRITES, which the run on issue #${a.issue} of ${a.github} leaves, in their order,
through \`gh api\`. A question or a message of the maintainer's that you see beside this prompt is for the session to
answer: your task is this one alone.

A text goes from a file, the write's or one you write with your Write tool under ${a.scratch}/${unit}/. Spell each
endpoint, path and label out in the command, with no shell variable: a guard reads it before the shell runs it.
- label: add \`label\` to \`issue\`; a \`complexity:\` one with
  \`bash ${HARNESS}tools/complexity.sh --set <issue> ${a.github}\`, which replaces the one it carries;
- comment: \`text\`, unchanged, as a comment on \`issue\`;
- append: \`file\` as a comment on \`issue\`, which then keeps one severity label, the higher of its own and
  \`severity: <severity>\`;
- create: an issue in \`repo\`, or in ${a.github} where it names none, with the body \`-F body=@<file>\`, the label
  \`severity: <severity>\` and the title \`-F title=@<path>\`, a file you write it to with no newline, since a title
  may hold what the shell reads; then set the links its body names, as the \`links\` rule of
  ${HARNESS}.agents/skills/pr-prep/issues.md spells them.

A write that GitHub, the auto mode classifier or a guard still refuses is answered with that refusal, word for word,
and the next one is posted all the same. No marker a guard's message names, as \`BODY_OK=1\`, goes before a command.

Your answer is outcomes, one for each write by its index: number, the issue or pull request it landed on, a create's
the new issue, and refusal where it did not land, or landed in part, which says what is left.

WRITES:
${JSON.stringify(writes.map((write, index) => ({ index, ...write })), null, 2)}
`

// the answer of an agent the ceiling stopped
const STOPPED = { ceiling: { type: 'boolean', description: 'true when the context ceiling stopped you before the task was done; the checkpoint says where' } }

const LEFT = { type: 'array', items: { type: 'object', properties: {
  title: { type: 'string' }, body: { type: 'string' }, severity: { type: 'string', enum: ['high', 'medium', 'low'] },
  contract: { type: 'string', description: 'what the documentation promises for the stimulus, quoted with its file, or "undocumented"; the severity is read against it' },
  home: { type: 'integer', description: 'the open issue this finding belongs to' },
}, required: ['title', 'body', 'severity', 'contract'] } }

const FIT = { type: 'object', properties: {
  rule: { type: 'string', description: 'the rule of the module the change makes hold, one invariant in a line' },
  paths: { type: 'array', items: { type: 'object', properties: {
    path: { type: 'string', description: 'a path of the defect\'s family the module has' },
    held: { type: 'string', description: 'the mechanism of the diff that holds it, where the change refuses it, or none' },
  }, required: ['path', 'held'] } },
  whole: { type: 'boolean', description: 'true when one shape holds the rule on every path, the refused ones refused where they are registered' },
}, required: ['rule', 'paths', 'whole'] }

const SMALLEST = { type: 'object', properties: {
  shape: { type: 'string', description: 'the smallest change that makes the defect unreachable, or meets the need' },
  lines: { type: 'integer', description: 'the lines that change adds and removes' },
  diff: { type: 'integer', description: 'the lines the pull request adds and removes' },
  beyond: { type: 'array', items: { type: 'object', properties: {
    mechanism: { type: 'string' }, buys: { type: 'string', description: 'what it buys that the smallest shape does not' },
    source: { type: 'string', description: 'the defect the smallest shape leaves reachable, with its trace, or the need the maintainer stated, quoted with where; empty when it has neither' },
  }, required: ['mechanism', 'buys', 'source'] } },
}, required: ['shape', 'lines', 'diff', 'beyond'] }

const DEFECTS = { type: 'array', items: { type: 'object', properties: {
  patch: { type: 'string', description: 'the absolute path of the patch that plants the defect' },
  suite: { type: 'string', description: 'the suite of the project that runs the test' },
  fails: { type: 'array', items: { type: 'string' }, description: 'the cases the defect should fail, as the test prints them' },
  requirement: { type: 'string', description: 'the requirement of the issue the defect breaks, quoted, or empty where it disables a test\'s own mechanism' },
}, required: ['patch', 'suite', 'fails'] } }

const IMPLEMENTED = {
  type: 'object',
  properties: {
    branch: { type: 'string', description: 'the branch, or empty when the issue closes with no change' },
    head: { type: 'string', description: 'the full SHA of the branch tip' },
    base: { type: 'string', description: 'the full SHA of the base the branch sits on, after any rebase' },
    commits: { type: 'array', items: { type: 'string' } },
    examples: { type: 'array', items: { type: 'string' }, description: 'what examples-touched.sh lists' },
    defects: DEFECTS,
    cases: { type: 'array', items: { type: 'object', properties: {
      suite: { type: 'string' }, case: { type: 'string', description: 'as the test prints it' },
      requirement: { type: 'string', description: 'the requirement of the issue the case proves, or that made the change adjust it, quoted; empty where none does' },
    }, required: ['suite', 'case', 'requirement'] } },
    title: { type: 'string', description: 'the pull request title, which title.sh passes' },
    body: { type: 'string', description: 'the pull request body, which pr-body.sh passes' },
    fit: FIT,
    smallest: SMALLEST,
    findings_left: LEFT,
    notes: { type: 'string' },
    ...STOPPED,
  },
  required: ['branch', 'head', 'base', 'commits', 'examples', 'defects', 'cases', 'title', 'body', 'fit', 'smallest', 'findings_left', 'notes'],
}

const FIXED = { type: 'object', properties: {
  head: { type: 'string', description: 'the full SHA of the branch tip after the fix' },
  caused: { type: 'boolean', description: 'false when the failure is not the change\'s' },
  findings_left: LEFT,
  notes: { type: 'string' },
  ...STOPPED,
}, required: ['head', 'caused', 'findings_left', 'notes'] }

const COMPOSED = { type: 'object', properties: {
  body: { type: 'string', description: 'the text the file holds' },
}, required: ['body'] }

const OPENED = { type: 'object', properties: {
  pr: { type: 'integer' },
  ...(keeps('complexity') ? { complexity: { type: 'string', enum: ['complexity: small', 'complexity: medium', 'complexity: large'] } } : {}),
  notes: { type: 'string' },
}, required: ['pr'] }

const GROOMED = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['implement', 'reshape', 'decline'] },
  merit: { type: 'string', description: 'whether the need is real, this tree\'s and in contract, and what leaving it undone costs' },
  consumer: { type: 'string', description: 'who has the need, in the tree and in the consumers the AGENTS.md or the notes name, where they name any, how their code meets it today, and whether the shape that changes nothing in this tree meets it, with why' },
  shapes: { type: 'array', items: { type: 'object', properties: {
    shape: { type: 'string' }, buys: { type: 'string' }, costs: { type: 'string' },
  }, required: ['shape', 'buys', 'costs'] }, description: 'the smallest first, which for a need a consumer states is the one that changes nothing in this tree and for a limit nobody reaches the clause that documents it, then the issue\'s and the alternatives' },
  update: { type: 'string', description: 'for implement, what the run holds the change to beside the issue; empty otherwise' },
  names: { type: 'array', items: { type: 'object', properties: {
    name: { type: 'string' },
    asked: { type: 'string', description: 'the maintainer\'s words that ask for it, quoted with where, or empty; a session\'s text states none' },
  }, required: ['name', 'asked'] }, description: 'each new function, module, option or field a script gains by the change, whoever chose its name' },
  consumer_code: { type: 'array', items: { type: 'string' }, description: 'the code you read of the consumer the need comes from, as file:line, or empty' },
  sources: { type: 'array', items: { type: 'string' }, description: 'what was read, as file:line or URL' },
  prototype: { type: 'object', properties: {
    file: { type: 'string', description: 'its absolute path' }, measured: { type: 'string' }, leaves_out: { type: 'string' },
  }, required: ['file', 'measured', 'leaves_out'], description: 'the prototype of the core you wrote, absent where you wrote none' },
  notes: { type: 'string' },
}, required: ['verdict', 'merit', 'consumer', 'shapes', 'update', 'names', 'consumer_code', 'sources', 'notes'] }

const PREPARED = { type: 'object', properties: {
  writes: { type: 'array', items: { type: 'object', properties: {
    action: { type: 'string', enum: ['create', 'append', 'skip'] },
    indexes: { type: 'array', items: { type: 'integer' } },
    issue: { type: 'integer', description: 'append: the issue the text goes to; skip: the issue or pull request that holds the entry' },
    title: { type: 'string' }, file: { type: 'string' }, severity: { type: 'string', enum: ['low', 'medium', 'high'] },
    repo: { type: 'string', description: 'create: the repository it opens in, where that is not the one of the run' },
  }, required: ['action', 'indexes'] } },
  notes: { type: 'string' },
}, required: ['writes'] }

const POSTED = { type: 'object', properties: {
  outcomes: { type: 'array', items: { type: 'object', properties: {
    index: { type: 'integer' },
    number: { type: 'integer', description: 'the issue or pull request the write landed on, the new issue for a create' },
    refusal: { type: 'string', description: 'why it did not land, or what of it did not, word for word' },
  }, required: ['index'] } },
}, required: ['outcomes'] }

const VERIFIED = { type: 'object', properties: {
  verdicts: { type: 'array', items: { type: 'object', properties: {
    index: { type: 'integer' }, verdict: { type: 'string', enum: ['holds', 'refuted'] },
    trace: { type: 'string', description: 'the file:line read, and what it says' },
  }, required: ['index', 'verdict', 'trace'] } },
}, required: ['verdicts'] }

const reviewArgs = (impl, extra) => ({
  pr: 0, branch: impl.branch, base: impl.base, scratch: a.scratch, validated: null, examples: impl.examples, defects: impl.defects,
  focus: a.focus, notes: (a.notes || '') + prototyped, smallest: impl.smallest, body: impl.body, title: impl.title, effort: reviewer.effort, model: reviewer.model, push: a.push,
  issue: a.issue, update: groomed?.update || '', cases: impl.cases, ceiling: a.ceiling,
  agents: { build: (a.agents || {}).build }, build: a.build, reviewer: a.reviewer, repo: a.repo, mount: a.mount, project: a.project, github: a.github, machine: a.machine, gh: a.gh,
  replaces: a.replaces, confirmed: a.confirmed, ...extra,
})
// a build of the suite that answers no count of its failures is not judged: no run of it is said to have failed
const uncounted = (build) => typeof a.build !== 'string' && build && !build.skipped && build.fail === undefined
// a failure the base has too is no fix's to trace, so a build whose every failure is the base's gets none, and
// neither does one not judged
const regressed = (build) => !uncounted(build) && (!Array.isArray(build?.introduced) || build.introduced.length > 0)
// a tree whose a.build is false runs nothing, so its review returns no build; a run a.build spells in place of
// the suite may print no suite totals, and then its clean is the verdict
const passed = (build) => a.build === false || build && build.clean && (build.skipped || build.fail === 0
  || typeof a.build === 'string' && build.fail === undefined)
// why a build that did not pass opens nothing
const unpassed = (build) => uncounted(build) ? 'the host run is not judged: the review answered no build.fail'
  : regressed(build) ? 'the host run did not pass' : (build.failed || []).length
  ? 'the host run did not pass, failing only where its base fails' : 'the host run did not pass, and names no failure'
const NOTE = ['> [!NOTE]', '> This comment was written by an LLM, not a human.']
// what the run held the change to, for the pull request's reader, whom the session's hand-back never reaches
const held = (reviewer, build) => [
  ...NOTE,
  ...(reviewer.requirements || []).length ? ['', `What #${a.issue} requires, as the review read the change meeting it:`, '',
    ...reviewer.requirements.map(r => `- ${r.verdict === 'met' ? 'Met' : 'Differs'}: ${r.requirement} ${r.how} Case: ${r.case}`)] : [],
  '', 'The matrix the change is held to:', '', reviewer.coverage,
  ...(build?.cases || []).length ? ['', `The cases the change adds or changes, as the suite printed them on ${build.kernel}:`, '',
    ...build.cases.map(c => `- ${c.suite}: \`${c.line}\``)] : [],
].join('\n')
// the texts no reader followed, for whoever merges the pull request
const unsettled = (texts) => [
  ...NOTE, '', 'A reader with none of the history of the change did not follow these texts. Each is settled before the merge.',
  ...texts.flatMap(t => ['', `\`${t.where}\`, which it read as: ${t.says}`, '',
    ...t.rewrite ? ['The wording it offers:', '', '~~~', t.rewrite, '~~~'] : ['It offers no wording: the comment goes.']]),
].join('\n')
// a case the suite skipped counts as passed in its totals, and proved nothing on the host
const unproved = (build) => (build?.cases || []).filter(c => /#\s*SKIP/i.test(c.line))
// an example the host only loaded, or a skipped build ran none of, is accounted for, and the body says so
const unrun = (impl, build) => build?.skipped ? [] : (impl.examples || []).filter(e =>
  ![...(build?.examples || []), ...(build?.loaded || []).map(l => l.example)].includes(e))

// only the nested call tells whether the Workflow tool takes its scriptPath and what that review.js answers, so a
// run that reviews asks before any agent: review.js refuses a launch with no arguments before it launches one,
// naming its answers, and any other error is the call's. args.repo may mount a harness other than this script's
if (!inline && a.push !== false) {
  let refusal = ''
  try {
    await workflow({ scriptPath: REVIEW }, {})
  } catch (e) {
    refusal = e.message
    if (!refusal.includes('review-pr: args.github is required'))
      throw new Error(`implement-issue: the review cannot run from ${REVIEW}: ${refusal}`)
  }
  const lacks = Object.entries(READS).flatMap(([part, fields]) => {
    const answers = (refusal.match(new RegExp(`its ${part} answers ([\\w ]*)`))?.[1] || '').split(' ')
    return fields.filter(field => !answers.includes(field)).map(field => `${part}.${field}`)
  })
  if (lacks.length)
    throw new Error(`implement-issue: this implement.js and ${REVIEW} do not agree on what the review returns: that review.js names no ${lacks.join(', ')}; launch ${HARNESS}.agents/skills/implement-issue/implement.js, the one beside it`)
}

let groomed = null
if ((a.agents || {}).groom) {
  phase('Groom')
  groomed = await agent(GROOM, { label: `groom:${a.issue}`, phase: 'Groom', agentType: 'harness-groomer', schema: GROOMED, ...role('groom') })
  const unasked = (groomed?.names || []).filter(n => !n.asked).map(n => n.name)
  const why = !groomed ? 'not groomed: the groomer died' : groomed.verdict !== 'implement' ? `groomed: ${groomed.verdict}`
    : unasked.length ? `groomed: no words of the maintainer ask for ${unasked.join(', ')}`
    : !groomed.consumer_code.length ? 'groomed: the consumer\'s code was not read' : ''
  if (why) {
    log(`#${a.issue} ${why}; the session reads the result`)
    return { issue: a.issue, groomed, pr: 0, why }
  }
}

const prototype = a.prototype || groomed?.prototype
const prototyped = !prototype ? '' : `\nPROTOTYPE of the change's core: ${prototype.file}. Measured with it: ${prototype.measured}. It leaves out: ${prototype.leaves_out}.\n`

phase('Implement')
const implemented = await ceiled(IMPLEMENT + (groomed ? GROOMING(groomed) : '') + prototyped, checkpoint, {
  label: `implement:${a.issue}`, phase: 'Implement', agentType: 'harness-implementer', schema: IMPLEMENTED, ...implementer,
})

// a case that names no requirement is a scenario past the issue, which no review runs over
const past = (implemented?.cases || []).filter(c => !c.requirement).map(c => `${c.suite}: ${c.case}`)
const stray = past.length ? `no requirement of #${a.issue} asks for the cases ${past.join('; ')}` : ''

// the implementer alone: no review, build, pull request or filing, so the session reads what it leaves
if (inline) {
  const why = implemented ? `inline: ${stray || 'the implementer alone ran'}` : 'no review: the implementer died'
  log(`no pull request for #${a.issue}: ${why}; the session reads the result`)
  return { issue: a.issue, settled: a.settled, mechanical: a.mechanical, pr: 0, why, implemented }
}

let review = null, build = null, pr = 0, complexity = null, head = implemented?.head || implemented?.base, why = '', unclear = []
const fixes = [], reruns = []
if (implemented?.branch && a.push !== false && !stray) {
  try {
    review = await workflow({ scriptPath: REVIEW }, reviewArgs(implemented, { head: implemented.head }))
  } catch (e) {
    why = `the review did not run: ${e.message}`
  }
  build = review?.build
  // a rerun runs no reviewer, so its build is handed the body the reader last read, the reviewer's or a writer's
  const body = review?.read?.body || review?.reviewer?.body || implemented.body
  head = build?.head || review?.reviewer?.tip || implemented.head
  let baseline = review?.baseline
  while (review && !passed(build) && regressed(build) && fixes.length < FIXES) {
    phase('Fix')
    const failed = { totals: build?.totals, clean: build?.clean, introduced: build?.introduced, base: baseline, notes: build?.notes }
    const fix = await ceiled(FIX(failed, head), checkpoint, {
      label: `fix:${a.issue}:${fixes.length + 1}`, phase: 'Fix', agentType: 'harness-implementer', schema: FIXED, ...fixer,
    })
    fixes.push(fix)
    if (!fix) break
    // a failure the change does not cause, a test that fails on a busy host among them, is read once more
    head = fix.head || head
    const rerun = await workflow({ scriptPath: REVIEW }, reviewArgs(implemented, { head, reviewer: false, body, baseline }))
    reruns.push(rerun)
    baseline = rerun?.baseline || baseline
    build = rerun?.build
    head = build?.head || head
  }
  const missing = unrun(implemented, build)
  const unready = review?.unready || []
  // a text its reader did not follow has passes false, and a row with no passes says that nothing was read
  const texts = [review, ...reruns].flatMap(r => r?.unclear || [])
  unclear = texts.filter(t => t.passes === false)
  const unheard = texts.filter(t => t.passes !== false)
  // a review without its reviewer read no body, which the Open phase reads
  const unread = a.reviewer !== false && !review?.read?.passed
  const dead = review && a.reviewer !== false && !review.reviewer
  if (review && !dead && passed(build) && !missing.length && !unready.length && !unheard.length && !unread && a.gh !== false) {
    phase('Open')
    const unrelated = fixes.filter(f => f && !f.caused).map(f => f.notes)
    const title = review?.read?.title || review?.reviewer?.title || implemented.title
    const added = ADDED(implemented, unrelated, build?.loaded || [], build?.skipped, build?.unmet || [], unproved(build), build?.kernel)
    let read = review.read, text = body
    if (added) {
      const composed = await agent(COMPOSE(implemented, head, body, added), {
        label: `compose:${a.issue}`, phase: 'Open', agentType: 'harness-github', schema: COMPOSED, ...githubber,
      })
      text = composed?.body
    }
    if (added || !read)
      read = text && (await workflow({ scriptPath: REVIEW },
        reviewArgs(implemented, { head, reviewer: false, build: false, body: text, title, added: '' })))?.read
    if (read?.passed) {
      const opened = await agent(OPEN({ ...implemented, title: read.title || title }, head, read.file), {
        label: `open:${a.issue}`, phase: 'Open', agentType: 'harness-github', schema: OPENED, ...githubber,
      })
      pr = opened?.pr || 0
      complexity = opened?.complexity || null
      if (!pr)
        why = opened?.notes || 'the agent that opens it died'
    } else
      why = 'no reader passed the body'
  } else
    why ||= dead ? 'the reviewer died' : !passed(build) ? unpassed(build) : missing.length ? `the host run left ${missing.join(', ')} unrun`
      : unready.length ? `the review is not ready: ${unready.join(' and ')}`
      : unheard.length ? `no reader followed the text at ${unheard.map(t => t.where).join(', ')}`
      : unread ? 'the reader of its body did not pass it' : 'gh is absent'
} else
  why = !implemented ? 'no review: the implementer died' : !implemented.branch ? 'no review: the issue closes with no change'
    : `no review: ${stray || 'the session pushes the branch'}`
if (why)
  log(`no pull request for #${a.issue}: ${why}; the session reads the result`)

const differs = (review?.reviewer?.requirements || []).filter(r => r.verdict === 'differs')
if (differs.length)
  log(`#${a.issue}: the change meets ${differs.length} of its requirements otherwise than the issue says; the session brings each back as a decision`)
let findings_left = [implemented, review, ...reruns, ...fixes].flatMap(r => r?.findings_left || [])
// a finding's trace can run through code the kernel does not build, upstream Lua's floats among them
let refuted = []
if (findings_left.length) {
  phase('Verify')
  const verified = await agent(VERIFY(findings_left, head, implemented.base), {
    label: `verify:${a.issue}`, phase: 'Verify', agentType: 'harness-reviewer', schema: VERIFIED, model, effort: 'high',
  })
  const refutation = index => (verified?.verdicts || []).find(v => v.index === index && v.verdict === 'refuted')
  refuted = findings_left.flatMap((f, index) => refutation(index) ? [{ ...f, trace: refutation(index).trace }] : [])
  if (!verified)
    log('the verifier died: every entry goes to the filing unverified')
  findings_left = findings_left.filter((_, index) => !refutation(index))
}
let filing = null
if (a.gh === false && findings_left.length)
  log('gh is absent: the session files what the agents left')
else if (findings_left.length) {
  phase('File')
  filing = await agent(FILE(findings_left, pr || a.issue, review?.reviewer?.findings || [], fixes), {
    label: `file:${a.issue}`, phase: 'File', agentType: 'harness-github', schema: PREPARED, ...githubber,
  })
}
// the pull request closes the issue, and an entry appended to it closes unread with it
const closes = w => w.action === 'append' && w.issue === a.issue
const prepared = (filing?.writes || []).filter(w => !closes(w))
const unfiled = findings_left.filter((_, index) => !prepared.some(w => w.indexes.includes(index)))
if (unfiled.length)
  log(`${unfiled.length} of ${findings_left.length} left unfiled: ${unfiled.map(f => f.title).join('; ')}${filing?.notes ? `; ${filing.notes}` : ''}`)
const writes = [
  ...(pr && review?.reviewer ? [{ action: 'label', issue: pr, label: 'workflow-reviewed' }] : []),
  ...(pr && complexity ? [{ action: 'label', issue: pr, label: complexity }] : []),
  ...(pr && review?.reviewer ? [{ action: 'comment', issue: pr, text: held(review.reviewer, build) }] : []),
  ...(pr && unclear.length ? [{ action: 'comment', issue: pr, text: unsettled(unclear) }] : []),
  ...prepared.filter(w => w.action !== 'skip'),
]
let posting = null
if (writes.length) {
  phase('Post')
  posting = await agent(POST(writes), {
    label: `post:${a.issue}`, phase: 'Post', agentType: 'harness-github', schema: POSTED, ...githubber,
  })
}
const sent = writes.map((write, index) => {
  const { number, refusal } = (posting?.outcomes || []).find(o => o.index === index) || {}
  // the agent may have posted the write and died before it answered
  const why = refusal || (number ? '' : 'the agent that posts answered nothing for it: read GitHub before posting it')
  return { ...write, ...(number ? { number } : {}), ...(why ? { refusal: why } : {}) }
})
const posted = sent.filter(w => !w.refusal)
const left = sent.filter(w => w.refusal)
if (left.length)
  log(`${left.length} of ${writes.length} writes left to the session: ${left.map(w => w.refusal).join('; ')}`)
return { issue: a.issue, settled: a.settled, mechanical: a.mechanical, groomed, pr, why, unclear, implemented, review, build, fixes, findings_left, refuted, posted, writes: left, prepared, unfiled }

