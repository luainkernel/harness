# Conventions of Lunatik and luaebpf

The conventions Lunatik, luaebpf and this repository keep beside the rules of `AGENTS.md`: what
keeps a mechanism past the small shape, how a decision reaches the maintainer, how a commit is
titled, what a pull request carries, which pull requests the session merges, the header a file opens
with and the blank line it ends with. A project that mounts the harness imports this file beside
`AGENTS.md` or keeps conventions of its own in their place, and the `replaces` key of its
`.agents/harness.conf` names those of this file it keeps its own in place of, whose checks the shared
scripts skip there, `title`, `decision`, `merge`, `license` and `blank`, and whose steps the shared
workflows drop, `smallest`, `complexity` and `mechanism`, which each launch passes as the key spells
them (`tools/checks/project.sh`); one that names none, the harness's own checkout among them, keeps
every one. Each passage sits under the section of `AGENTS.md` it belongs to, and an issue or a pull
request named by its number alone, #N, is luainkernel/lunatik's, as there.

## Deciding what to change

What keeps a mechanism past the small shape: `.agents/rules/shape.md`, read before code is
written or judged.

* A decision brought to the maintainer, in a reply as in an issue, a review or a pull request, is one
  he takes in one read: `Decision:` and the question in a line, the options lettered `A)`, `B)`, each
  with what it changes, and `Recommendation:` with the option and its reason; "the maintainer's call"
  names who decides and not what. The options include the smallest change that makes the defect
  unreachable, or, for a need a consumer states, the one that changes nothing in this tree, or, for a
  limit nobody reaches, the clause that documents it, its issue kept open, and each larger one says
  what it buys over it. Each decision carries an ID, `D1`, `D2`,
  kept until it is answered, so the answer is `D3 B`; a text that brings two or more opens with a table
  of them, the ID, the question, the options and the recommendation in a few words each, and gives below
  each ID what its options change. `tools/checks/decision.sh` names a decision without its ID, and two
  without the table.
* A recommendation's reason is what the option buys. That an option leaves an API as it stands is
  not one: the break is a cost of the option that makes it, weighed with the API's users counted, in
  the tree and in the known consumers, against what that option buys. A reason that holds for every
  option, "nothing uses it yet", decides between none; `tools/checks/decision.sh` names a
  recommendation that rests on keeping an API. The reason is what the option buys over the one it
  beats, named by its letter, `B, because over A it ...`: a list of what the option does leaves the
  maintainer to ask what it buys over the others; `decision.sh` names a recommendation that names no
  other option.
* The decisions and the questions that wait on the maintainer live in one file a session,
  `/tmp/session-<name>/decisions.txt`, `<name>` the session's title, for every repository the session
  works on, in his language. The session keeps each decision as an item of `decisions-items.txt` in that
  directory, those that hold work the session could start at once first, `D<number>. <question>` on a
  line, what it is about and why it matters, its options `A)`, `B)`, the recommended one first, and what
  that one buys over each other, and `tools/decisions-render.sh` writes the file from the items, in
  their order, a new one at the top. The turn that asks a decision, records an answer or finds a
  question renders it again, an answered item leaves it, and the reply names the file and the IDs, not
  the questions: "assim nao preciso ficar scrollando o terminal" (2026-12-05). An answer past 30 lines
  that are not blank goes the same way to `/tmp/session-<name>/<subject>.txt` (`long-answer.sh`).

## Patches and commits

A subject line, a pull request's label and its scope, the copyright years and the last blank line: the
pr-prep skill's `conventions.md`, read before a commit or a pull request.

* A harness pull request the session opened, one whose every file `harness-mixed.sh` reads as the
  harness, merges without waiting for the maintainer on its CI and a proof, a comment of the session
  on it that names its head beside the command that shows the defect before, its result after and the
  case still refused, or, for text no command reads, the passage it replaces beside the new one: what
  a correction teaches binds the next session that day, and the maintainer reads it on master, in the
  report the merged skill hands him. One that changes what decides a post, a push, a merge or a
  rewrite, but as a port or a fix that brings its cases, passes `review.js` at `high`
  first; the rest spends no agent on a review, as the maintainer asked on 2026-11-22, "devemos
  atualizar o harness tb para contemplar mudancas mecanicas como essa sem queimar token".
  `tools/checks/merge-guard.sh` refuses any other merge the session runs; `MERGE_OK=1` merges one he
  ordered merged in his own words.
* A pull request the maintainer approves in his own words, `2214 aprovado`, is the session's to
  take to master: its fixups fold into the commits they correct, the tree the one he read and the
  messages re-read against it, and it merges by rebase, the head named, with `MERGE_OK=1`,
  waiting for no CI and running no suite, and the merged skill runs. A pull request of his own
  account carries no GitHub approval, so his word is the approval: "o que eu aprovar, vc pode mergear
  vc mesmo", and on 2026-11-15 "o que aprovar, pode seguir sem CI e sem suite".
