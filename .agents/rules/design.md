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
* A module is one mechanism: a header that has to number the mechanisms its module holds lists modules
  not written yet.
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


## Where a file goes

* Code lives and installs where it runs: what runs in the kernel, what runs in the CLI on the host and
  what both run each have a tree, and a file installs only from the tree of the side that runs it. A
  compiler that runs only in the CLI reached review after review in the kernel's tree, installing into
  the kernel's script path, and then required a module of the kernel side through a copy `make install`
  put in its own root. A new top level directory gets its row in the Layout table of `AGENTS.md`, which
  says which side it is.
* A definition goes where the tree keeps its kind, and that place is read before the definition is
  written: the declarations of its siblings point at it. A compiler's runtime helper lives in the core
  that exports each one the kernel does not, never in a binding or in an auxiliary file beside nothing
  of its kind (#2132).
* A module or an example that needs a second file gets a directory, not a prefixed sibling:
  `examples/systrack/probe.lua` beside `device.lua`, never `systrack_device.lua` beside `systrack.lua`.
  The directory is named for what it holds and never as the directory that holds it: a reader takes
  `x/x/` for a copy made by mistake.
* All documentation lives under one directory, and a second top level one, `docs/` beside `doc/`, is
  never created: a guide page, a design note and the reference each have a place in it, and the README,
  which is the site's home page, links to what it does not say in a few lines. The documentation build's
  exit status is read and not its output, since a generator quits on a module it cannot place with a line
  that says neither "warning" nor "error".

## Investigating

* A report that something does not work is looked at first in the code the session wrote: is there a
  path in it that produces the symptom, run through each path, the shared state, the race, the
  precondition assumed, the initialisation order. Only when none is found is the environment looked at,
  and said as doubt of the code with nothing found, never as a place to put the blame. A `local toggle`
  shared between two opens of a device was the bug of a read that returned empty while the session
  suggested a reload.
* A failure reported from another build is read from that build's own configuration before any
  mechanism is theorised: list what differs from the session's environment and obtain those artifacts
  first, a Makefile or a package list is cheap, and a symptom reproduced locally is not the case. What an
  earlier step proved cuts the hypotheses, a synchronous shutdown that stops every runtime leaves only
  the dependency between modules, and the order of the list was the one variable left, which an hour of
  theories about a reference count had not read.
* A tool the task needs and the machine lacks is installed, and "the machine has none" is no reason to
  skip a check. It is chosen on merit, the version the project supports and a maintained one that covers
  the case, which means running the candidates over the tree before one is recommended: the distribution's
  `node` lacked optional chaining and its `luacheck` had been unmaintained since 2018.
* A record of what happened, a log of prompts, a timeline, a quotation, is extracted from its source
  with a tool and never rebuilt from memory or from a summary: what the session wrote around the quotes
  came out as a plausible fiction, and a prompt queued while it worked is not a `user` message of the
  transcript, so a filter on that type reads it as never said.

## What the session's access reaches

* What the work runs on, a host, a lab or a service, is done by the session with the access it holds, as
  far as that access reaches, and it reads what the access reaches, in its memory and the files that
  memory names, before a design or an option plans a third party, a person, a host's administrator or a
  vendor. A text names one only for a step that a tool result of the turn shows the access cannot take,
  and says what failed; an option rejected "because it depends on a third party" stands only with that
  same result. An ask of a third party goes where that party reads it, or reaches the maintainer as his
  step with the channel named: an issue of our own that names no addressee is no ask, and a reply that
  reports it as made reports an ask nobody read. A session recommended that the administrator of the
  test machines revert them through the hypervisor, rejected the other option for an interface and a
  credential "that we do not know today", filed the ask as an issue of its own repository and reported
  it made, holding root on those machines all along: "Erro grosseiro, isso deve entrar na fila do
  harness dos seus erros" (luainkernel/harness#618, `tools/checks/own-access.sh`).

