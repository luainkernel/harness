---
paths:
  - "**/*.c"
  - "**/*.h"
---

# C

The C of a project that mounts the harness, a binding the kernel's Lua loads or a module over libbpf
that the CLI's Lua requires, is written as Lunatik's is, from what its reviews asked:
luainkernel/luaebpf#173 met again what Lunatik's rules had settled. What a project adds beside this
file, its kernel rules among them, is in its own rules.

## Style

* C99: initialize at declaration.
* `else` on a line of its own, never `} else {`.
* A single statement `if`, and a loop whose body is one statement, an `if` included, take no braces.
* Block comments `/* */`, never `//`.
* A multi line macro is `do { ... } while (0)`.
* An assignment used as a value inside a condition is parenthesised: `<` binds tighter than `=`, so
  `n = f() < 0` stores the comparison and not the count.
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
  Lua stack index is `ix` and its callback `cb`, so importing `arg` or `callback_ref` where the base
  settled on a shorter word is a deviation.
* A helper's name is the verb the tree already uses for that step, `match`, `find`, `register`,
  `free`, `share`, `own`, `attach` and `detach` being the ones in place. The noun joins the verb
  when that verb has more than one kind to act on, `luarcu_newentry` beside `luarcu_newtable`, or when
  the mirror it pairs with carries one, as `luadarken_freerequest` does beside `luadarken_setrequest`;
  it does not when it only repeats what the type already says, which is what `luanetfilter_findhook`
  did in a file whose only list holds hooks. The name says what the helper does to what it changes,
  not the piece it inserts: the helper that rewrites a monitored method's raise is `lunatik_fixerror`,
  where `namemethod` named only the name it puts in.

## Helpers

How a step becomes a helper, a macro or a pair in C, where `design.md` splits a function into its steps:

* Prefer a named `static inline` helper over an open coded repetition, and do not inline an existing
  named helper into its callers while refactoring; they exist for readability and symmetry. Nor a
  named local into the expression that reads it to save a line: #1867 folded `const char *method`
  into the `luaL_gsub` that reads it, and the review asked for the name back.
* A predicate that is one expression over its arguments is a function-like macro, as `lunatik_isirq`
  and `luanetfilter_isverdict` are, and a `static inline` is for a helper that carries a statement, a
  local or a loop. luainkernel/luaebpf#173 wrote `lualoader_isegress` as a function whose body was
  `return strcmp(...) == 0`, and the maintainer asked "why not a macro?". Predicates of one family read
  alike, all macros or all functions.
* When a two line pattern repeats in every method, collapse it into one helper or macro.
* A function does one thing; whether to do it is its caller's decision. An early return added at the
  top of a function that creates something, guarded by a lookup with its own stack juggling, moves
  that decision into the wrong place: the lookup becomes a `has`/`is` predicate beside the ones the
  header already has, and the caller that loops over the work tests it, as `lunatik_newclasses` tests
  `lunatik_hasclass`.
* A guard a change adds to a function that exists, a state read, changed and given back around a call,
  is a pair of helpers that mirror, a `stop` and its `restart`, and the function that calls reads as
  the pairs it nests: lines added inline grow a function that the next guard grows again. #1879 first
  cleared its hook in eight lines inside `lunatik_pcallobject`, beside the collector stop inlined
  there before it; both are pairs now.
* A helper meant to be shared is held to a higher design bar than a one-off, because everything
  built on it inherits its shape: a pair mirrors, so whatever one half acquires or registers its
  partner releases or unregisters, and an argument on one appears on the other; a family of helpers
  or macros names the same argument the same way, carries the same prefix, and types a value for
  what it is, not for how it is stored.
* A step one caller adds to a helper extracted from functions that exist is an argument the helper
  takes and applies where the old body ran it, not a wrapper that runs the step and then returns the
  helper. #2493's `luacrypto_pushbuffer` first left `crypto.aead`'s move of its result
  in `luacrypto_aead_finish`, ahead of the check the old body ran it after, until the maintainer asked
  why the indirection.
* A macro that grows an arm or an operation to carry a new rule is the moment to write the functions
  instead, as the lock functions of `lunatik_lock.h` are, over one predicate, `lunatik_isirqsave`. A
  rule that takes one sentence to state takes one predicate to code.
* The minimal representation: a raw pointer where a struct would wrap one field, a fresh allocation
  where a cache would need invalidating, a function where a macro is not clearer. A structure earns
  its place by what it buys, not by looking more complete.
* A field that stores what its reader can compute when it runs is a copy, not a field: the fsnotify
  event's frame kept the accessing task's pid for an accessor that only ever runs inside the callback,
  in that task, where `current` answers.

## The Lua C API

* A pointer-keyed registry slot is read with `lua_rawgetp` and written with `lua_rawsetp`, never
  with `lua_pushlightuserdata` followed by `lua_rawget` or `lua_rawset`. The pair spells one
  operation as two, and on the write it leaves the key on the stack under whatever runs between them.
* `luaL_argcheck` is for a value that arrived at an index and is wrong: using it for an error no
  argument could have fixed blames argument #1 for it. A check of the state the call runs in raises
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
  need, by default, even where it would do no harm on the others: the guard keeps it out of the
  versions that do not need it, and a floor raised past that release deletes the guard, with the code
  where only the older versions need it, which a comment naming the range does neither of. #2634
  first kept unguarded a `srcu_barrier` that 7.0 no longer needs, for one line and no version to get
  right, and #2630 deferred an `scx` callback's frees on every kernel where only 7.0's sheaves let a
  free wake kswapd; the maintainer: "deveria ser o caso padrao usar os ifdefs, nao vejo merito em
  nao ter usado".
* A guard puts the current version's code in its `#if` arm and the older version's in `#else`, tested
  with `>=` on the version that introduced the API, or on the macro that arrived with it where a
  stable series backports the change: raising the floor then deletes `#else` arms and touches no line
  that stays. `lunatik_pusherrname` is the shape, `errname` in the `#if` arm and the `%pe` fallback
  below it; `#if (LINUX_VERSION_CODE < KERNEL_VERSION(6, 19, 0))` with the current call in `#else` is
  the inversion.
* Every arm of a guard or a header probe is safe on the versions it selects: where one lacks what the
  safe shape needs, that arm refuses with an error the caller sees rather than taking the unsafe path,
  and what each arm does is said in the module's documentation, where the author of a script reads,
  and not only in the commit body: an `#ifdef` arm without `sk_net_refcnt_upgrade` would leave a closed
  TCP socket without a reference on its namespace, where an orphan's timer can run on a freed one.

## Documentation

* A function a script calls is documented in the form of Lunatik's bindings, `lib/luabpf.c` among
  them: a `/***` block of one line of what it does, then `@function`, `@tparam`, `@treturn` and
  `@raise`, the condition of a refusal a clause of the summary or of `@treturn`:

        /***
        * Updates a key in the map.
        * @function update
        * @tparam string key Packed key.
        * @treturn boolean success; `false` when the flag condition is not met.
        */

  A paragraph of rationale, or the cases of a decision that another issue holds, is not that block:
  luainkernel/luaebpf#173 first documented `attach` in eight lines of why, and the maintainer asked why
  not "following lunatik standards" and why "such long explanation". What `comments.md` says of a doc
  block holds for it.
* A file that holds one module opens with a `/***` block whose last tag is `@module`, as `lib/luaset.c`
  does, and `/*** @section name */` separates logical sections in a merged C file and groups them in
  the docs.

