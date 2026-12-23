# The title and the body of a pull request

The title is a subject, `<area>: <what changes for whoever uses it>`, and the body
says what and why, nothing the commits already say, with no "Test plan" section and no em dashes.

- A project whose `replaces` key names `body` keeps a form of its own for a body: what this card says
  of a body's paragraphs, first sentence and fenced block, of the commits' words in it, of em dashes and
  of a "Test plan" section does not bind it, and the rest does. One that names `footer` keeps the footer
  its tool writes in a body, which is no paragraph.
- The body explains the change to a reviewer who has not read its issue, in four short paragraphs
  at most: the failure or the need in one plain sentence, what a script can do today and what
  breaks; what the change lets a script or a user do, shown, where it reaches one, by the code they
  write, in a fenced block that reads on its own, every name in it defined there; what changes from
  today, the hand-written stub it replaces or the refusal it lifts; and what it costs or needs, a
  kernel, a build step, a path that pays more. An example counts as no paragraph. How the problem was
  found, what was measured and what was tried belong in the commits, and so do the words of that work,
  a test's cells and plan lines, a fixup, a squash, the push, and so does the mechanism: the
  body says what a reader of the API meets, not how the code reaches it. A change that reaches what a
  script writes or calls and shows no code says why none is shown, as "Nothing a script calls changes".
- The body names every example that uses a binding the change touches: of what was run, that sentence
  alone is the body's. The project's `bash tools/checks/examples-named.sh <body> <changed files>`
  fails a body that leaves one of them unnamed, which `pr-body-guard.sh` runs when the pull request
  opens. An example is named as `examples/<name>` or as `<name>` in backticks, "`dnsblock`,
  `dnsdoctor` ran", never as a bare word, which the check does not read.
- A change no script meets, a refactor of code a contributor extends, has that contributor for the
  reader of its API and takes paragraphs of its own: what extending the code costs today; what the
  contributor writes now, in a fenced block; the work that waits on it, each issue or pull request
  named; and the sentence that no script changes, with what showed it. The opcodes, functions and
  files it touches, a file it moves and the comments it adds are the mechanism, and a body that
  speaks of them in place of those paragraphs breaks this rule.
- The title and every subject of the branch are one plain clause of about 60 characters at most,
  with no subordinate clause, "where", "so", "whose", "as ...", the why left to the body:
  `title.sh` names one with no area, past the length or opening such a clause, and `pr-body-guard.sh`
  refuses the title the session posts.
- A pull request that finishes a phase of an epic carries `Closes #<phase issue>` on a line of its
  own, and one that finishes none says `#<epic>, which it does not close`: a body that only says it
  is part of the epic, or answers an issue, closes nothing when it merges, and `pr-body.sh` fails it.
