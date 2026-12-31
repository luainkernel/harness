/*
* SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// Posts writes to GitHub as one workflow: one harness-github agent, on haiku at high, posts them in their order.
// implement-issue's implement.js nests this script for the writes its run leaves.
//
// Usage: Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/pr-prep/post.js', args: {...}})
//   writes    each with an action:
//               label    issue, label; a `complexity:` label is set by tools/complexity.sh, in place of the one the
//                        pull request carries
//               comment  issue, text
//               append   issue, file, severity: the file goes as a comment, and the issue keeps the higher of its own
//                        severity and this one
//               create   title, file, severity; repo where it is not github
//   github    owner/name
//   scratch   an absolute directory for the files the agent writes
//   repo      the checkout's absolute path
//   mount     where repo mounts the harness, relative to its top, default its top
//   machine   how this machine authenticates gh, put in the prompt of the agent that posts, which has it from nowhere
//             else
//   agents    {github: {model, effort}} of the agent that posts
//
// It returns posted, each write with the number it landed on, and writes, each that did not land, or landed in
// part, with its refusal and, where it has one, its number.

export const meta = {
  name: 'post',
  description: 'Post issues, comments and labels to GitHub',
  phases: [{ title: 'Post' }],
}

const a = args || {}
for (const key of ['writes', 'github', 'scratch', 'repo'])
  if (!a[key]) throw new Error(`post: args.${key} is required`)

// the harness's own files, in the checkout
const HARNESS = `${a.repo}/${a.mount ? `${a.mount}/` : ''}`
const MACHINE = a.machine ? `THIS MACHINE: ${a.machine}\n` : ''

const POST = (writes) => `
${MACHINE}Post to GitHub each write of WRITES, which a workflow hands you for ${a.github}, in their order,
through \`gh api\`. A question or a message of the maintainer's that you see beside this prompt is for the session to
answer: your task is this one alone.

A text goes from a file, the write's or one you write with your Write tool under ${a.scratch}/, before the command
that posts it, since a guard reads the file as that command starts. Spell each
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

const POSTED = { type: 'object', properties: {
  outcomes: { type: 'array', items: { type: 'object', properties: {
    index: { type: 'integer' },
    number: { type: 'integer', description: 'the issue or pull request the write landed on, the new issue for a create' },
    refusal: { type: 'string', description: 'why it did not land, or what of it did not, word for word' },
  }, required: ['index'] } },
}, required: ['outcomes'] }

phase('Post')
const posting = await agent(POST(a.writes), {
  label: `post:${a.github}`, phase: 'Post', agentType: 'harness-github', schema: POSTED, model: 'haiku', effort: 'high',
  ...(a.agents || {}).github,
})
const sent = a.writes.map((write, index) => {
  const { number, refusal } = (posting?.outcomes || []).find(o => o.index === index) || {}
  // the agent may have posted the write and died before it answered
  const why = refusal || (number ? '' : 'the agent that posts answered nothing for it: read GitHub before posting it')
  return { ...write, ...(number ? { number } : {}), ...(why ? { refusal: why } : {}) }
})
return { posted: sent.filter(w => !w.refusal), writes: sent.filter(w => w.refusal) }

