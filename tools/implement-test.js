/*
* SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// Runs implement.js over the answers a JSON file holds and holds its result's why to theirs; implement-test.sh says how.

const fs = require('fs')
const path = require('path')
const script = path.join(__dirname, '..', '.agents', 'skills', 'implement-issue', 'implement.js')
const answers = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'))
// the Workflow tool runs a script as the body of an async function, so it may return and await at its top
const body = fs.readFileSync(script, 'utf8').replace(/^export /m, '')
const run = new (Object.getPrototypeOf(async function () {}).constructor)('args', 'agent', 'workflow', 'log', 'phase', body)
const args = { issue: 1, github: 'owner/name', effort: 'low', scratch: '/scratch', repo: '/repo', ...answers.args }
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
  launched.push(options.label.split(':')[0])
  prompted(options.label.split(':')[0], prompt)
  return answers[options.label.split(':')[0]] ?? null
}
// a list answers one nested review a call, in order
const reviews = [].concat(answers.review ?? null)
const workflow = async (options, reviewArgs) => {
  launched.push('review')
  prompted('review', JSON.stringify(reviewArgs))
  const review = reviews.length > 1 ? reviews.shift() : reviews[0]
  if (typeof review === 'string')
    throw new Error(review)
  return review
}
// a run that throws has its message for its why
run(args, agent, workflow, () => {}, () => {}).catch(e => ({ why: e.message })).then(result => {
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
  if (lacking.length) {
    console.log(lacking.join('\n'))
    process.exitCode = 1
  }
})

