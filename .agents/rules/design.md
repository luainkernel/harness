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

What the maintainer's reviews asked of how a change is put together, in any language; `code.md`
holds when a mechanism stays and `shape.md` what keeps it.

* Logic that exists is called, not written again. A struct another module defines is used through
  its exported API, and the same holds for behaviour: look for the helper the tree already has before
  writing one. `lunatik_pusherrname` already turns an errno into `EINVAL`, and `autogen`'s emitter
  already writes the `config.lua` a Makefile was about to write a second time. Where what exists lacks
  one input, the change passes it: the Makefile hands the emitter the list it selected, and the second
  generator is never written. Only after the search finds nothing is the new code written, and the
  commit body says what was searched.
* A block that two scripts or modules spell is a module both require, made before the change is
  shown and not after a reviewer points at it. Grep the siblings first for the module they already
  share: the tests of Lunatik share Lua through `tests/data/zeroing.lua` and `tests/tc/packet.lua`,
  and a helper rejected on the belief that tests share none was one grep from existing. A block of
  three or four lines in two files is enough, and weighing a helper by the lines it saves at one call
  site is the wrong count. The duplication met on the way, in a file the change does not touch, leaves
  as an issue or a pull request with its number, not as a line saying it was not done.
* A function that validates, measures, allocates and packs in one block is four functions: each step
  is a helper with its name, and the function that builds only orders them, `measure`, then `alloc`,
  then `pack`. A change that makes a function longer asks first which step is new.
* A limit or a bug of what a new module builds on is fixed at its source, and the module uses the
  design that source then allows. A module that keeps its own `kvmalloc` and `kvfree` to avoid the
  core's free of a pointer that may be vmalloc'd has copied the defect into itself: the fix is the
  core's free, and the module then takes one allocation, its data a flexible array member. The
  workaround offered as the quick way, or as the recommended one, is the shape the review sends back;
  it is named only when the maintainer asks for the conservative path.
* A rule or a check that, obeyed, makes the code worse than it was is narrowed, and the code is not
  rewritten to fit it. Lunatik's sentinels named a one line `__gc` because a check flagged every
  function inline in a table field, and the original read better; the fix was the rule, a closure of
  one statement stays inline, and the check, proved in both directions. Before a change that exists
  only because a check flagged the code, put the two versions side by side.
* A contract or an invariant is proposed after the tree is searched for counterexamples: the guards
  that already exist and the entry points that bypass it. A claim that memory stays protected even
  against a script fails where `load()` takes a binary chunk, and one that context and lifetime are out
  of contract fails where `lunatik_cannotsleep` guards exactly those. A text is read before it is
  criticised, and a claim in a commit body of what holds a lock or runs in which context names the
  function that establishes it.

