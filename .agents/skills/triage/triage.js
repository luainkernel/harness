/*
* SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// Places the open issues that tools/triage.sh --packet wrote down, a harness-triager agent for each packet.
// It returns the placements of all of them, which tools/triage.sh --set checks and writes, and in unread the
// packets that got no answer. The card of the round, ./SKILL.md, holds the criteria each agent places by.
//
// Usage: Workflow({scriptPath: '<harness>/.agents/skills/triage/triage.js',
//                  args: {packets: [...], card: '<harness>/.agents/skills/triage/SKILL.md',
//                         agents: {triage: {model, effort}}}}), where agents is optional

export const meta = {
  name: 'triage',
  description: 'Places the open issues of each packet of a triage round',
  phases: [{ title: 'Triage' }],
}

const field = description => ({ type: ['string', 'null'], description })
const PLACEMENTS = { type: 'object', properties: {
  placements: { type: 'array', description: 'one entry for each issue of the packet; a field the issue does not miss, or the text does not settle, is null', items: { type: 'object', properties: {
    issue: { type: 'string', description: 'the issue, as the packet spells it' },
    milestone: field('the title of an open milestone of its repository'),
    parent: field('an open epic, as the packet spells it'),
    severity: field('high, medium or low'),
    complexity: field('small, medium or large'),
    question: field('what a person has to answer, where the text does not settle a field'),
  }, required: ['issue', 'milestone', 'parent', 'severity', 'complexity', 'question'] } },
}, required: ['placements'] }

const how = { model: 'haiku', effort: 'low', ...((args.agents || {}).triage || {}) }
const answers = await parallel(args.packets.map(packet => () => agent(
  `The card of the triage round is ${args.card}. The packet is ${packet}.`,
  { label: `triage:${packet.split('/').pop()}`, phase: 'Triage', agentType: 'harness-triager',
    model: how.model, effort: how.effort, schema: PLACEMENTS })))

return {
  placements: answers.filter(Boolean).flatMap(answer => answer.placements),
  unread: args.packets.filter((packet, i) => !answers[i]),
}
