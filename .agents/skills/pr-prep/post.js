/*
* SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// Posts writes to GitHub as one workflow: one harness-github agent, on haiku at high effort, posts them in their
// order. A text that needs a reader is read first by review.js, with reviewer and build false: the title and the
// body of a pull request, and with args.issues the body of a new issue. One the reader fails is not posted.
// implement-issue's implement.js nests this script for the writes of its run, and since workflow() nests one
// level, it hands it none that needs a reader.
//
// Usage: Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/pr-prep/post.js', args: {...}})
//   writes    each with an action:
//               label    issue, label; a `complexity:` label is set by tools/complexity.sh, in place of the one the
//                        pull request carries
//               comment  issue, text
//               append   issue, file, severity: the file goes as a comment, and the issue keeps the higher of its own
//                        severity and this one
//               create   title, body or file, severity (low, medium or high); repo where it is not github; each link
//                        the body names is set, to an epic ("Part of #<epic>.") or to an issue it waits on
//               pull     title, body, branch, head (its full SHA), base, default trunk, which the checkout holds as
//                        origin/<base> for the reader; opened as a draft where base is not trunk, and labelled
//                        complexity: where the project keeps that convention
//             and, on any, markers, {<name>_OK: what the session did}: the agent puts <name>_OK=1 before the write's
//             command, for a guard that refuses it without one, and the session answers for having done what it says
//   github    owner/name
//   scratch   an absolute directory for the files the agents write
//   repo      the checkout's absolute path, under a directory the session may read, or the Workflow tool refuses to
//             load its review.js
//   mount, project  as implement.js takes them
//   machine   how this machine authenticates gh, put in the prompt of the agent that posts, which has it from nowhere
//             else
//   trunk     the branch the repository merges into, default master
//   issues    the issues key of the project's .agents/harness.conf, where it names one: the body of a create is
//             then read
//   replaces, rules  as review.js takes them
//   kind, row, reason, confirmed  as review.js takes them, which the reader of a pull request's title and body runs
//             on, workflow-effort-guard.sh writing row from kind
//   agents    {github: {model, effort}} of the agent that posts
//
// It returns posted, each write with the number it landed on; writes, each that did not land, or landed in part,
// with its refusal; and unclear, each comment or passage of a pull request's change its reader did not follow. A
// write that was read carries the title and the body review.js returned, which it may have rewritten, and read, the
// reader's answer.

export const meta = {
  name: 'post',
  description: 'Post issues, comments, labels and pull requests to GitHub, a text that needs a reader read first',
  phases: [{ title: 'Read' }, { title: 'Post' }],
}

const a = args || {}
for (const key of ['writes', 'github', 'scratch', 'repo'])
  if (!a[key]) throw new Error(`post: args.${key} is required`)
for (const write of a.writes) {
  const named = JSON.stringify(write.title || write.issue)
  // pr-body-guard.sh refuses a new issue with no severity label, once its reader and the agent ran
  if (write.action === 'create' && !/^(low|medium|high)$/.test(write.severity))
    throw new Error(`post: the new issue ${named} takes a severity, low, medium or high (.agents/skills/review-pr/process.md, "Findings")`)
  if (!Object.values(write.markers || {}).every(did => typeof did === 'string' && did.trim()))
    throw new Error(`post: a marker of the write ${named} does not say what the session did`)
}

// the harness's own files, in the checkout
const HARNESS = `${a.repo}/${a.mount ? `${a.mount}/` : ''}`
// the checkout of the repository under change, the project's submodule where a project is named
const TREE = a.project ? `${a.repo}/${a.project}` : a.repo
const REVIEW = `${HARNESS}.agents/skills/review-pr/review.js`
const MACHINE = a.machine ? `THIS MACHINE: ${a.machine}\n` : ''
const trunk = a.trunk || 'master'
const keeps = (name) => !(a.replaces || '').split(/\s+/).includes(name)

const POST = (writes) => `
${MACHINE}Post to GitHub each write of WRITES, which a workflow hands you for ${a.github}, in their order,
through \`gh api\`. A question or a message of the maintainer's that you see beside this prompt is for the session to
answer: your task is this one alone.

A text goes from a file, the write's or one you write with your Write tool under ${a.scratch}/, before the command
that posts it, since a guard reads the file as that command starts. Spell each
endpoint, path and label out in the command, with no shell variable: a guard reads it before the shell runs it.
- label: add \`label\` to \`issue\`; a \`complexity:\` one with
  \`bash ${HARNESS}tools/complexity.sh --set <issue> ${a.github} <token file>\`, which replaces the one it carries;
- comment: \`text\`, unchanged, as a comment on \`issue\`;
- append: \`file\` as a comment on \`issue\`, which then keeps one severity label, the higher of its own and
  \`severity: <severity>\`;
- create: an issue in \`repo\`, or in ${a.github} where it names none, with the body \`-F body=@<file>\`, the label
  \`severity: <severity>\` and the title \`-F title=@<path>\`, a file you write it to with no newline, since a title
  may hold what the shell reads; then set the links its body names, as the \`links\` rule of
  ${HARNESS}.agents/skills/pr-prep/issues.md spells them;
- pull: a pull request in ${a.github} of \`branch\` against \`base\`, with the body \`-F body=@<file>\`, the title
  as a create's and \`-F draft=true\` where \`draft\`. Push \`head\` to \`branch\` from
  ${TREE} first where GitHub's tip of it is not that SHA. One GitHub already has open for the branch is that one, not
  opened twice${keeps('complexity') ? '; then label it `complexity:`, as a label write does' : ''}.

A write that GitHub, the auto mode classifier or a guard still refuses is answered with that refusal, word for word,
and the next one is posted all the same. No marker a guard's message names, as \`BODY_OK=1\`, goes before a command, but
\`<name>=1\` for each name the write's \`markers\` holds, before that write's command: the session answers for it.

Your answer is outcomes, one for each write by its index: number, the issue or pull request it landed on, a create's
or a pull's the new one, and refusal where it did not land, or landed in part, which says what is left. A write that
landed whole carries no refusal, whatever was refused on the way.

WRITES:
${JSON.stringify(writes.map(({ body, read, ...write }, index) => ({ index, ...write, ...(write.file ? {} : { body }) })), null, 2)}
`

const POSTED = { type: 'object', properties: {
  outcomes: { type: 'array', items: { type: 'object', properties: {
    index: { type: 'integer' },
    number: { type: 'integer', description: 'the issue or pull request the write landed on, the new one for a create or a pull' },
    refusal: { type: 'string', description: 'why it did not land, or what of it did not, word for word' },
  }, required: ['index'] } },
}, required: ['outcomes'] }

// pr-body-guard.sh refuses a pull request's body no reader passed, and a new issue's where the project keeps rules
// for one, which args.issues names
const needsReader = write => write.action === 'pull' || write.action === 'create' && a.issues && write.body

// reads the text of a write with review.js, and leaves the write in ready, with the file to post, or in held
const readFirst = async (write, index) => {
  let review = null, refusal = 'no reader passed it'
  try {
    review = await workflow({ scriptPath: REVIEW }, {
      // review.js names its files by the branch, which for an issue is only a name for the text
      ...(write.action === 'pull' ? { branch: write.branch, head: write.head, base: `origin/${write.base}` }
        : { branch: `issue-${index}-${write.title.toLowerCase().replace(/[^a-z0-9]+/g, '-').slice(0, 40)}`, issues: a.issues }),
      pr: 0, title: write.title, body: write.body, reviewer: false, build: false, github: write.repo || a.github,
      scratch: a.scratch, repo: a.repo, mount: a.mount, project: a.project, replaces: a.replaces, rules: a.rules,
      kind: a.kind, row: a.row, reason: a.reason, confirmed: a.confirmed,
    })
  } catch (e) {
    refusal = `the reader did not run: ${e.message}`
  }
  unclear.push(...(review?.unclear || []))
  const { passed, file, title, body, answer } = review?.read || {}
  // review.js may return the title and the body rewritten: those replace the ones the launch gave
  const text = { ...write, title: title || write.title, body: body || write.body, ...(answer ? { read: answer } : {}) }
  if (passed) ready.push({ ...text, file })
  else held.push({ ...text, refusal })
}

const unclear = [], held = [], ready = []
// a write an earlier run returned is passed again as it came, so its refusal is dropped
for (const [index, { refusal, ...given }] of a.writes.entries()) {
  const base = given.base || trunk
  const write = given.action === 'pull' ? { ...given, base, draft: base !== trunk } : given
  if (needsReader(write)) {
    phase('Read')
    await readFirst(write, index)
  } else
    ready.push(write)
}

let posting = null
if (ready.length) {
  phase('Post')
  posting = await agent(POST(ready), {
    label: `post:${a.github}`, phase: 'Post', agentType: 'harness-github', schema: POSTED, model: 'haiku', effort: 'high',
    ...(a.agents || {}).github,
  })
}
const sent = ready.map((write, index) => {
  const { number, refusal } = (posting?.outcomes || []).find(o => o.index === index) || {}
  // the agent may have posted the write and died before it answered
  const why = refusal || (number ? '' : 'the agent that posts answered nothing for it: read GitHub before posting it')
  return { ...write, ...(number ? { number } : {}), ...(why ? { refusal: why } : {}) }
})
return { posted: sent.filter(w => !w.refusal), writes: [...held, ...sent.filter(w => w.refusal)], unclear }

