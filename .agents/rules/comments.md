---
paths:
  - "**/*.c"
  - "**/*.h"
  - "**/*.js"
  - "**/*.ts"
  - "**/*.go"
  - "**/*.rs"
  - "**/*.java"
  - "**/*.S"
  - "**/*.ld"
  - "**/*.dts"
  - "**/*.css"
  - "**/*.lua"
  - "**/*.sql"
  - "**/*.sh"
  - "**/*.bash"
  - "**/*.py"
  - "**/*.awk"
  - "**/*.mk"
  - "**/*.yml"
  - "**/*.yaml"
  - "**/*.toml"
  - "**/*.conf"
  - "**/*.cfg"
  - "**/*.ini"
  - "**/*.cmake"
  - "**/*.service"
  - "**/*.nft"
  - "**/Makefile"
  - "**/Kbuild"
  - "**/Kconfig"
  - "**/Dockerfile"
  - "**/.gitignore"
  - "**/.gitattributes"
  - "**/.luarc.json"
  - "**/bin/**"
  - "**/deb/**"
  - "**/openwrt/**"
  - "**/tools/**"
  - "**/tests/**"
  - "**/doc/**"
  - "**/README.md"
---

# Comments and documentation

A comment stays only where it passes one test, which each fact it states takes in this order:

1. The code already says it: it goes.
2. The code can say it, by a name, a default or a definition: the code changes, and it goes.
3. It is about one definition, or one line: it stands there, in one line that says what breaks without it,
   and a word that does not say that goes.

What is left for the head of a file is what the file is and how it is used.
A doc block, `/***` or `---`, documents an API, and takes what is said of one below in place of the test.
A comment that fails is written again from the test, not patched where the remark fell.
`tools/checks/comment-test.sh` refuses the push of what a program can tell of it.

* Comments describe the present, not the history: say why the code is what it is, not what it would take if
  something changed. Speculation about a future refactor ages badly and reads as doubt.
* A comment is read by someone who has that line and the code around it and nothing else: each thing it
  names is a name that code carries, no label the writer coined. A line that moves takes its comment
  rewritten against what it now sits beside.
* A comment goes beside its code where it fits there (`comment-style.sh`): one that does not fit keeps the
  problem the reader would meet and drops how the code gets to it, `the monitor would blame self` and not
  `the monitor would take one off the number and blame self`, and moves above the code only where that still
  does not fit. A comment about a specific call goes on that call's line, or directly above it:
  `%pe keeps the sign` is about the `snprintf` that formats the errno, and on the `lua_pushstring` below it
  reads as a note about pushing a string.
* Code that serves a range of kernels says the range, above the line it applies to: `-- v6.11 and
  later: sk_skb_reason_drop(sk, skb, reason)` above that entry of a table. What changed at the release is
  history and goes in the commit body (`comment-style.sh`).
* A literal in a comment is either the rule or marked as one instance of it. `/* "-ENOENT":
  errname keeps the sign */` reads as a case special to that errno; `/* %pe keeps the sign, e.g.
  "-ENOENT" */` says the rule and
  shows one value of it. A bare example reads as the whole.
* An invariant is worded in the direction it binds, naming the side that is bounded: "one runtime per
  CPU".
* A comment that points at a document names the file and never a section number, which renumbers.
* A condition of three tests or more, or one that runs onto the next line, is a predicate that has not
  been named yet: it takes a name, defined where its reader is.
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
* Enumerate in one place only, and prefer none: a list of modules that adopt a rule rots on the next
  adoption, and the list of who calls a guard is the code. Restrictions on using a function are
  documented on that function, in its own `@raise`, where the caller reads.
* A doc block, a document and the code they describe share vocabulary: an `@raise` states its condition in
  the same words as the error message it documents, and a rename in the code is a rename in the prose
  above it. An error message that names an API element quotes its canonical name, `rcu.table` and
  not a paraphrase of it; the name is looked up, never composed.

