---
paths:
  - "**/*.c"
  - "**/*.h"
  - "**/*.lua"
  - "**/*.sh"
  - "**/*.js"
  - "**/Makefile"
  - "**/Kbuild"
  - "**/bin/**"
  - "**/tools/**"
---

# Building a change from what exists

How a change is put together, in any language; `code.md` holds when a mechanism stays and `shape.md` what
keeps it.

* Logic that exists is called, not written again: a struct another module defines is used through its
  exported API, and the helper the tree already has is looked for before one is written. Where what exists
  lacks one input, the change passes it. New code is written only after the search finds nothing, and the
  commit body says what was searched.
* A block of three or four lines that two scripts or modules spell is a module both require, made before
  the change is shown: grep the siblings first for the module they already share. Duplication met in a file
  the change does not touch leaves as an issue or a pull request with its number.
* A function that validates, measures, allocates and packs in one block is four functions, and the one that
  builds only orders them. A change that makes a function longer asks first which step is new.
* A module is one mechanism: a header that has to number the mechanisms its module holds lists modules
  not written yet.
* A limit or a bug of what a new module builds on is fixed at its source, and the module uses the
  design that source then allows: a workaround inside the module copies the defect into it. The workaround
  is named only when the maintainer asks for the conservative path.
* A rule or a check that, obeyed, makes the code worse than it was is narrowed, and the code is not
  rewritten to fit it. Before a change that exists only because a check flagged the code, put the two
  versions side by side.
* A contract or an invariant is proposed after the tree is searched for counterexamples: the guards
  that already exist and the entry points that bypass it. A text is read before it is criticised, and a
  claim in a commit body of what holds a lock or runs in which context names the function that establishes
  it.

## Where a file goes

* Code lives and installs where it runs: what runs in the kernel, what runs in the CLI on the host and
  what both run each have a tree, and a file installs only from the tree of the side that runs it. A new top
  level directory gets its row in the Layout table of `AGENTS.md`, which says which side it is.
* A definition goes where the tree keeps its kind, and that place is read before the definition is
  written: the declarations of its siblings point at it.
* A module or an example that needs a second file gets a directory, not a prefixed sibling:
  `examples/systrack/probe.lua` beside `device.lua`, never `systrack_device.lua` beside `systrack.lua`.
  The directory is named for what it holds and never as the directory that holds it: a reader takes
  `x/x/` for a copy made by mistake.
