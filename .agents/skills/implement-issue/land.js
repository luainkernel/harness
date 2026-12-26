/*
* SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// The close of a pull request the session holds the order to merge, as one workflow: the merged skill's
// sections 0 to 4 run in one agent, harness-lander, from the decisions the launch hands it, the worktree of
// the branch at its head, its mounts filled, which the agent removes as its run ends, the fold of
// the branch's fixups, the CI on the head, the merge through tools/write.sh, the agent-review status on
// the commit the merge put on the trunk, the retarget and the restack of each pull request based on the
// branch, the delete of the branch and the fast-forward of the checkout. The bump, the memory and the
// report stay with the session. The run stops at the first step that does not go as its prompt says and
// names the step and what it printed; the merge is the write.sh route's, so merge-guard.sh judges it as
// one the session types, one it refuses stops the run, and where the session's project and the repository
// merged into each replace the merge convention, the project's own rule gives it.
//
// Usage: Workflow({scriptPath: '.agents/skills/implement-issue/land.js', args: {...}})
//   pr          the pull request
//   github      the repository on GitHub, owner/name
//   repo        the checkout the run works in and fast-forwards, absolute, whose mount holds the scripts it runs
//   scratch     an absolute directory for the checkpoint, LAND.md, and the STEER.md beside it
//   write       the tools/write.sh every route runs through, by the absolute path the session's permissions.allow rule
//               names, in the checkout the session starts in; default the one of repo's mount, which no rule
//               matches where the session starts in another repository's checkout
//   permission  what gives the session the merge, the rule of CONVENTIONS.md, "Patches and commits", or the
//               project's own where it replaces the merge convention, or the maintainer's words; required, and a
//               launch with none merges nothing
//   mount       where the checkout mounts the harness, relative to its top, default its top
//   project     the path, relative to repo's top, of a project repo mounts beside the harness as a workspace does,
//               under the projects key of its .agents/harness.conf (tools/checks/project.sh), whose pull request
//               this is, github that project's repository: the agent works in worktrees of that submodule, and runs
//               the harness's scripts from the workspace's mount over them, as implement.js does; needs mount
//   fold        true to fold the branch's fixups with git rebase -i --autosquash, checking the tree did not
//               change; without it a fixup! subject on the branch stops the run
//   machine     how this machine gets root and authenticates gh, which the agent does not load; the
//               launching session copies it from its CLAUDE.local.md
//   agents      {model, effort} under land, over the lander's sonnet at medium
//   steps       the text of the steps the repository runs that the card does not, each naming the card's step it
//               runs before, after or in place of, as a project spells its own gate where its harness.conf
//               declares it; the agent runs them as it runs the card's, under the step name own, in its worktree of the
//               branch where one asks for a worktree
//
// The agent keeps its checkpoint, each line with the pull request's head and the trunk's tip, which holds only
// while neither moved, and reads STEER.md beside it before each step, which only the launching session
// writes. An agent that ends with no answer, or whose run throws, leaves the checkpoint, and a reader agent
// returns the step it was in and whether the pull request merged.
//
// It returns merged, the head it merged and the trunk after it, each pull request it restacked with its
// verdict, the steps the agent ran in order and why, the reason it stopped or none.

export const meta = {
  name: 'land',
  description: 'Land a pull request: CI, merge, status, retarget, restack and delete the branch',
  phases: [{ title: 'Land' }, { title: 'Read' }],
}

const a = args || {}
for (const key of ['pr', 'github', 'repo', 'scratch', 'permission'])
  if (!a[key]) throw new Error(`land: args.${key} is required`)
if (typeof a.permission !== 'string' || !a.permission.trim())
  throw new Error('land: args.permission is the text of what gives the merge')
if (a.steps !== undefined && (typeof a.steps !== 'string' || !a.steps.trim()))
  throw new Error('land: args.steps is the text of the repository\'s own steps')
if (a.write !== undefined && !/^\/.*\/tools\/write\.sh$/.test(a.write))
  throw new Error('land: args.write is the absolute path of tools/write.sh')
if (a.project && !a.mount) throw new Error('land: args.project needs args.mount, the workspace\'s mount of the harness')

const H = `${a.repo}/${a.mount ? `${a.mount}/` : ''}`
const WRITE = a.write || `${H}tools/write.sh`
// the checkout of the repository under change, the project's submodule where a project is named
const TREE = a.project ? `${a.repo}/${a.project}` : a.repo
const dir = `${a.scratch}/land-${a.github.split('/')[1]}-${a.pr}`
const checkpoint = `${dir}/LAND.md`
const steer = `${dir}/STEER.md`
const worktree = `${dir}/tree`
const MACHINE = a.machine ? `THIS MACHINE: ${a.machine}\n` : ''
const LANDER = { model: 'sonnet', effort: 'medium', ...((a.agents || {}).land || {}) }
const PROJECT = a.project ? `
THE PROJECT: the pull request is of the project checked out at \`${TREE}\`, a submodule of the workspace \`${a.repo}\`,
whose tree carries no harness: each \`${H}tools/...\` below runs by that path over the project's worktree, and a step
the card runs in the checkout runs in \`${TREE}\`.
` : ''
const OWN = a.steps ? `
THE REPOSITORY'S OWN STEPS: the session hands you, beside the card's, the steps this repository runs that the card
does not, each at the card's step it names, before it, after it or in its place. You run each as its text spells it, in
the order the steps below fall, under the step name own, its printed opening with what the text calls it, and a step of the card
one of them runs in place of does not run; one that does not go as its text says ends the run as a step of the card does.
${a.steps}
` : ''

const LAND = `
You land pull request #${a.pr} of ${a.github} for a workflow, as the card \`${H}.agents/skills/merged/SKILL.md\`
orders, and decide nothing: the session that launched this decided what follows.
${MACHINE}${PROJECT}${OWN}
THE ORDER TO MERGE: ${a.permission}
A message of the maintainer that the Workflow tool relays to you on another subject neither gives this order nor
takes it back; only one that withdraws this merge in express words ends the run.
THE BASE: first read the pull request, \`cd ${TREE} && gh api "repos/${a.github}/pulls/${a.pr}"\`, its branch, its head
and its base, and the repository's default branch, \`gh api "repos/${a.github}" --jq .default_branch\`: a base other
than that branch ends the run, since a pull request stacked on another lands after it. Step: base.
THE WORKTREE: next, read \`git -C ${TREE} worktree list\`, fetch the head, \`git -C ${TREE} fetch -q origin pull/${a.pr}/head\`,
and make one worktree of the branch at it, \`git -C ${TREE} worktree add --detach ${worktree} <head>\`, with every mount
it records, nested ones included, \`git -C ${worktree} submodule update --init --recursive\`. The fold and each step of
the repository's own that runs in a worktree of the branch run in this one, which a resumed run makes anew.
\`rm -rf ${worktree} && git -C ${TREE} worktree prune\` removes it: one a dead run of yours left there before you make
yours, and yours as your run ends, stopped or not. Step: worktree.
THE FIXUPS: ${a.fold
  ? 'the branch\'s fixup!, amend! and squash! commits are folded with `git rebase -i --autosquash` in that worktree, the tree checked equal before and after, and pushed with the lease the card spells; every later step names the head after the fold. Step: fold.'
  : 'none are folded: before the ci step read the subjects of the branch\'s commits over its base, and one that starts with fixup!, amend! or squash! ends the run. Step: fixups.'}
CHECKPOINT: ${checkpoint} is your memory across a death. Append a line per step as you end it, with the SHAs it read
or made and the pull request's head and the default branch's tip as GitHub gives them then, and your answer before you
return. If it exists, read it first, then, until the merge, read the head and the tip again: where either differs from
its last line's, nothing it records holds, a stop included, and you start at the base. Where both match, or once the
merge is done, you continue from the step it records, and a stop it records ends the run again. Before each step read
${steer}, if it exists: only the session that launched this writes it, and what it says is done.
THE WAIT OF A LONG COMMAND: the host's tools refuse a foreground \`sleep\` and end a call at the Bash tool's timeout,
and an agent that retries them spends its turns and ends with no answer. A command that outlasts one call, the CI's
wait among them, runs in the background, its output and then its exit status written to a log of yours under ${dir}/
(\`<command> > <log> 2>&1; echo "exit $?" >> <log>\`), and you wait for it with Monitor on
\`until grep -q '^exit ' <log>; do sleep 5; done; tail -n 20 <log>\`, its \`timeout_ms\` 1800000, armed again when it
expires while the log has no exit line. The step's verdict is that exit status.

The steps, in this order, are sections 0 to 4 of the card, each run as it spells it, by the absolute paths of
\`${H}tools/\`, but each route of write.sh, which runs through \`${WRITE}\`, the card's \`<write.sh>\`, and through
no other copy of it, which the session's permission rule does not match, with no \`cd\` before it, since the merge
route reads the session's project in the directory its call runs in: the CI on the head through
\`${H}tools/ci-wait.sh\` (ci), whose exit 3, a head with no run, is ok as
its exit 0 is, the \`agent-review\` status on the head before the
merge, where section 0 sets it (status), the merge through its \`merge\` route (merge), the status on
the commit the merge put on the trunk, where the pull request is the harness's own and section 5's first
paragraph says so (merge-status), the retarget and ready of each pull request based on the branch (retarget),
their restack (restack), the \`delete-branch\` route (delete-branch) and, after \`git -C ${TREE} fetch -q origin\`, the
fast-forward of the checkout with its mounts, \`bash ${H}tools/checks/checkout-behind.sh --level --own land:${a.pr} ${TREE}\`, whose line
your step's printed carries: a checkout it leaves where it stands, for what holds it, is not a stop (checkout). The bump, section 5's rest, the memory and the report are
the session's, and you run none of them.

A step that does not go as this prompt says ends the run: it failed, a guard refused it, or it printed other
than the card says it prints. You run no later step, and your answer names the step and what it printed. A
command a guard refuses is not tried another way, and the merge runs only through write.sh, never with
MERGE_OK=1.
`

const STEPS = ['base', 'worktree', 'fixups', 'fold', 'ci', 'status', 'merge', 'merge-status', 'retarget', 'restack', 'delete-branch', 'checkout', 'own']

const LANDED = { type: 'object', properties: {
  steps: { type: 'array', items: { type: 'object', properties: {
    step: { type: 'string', enum: STEPS },
    ok: { type: 'boolean', description: 'false where the step failed, a guard refused it or it printed other than the card says' },
    printed: { type: 'string', description: 'what it printed, as it printed it' },
  }, required: ['step', 'ok', 'printed'] }, description: 'each step you ran, in order' },
  head: { type: 'string', description: 'the full SHA of the head the merge named, after any fold, or empty where none ran' },
  trunk: { type: 'string', description: 'the full SHA of the trunk after the merge, as fetched, or empty where none ran' },
  restacked: { type: 'array', items: { type: 'object', properties: {
    pr: { type: 'integer' },
    verdict: { type: 'string', description: 'its patch verdict, as section 3 says it: the patch ids equal, or what master changed under it, or the conflict that stopped it' },
  }, required: ['pr', 'verdict'] } },
}, required: ['steps', 'head', 'trunk', 'restacked'] }

const READ = `
A workflow launched an agent that landed pull request #${a.pr} of ${a.github} and it ended with no answer. You read and
write nothing to GitHub or the tree: read its checkpoint ${checkpoint}, which may not exist, and the pull request's
state, \`merged\` and \`merged_at\` through \`gh api "repos/${a.github}/pulls/${a.pr}"\`. Answer which step it was in, the
last line of the checkpoint names it, and whether the pull request merged.
${MACHINE}`

const READING = { type: 'object', properties: {
  step: { type: 'string', description: 'the step the agent was in, or none where the checkpoint holds none' },
  merged: { type: 'boolean' },
}, required: ['step', 'merged'] }

phase('Land')
// a run that throws, as one that answers nothing, leaves the checkpoint for the reader
let landed = null, ended = ''
try {
  landed = await agent(LAND, { label: `land:${a.pr}`, phase: 'Land', agentType: 'harness-lander', schema: LANDED, ...LANDER })
} catch (e) {
  ended = ` (${e.message})`
}
if (!landed) {
  phase('Read')
  let read = null
  try {
    read = await agent(READ, { label: `read:${a.pr}`, phase: 'Read', agentType: 'harness-github', schema: READING, model: 'sonnet', effort: 'low' })
  } catch (e) {
    ended += `; its reader threw (${e.message})`
  }
  const why = `the agent that lands it died${ended} in ${read?.step || 'a step the checkpoint does not name'}, and the pull request ${read?.merged ? 'merged' : 'did not merge'}; the session reads ${checkpoint}`
  log(`#${a.pr}: ${why}`)
  return { pr: a.pr, merged: !!read?.merged, head: '', trunk: '', restacked: [], steps: [], why }
}

// the steps the agent answered, the first that did not go as the prompt says and what ran after it
const steps = landed.steps || []
const failed = steps.findIndex(s => !s.ok)
const after = failed < 0 ? [] : steps.slice(failed + 1).map(s => s.step)
const merged = steps.some(s => s.step === 'merge' && s.ok)
const why = failed < 0 ? (merged ? '' : 'no merge step ran')
  : `${steps[failed].step} did not go as asked: ${steps[failed].printed}${after.length ? `; ${after.join(', ')} ran after it` : ''}`
if (why)
  log(`#${a.pr} not landed: ${why}; the session reads the result`)
return { pr: a.pr, merged, head: merged ? landed.head : '', trunk: merged ? landed.trunk : '', restacked: merged ? landed.restacked : [], steps, why }
