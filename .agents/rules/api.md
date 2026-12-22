---
paths:
  - "**/lib/**"
  - "**/*.c"
  - "**/*.h"
---

# The API of a Lua module

What a script that requires a module sees, whichever language the module is written in. A project
whose API is frozen at a release adds that to these rules in its own.

They serve a smaller API and a smaller core, never a larger one. A reading of one of them that
multiplies names or threads a mechanism through the core is read again for what the rule is for, and
the smallest shape that keeps that purpose is the one taken: Lunatik's `linux.tracing` is one function
and not three, since its boolean is the value the call writes.

* An API is designed from its caller's line, and the module owns the whole step: a quoting or a check
  the caller has to remember to apply ships the mistake it exists to prevent.
* A module whose object is its own type constructs it with `.new`; a module of several types names a
  factory for each (`crypto.shash`, `bpf.hash`, `rcu.table`); a kernel registration takes the verb it
  mirrors (`netfilter.register`, `hid.register`, `fsnotify.watch`, `thread.run`).
* A registration stops with `stop`, a resource closes with `close`; both are idempotent, and a handle
  that has one offers `__close` equal to it. Dropping a handle stops nothing: a registration stays
  anchored in its runtime until `stop` or the end of the runtime, and the constructor's doc says so.
* A class's name, the `__name` a type error quotes, is the module then the type, joined by a dot
  (`rcu.table`, `crypto.aead`, `lunatik.runtime`): what a script types to reach it.
* Required arguments come first and optional ones last; a set of named fields is a table; a choice the
  binding defines is a string read by `luaL_checkoption`; a kernel value is an integer a `linux.*` table
  names; no positional boolean changes what a call does or how many values it returns. A boolean
  that is the value an accessor writes selects no mode: `linux.tracing([on])` reads given none or
  nil, writes given a boolean, refuses anything else, and is one function.
* A duration a script hands a wait is in milliseconds, a clock or an accounting read is in
  nanoseconds, and every `@tparam` and `@treturn` of a time names its unit.

