---
paths:
  - "**/lib/**/*.lua"
  - "**/*.c"
  - "**/*.h"
---

# The API of a Lua module

What a script that requires a module sees, whichever language the module is written in. These rules serve a
smaller API and a smaller core: a reading of one that multiplies names or threads a mechanism through the
core is wrong.

* An API is designed from its caller's line, and the module owns the whole step: a quoting or a check
  the caller has to remember to apply ships the mistake it exists to prevent.
* A module whose object is its own type constructs it with `.new`, or with a call of the class through
  `:__call`; a module of several types names a factory for each (`crypto.shash`, `bpf.hash`, `rcu.table`); a kernel registration takes the verb it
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

