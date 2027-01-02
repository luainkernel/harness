# Commits, the review of your own change and a pull request

Read before a commit, a push, a hand-back or a pull request.

## Patches and commits

* Small, auditable, incremental commits. Each one stands alone and adds value.
* A commit is one change and everything that change entails, even across modules: a new core check
  adopted by four bindings is one commit. It is staged by purpose, the files of that change named and
  `git diff --cached` read against the message, never the whole tree an edit left behind.
  Independent fixes are separate commits, even when a single review finding uncovered them all; the finding
  is the reviewer's unit, not the committer's.
* A change that removes the last reader of a value removes what was written for it, as the NUL
  terminator and its byte go with the last read of a key as a C string. For every read the diff removes, ask what was stored, sized or kept only for that
  read; `tools/checks/terminator.sh` names the NUL case.
* Read the commit before pushing it, not only the working tree: `git show` the diff that is about to
  be published. Instrumentation added while debugging — a `pr_err`, a hardcoded branch — is invisible
  in a passing test and lands in the pull request.
* After resolving a rebase or a merge, `git grep -n '^<<<<<<< '` before committing. `git add -A`
  stages a conflict marker without complaining, and `git rebase --continue` runs no pre-commit hook,
  so the markers reach the branch and surface far from the resolution.
* Change only what the task requires. Do not reformat untouched lines, do not move code, do not
  rename variables in passing. Compare `git diff` against `git diff -w` before committing to catch
  stray whitespace.
* No dead, commented-out or unnecessary code. A branch that cannot execute — a nil check on a call that
  raises instead of returning nil — is noise that misstates the API's contract.
* No cosmetic changes inside a feature or fix commit, not even a blank line.
* Never remove an existing comment unless the change made it factually wrong.
* Restoring something that was removed puts it back exactly where and how it was.
* A pull request's title and body are written as the pr-prep skill's `body.md` says.
* A pull request that replaces another says so in the body, `Alternative to #N`, and the merge of
  the replacement closes #N in the same breath: one left open is a claim about the queue nobody made.
  `tools/pr-status.sh` marks an open pull request a merged body names that way as superseded and
  keeps it out of `--ready`.
* A mechanism of the harness that rests on a command an agent runs, a guard's record among them, is
  exercised under the auto mode the sessions run in before it merges.
* A cause that a commit or a pull request names and no trace shows is written as a hypothesis.
* A pull request reaches the maintainer's first review squashed: until he has read it, a correction
  folds into the commit it corrects, `git commit --fixup=<hash>` and `git rebase -i --autosquash` at
  once, and the branch goes up with `--force-with-lease`. After his review, a correction is
  `git commit --fixup=<hash>`, not a standalone "address review comments" commit, so what changed
  since he read it is a commit of its own. Never fixup a commit that is already on `master`; that
  becomes a new commit on a new branch.
* A fixup after the maintainer's review is pushed as soon as it is made, onto the pull request's own
  branch. It adds a commit, so it
  fast-forwards the branch and moves nothing a reviewer already read; what waits for the maintainer is
  the squash, and a rewrite is said out loud. A fixup that lives only on the machine that wrote it is
  outside the review, and a cleared worktree or a reboot takes it; one that lives only on `review/<n>`
  is outside it too, since the pull request lists its own branch's commits and nothing else, and
  "the fixups are on the pull request" is said after `gh api repos/.../pulls/<n>/commits` lists them,
  not before. The same holds for work handed to a reviewing agent: telling it not to push leaves the
  push owed by whoever gave the instruction.
* Each comment the maintainer leaves on a pull request is answered on the pull request, an inline one
  in its thread and one of the conversation by a comment that quotes its first line, as the fixup that
  meets it is pushed; the pull request goes back to him only once `tools/checks/unanswered.sh <pr> <token file>`
  names none.
* Work an agent does for a workflow outlives the agent. Its branch is pushed at each commit, pull
  request or not, and what it measured and decided goes to a checkpoint file, a line per step, that
  the agent relaunched in its place reads before anything else; the workflow then resumes with the
  finished agents from its cache and the unfinished ones from their branch and checkpoint.
* A fold changes no content, and that is proved before the push: the branch is rebased onto the default
  branch first, its head written down, and after the fold `git diff <that head> HEAD` is empty. An equal
  tree says nothing of the boundaries inside it, so `git show --stat` of each commit is read against its
  message, and a fixup whose content belongs to two commits is split into one for each. A fold by
  `git reset --soft` onto a master newer than the branch's own drops what master gained in between.
* After squashing, re read the comments, the commit bodies and the identifiers so they describe the
  final state rather than the path taken. A name is a residue as easily as a sentence: a type renamed
  to tell it apart from a sibling keeps that name after the sibling goes, and then the noun tells it
  apart from nothing. For every name the branch introduces or changes, ask what it distinguishes from
  in the final tree, and whether master already had a name for the same thing;
  `tools/checks/rename-orphaned.sh` catches the typedef case, and `tools/checks/body-identifiers.sh`
  the paragraph that still explains a mechanism a folded fixup removed.
* Naming an existing literal is done by visiting every call site of what carries it: sweep for the
  function's callers or the field's users, not for the literal, which misses positional arguments.
* Changing the value of a field visits every reader of it, in the code and in the field's doc, and
  asks what each does with the value: `class->name` is the type name a type error quotes and the
  name every context error prints. A reader that merely compiles
  against the new value is not accounted for.
* A report of a push names the ref it moved and, separately, what it was rebased onto. "Force-pushed
  onto current master" reads as the one thing nobody may do, and a reader who has to parse a sentence
  to find out whether `master` was rewritten has already been alarmed for nothing. Say which branch
  took the push; the base is a different clause.

## Reviewing your own change

Run the rules of `AGENTS.md`, `CONVENTIONS.md` and `.agents/rules/` over your own diff, read it against the
naming, the idioms and the comment density of the file it changes, and read each claim of the commit messages
and the body against the code, before you show it, and again after a rewrite or a force-push. Prove the
behaviour on the operation alone, not on a round trip that hides a partial result.

Before the hand-back, every function the diff touches is re-read whole, not by its changed lines:
a new branch is asked whether it is this function's job or its caller's, a condition with stack
juggling is asked whether it is a predicate helper, and a guard the new shape made redundant is
removed. The maintainer reading a function and finding it dirtier than before is the pass not run.

The hand-back lists each finding of your own review that the change does not apply, with the
reason. A finding dropped in silence is found again by the maintainer, who then doubts the whole
review; and "few sites" is not a reason against a rule that collapses a repeated pattern.

A review comment names a principle, not a token. Read the words as written, say which principle they
invoke, and fix that: a note that an `enum` is formatted inline asks for the formatting, not for a
`#define`, and changing both leaves the reviewer to undo one.

## Before opening a pull request

Beside what the project's AGENTS.md asks here, its build, its suite and its examples among it:

1. new tests are wired into their suite and described, and the hand-back carries the matrix the
   change is held to: for each guard or mechanism it adds, the operations by types by outcomes,
   each cell naming its test or saying why it is not covered. Wiring is what a check confirms; the
   matrix is what a rewrite inherits from the branch it replaces unless it is written down;
2. error paths audited: for each raise, everything already acquired is released;
3. commits are small, ordered, and none of them undoes another;
4. the branch is handed back merge-ready, not as a working scratch: the session's commits grouped into
   a clean history that none of them undoes, nothing left to squash, the pull request title and body
   describing the final state. On a harness or docs pull request you author, tidy it before returning
   it, unasked — what comes back is reviewed and merged, not tidied first.
5. the simplification pass, before sending: each mechanism the change adds names what it buys over the
   minimal shape (`.agents/rules/shape.md`).
