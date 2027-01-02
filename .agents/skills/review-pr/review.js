/*
* SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
* SPDX-License-Identifier: MIT OR GPL-2.0-only
*/

// A review as a workflow in two phases, each short enough to survive a provider error and resumable
// from the cache when one does not: a reviewer that reads the change once, through the packet the
// machine gathers for it or, past a head the maintainer read, what git shows moved, and a build that
// runs the host only when tools/checks/functional.sh names a file it reads past the validated head, or
// past the base where none was, or an example the change touches was not run on the validated head.
// Between them a reader with none of the change's history, the harness-body-reader agent, reads the title
// and the body the run returns, and a writer rewrites the ones it fails on its problems before it reads
// them again. With neither phase the reader also reads the body of an issue, args.issues naming the project's rules.
// Another reader with none of that history holds each comment the change adds or rewrites to the test of
// .agents/rules/comments.md, and reads each passage of a README or of a page under doc/, where
// tools/checks/prose.sh finds one in what base...tip adds, which an agent runs since this script reads no file; a
// comment that fails and a passage it cannot follow are returned in unclear with their rewrite. Its cases are
// .agents/agents/cases/comment-reader/, a file each, whose front matter gives the verdict expected for the
// comment or the passage it names; each runs as args.added, the text under it, with reviewer and build false and
// kind tests, after a change to the reader's prompt.
//
// Every phase appends what it finds to a checkpoint file the moment it finds it, so a phase that
// dies leaves its findings on disk and its successor continues from them instead of reading the
// branch again.
//
// Usage: Workflow({scriptPath: '.agents/skills/review-pr/review.js', args: {...}})
//   pr          the pull request, or 0 for a branch none opened yet, which has no conversation to read
//   branch      the author's branch, fetched by name, and pushed by name only where the posting account opened
//               the pull request: on another author's, the fixups go on review/<pr>-fixups-<head>, the
//               first nine digits of head, and the build waits for the author's answer to them
//   head, base  the head to review and the base it sits on, as full or short SHAs
//   scratch     an absolute directory for worktrees and the checkpoint
//   validated   {suite: "pass:N fail:0 skip:0", core: "<srcversion>", examples: [...]} when the exact
//               head already passed the suite, with the examples run on it through
//               tools/watchdog.sh, or null to build and run it here when functional.sh
//               names a file of the branch
//   baseline    the failures a build of this run's caller measured at base, which the build compares the tip's
//               with and does not measure again
//   examples    the examples the change touches, as tools/checks/examples-touched.sh lists
//               them over the changed files; the build phase runs whichever of them
//               validated does not carry
//   defects     [{patch, suite, fails, requirement, survives}], the defect each new test is for, or each
//               requirement of the issue, as implement-issue's implementer writes them; survives traces why the
//               kernel outlives the defect, and a launch with one that says none is refused. The build plants
//               each once the suite passed, but those the reviewer's unsafe names, and none where the reviewer died
//   focus       what this round is for, in the maintainer's words
//   notes       what the launching session adds, in its own words, which the reviewer reads as the session's
//   reviewed    the head the maintainer read, when head is a rebase or a split of it meant to change no
//               content: the reviewer reads the range-diff of that head against head and the files both
//               the branch and the base's new commits touch, in place of the packet, and nothing else
//   issue       the issue the change answers, whose requirements the review holds the final diff to;
//               a pull request's are the issues its body closes
//   update      what a groomer settled for that issue, which binds as the issue does and is written
//               to no issue
//   cases       [{suite, case}], the cases the change adds or changes, as the test prints them;
//               the build answers the line the suite printed for each
//   smallest    the implementer's smallest shape, when implement-issue launches the review
//   body        the body a branch with no pull request yet opens with, which the reviewer answers
//               corrected against the final diff, a reader with none of its history reads, and the
//               build reads for what it claims of the examples
//   title       the title it opens with, which the reviewer answers corrected as the body, and the
//               reader reads in its prompt, before the body
//   rules       the absolute paths of the files of rules the reader reads beside .agents/skills/pr-prep/body.md,
//               or beside the file issues names, a rule of theirs failing a title, a body or an issue as one of
//               that file does; default none
//   issues      the issues key of the project's .agents/harness.conf, the file that holds its rules for an issue, when
//               body is an issue's, in a run of neither phase. The reader reads it once, with no writer, against
//               three sources: the pr-prep skill's issues.md, but for the rules the replaces key names; the file
//               issues names; and the files of rules. With no pr, branch is a name for the text, and the reader
//               writes the body to <scratch>/review-<branch>/body.md
//   reads       how many times the reader reads the title and the body, a writer rewriting them between two reads,
//               default 3, and 1 on a mechanical change; 1 for a case of the reader, whose verdict is the first read's
//   kind        the kind of the change, a row of the table of the implement-issue card, which gives the reviewer's
//               model and effort: workflow-effort-guard.sh refuses a launch that names none, but one that reads an
//               issue's body alone. On a mechanical change, as the kind names it or as tools/checks/functional.sh
//               --content finds in a diff of comments, headers and spacing alone, whatever the kind, the readers run
//               on sonnet and read once
//   row         the row of that kind, {groom, implement, review}, each {model, effort}, which the guard writes
//               into the launch
//   reason      why the change needs opus, which the guard shows the maintainer before the launch; a launch whose
//               reviewer or writer runs on opus and that gives neither it nor confirmed is refused before an agent
//               runs, and on a diff of comments, headers and spacing alone a reviewer on opus is refused whatever
//               the reason, but for the maintainer's words in confirmed
//   reviewer    false to run without the reviewer, as implement-issue does after a fix, and with build false too
//               the readers alone, as the pr-prep skill runs them on a body the session posts
//   added       lines, each one added opening with `+`, which the reader of comments and passages reads in place of
//               the diff, as each of its cases hands them; '' launches no such reader, for a head another run
//               read; default none, which reads what base...tip adds
//   effort      the reviewer's reasoning effort, over the row's
//   model       the model the reviewer and the writer run on, over the row's; a launch with no model and effort of
//               either is refused before an agent runs, none taking a default
//   confirmed   the maintainer's words that ask, for the reviewer of the harness, for another model than sonnet
//               or an effort below high; a launch of one without his words is refused before an agent runs,
//               and one with reviewer false is held to none of it
//   agents      {model, effort} for each phase's agent, under review and build: review's over effort
//               and model, build's over its agent's definition, sonnet at medium effort; build's type
//               is the agent the build runs in, default harness-host, which runs the cycle the
//               project's AGENTS.md names, so a project whose build needs another agent names it
//   push        false where a push from an agent is refused on this machine, so a fixup stays a
//               commit on review-<name>-<pr>-fixups and the session that launched the review pushes it
//   repo        the checkout the phases work in, default the repository they start in
//   machine     how this machine gets root and authenticates gh, for the build phase, whose agent
//               loads no CLAUDE.local.md; the launching session copies it from there
//   gh          false where the gh CLI is absent, so the REST calls go through curl
//   github      the repository on GitHub, owner/name; required, since the threads are read and the
//               checkpoints named by it. A launch that names none is refused, and the refusal names what the
//               reviewer and the build answer, which implement.js reads before it nests this script.
//               A repository that carries no packet of its own is reviewed with
//               this tree's packet and its own build. What the review and the build do of the project's
//               own, its kernel readings, its contract, its build and its suite, they do as its AGENTS.md asks
//   mount       where the checkout mounts the harness, relative to its top, default its top, as a tree
//               that carries the harness there does; the harness's scripts below are read under it
//   project     the path, relative to repo's top, of a project repo mounts beside the harness as a workspace
//               does, under the projects key of its .agents/harness.conf (tools/checks/project.sh), whose
//               branch this is: the phases work in that submodule's checkout, and since a tree of the
//               project carries no harness, read the harness's scripts under the mount of repo
//   packet      the script that writes the packet, default tools/review-packet.sh of the harness in the tree under
//               review; an absolute path to this tree's where that tree carries none
//   build       what the build phase runs instead of the project's build and suite, for a tree that
//               carries no harness, or false where nothing runs on the host
//   ceiling     the tokens of context past which tools/checks/ceiling-guard.sh stops the reviewer: it closes
//               the checkpoint and returns, and the same prompt is launched again for one that reads it
//               first; default none
//   replaces    the replaces key of the project's .agents/harness.conf as it spells it, the conventions
//               of CONVENTIONS.md it keeps its own in place of, since the runtime reads no file
//               (tools/checks/project.sh); default none, as in the harness's own checkout. Where it
//               names smallest, a mechanism past the smallest shape needs no source to stay, and
//               mechanism, no commit is held for landing on its own
//
// It returns each phase's answer and findings_left, every finding a phase leaves as an issue, with a title and
// a body that can be filed as they stand, read, the reader's last answer, with the file that holds the body it
// read, the title and the body it read and whether it passed, unclear, each comment or passage its reader did
// not pass, or a row saying that nothing was read, defects, those handed that the reviewer did not find
// unsafe, and unready, what the script refuses of the reviewer's answer, a line for each reason, on which
// implement.js opens no pull request.

export const meta = {
  name: 'review-pr',
  description: 'Review a pull request: read it for findings over the packet the machine gathers, build and run only if needed',
  phases: [{ title: 'Review' }, { title: 'Read' }, { title: 'Build' }],
}

const a = args
const agents = a.agents || {}
const effort = agents.review?.effort || a.effort || a.row?.review?.effort
const builder = { effort: (agents.build || {}).effort || 'medium', ...((agents.build || {}).model ? { model: agents.build.model } : {}) }
const github = a.github || ''
// the reviewer of the harness, which the repository's name tells, runs on the maintainer's profile
const profiled = a.reviewer !== false && /\/harness$/.test(github)
const model = agents.review?.model || a.model || a.row?.review?.model
const given = (said) => typeof said === 'string' && said.trim()
// a run that reads an issue's body alone launches neither a reviewer nor a writer
const runs = a.reviewer !== false || !a.issues
// a launch with no github is refused below, which implement.js asks for with no arguments
if (github && runs && !(model && effort))
  throw new Error('review-pr: no model and effort for the reviewer and the writer: launch this script by its scriptPath with args.kind, from whose row workflow-effort-guard.sh writes args.row, or name args.model and args.effort')
const beyond = profiled && (!/sonnet/.test(model) || !/^(high|xhigh|max)$/.test(effort)) ? `its reviewer on ${model} at ${effort}` : ''
if (beyond && !given(a.confirmed))
  throw new Error(`review-pr: a review of the harness runs its reviewer on sonnet at high; ${beyond} waits for the maintainer, whose words go in args.confirmed`)
if (beyond) log(`the maintainer confirmed ${beyond}: ${a.confirmed}`)
if (github && runs && /opus/.test(model) && !given(a.reason) && !given(a.confirmed))
  throw new Error('review-pr: this launch runs its reviewer or its writer on opus and says no reason: args.reason says why the change needs it')
// the harness's scripts, under the mount in the tree under review, or in repo's where a project's is
const H = a.project ? `${a.repo}/${a.mount ? `${a.mount}/` : ''}` : a.mount ? `${a.mount}/` : ''
const packetTool = a.packet || `${H}tools/review-packet.sh`
// the repositories that share the harness share no numbering, so a checkpoint carries the repository's name
const unit = a.pr ? `review-${github.split('/')[1]}-${a.pr}` : `review-${a.branch}`
const checkpoint = `${a.scratch}/${unit}/REVIEW.md`
const packet = `${a.scratch}/${unit}/packet.txt`
const bodyFile = `${a.scratch}/${unit}/body.md`
// the agents of a session share its scratchpad, where two files of one name overwrite each other
const OWN_FILES = `Write every script, message and other file you hand to a command under ${a.scratch}/${unit}/, never in the scratchpad your system prompt names, which every agent of the session shares.`
// the prompt is read by an agent with a shell, so the default resolves on the machine that runs it
const repo = a.project ? `${a.repo}/${a.project}` : a.repo || '$(git rev-parse --show-toplevel)'
// the harness's own files, in the checkout
const HARNESS = a.project ? H : `${repo}/${H}`
// gh is not on every machine; the same REST call goes through curl where it is absent
const api = (path) => a.gh === false
  ? `curl -sS -H "Authorization: Bearer $GH_TOKEN" "https://api.github.com/${path}?per_page=100"`
  : `gh api --paginate ${path}`
const keeps = (name) => !(a.replaces || '').split(/\s+/).includes(name)
// ceiling-guard.sh reads the ceiling and the checkpoint on this line of the prompt, which a launch with
// no ceiling leaves out
const CEILING = !a.ceiling ? '' : `
CONTEXT CEILING: ${a.ceiling} tokens, checkpoint ${checkpoint}
Past that context ${H}tools/checks/ceiling-guard.sh refuses every call but your answer, one that names the
checkpoint and git: write in the checkpoint where you are, the worktree and what is left, commit and push the
fixups made, and answer with ceiling true, ready false and the rest as far as it stands; a reviewer launched in
your place reads the checkpoint first.
`
// the answer of a reviewer the ceiling stopped
const STOPPED = { ceiling: { type: 'boolean', description: 'true when the context ceiling stopped you before the review was done; the checkpoint says where' } }

// a push from an agent is refused on some machines, so the fixup stays a commit and its launcher pushes
const FIXUP = a.push === false
  ? `A finding you can fix ships as \`git commit --fixup=<the commit that introduced it>\` on the local
branch ${unit}-fixups, taken from \`${a.branch}\`. Push nothing: the session that launched this
review pushes, and your answer names every SHA it made.`
  : a.pr
  ? `A finding you can fix ships as \`git commit --fixup=<the commit that introduced it>\` in your own
worktree, detached at the head of \`${a.branch}\`, pushed as soon as made (\`git push origin HEAD:refs/heads/${a.branch}\`;
where \`origin\` is not writable from this machine, CLAUDE.local.md says how it pushes).`
  : `A finding you can fix is \`git commit --fixup=<the commit that introduced it>\` in your own worktree, detached at
\`${a.head}\`, folded into that commit before you return (\`git rebase -i --autosquash --keep-base ${a.base}\`, which keeps the
fork point, so a base that moved past it does not carry the branch onto it), since no pull request exists yet
and the maintainer's first review reads it squashed; push it with \`git push origin HEAD:refs/heads/${a.branch}
--force-with-lease=refs/heads/${a.branch}:<the head you started from>\` (where \`origin\` is not writable from
this machine, CLAUDE.local.md says how it pushes), and your answer's tip is the head after the fold.`
// a review's fixups reach a pull request's branch only where the posting account opened it
const THEIRS = !a.pr ? '' : ` Read who opened the pull request before your first fixup, or before your answer where you
make none, \`user.login\` of \`${api(`repos/${github}/pulls/${a.pr}`)}\`, against the account that posts, \`login\` of
\`${api('user')}\`: where they differ, or the account cannot be read, \`${a.branch}\` is the author's and takes nothing
from this review, and the fixups go to \`refs/heads/review/${a.pr}-fixups-${`${a.head}`.slice(0, 9)}\` in its place, a branch
of ours the review links as suggestions, named for the head it sits on, so that a later round moves no commit an
earlier one linked. Your answer's theirs says so. The review is then posted on \`${a.head}\`, so each finding's
file and line in your answer are that commit's, a line a hunk of \`git diff ${a.base}...${a.head}\` adds or keeps,
never your tip's.`

// a SHA handed by hand can name no commit, and the branch's tip, which an agent then reaches for, is not the one meant
const NAMED = (shas, answer) => `Resolve ${[...new Set(shas.filter(Boolean))].map(s => `\`${s}\``).join(', ')} once
\`${a.branch}\` is fetched, each with \`git -C ${repo} rev-parse --verify <sha>^{commit}\`; where one names no commit,
${answer}, with the error, and put no other commit in its place, the branch's tip included.`

const COMMON = `
You are reviewing ${a.pr ? `pull request #${a.pr}` : `the branch \`${a.branch}\`, which has no pull request yet,`} of
${github}, in the checkout at \`${repo}\`: branch \`${a.branch}\`, head \`${a.head}\`, base \`${a.base}\`.
${NAMED([a.head, a.base, a.reviewed], 'review nothing: answer ready false')}

CHECKPOINT, before anything else: the file ${checkpoint} is the review's memory across phases and across
a phase that dies. If it exists, read it and continue from it; do not redo what it records. Append every
finding the moment you close it, one line each:
\`file:line | what | disposition\` where disposition is \`fixup <sha>\`, \`stays: <reason>\` or \`issue: <title>\`.
An \`issue:\` line is also an entry of your answer's findings_left, whose body can be filed as it stands: what
the code does and where, the trace, ${keeps('solution') ? 'and no fix, which an issue leaves to whoever implements it' : 'the fix where there is one'}; its severity is the label
${H}.agents/skills/review-pr/process.md "Findings" names, and its home the open issue it belongs to, where one exists.
Your final answer is assembled from that file, not the other way round, and goes back into it under a heading
for your phase before you return, so a death between your last tool call and the runner's record still leaves
the verdict on disk.

ENVIRONMENT:
- Work in a worktree of your own, ${a.scratch}/wt/${unit}-<phase>, created with that ABSOLUTE path
  (\`(cd ${repo} && bash ${H}tools/worktree.sh add <abs path> <ref>)\`). A worktree that has the
  branch checked out is the launching session's, with its work in progress, and no phase commits, rebases or checks out there. The worktrees and the stash are
  shared, as AGENTS.md "Build, install, test" says, and the host as the project's AGENTS.md and the guards say.
- GitHub reads go through \`${api('<path>')}\`. DO NOT POST ANYTHING TO GITHUB.
- A command the host's policy refuses is written in the checkpoint and not tried again.
- ${OWN_FILES}

${a.focus ? 'THIS ROUND, in the maintainer\'s words: ' + a.focus : ''}
${a.notes ? 'FROM THE SESSION THAT LAUNCHED THIS: ' + a.notes : ''}
`

// a requirement nobody held the diff to closes with the issue, met or not
const asked = a.issue ? `issue #${a.issue}` : a.pr ? 'each issue the pull request\'s body closes' : ''

const REVIEW = COMMON + `
PHASE: REVIEW. The process is ${H}.agents/skills/review-pr/process.md; read its "Findings" and "Fixups" first.
You read the kernel, the contract and the reference documents as the project's AGENTS.md asks.

Then, in your worktree at \`${a.head}\`, write the packet the machine gathers for you, and read it whole
before anything else: \`bash ${packetTool} ${a.base} ${a.head} > ${packet}\`. It carries the commits
with their bodies, the files, what every check says and the diff with each function it touches whole, so
open a file beyond it only for what it does not show: a caller, a sibling, the kernel. The rules for the
files you read load with them, from .agents/rules/.${a.pr ? `
Read the pull request's threads too (\`${api(`repos/${github}/pulls/${a.pr}/comments`)}\` and
\`${api(`repos/${github}/issues/${a.pr}/comments`)}\`), which record what the maintainer cares about,
and run ${H}tools/checks/pr-body.sh over its body and the files the change carries, and ${H}tools/checks/title.sh over its
title.` : ''}${asked ? `
The change answers ${asked}: read it and its comments${a.update ? `, and what the run's groomer settled, which
binds as the issue does: ${JSON.stringify(a.update)}` : ''}. Your answer's requirements holds the final diff to
each requirement it states and each point an Update: or the groomer settles, quoted: how the diff meets it, and
the case that fails when the diff does not, or why no case can. One the diff meets otherwise than its words say, or in part,
differs, and goes back to the session as a decision, since an issue closed by a change that narrowed it closes
narrowed with nobody having decided. One no case can fail on is a missing test, a finding of its own: a case
that reads no dmesg line a sleep prints proves nothing of a requirement that nothing sleeps.` : ''}

Every line under "# Checks" is answered in the checkpoint: a fixup, or why the code stays; a line of
function-shape.sh with the function's jobs listed. Where a check complains about something master already does, say so with the evidence.

Read the fit before any mechanism alone, as ${H}.agents/skills/review-pr/process.md says of a fix: the module the
change lands in, whole, the rule of it the change makes hold, and each path of the defect's family with the
mechanism of the diff that holds it, or none. Mechanisms added one per path, each kept for a defect of its own, or
a path left to a later change, are a finding: the smallest shape that holds the rule on every path, shipped as the fixups
that replace what it subsumes, or the offer refused where no such shape exists. Your answer's fit is that reading of
the final diff, your fixups included.

A C function the diff adds to a module that Lua calls is read against ${H}.agents/rules/code.md: one that does what a
Lua function of the tree already does, or that decides what the Lua caller could from the module's calls, is a
finding against the rule, shipped as the fixup that leaves the calls in C and moves the rest to the Lua.

A helper the diff adds for what the C library, Lua's library or a header of the kernel offers is a finding,
shipped as the fixup that makes the call. So is a function it adds to a module's table that one function of its
own file calls and nothing else does: shipped as the fixup that moves it into that caller, or makes it a local
function where it is a job of its own.

Look for the smallest shape first: for every mechanism the diff adds (a registration path, a new API argument,
a helper, a name), write the smaller change that would leave the same defect unreachable and why it was not
taken${keeps('smallest') ? `; where correctness is equal and the shape is smaller, that is a finding, shipped as the fixup that
makes it` : ''}. Your answer's smallest is that reading of the whole diff: the smallest shape, its size beside the
diff's, and what each mechanism past it buys. Each one, the implementer's included, is kept or removed${keeps('smallest') ? `: it
stays only with a source, a defect the smallest shape leaves reachable, traced, or a need the maintainer
stated (${H}.agents/rules/shape.md), and one without is removed by a fixup and
answered removed` : ` as the project's AGENTS.md weighs it, one removed by a fixup and answered removed`}.${a.smallest ? `
The implementer's own reading, which yours is not bound by: ${JSON.stringify(a.smallest)}` : ''}${a.body && !a.pr ? `
The pull request opens with this body once the build passes; read it with the commit bodies, and your answer's
body is this text with what the final diff, your fixups included, makes untrue, or ${H}tools/checks/pr-body.sh names
over it and the files the change carries, corrected as ${H}.agents/skills/pr-prep/body.md says a body is written, the
rest as it stands:
${JSON.stringify(a.body)}` : ''}${a.title && !a.pr ? `
It opens with the title ${JSON.stringify(a.title)}, and your answer's title is that one with what the final diff
makes untrue, or ${H}tools/checks/title.sh names, rewritten.` : ''}

Variants the diff adds that differ only by a datum are read against ${H}.agents/rules/code.md: a function, a
branch or a block copied from a sibling with another name, constant or type in it is a finding, whether the
copy is new or one more of the copies the change extends, shipped as the fixup
that moves the datum into a table and makes the variants from it.

For every read the diff removes, name what was stored, sized or kept only for that read. For every helper the
diff extracts from functions that existed, read each caller's steps against the checks the helper now makes, in
the order the old bodies ran them: a step one caller keeps around the helper's call is an argument the helper
lacks. Then residues of
the path: anything in the final diff that exists because of how the branch grew rather than because the final
shape needs it, names first, then comments, LDoc, commit bodies, the pull request body, READMEs and every
reference document the diff touches. Then what the change duplicates: a field that keeps its own copy of a
value another field carries, every reader of the original, and which of the two each one wants. Then
correctness:
for every raise, what is held and who releases it; every get against its put; the execution context of every
path; the teardown order. Then the matrix the change is held to, operation by type by outcome including the
successes, and what the tests prove.

Before a finding is written, read the code once more to refute it: one whose stimulus is out of the
contract the project's AGENTS.md states is dismissed, neither fixed nor left as an issue, and one the code
does not reach is dropped.

${FIXUP} Its SHA goes in the checkpoint line. Ask of each one whether the finding is answered by removing
rather than adding. A fixup that changes what the project builds must at least build clean before it leaves
your phase; the suite is the Build phase's.${THEIRS}${(a.defects || []).length ? `

The Build phase plants each defect below over your tip, and a fixup over a line one carries leaves it unable to
apply. After your last fixup, run \`git apply --check <patch>\` of each over your tip; one that no longer
applies you write again at the same path, carrying the defect the old patch carries: edit the tree, see that
the project's build takes it, \`git diff > <patch>\`, then \`git apply -R <patch>\`, each a call of its own. Note
each one written again in the checkpoint.
Each runs on a host other sessions share, where a crash is a forced reboot. Trace each in the source yourself,
before you read its survives: what the defect leaves behind in that suite, a registry entry, a reference, a lock, a
field not set, and each reader of it up to the end of the runtime and the unload, the finalizers among them
(${H}.agents/rules/tests.md). Your answer's unsafe names each patch and suite where a reader can crash or hang the
kernel, or where the trace does not end, and the build does not plant it there.
${JSON.stringify(a.defects, null, 2)}` : ''}
`

// a head the maintainer read was reviewed whole, so a rebase or a split of it is read where it moved
const REREAD = COMMON + `
PHASE: REVIEW of a rebase or a split of \`${a.reviewed}\`, the head the maintainer read, which was reviewed
whole. In your worktree at \`${a.head}\`, where <old> is the base he read, \`git merge-base ${a.reviewed} ${a.base}\`,
read what moved, whole: \`git range-diff <old>..${a.reviewed} ${a.base}..${a.head}\`, and the files both the
branch and the base's new commits touch,
\`comm -12 <(git diff --name-only <old> ${a.base} | sort) <(git diff --name-only ${a.base} ${a.head} | sort)\`.
Read the hunks range-diff marks changed and, in each of
those files, where the branch's hunks meet the base's new code, \`git diff ${a.base} ${a.head} -- <file>\`, and
nothing else: no packet, no thread, no issue. Your answer's fit, smallest, coverage and requirements answer what
those show alone, and its findings what they show wrong, a conflict resolved into other code, a commit that no
longer stands alone, a message the move made untrue. A commit range-diff marks \`<\` and pairs with none left
the branch: the new base carries it when a pull request below merged, as \`git log --oneline <old>..${a.base}\`
shows, and the move dropped it otherwise.

${FIXUP} Its SHA goes in the checkpoint line.${THEIRS}
`

const unrun = (a.examples || []).filter(e => !(a.validated?.examples || []).includes(e))
const since = a.validated ? a.head : a.base
// functional.sh says what this tree's suite reads, not what a build of another tree or of a tool does
const asks = typeof a.build !== 'string' && (!a.validated || !unrun.length)

// the defects the build plants: every one handed where the launch runs no reviewer, otherwise those the
// reviewer's unsafe does not name, and none where the reviewer died
const planted = () => (a.defects || []).filter(d => a.reviewer === false
  || reviewer && !(reviewer.unsafe || []).some(u => u.patch === d.patch && u.suite === d.suite))

const BUILD = (tip, body) => `
PHASE: BUILD of ${a.pr ? `pull request #${a.pr}` : `the branch \`${a.branch}\``} of ${github}, in the checkout at \`${repo}\`.
${a.machine ? 'THIS MACHINE: ' + a.machine : 'Root commands run as `sudo <cmd>`; confirm that works without a prompt (`sudo -n true`) and, where it does not, skip the build and say so.'}
${NAMED([tip, asks && since], 'build nothing: answer clean false')}
${OWN_FILES}

In a worktree of your own, ${a.scratch}/wt/${unit}-build, at \`${tip}\`, the tip of \`${a.branch}\` with every fixup
(\`(cd ${repo} && bash ${H}tools/worktree.sh add <abs path> ${tip})\`): ${typeof a.build === 'string' ? `${a.build}
Your answer's clean says whether that run passed.` : `the build clean, then the install, the reload and the whole suite through ${H}tools/lunatik-host,
as the project's AGENTS.md asks them, which you read in your worktree, since you load no CLAUDE.md, then the
examples the change touches through ${H}tools/watchdog.sh, each one driven as its README says and stopped, with
dmesg read after; a test that fails is reported with what ${H}tools/journal.sh prints around its line.`}
Your answer's kernel is what \`uname -srm\` prints here.${(a.cases || []).length ? ` Its cases holds, for each case below,
the line the suite printed for it, copied as printed, \`ok\`, \`not ok\` or a \`# SKIP\` with its reason: a case
that skipped proved nothing on this host, whatever the totals say.
${JSON.stringify(a.cases, null, 2)}` : ''}
${(a.examples || []).length ? `The examples the change touches: ${a.examples.join(', ')}. Your answer's examples names
the ones that ran clean, driven until they did what their README shows, spelled as they are listed here; one
that only loaded and stopped, or could not run on this host, goes in loaded instead, with why.` : 'The change touches no example.'}
${unrun.length ? 'These have not been run on this head: ' + unrun.join(', ') + '.' : ''}
A run that fails at the tip is read against its base: your answer's failed names each failure as the run printed
it, the suite and the case or the check, and ${a.baseline ? `the base's, measured at \`${a.base}\` already and not
run again, are ${JSON.stringify(a.baseline)}` : `base_failed names those of the same run, once, in a worktree of its own
at \`${a.base}\`, after the tip's`}. Your answer's introduced names the failures of the tip the base does not
have, and your notes trace only those: one the base has too is the base's.
${body ? `The pull request opens with the body below once this build passes. After the examples, read what its
sentence on them claims against what you ran: each claim you did not make, a mode, a command, a query, an
outcome, goes in your answer's unmet, with why: not run, could not run on this host, or ran and showed something
else. Run nothing past what the README drives; the difference is reported. A build that skips answers none.
${JSON.stringify(body)}` : ''}
${planted().length ? `Once the suite passed, plant each defect below in turn, to watch the test it is for
fail: \`git apply <patch>\` in a call of its own, so the project's crash-guard.sh, where it has one,
reads the tree it leaves, then the build, and only when it builds the install, the reload and the run of that
suite through ${H}tools/lunatik-host; the cases it names
should fail, and no other, or, for one that names a requirement, at least one of them and no other, since a report
the kernel rate-limits, \`might_sleep()\`'s, lands in whichever case reaches the path first. \`git apply -R <patch>\`, in a call of its own, reverts it before the next. After the
last, build, install and reload the tip again and run those suites once more. A patch \`git apply\` refuses
plants nothing and answers applied false with failed empty; it and a call a guard refuses are reported, not
tried another way. Your answer's discrimination says, for each patch, whether it applied and the cases that
failed.
${JSON.stringify(planted(), null, 2)}` : ''}
${asks ? `Before any of that: ${a.validated ? `\`${a.head}\` already passed (${a.validated.suite}, core ${a.validated.core}),
so ask what the branch changed since` : 'no head of this branch was validated, so ask what it changed from its base'} in
what the host reads, \`(cd ${repo} && bash ${H}tools/checks/functional.sh ${since} ${tip})\`. When it names nothing, comments,
spacing, documents or the harness alone having moved, run nothing, the examples included: answer skipped true, with
the tip as head, ${a.validated ? 'the validated totals and core' : `totals and core empty, since nothing was measured,
clean true`}, and in notes \`${since}\` and what \`git diff --name-only ${since} ${tip}\` lists.` : ''}
Remove your worktree at the end (\`(cd ${repo} && bash ${H}tools/worktree.sh rm <tree>)\`), and nothing else
under ${a.scratch}/, which holds every phase's checkpoints and defect patches.
`

// what a title and a body are held to, the skill's rules and those of the files a launch names beside it
const RULES = () => `\`${HARNESS}.agents/skills/pr-prep/body.md\`${!(a.rules || []).length ? '' : `, and what these files
state of a title or a body, a rule of theirs failing one as a rule of the skill does: ${a.rules.map(f => `\`${f}\``).join(', ')}`}`

// what the reader is told where the project replaces the convention of the word
const OWN = {
  body: 'The project keeps a form of its own for a body: no rule on the form of a body is a problem.',
  footer: 'The tool of the project writes a footer in a body: the footer is no problem and no paragraph.',
}

const READ = (title, text) => `
The body of ${a.issues ? `an issue of ${github}` : `${a.pr ? `pull request #${a.pr}` : `the pull request the branch \`${a.branch}\` opens`} on ${github}`} is
the file ${bodyFile}, which you write first with your Write tool, exactly as this text: ${JSON.stringify(text)}.${title ? `
Its title is ${JSON.stringify(title)}.` : ''}
The checkout is at \`${repo}\`; ${a.issues ? `an issue is held to the rules every project shares and
to those the project keeps in a file of its own.
The rules an issue is held to are \`${HARNESS}.agents/skills/pr-prep/issues.md\` and \`${repo}/${a.issues}\`.${!a.replaces ? '' : `
The project's replaces key names \`${a.replaces}\`: a rule of the first that opens with one of these words is not the project's.`}${!(a.rules || []).length ? '' : `
What these files state of an issue fails it as a rule of those files does: ${a.rules.map(f => `\`${f}\``).join(', ')}.`}` : `the rules a title and a body are held to are
${RULES()}.${Object.keys(OWN).filter(word => !keeps(word)).map(word => `\n${OWN[word]}`).join('')}`}
`

const READ_OUT = { type: 'object', properties: {
  title: { type: 'string', description: 'what the title says changes and for whom, in one line, from the title alone; empty when none was handed' },
  restated: { type: 'string', description: 'what the pull request does, or the issue asks, and why, in two lines, from the title and the body alone' },
  problems: { type: 'array', items: { type: 'object', properties: {
    quote: { type: 'string' }, rule: { type: 'string' }, why: { type: 'string' },
  }, required: ['quote', 'rule', 'why'] } },
  remarks: { type: 'array', description: 'what else you would rather not read, which fails nothing', items: { type: 'object', properties: {
    quote: { type: 'string' }, why: { type: 'string' },
  }, required: ['quote', 'why'] } },
  verdict: { type: 'string', enum: ['pass', 'fail'] },
}, required: ['title', 'restated', 'problems', 'remarks', 'verdict'] }

const WRITE = (tip, title, text, problems) => `
The pull request ${a.pr ? `#${a.pr}` : `the branch \`${a.branch}\` opens`} on ${github} goes out with the title and the
body below, and a reader with none of the change's history failed them on the problems below, each quoting the words
it could not follow and the rule it holds them to. The change is the branch \`${a.branch}\` at \`${tip}\` over
\`${a.base}\`, in the checkout at \`${repo}\`: read its commits, \`git -C ${repo} log ${a.base}..${tip}\`, and the files
of its diff, \`git -C ${repo} diff --name-only ${a.base}...${tip}\`, each as \`git -C ${repo} show ${tip}:<file>\`, and the
rules a title and a body are held to, ${RULES()}.

Rewrite what each problem quotes so that the reader can follow it and its rule holds, true to the change as its commits
and its diff show it, and keep the rest as it stands, the issues it closes and what it says of each example among it.
${OWN_FILES}
Write the body to a file of your own there and run, in \`${repo}\`, \`bash ${H}tools/checks/pr-body.sh <file>
<the files that diff lists>\`${title ? ` and \`bash ${H}tools/checks/title.sh '<title>'\`` : ''}, and rewrite what they name.
Change nothing in the checkout and write nothing to GitHub. Your answer is the title, empty where none is given, and the
body.
${title ? `Title: ${JSON.stringify(title)}
` : ''}Body: ${JSON.stringify(text)}
Problems: ${JSON.stringify(problems, null, 2)}
`

const WRITE_OUT = { type: 'object', properties: {
  title: { type: 'string' }, body: { type: 'string' },
}, required: ['title', 'body'] }

const LEFT = { type: 'array', items: { type: 'object', properties: {
  title: { type: 'string' }, body: { type: 'string' }, severity: { type: 'string', enum: ['high', 'medium', 'low'] },
  contract: { type: 'string', description: 'what the documentation promises for the stimulus, quoted with its file, or "undocumented"; the severity is read against it' },
  home: { type: 'integer', description: 'the open issue this finding belongs to' },
}, required: ['title', 'body', 'severity', 'contract'] } }

const SMALLEST = { type: 'object', properties: {
  shape: { type: 'string', description: 'the smallest change that makes the defect unreachable, or meets the need' },
  lines: { type: 'integer', description: 'the lines that change adds and removes' },
  diff: { type: 'integer', description: 'the lines the pull request adds and removes' },
  beyond: { type: 'array', items: { type: 'object', properties: {
    mechanism: { type: 'string' }, buys: { type: 'string', description: 'what it buys that the smallest shape does not' },
    source: { type: 'string', description: 'the defect the smallest shape leaves reachable, with its trace, or the need the maintainer stated; empty when it has neither' },
    verdict: { type: 'string', enum: ['kept', 'removed'], description: keeps('smallest') ? 'removed by a fixup when it has no source' : 'removed by a fixup' },
  }, required: ['mechanism', 'buys', 'source', 'verdict'] } },
}, required: ['shape', 'lines', 'diff', 'beyond'] }

const FIT = { type: 'object', properties: {
  rule: { type: 'string', description: 'the rule of the module the change makes hold, one invariant in a line' },
  paths: { type: 'array', items: { type: 'object', properties: {
    path: { type: 'string', description: 'a path of the defect\'s family the module has' },
    held: { type: 'string', description: 'the mechanism of the diff that holds it, where the change refuses it, or none' },
  }, required: ['path', 'held'] } },
  whole: { type: 'boolean', description: 'true when one shape holds the rule on every path, the refused ones refused where they are registered' },
}, required: ['rule', 'paths', 'whole'] }

const FINDINGS = {
  type: 'object',
  properties: {
    ready: { type: 'boolean', description: 'whether the tree of your tip, your fixups included, can merge: a defect a fixup of yours closed leaves it true, folded or not, since agent-review.sh reads it of that tree' },
    findings: { type: 'array', items: { type: 'object', properties: {
      file: { type: 'string' },
      line: { type: 'integer', description: 'the line of file on the commit the review is posted on, your tip, or the head handed where theirs, one a hunk of the pull request\'s diff there adds or keeps; 0 where the finding has none' },
      unanchored: { type: 'string', description: 'why the finding has no line in that diff, where line is 0; empty where line names one' },
      what: { type: 'string' }, disposition: { type: 'string' },
    }, required: ['file', 'line', 'unanchored', 'what', 'disposition'] } },
    fixups: { type: 'array', items: { type: 'string' } },
    tip: { type: 'string', description: 'the full SHA of the branch tip after every fixup' },
    coverage: { type: 'string', description: 'the matrix the change is held to, and what nothing on this kernel can see' },
    requirements: { type: 'array', items: { type: 'object', properties: {
      requirement: { type: 'string', description: 'the requirement, or the point of an Update:, quoted with where it is stated' },
      how: { type: 'string', description: 'how the final diff meets it, with file:line' },
      case: { type: 'string', description: 'the case that fails when the diff does not meet it, as the test prints it, or why none can' },
      verdict: { type: 'string', enum: ['met', 'differs'], description: 'differs when the diff meets it otherwise than its words, or in part' },
    }, required: ['requirement', 'how', 'case', 'verdict'] }, description: 'empty when the change answers no issue' },
    fit: FIT,
    smallest: SMALLEST,
    apart: { type: 'array', items: { type: 'string' }, description: `each commit that can land on its own, for files the change does not need or as a fix of another defect master carries, in a file the change edits too or not (${H}.agents/skills/pr-prep/conventions.md), by SHA and subject; empty when none` },
    body: { type: 'string', description: 'the body the pull request opens with, when one was handed to correct' },
    title: { type: 'string', description: 'the title the pull request opens with, when one was handed to correct' },
    findings_left: LEFT,
    unsafe: { type: 'array', items: { type: 'object', properties: {
      patch: { type: 'string', description: 'the path of the defect, as it was handed' }, suite: { type: 'string' },
      why: { type: 'string', description: 'the reader that can crash or hang the kernel, by file:line, or where the trace stops' },
    }, required: ['patch', 'suite', 'why'] }, description: 'the defects handed that the build must not plant, empty when none' },
    theirs: { type: 'boolean', description: 'true when the pull request was opened by an account other than the one that posts, or the account could not be read; false for a branch with no pull request' },
    notes: { type: 'string' },
    ...STOPPED,
  },
  required: ['ready', 'findings', 'fixups', 'tip', 'coverage', 'requirements', 'fit', 'smallest', 'apart', 'findings_left', 'theirs', 'notes',
    ...((a.defects || []).length ? ['unsafe'] : [])],
}

// sed drops the removed lines: a text's old wording would tell the reader what the new one fails to say
const TEXTS = (tip) => `
You read what a change of ${github} adds or rewrites of comments in code and of documentation, knowing nothing of why
it was made: read no issue, pull request, commit message or log. Read \`${HARNESS}.agents/rules/comments.md\` first,
whose test a comment is held to. ${a.added ? `Its lines follow, each one it adds
opening with \`+\`:
${a.added}` : `Its lines are what \`git -C ${repo} diff -U20 ${a.base}...${tip} | sed '/^-/d'\` prints, each one it adds opening
with \`+\`; run it a file at a time where it is long, and where a comment's code or a passage's page runs past a hunk,
read the file with \`git -C ${repo} show ${tip}:<file>\`.`}
Answer for each comment in code that an added line adds or rewrites, a doc block as one, and for each passage of a
README or of a page under doc/ that one adds or rewrites, a paragraph, a list item or a table as one. Read a comment as
someone who has it and the code around it and nothing else, and a passage as the person its page is for, who has that
page and nothing else: beside that rule, open no other file, branch or worktree and search for no name, since what a
search tells you the text does not. Its says is what it tells you, and for a passage what it asks you to do, in your
own words.
A comment passes only by the test, a doc block and the head of a file by what the rule says of each. Ask what breaks
without the line: it fails where a word of it does not say that, or names nothing in that code. Its step is then the step of the test it
fails, and its rewrite is written again from the test and never patched: take out each word you cannot place before you
put one in, never make it longer than the text, and leave it empty where the comment goes. At step 2, code is the code
that says it.
A passage does not pass where you cannot say what it asks without guessing, nor where it gives a reason and leaves what
it asks of you to be inferred from it. What a passage could also cover or explain fails nothing. Its rewrite is then the
text as it should stand, true to that page, and its step is 0.
`

const TEXTS_OUT = { type: 'object', properties: {
  texts: { type: 'array', items: { type: 'object', properties: {
    where: { type: 'string', description: 'file:line' }, text: { type: 'string' }, says: { type: 'string' },
    passes: { type: 'boolean' }, rewrite: { type: 'string' },
    step: { type: 'integer', description: 'the step of the test of comments.md a comment fails, 0 for one that passes and for a passage' },
    code: { type: 'string', description: 'at step 2, the code that says what the comment said' },
  }, required: ['where', 'text', 'says', 'passes', 'rewrite', 'step'] } },
}, required: ['texts'] }

const PASSAGE = /(^|\/)(readme(\.[^/:]*)?|doc\/[^:]*\.md)(:|$)/i
const size = (text) => (text.match(/[\p{L}\p{N}]/gu) || []).length
// a comment's rewrite longer than the comment is refused, a passage's is not
const held = ({ rewrite, ...t }) => !PASSAGE.test(t.where) && size(rewrite) > size(t.text)
  ? { ...t, refused: true } : { ...t, rewrite }

// the script reads no file, so an agent runs the program that says whether there is anything to read
const PROSE = (tip) => `
Run \`cd ${repo} && bash ${H}tools/checks/prose.sh ${a.base} ${tip}; echo $?\` and nothing else. Your answer's status
is the number on the last line it prints.
`

const PROSE_OUT = { type: 'object', properties: { status: { type: 'integer' } }, required: ['status'] }

// as PROSE, for whether the diff holds more than comments, headers and spacing; a fork's head is fetched by its SHA
const CONTENT = `
Run \`cd ${repo} && { git fetch -q origin; git fetch -q origin ${a.head}; bash ${H}tools/checks/functional.sh --content ${a.base} ${a.head}; echo $?; }\`
and nothing else. Your answer's status is the number on the last line it prints.
`

const BUILD_OUT = {
  type: 'object',
  properties: {
    totals: { type: 'string' }, core: { type: 'string' }, head: { type: 'string' },
    fail: { type: 'integer', description: `how many cases the totals count as failed, 0 where nothing ran${typeof a.build === 'string' ? '; absent where the run prints no count' : ''}` },
    skipped: { type: 'boolean', description: 'true when functional.sh named nothing past the validated head, or past the base where none was' },
    examples: { type: 'array', items: { type: 'string' } }, clean: { type: 'boolean' }, notes: { type: 'string' },
    failed: { type: 'array', items: { type: 'string' }, description: 'each failure of the run at the tip, as it printed it' },
    base_failed: { type: 'array', items: { type: 'string' }, description: 'each failure of the same run at the base, empty where the tip passed or the base was handed' },
    introduced: { type: 'array', items: { type: 'string' }, description: 'the failures of the tip the base does not have' },
    kernel: { type: 'string', description: 'what uname -srm prints on the host the build ran on' },
    cases: { type: 'array', items: { type: 'object', properties: {
      suite: { type: 'string' }, case: { type: 'string' }, line: { type: 'string', description: 'the KTAP line the suite printed for it' },
    }, required: ['suite', 'case', 'line'] }, description: 'the line of each case handed, empty when none was or nothing ran' },
    loaded: { type: 'array', items: { type: 'object', properties: {
      example: { type: 'string' }, why: { type: 'string' },
    }, required: ['example', 'why'] }, description: 'the examples that only loaded and stopped, or could not run on this host' },
    unmet: { type: 'array', items: { type: 'object', properties: {
      example: { type: 'string' }, claim: { type: 'string' }, why: { type: 'string' },
    }, required: ['example', 'claim', 'why'] }, description: 'what the body handed claims of the examples that this run did not make' },
    discrimination: { type: 'array', items: { type: 'object', properties: {
      patch: { type: 'string' }, applied: { type: 'boolean', description: 'false when git apply refused the patch, which planted nothing' },
      failed: { type: 'array', items: { type: 'string' }, description: 'the cases that failed with the defect planted' },
      notes: { type: 'string' },
    }, required: ['patch', 'applied', 'failed'] } },
    findings_left: LEFT,
  },
  // a run a.build spells may print no count
  required: ['totals', 'core', 'head', 'clean', 'findings_left', ...(typeof a.build === 'string' ? [] : ['fail'])],
}

// implement.js makes a launch that names no github before it nests this script, and refuses a review.js whose
// refusal of it does not name every answer implement.js reads: no agent runs above this line
if (!a.github)
  throw new Error(`review-pr: args.github is required; its reviewer answers ${Object.keys(FINDINGS.properties).join(' ')}; its build answers ${Object.keys(BUILD_OUT.properties).join(' ')}`)

const untraced = (a.defects || []).filter(d => !(typeof d.survives === 'string' && d.survives.trim()))
if (untraced.length)
  throw new Error(`review-pr: no survives says why the kernel outlives the defect of ${untraced.map(d => `${d.patch} in ${d.suite}`).join(', ')} (.agents/rules/tests.md)`)

// the readers of a mechanical change run on sonnet and read once: one that touches code is known by its kind alone, and
// a diff of comments, headers and spacing alone is one whatever the kind
let mechanical = a.kind === 'mechanical'
if ((!mechanical || /opus/.test(model)) && (a.reviewer !== false || typeof a.added !== 'string') && a.base && a.head && !a.issues) {
  phase('Review')
  const diff = await agent(CONTENT, {
    label: `content:${a.pr || a.branch}`, phase: 'Review', agentType: 'Explore', model: 'haiku', effort: 'low', schema: PROSE_OUT,
  })
  const plain = diff?.status === 0
  mechanical ||= plain
  // functional.sh exits 1 where it names a file; any other answer than 0 or 1, or none, compared nothing
  if (a.reviewer !== false && /opus/.test(model) && diff?.status !== 1 && !given(a.confirmed))
    throw new Error(plain
      ? 'review-pr: the diff changes comments, headers or spacing alone, which no reviewer reads on opus: launch it with args.kind mechanical'
      : 'review-pr: tools/checks/functional.sh --content did not say what the diff changes, so no reviewer reads it on opus')
}

let reviewer = null, waits = false
if (a.reviewer !== false) {
  phase('Review')
  const prompt = (a.reviewed ? REREAD : REVIEW) + CEILING
  const options = { label: `review:${a.pr || a.branch}`, phase: 'Review', agentType: 'harness-reviewer', effort, schema: FINDINGS, model }
  reviewer = await agent(prompt, options)
  // a reviewer the ceiling stopped is launched again on its prompt, which reads the checkpoint first: once, since
  // its first launch reads the packet, and again after each relaunch that pushed a fixup
  for (let n = 2, last; reviewer?.ceiling && (n === 2 || reviewer.tip !== last); n++) {
    last = reviewer.tip
    reviewer = await agent(prompt, { ...options, label: `${options.label}:${n}` })
  }
  // what the review found on another author's pull request is the author's to answer before the host runs it
  waits = !!reviewer?.theirs && (!reviewer.ready || reviewer.fixups.length > 0)
  if (reviewer?.ceiling) {
    log(`the reviewer stopped at the ceiling with no fixup since its last launch; the session reads ${checkpoint}`)
    reviewer = null
  }
}

// the title and the body the run returns, the ones the reviewer corrected or, in a run of neither phase, the ones
// handed, are read by a reader with none of the change's history, and rewritten on what it fails them for
const handed = a.reviewer !== false ? !a.pr && (reviewer?.body || a.body) : a.build === false && a.body
const titled = a.reviewer !== false ? !a.pr && (reviewer?.title || a.title) : a.build === false && a.title
const tip = reviewer?.tip || a.head
let read = null
if (handed) {
  phase('Read')
  let title = titled || '', text = handed
  for (let n = 1; ; n++) {
    const answer = await agent(READ(title, text), {
      label: `read:${a.pr || a.branch}:${n}`, phase: 'Read', agentType: 'harness-body-reader', effort: 'high', schema: READ_OUT,
      ...(mechanical ? { model: 'sonnet' } : {}),
    })
    read = { passed: answer?.verdict === 'pass', file: bodyFile, title, body: text, answer }
    // the writer reads a branch's change, which an issue has none of
    if (read.passed || !answer || a.issues || n >= (a.reads || (mechanical ? 1 : 3)))
      break
    const written = await agent(WRITE(tip, title, text, answer.problems), {
      label: `write:${a.pr || a.branch}:${n}`, phase: 'Read', effort, schema: WRITE_OUT, model,
    })
    if (!written)
      break
    title = title && (written.title || title)
    text = written.body
  }
  if (!read.passed) {
    if (reviewer)
      reviewer.ready = false
    log(`not ready: the reader of the body names ${(read.answer?.problems || []).map(p => JSON.stringify(p.quote)).join(', ') || 'nothing it answered'}`)
  }
}

let unclear = []
const ranged = typeof a.added !== 'string' && a.base && tip && !a.issues
let prose = null
if (ranged) {
  phase('Read')
  prose = await agent(PROSE(tip), {
    label: `prose:${a.pr || a.branch}`, phase: 'Read', agentType: 'Explore', model: 'haiku', effort: 'low', schema: PROSE_OUT,
  })
}
// prose.sh exits 0 where it names no file and 1 where it names one; any other answer, or none, compared nothing
if (ranged && !(prose?.status <= 1))
  unclear = [{ where: 'every file', says: 'tools/checks/prose.sh did not run' }]
else if (a.added || prose?.status === 1) {
  phase('Read')
  const answer = await agent(TEXTS(tip), {
    label: `texts:${a.pr || a.branch}`, phase: 'Read', agentType: 'Explore', model: mechanical ? 'sonnet' : 'opus', effort: 'high',
    schema: TEXTS_OUT,
  })
  // a reader that died read nothing
  unclear = answer ? answer.texts.filter(t => !t.passes).map(held) : [{ where: 'every text', says: 'the reader died' }]
}
if (unclear.length) {
  if (reviewer)
    reviewer.ready = false
  log(`not ready: no reader passed the text at ${unclear.map(t => t.where).join(', ')}`)
}

const changed = a.reviewer !== false && (!reviewer || reviewer.fixups.length > 0)
let build = null
if (a.build === false)
  log('build skipped: nothing runs on the host for this tree')
else if (waits)
  log(`build skipped: #${a.pr} is another author's and its review did not pass it, so the round after the author's answer builds it`)
else if (!a.validated || changed || unrun.length) {
  phase('Build')
  build = await agent(BUILD(tip, !a.pr && (read?.body || reviewer?.body || a.body)), { label: `build:${a.pr || a.branch}`, phase: 'Build', agentType: agents.build?.type || 'harness-host', schema: BUILD_OUT, ...builder })
  if (build?.skipped)
    log(`build skipped: the branch moved past ${a.validated ? `${a.head}, validated,` : `its base ${a.base}`} only in what the build does not read`)
} else {
  log(`build skipped: head ${a.head} already validated (${a.validated.suite}, core ${a.validated.core}, examples ${(a.validated.examples || []).join(' ') || 'none'}) and no fixup changed it`)
}

// what the script refuses of the reviewer's answer, a row for each reason: its words, the name in replaces that lifts it,
// and the mechanisms or the commits it holds the review for
const unready = [
  ['kept without a source', 'smallest', (reviewer?.smallest?.beyond || [])
    .filter(b => b.verdict === 'kept' && !(b.source || '').trim()).map(b => b.mechanism)],
  ['commits that land on their own', 'mechanism', reviewer?.apart || []],
].flatMap(([why, name, of]) => keeps(name) && of.length ? [`${why}: ${of.join('; ')}`] : [])
if (unready.length) {
  reviewer.ready = false
  log(`not ready: ${unready.join(' and ')}`)
}
if (reviewer?.fit && !reviewer.fit.whole) {
  reviewer.ready = false
  log(`not ready: no one shape holds ${reviewer.fit.rule}`)
}

const findings_left = [reviewer, build].flatMap(p => p?.findings_left || [])
// a tip that failed had its base measured, and a later build of the caller's compares with that
const baseline = a.baseline || ((build?.failed || []).length ? build.base_failed || [] : undefined)
return { checkpoint, reviewer, build, defects: planted(), validated: build && !build.skipped ? null : a.validated, baseline, findings_left, unready, read, unclear }

