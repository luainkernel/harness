---
paths:
  - "**/doc/**/*.md"
  - "**/doc/**/*.svg"
  - "**/doc/design/**"
---

# Design documents

What a document that specifies or proposes a design, and its figures, are held to beside `comments.md`.
What a project adds, the files it keeps them in, their formats and its checks, is in its own rules.

* A document is read by someone with none of the context that wrote it: no reference to a session, a
  chat, an earlier draft or a local path, and no name or revision tag that only its authors' history
  explains. Time is a date, a tree or a tag, never `now` or `recently`, and a source is one the reader
  can open, a moving one with the tree or version it was read at.
* A change to a contract, a field or a behaviour updates every document that states it, in its commit.
* A facility the design needs and lacks, a binding or a kernel option, is stated as a requirement on
  whoever provides it.
* A format, a protocol, a layout or an API shape is defined after a survey of the established ones for
  the same problem, each with its fit and its cost, and the document adopts one, derives from one or
  says why none serves.
* A cryptographic primitive is chosen from the property the design needs, not from the tool already at
  hand: integrity that only the producer checks is a MAC, verification by a third party a signature,
  secrecy a cipher.
* What enforces something, a licence or a permission check, is documented with what it holds against a
  hostile party and where it stops, each stopping point a named limitation.
* A figure takes the form of the question it answers: an exchange in time order is a sequence diagram,
  parties and their channels are blocks and lines, a path through stages is the stages in order, and who
  moves what is a block for each owner with the flows between them. No box holds a list of numbered
  steps, which shows no order between the participants.

## Where a design lives

Git holds the versions of a design, and the design of a release is read at its tag: no directory is named
for a version (`tools/checks/design-version.sh`). The path of a clause under `doc/design/` says its state:

| Path | State | What it holds |
|---|---|---|
| `<subject>.md` | in force | How the project works at this commit |
| `<subject>/` | in force | The same, where one file does not hold it: `README.md` opens it and names the others |
| `testing.md`, the project's or in a subject's directory | in force | The cases, no number used twice in the project |
| `decisions/<number>-<name>.md` | decided | One decision, its options and its reason |
| `proposals/<number>-<name>.md`, or a directory of that name | proposed | A design not built yet, the order of its phases and its milestone |

* A file is written once it has something to hold: a small project keeps one for each subject and no more.
* The number is that of the issue or the pull request the text belongs to, which no other branch takes.
* The change that builds a part of a proposal moves that part into its subject, and the one that builds the
  last part removes the proposal, with no archive: git keeps it, and a search finds an archive as if in force.
* A verified fact sits beside the clause that rests on it, with its source and the tree it was read at. One
  that supports nothing in force leaves with its proposal.
* A decision has a file where a later change could undo it without knowing the reason. It is not edited, but
  for the line that names the decision that supersedes it.
* The state of a phase, open or done, is on GitHub, in its milestone and its issues, and in no document.
* A project laid out otherwise moves in an issue of its own, and until then writes a new design as a proposal.
