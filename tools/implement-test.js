/*
* SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// Runs implement.js, land.js, review.js, post.js or new-files.js over the answers a JSON file holds and holds its result to theirs; implement-test.sh says how.

const fs = require('fs')
const path = require('path')
const answers = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'))
const skills = path.join(__dirname, '..', '.agents', 'skills')
// each workflow's script and what a launch of it names beyond github, scratch and repo
const workflows = {
  implement: ['implement-issue/implement.js', { issue: 1, effort: 'low', settled: 's', mechanical: 'none' }],
  land: ['implement-issue/land.js', { pr: 1, permission: 'p' }],
  review: ['review-pr/review.js', { pr: 1, branch: 'b', head: 'h', base: 'b0' }],
  post: ['pr-prep/post.js', {}],
  'new-files': ['../../tools/new-files.js', { checkout: '/repo', mount: 'harness', files: [{ blob: 'b1', path: 'tools/a.sh' }] }],
}
const [script, named] = workflows[answers.workflow || 'implement']
// the Workflow tool runs a script as the body of an async function, so it may return and await at its top
const compile = file => new (Object.getPrototypeOf(async function () {}).constructor)(
  'args', 'agent', 'workflow', 'log', 'phase', 'parallel', fs.readFileSync(file, 'utf8').replace(/^export /m, ''))
const run = compile(path.join(skills, script))
const args = { github: 'owner/name', scratch: '/scratch', repo: '/repo', ...named, ...answers.args }
// what the run hands an agent, its prompt, or a nested review, its arguments as JSON, lacks of the strings
// prompted lists under the first word of the agent's label or under review
const lacking = []
const prompted = (word, text) => {
  for (const want of (answers.prompted || {})[word] || [])
    if (!text.includes(want))
      lacking.push(`${word} lacks ${want}`)
}
const launched = []
const agent = async (prompt, options) => {
  const word = options.label.split(':')[0]
  launched.push(word)
  prompted(word, prompt)
  // options maps such a word to the model and effort its agent must run at
  for (const [key, want] of Object.entries((answers.options || {})[word] || {}))
    if (options[key] !== want)
      lacking.push(`${word} runs at ${key} ${options[key]}`)
  // requires maps such a word to the fields the schema of its agent's answer must require
  for (const field of (answers.requires || {})[word] || [])
    if (!options.schema.required.includes(field))
      lacking.push(`${word} may leave out ${field}`)
  // throws maps such a word to the message the agent's run throws with
  if ((answers.throws || {})[word])
    throw new Error(answers.throws[word])
  return answers[word] ?? null
}
// a list answers one nested review a call, in order
const reviews = [].concat(answers.review ?? null)
// what the Workflow tool throws where a nested script nests another
const nested = async () => { throw new Error('workflow() cannot be called from within a child workflow') }
const workflow = async (options, reviewArgs) => {
  // unreadable is the message the tool refuses the scriptPath with, whatever the arguments
  if (answers.unreadable)
    throw new Error(answers.unreadable)
  // a call that names no github asks whether review.js can be nested: review.js itself answers it, and an agent
  // it reached would be listed in launched
  if (!reviewArgs.github)
    return compile(path.join(skills, 'review-pr', 'review.js'))(reviewArgs, agent, workflow, () => {}, () => {})
  // a nested post.js runs itself, over the same agents, and nests nothing
  if (options.scriptPath.endsWith('/post.js'))
    return compile(path.join(skills, 'pr-prep', 'post.js'))(reviewArgs, agent, nested, () => {}, () => {})
  launched.push('review')
  prompted('review', JSON.stringify(reviewArgs))
  const review = reviews.length > 1 ? reviews.shift() : reviews[0]
  if (typeof review === 'string')
    throw new Error(review)
  return review
}
// a run that throws, a launch the script refuses among them, has its message for its why
const parallel = thunks => Promise.all(thunks.map(thunk => thunk()))
run(args, agent, workflow, () => {}, () => {}, parallel).catch(e => ({ why: e.message })).then(result => {
  const why = result.why || '', want = answers.why || ''
  if (want ? !why.startsWith(want) : why) {
    console.log(why || 'no why')
    process.exitCode = 1
  }
  // the agents and reviews the run launched, in order, as a list of their first words holds them; and each key of
  // returned, which the result carries as the answer of the agent whose first word its value is
  if (answers.launched && JSON.stringify(launched) !== JSON.stringify(answers.launched))
    lacking.push(`launched ${launched.join(' ')}, not ${answers.launched.join(' ')}`)
  for (const [key, word] of Object.entries(answers.returned || {}))
    if (JSON.stringify(result[key]) !== JSON.stringify(answers[word]))
      lacking.push(`${key} is not the answer of ${word}`)
  // the fields of the result the file names, as JSON
  for (const [key, value] of Object.entries(answers.result || {}))
    if (JSON.stringify(result[key]) !== JSON.stringify(value)) {
      console.log(`${key} is ${JSON.stringify(result[key])}`)
      process.exitCode = 1
    }
  if (lacking.length) {
    console.log(lacking.join('\n'))
    process.exitCode = 1
  }
})

