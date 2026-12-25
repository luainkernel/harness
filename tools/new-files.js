/*
* SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// A reader for each file a pull request adds under tools/, .claude/hooks/ or .agents/ of a project that
// mounts the harness, each told nothing of the change's history, says whether the file does the job of one
// of the mount's and whether it is a guard that guesses at prose. What it answers is read from its own run
// by tools/write/new-files.sh, which sets the new-files status where a run read every added file and refused
// none: the value returned here only shows the session what each said.
//
// Usage: Workflow({scriptPath: '<harness>/tools/new-files.js', args: {github: '<owner>/<name>',
// checkout: '<a checkout of it that holds the head>', mount: '<the mount>', files: [{blob, path}, ...]}}),
// the call `tools/write.sh new-files` prints

export const meta = {
  name: 'new-files',
  description: 'A reader for each added file says whether it does the job of a file of the mount or guesses at prose',
  phases: [{ title: 'Read' }],
}

const READ_OUT = { type: 'object', properties: {
  job: { type: 'string', description: 'the file of the mount whose job this one does, in whole or in its main part, with the lines of both that show it; empty where it does none' },
  guess: { type: 'string', description: 'where the file is a guard whose verdict rests on a guess at prose while the act could be read directly: that act, where it is read, and the lines that guess; empty otherwise' },
  verdict: { type: 'string', enum: ['refuse', 'pass'] },
}, required: ['job', 'guess', 'verdict'] }

const { checkout, mount, files } = args

return await parallel(files.map(({ blob, path }) => () => agent(`\`git -C ${checkout} cat-file -p ${blob}\` prints the file ${path}, which a change adds. The file is new: read no issue, history or session file. The harness is mounted at ${checkout}/${mount}. Answer two things, each with the lines that show it:
1. Does the file, in whole or in its main part, do the job of a file of the mount? Name that file. One that only points at or runs a file of the mount does not do its job.
2. Is it a guard whose verdict rests on a guess at prose, where the act it forbids could be read directly? Name the act and where it is read.
The verdict is refuse where either answer is yes, or where the command fails, and pass otherwise. Answer in under 200 words.`, {
  label: `new-file:${blob} ${path}`, phase: 'Read', agentType: 'Explore', model: 'sonnet', effort: 'high', schema: READ_OUT,
}).then(read => ({ path, ...read }))))
