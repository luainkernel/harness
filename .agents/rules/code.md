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

# Changing code

The passages of `AGENTS.md`, *Deciding what to change*, that govern the code a change writes.

Code on `master` is not settled. When a new design makes an existing mechanism simpler, or subsumes
it, change or remove it. Working around it to keep a diff small leaves two mechanisms doing one job,
and every later change has to serve both. Authorship is not a reason to keep code, and neither is how
recently it was merged; a commit that removes or subsumes something already on `master` names it in
the body.

The first shape of a fix is the smallest change that makes the observed defect unreachable, and
every mechanism past it is named with what it buys that the small one does not. A structural
answer the kernel offers is not the smaller one by being structural. Write the small shape down first,
even when the larger one is chosen, so the choice is a comparison and not a default.

Code another project wrote is reused, not copied. A function that follows the method of one it cannot
call, a `static` one, names it (`copied.sh`) in a note of one line above it,
`/* based on math_random() @ lua/lmathlib.c */` in Lunatik's `lib/lualinux.c`,
`-- based on bpf_core_calc_field_relo() @ tools/lib/bpf/relo_core.c` in the compiler's `vmlinux.lua`; the
copyright lines of a header name who wrote the file, and a third party's does not go there.

A C module that Lua calls exposes the calls of the library or kernel API it wraps, and what decides,
walks or refuses by policy is the Lua that calls it: the C keeps the checks that stop a wrong argument
from crashing and trusts what its Lua layer guarantees, and a C function that does what a Lua function
of the tree already does, or that decides what its Lua caller could from the module's calls, is policy in
the wrong language.

Reshaping or renaming an API means updating every consumer, grepped for — including consumers in
stacked or sibling pull requests that will rebase onto the change. A caller left on the old shape
compiles against a Lua module and only fails when its code path runs. The grep is taken on the
branch's own base when the change is written, not from a read made earlier in the session.

The same holds for a value, not only a name. A change that keeps its own copy of a value the kernel
rewrites has decided the two can differ: grep every reader of the original and settle which of the two each
one wants, on every architecture and not only the one the host runs.

The kernel a consumer builds on bounds what a change may use, and not every consumer sits inside
the range `AGENTS.md` declares: a product built on Lunatik can ship on an older vendor kernel. An API newer
than a known consumer's kernel is a decision taken here, with the floor it sets named, not one discovered at
that consumer's build.

* Do not land an implementation you already intend to replace. A guarantee that holds only on some
  paths is not a guarantee: make it structural or do not offer it. Merging a half measure and opening
  a follow up that deletes it pollutes the history across pull requests the same way a commit that
  undoes another one pollutes a branch.
* A sweep greps the widest form of what it replaces, the word and not the phrase, judges each hit, and
  ends on a grep that finds none left.
* Removing a check as redundant is verified, not asserted: trace the invariant to whoever establishes
  it and confirm every path that sets the value does.
* Refusing is a legitimate outcome. A combination with no sound semantics yet is refused where it is
  registered, with an error that names the reason, rather than shipped as an approximation, and the reason
  is written where the refusal is made, so the change that lifts it finds it.
* Variants that differ only by a datum come from a table that holds the datum, not from copies of
  the code, and a change that adds one more variant adds a row to the table, not another copy. Variants
  that differ by a step and not by a datum are not this rule, and stay as functions.
