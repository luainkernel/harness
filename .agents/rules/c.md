---
paths:
  - "**/*.c"
  - "**/*.h"
---

# C

These rules bind the C of a project that mounts the harness, a binding the kernel's Lua loads or a module
over libbpf that the CLI's Lua requires. What a project adds beside this file, its kernel rules among them,
is in its own rules.

## Style

* C99: initialize at declaration.
* `else` on a line of its own, never `} else {`.
* A single statement `if`, and a loop whose body is one statement, an `if` included, take no braces.
* Block comments `/* */`, never `//`.
* Two short mutually exclusive calls read better as a ternary than a four line if/else; void arms are
  fine. This does not transpose to Lua (`lua.md`).
* Function pointers get a named typedef: `lua<libname>_<role>_t`.
* A sentinel value gets a name as soon as it appears in more than one place: `cpu != LUNATIK_CPU_NONE`
  says what `cpu >= 0` only implies, and ties the definition, the default and every test of it.
* A log or error message is one terse line naming the condition, in the tree's voice, `couldn't find
  X`, lowercase, no trailing period, not a sentence spelling out the cause and its caveats. The
  reasoning behind a failure belongs in a code comment or the commit message; a message that reads as
  a paragraph is the smell.

## Names

* The symbols of a module Lua requires are prefixed `LUA<LIBNAME>_` and `lua<libname>_`, as
  `luaebpf.loader`'s `LUALOADER_` and `lualoader_` are.
* A name matches what the tree already calls the same thing; grep for it before choosing. Lunatik's
  Lua stack index is `ix` and its callback `cb`.
* A helper's name is the verb the tree already uses for that step, `match`, `find`, `register`, `free`,
  `attach`, and names what the helper does to what it changes. A noun joins the verb only where the verb
  has more than one kind to act on or its mirror carries one, not to repeat what the type already says.

## Helpers

How a step becomes a helper, a macro or a pair in C, where `design.md` splits a function into its steps:

* Prefer a named `static inline` helper over an open coded repetition, and do not inline one, nor a named
  local, into its readers while refactoring: they exist for readability and symmetry.
* A predicate that is one expression over its arguments is a function-like macro, as `lunatik_isirq`
  and `luanetfilter_isverdict` are, and a `static inline` is for a helper that carries a statement, a
  local or a loop. Predicates of one family read alike, all macros or all functions.
* When a two line pattern repeats in every method, collapse it into one helper or macro.
* A function does one thing; whether to do it is its caller's decision. An early return added at the
  top of a function that creates something, guarded by a lookup with its own stack juggling, moves
  that decision into the wrong place: the lookup becomes a `has`/`is` predicate beside the ones the
  header already has, and the caller that loops over the work tests it, as `lunatik_newclasses` tests
  `lunatik_hasclass`.
* A guard a change adds to a function that exists, a state read, changed and given back around a call,
  is a pair of helpers that mirror, a `stop` and its `restart`, and the function that calls reads as
  the pairs it nests.
* A helper meant to be shared is held to a higher design bar than a one-off, because everything
  built on it inherits its shape: a pair mirrors, so whatever one half acquires or registers its
  partner releases or unregisters, and an argument on one appears on the other; a family of helpers
  or macros names the same argument the same way, carries the same prefix, and types a value for
  what it is, not for how it is stored.
* A step one caller adds to a helper extracted from functions that exist is an argument the helper
  takes and applies where the old body ran it, not a wrapper that runs the step and then returns the
  helper.
* A macro that grows an arm or an operation to carry a new rule is the moment to write the functions
  instead, as the lock functions of `lunatik_lock.h` are, over one predicate, `lunatik_isirqsave`. A
  rule that takes one sentence to state takes one predicate to code.
* The minimal representation: a raw pointer where a struct would wrap one field, a fresh allocation
  where a cache would need invalidating, a function where a macro is not clearer. A structure earns
  its place by what it buys, not by looking more complete.
* A field that stores what its reader can compute when it runs is a copy, not a field.

## The Lua C API

* A pointer-keyed registry slot is read with `lua_rawgetp` and written with `lua_rawsetp`, never
  with `lua_pushlightuserdata` followed by `lua_rawget` or `lua_rawset`. The pair spells one
  operation as two, and on the write it leaves the key on the stack under whatever runs between them.
* `luaL_argcheck` is for a value that arrived at an index and is wrong: using it for an error no
  argument could have fixed blames argument `#1` for it. A check of the state the call runs in raises
  with `luaL_error`, and is named for what it examines, not for its polarity, which belongs in the
  message.
* A raise leaves the function without returning, so for every raise after acquiring a resource, know
  what is already held and who releases it; validate before acquiring whenever the check does not
  need the resource, and compute a value after the checks that do not read it. The mirror holds too:
  a reference the release will drop is taken before the first call that can raise, and a registration
  made before the object is complete is undone on every error path out of the constructor.
* A size, length or count that arrives from Lua is bounded for what the binding itself can serve,
  before it sizes an allocation: a rounding to a power of two is undefined at zero, a conversion to
  a narrower type truncates, and the multiplication that sizes an object wraps before any allocator
  sees it.

## Versions

What a project supports is a range of the kernel's releases and of the libraries it links, and a
version guard is how code serves a part of it.

* Code that only some versions of the range need goes under a guard on the release that changes the
  need, by default, even where it would do no harm on the others: a floor raised past that release then
  deletes the guard, with the code where only the older versions need it.
* A guard puts the current version's code in its `#if` arm and the older version's in `#else`, tested
  with `>=` on the version that introduced the API, or on the macro that arrived with it where a
  stable series backports the change: raising the floor then deletes `#else` arms and touches no line
  that stays. `lunatik_pusherrname` is the shape, `errname` in the `#if` arm and the `%pe` fallback
  below it.
* Every arm of a guard or a header probe is safe on the versions it selects: where one lacks what the
  safe shape needs, that arm refuses with an error the caller sees rather than taking the unsafe path,
  and what each arm does is said in the module's documentation, where the author of a script reads.

## Documentation

* A function a script calls is documented in the form of Lunatik's bindings, `lib/luabpf.c` among
  them: a `/***` block of one line of what it does, then `@function`, `@tparam`, `@treturn` and
  `@raise`, the condition of a refusal a clause of the summary or of `@treturn`. It is held to what
  `comments.md` says of a doc block, and reads as this one does:

        /***
        * Updates a key in the map.
        * @function update
        * @tparam string key Packed key.
        * @treturn boolean success; `false` when the flag condition is not met.
        */

