/*
* SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// A reader with none of the session's history, the harness-decision-reader agent, one for each packet
// tools/decision-packet.sh wrote, tries to refute the recommendation of its decision. What it answers is
// read from its own run by tools/checks/decision-read.sh, which tools/decisions-render.sh runs: the value
// returned here only shows the session what it said.
//
// Usage: Workflow({scriptPath: '<harness>/tools/decision-read.js', args: {packets: [...]}}), the call
// decision-packet.sh prints

export const meta = {
  name: 'decision-read',
  description: 'A reader with none of the session\'s history tries to refute a decision before it reaches the maintainer',
  phases: [{ title: 'Read' }],
}

const READ_OUT = { type: 'object', properties: {
  reasons: { type: 'array', description: 'one entry for each gain an over line claims and each claim of the ❗ line', items: { type: 'object', properties: {
    line: { type: 'string', enum: ['❗', ...'BCDEFGHIJKLMNOPQRSTUVWXYZ'], description: 'the letter of the option the gain is claimed over, or ❗' },
    claim: { type: 'string', description: 'in the language of the item: who decides may be shown it' },
    searched: { type: 'string' },
    found: { type: 'string', description: 'what was found, with its path and line, issue or comment, in the language of the item' },
    word: { type: 'string', enum: ['holds', 'given', 'kept', 'false'] },
  }, required: ['line', 'claim', 'searched', 'found', 'word'] } },
  settled: { type: 'array', description: 'each earlier answer or rule that settles the question the item asks, so that nothing is left to ask; one that does not settle it is not listed, and the array is empty where none does', items: { type: 'object', properties: {
    by: { type: 'string', description: 'the answer or the rule, quoted' },
    found: { type: 'string', description: 'where it is' },
  }, required: ['by', 'found'] } },
}, required: ['reasons', 'settled'] }

return await parallel(args.packets.map(packet => () => agent(`The packet of the decision is ${packet}.`, {
  label: `decision:${packet.split('/').pop()}`, phase: 'Read', agentType: 'harness-decision-reader', effort: 'high', schema: READ_OUT,
})))
