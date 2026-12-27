---
paths:
  - "**/*.c"
  - "**/*.h"
  - "**/*.lua"
  - "**/*.sh"
  - "**/doc/**/*.md"
  - "**/README.md"
  - "**/config.ld"
  - "**/bin/**"
  - "**/tools/**"
---

# Comments and documentation

* Comments describe the present, not the history.
* A consumer does not document the API it calls: what a binding does belongs to its doc block and to
  the example's own `README.md`, and a copy in the script that calls it rots on the next change.
* A comment is one line carrying the reason the code is not obvious, nothing the code below already
  says. State the why; the what and the how are the code's job. A second clause defending the choice,
  or walking the mechanism a second time, is neither and reads as doubt: `/* a bottom-half unlock with
  IRQs off runs the pending softirqs inline, inside a kprobe handler */` gives the reason and stops. It
  goes beside its code (`comment-style.sh`): one that does not fit there keeps the problem the reader would
  meet and drops how the code gets to it, `the monitor would blame self` and not `the monitor would take one
  off the number and blame self`, and moves above the code only where that still does not fit.
* A comment is read by someone who has that line and the code around it and nothing else: each thing it
  names is a name that code carries, no label the writer coined, and its reason says what runs and what
  that would break. A line that moves takes its comment rewritten against what it now sits beside.
* A comment about a specific call goes on that call's line, or, where it does not fit there, directly above the
  call, on no other line of the statement (`comment-style.sh`) and not above the function signature, and
  the call is the one the fact is about: `%pe keeps the sign` is about the `snprintf` that formats
  the errno, and the `buf + 1` on the line below reads on from it; put on the `lua_pushstring`
  instead, it reads as a note about pushing a string.
* Code that serves a range of kernels says the range, above the line it applies to: `-- v6.11 and
  later: sk_skb_reason_drop(sk, skb, reason)` above that entry of a table. What changed at the release is
  history and goes in the commit body (`comment-style.sh`).
* A literal in a comment is either the rule or marked as one instance of it. `/* "-ENOENT":
  errname keeps the sign */` reads as a case special to that errno; `/* %pe keeps the sign, e.g.
  "-ENOENT" */` says the rule and
  shows one value of it. A bare example reads as the whole.
* A value the code owns, a constant's, a default or a limit, is not copied into a comment, which names the
  constant.
* An invariant is worded in the direction it binds, naming the side that is bounded: "one runtime per
  CPU".
* A comment that points at a document names the file and never a section number, which renumbers.
* When the surprise is the call itself, the comment opens on the choice and then gives its reason,
  `/* lunatik_putobject instead of lunatik_stop: a stop would lock, and this can run in softirq */`: a
  reason that names the call not made and leaves the choice unsaid sends the reader looking for that call
  (`comment-style.sh`). When the alternative is the other arm of the same `if`, the reason alone,
  `else /* this arm may sleep */`.
* A condition that needs a comment to say what it tests, has three tests or more, or runs onto the next
  line is a predicate that has not been named yet: it takes a name, defined where its reader is, with the
  line of reason on the definition and nothing on the use.
* A comment on a definition gives the one reason its name and body cannot state, never what the
  definition does or what its one caller concludes from it; when the name says what it does, it takes
  no comment at all, and an internal `static inline` helper or function-like macro takes no block.
* Public functions and object types get LDoc comments, what each takes and returns in tags and not in
  prose. Use `@type <class>` names that do not collide with a function name, or LDoc will attach the wrong
  things.
* LDoc does not surface a method a class inherits. To show it on the subclass's page, add a doc-only
  `@function <class>:<method>` block there, with no function under it. A `--` comment placed directly
  before a `---` doc block silences that block; keep any rationale note above the doc block or inside
  the function.
* A C file that holds one module opens with a `/***` block whose last tag is `@module`. Sections of a file
  are told apart by what LDoc groups, `/*** @section name */` in C and a doc block in Lua, never by a
  decorative banner, `--== name ======`, `-----` or `####`, which generates no documentation.
* A new module needs an entry in `config.ld`, inserted in alphabetical order; the site lists it from
  there.
* Do not insert code between a doc block and the function it documents.
* A doc block states the contract, not how it was found: the crash that motivated a guard and the scenario
  that produced a stale state go in the commit body.
* The same holds for inline rationale: say why the code is what it is, not what it would take if
  something changed. Speculation about a future refactor ages badly and reads as doubt.
* Enumerate in one place only, and prefer none: a list of modules that adopt a rule rots on the next
  adoption, and the list of who calls a guard is the code. Restrictions on using a function are
  documented on that function, in its own `@raise`, where the caller reads.
* A doc block, a document and the code they describe share vocabulary: an `@raise` states its condition in
  the same words as the error message it documents, and a rename in the code is a rename in the prose
  above it. An error message that names an API element quotes its canonical name, `rcu.table` and
  not a paraphrase of it; the name is looked up, never composed.

