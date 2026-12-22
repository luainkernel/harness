---
paths:
  - "**/*.lua"
---

# Lua style

* Line length 120.
* Tabs indent. A table constructor hugs its braces, `{x = y}`, and one written over several lines takes
  an entry a line, a comma after the last. The `require`s are one unbroken block of `local`s with the `=`
  aligned, a blank line before what follows it, and an `if` with an `else` is written over lines.
* Localize stdlib functions at the top of a new module of the Lua the kernel runs: `local insert =
  table.insert`. In the Lua that runs once on the host, the CLI and the compiler, which the `host` key of
  the project's `.agents/harness.conf` names, a function of a module is called through the module,
  `table.insert(list, v)`, `insn.alu(op)`, never aliased in a
  local at the top of the file: there the alias is a cache no run asked for, and the maintainer asked
  "why caching?" of `local alu, jump, reg = insn.alu, insn.jump, insn.reg` on #2235 and "why cashing all
  of these as locals? it seems a bit of premature optimization?" of a block of them on #2202, of the
  compiler's context. A constant a module exports stays a named `<const>`; `lua-style.sh` names an alias
  a change adds there.
* `require("x")` with parentheses.
* Use `table.insert`, not `t[#t+1] = v`.
* No nested function definitions; helpers go at module level.
* A function past thirty lines or nested past two blocks does more than one job, as a C function does,
  and so does one branching more than four ways: its steps are helpers, and a dispatch is a table of
  handlers (below).
  The maintainer asked it of `call.CALL` on #2202, grown by a fifth arm, "this function seems too
  complex/long and should be modularized; we are committing the same flaw over and over again", and of
  `declare` in the map module on #948, "this function is too long and complex ... we should clean up
  this module as a whole and also improve our harness to not end up on this situation again".
  `function-shape.sh` names a function a change adds or grows past them.
* Code two scripts of one directory repeat goes in a module beside them that both require: the data
  suite's buffer checks live in `tests/data/zeroing.lua`, required as `tests.data.zeroing`.
* Hooks and callbacks are named `local function`s referenced by name, never anonymous functions inline
  in a table field. A closure of one statement stays where it is used, as a sentinel's `__gc` that
  stops its child does: named, it only moves that statement away from the one place it is read.
  A function is declared `local function name` or `function module.name`, never `local name = function`.
* Named constants at the top: `local PORT <const> = 5562`. No magic numbers, and no literal a file
  spells twice: the script path `runner.run` and `runner.stop` both name is one local, or a rename
  of the script leaves a dangling runtime behind. What runs as the file loads, a hook's registration,
  sits below the definitions.
* A kernel constant is read from the `linux.*` table `autogen/` generates, as `bin/luaebpf/lib/bpf/xdp.lua`
  reads `require("linux.xdp").action`, and where no table carries it, Lunatik's `autogen/specs.lua` takes
  the header that defines it: never a literal beside a comment naming the kernel's symbol, nor a set the C defines
  picked from such a table by name. The maintainer asked "why hardcoded?" of `local SKB_LOAD_BYTES
  <const> = 26 -- BPF_FUNC_skb_load_bytes` on #2235 and of an XDP action range spelled as
  `action.ABORTED` and `action.REDIRECT` on #2223, and "shouldn't this come from autogen? why hardcoding
  this?" of `local MAXSTACK <const> = 512 -- MAX_BPF_STACK` on #2202. The project's `hardcoded.sh`, where
  it has one, names such a value a change adds.
* CAPS `<const>` marks a scalar constant; a table used as a lookup, dispatch, or allow-list is a
  lowercase name by role — `codecs`, `tokens`, `fields` — never caps, even when it is `<const>`.
* Prefer the standard library (`string.match`, `string.gsub`, `table.*`) over hand written loops.
* A call repeated with the same arguments in one flow is resolved once into a local:
  `local kind = type(spec)`, then compare `kind`.
* Dispatch over a type or a key uses a table whose handlers are declared in place —
  `function codecs.string(format)` — not an if/elseif chain. Look the handler up once and guard the
  result with `== nil`; a looked-up constructor is named `new`, never the same name as what it builds.
* `cond and f() or g()` only when `f` is guaranteed to return a truthy value: if `f()` returns nil or
  false, `g()` runs too. Side effects and doubtful returns take if/else.
* A value with a default is `x or d`, `counts[k] = (counts[k] or 0) + 1` and `frame.aborted = frame.aborted or
  frame.code:label()`, in place of an `if` over `x` that assigns in its arms or returns `x` past it, wherever
  `x` cannot be `false`. luainkernel/luaebpf#157 counted with `local n = counts[k]; if n then counts[k] =
  n + 1 else counts[k] = 1 end` and the maintainer asked "pq nao usar curto circuito aqui?", then "isso
  deveria ser um padrao de programacao geral nosso em Lua". Where `false` reaches `x` and means something
  other than nil, the `if` stays, as `programs.lua` keeps `if program.license == nil` for a license of
  `false` it refuses. `lua-style.sh` names the `if` a change adds that gives a value its default or
  assigns one target in each arm; a read of it that is not a default, as the `if` of a case that tests
  each spelling of a test, stays too.
* Two returns that differ in one value are one return whose value is that choice: `return msg, msg
  and net.ntoa(ip) or ip, port` in `inet.udp:receivefrom`, where an `if` returned `nil, ip` above a
  second `return`, the `and`/`or` held to the rule above (`net.ntoa` answers a string). The trailing
  `nil` the shorter arm left off reads the same to every caller but `select("#", ...)`, so a test
  reads the values and not their count. `lua-style.sh` names the `if` that returns `nil` above a
  return of what it tested.
* Name variables by role, not by structure: `proxy`, not `tbl`; `openproxy` to pair with `openqueue`,
  not `opentable`.
* A module that makes objects returns a class or namespace table named for the module, never `M` and
  never a bare function; that return is for builders like `class` and `struct`. The object holds its
  underlying handle in a named field — `socket`, `tfm` — not one prefixed with an underscore, and is
  constructed through `.new` or a `:__call` method on the class, as `hkdf` and `inet` do, not a
  metatable wrapped around the module to make it callable, which nothing in the tree does. The
  instance metatable is named for what it is, not `mt`.
* A packet path builds no closure, concatenation or table per packet, and returns early on what it does
  not handle.
* A proxy's metamethods do not allocate per access. `bpf.map`'s `view` resolves a key in one lookup;
  an `__index` that builds a closure on every method fetch, or composes `"get" .. key`, pays that on
  every packet in a softirq path, and the composed name collides with a real method spelled the same.
  A fixed set of fields is a table looked up once, not a name assembled each time.
* Never `require("foo").method()`: a module is required once, into a local, and called by name
  afterwards, `local genl = require("linux.genl")` once, then `genl.id`, `genl.ctrl` and `genl.layout`,
  never a `require` per field.
* An object's operations are methods, `function inet:send(...)` called as `sock:send(...)`, never free
  functions that take the object as their first argument, `M.call(sock, ...)`. A module that wraps one
  object has no helper whose only work is to create that object, `new_socket`: the constructor is it.
* A variable, a parameter and a local function are named for what they hold, in a word: `sock`, not `s`,
  and `route`, not `r`, and `frame`, not `f`, which the maintainer asked of the compiler's lowering,
  "pq nao chamar de frame? fica mais claro termos frame: em vez de f:, aplica-se a implementacao
  inteira". The idiom of the file a change lands in does not stand against it: a name the rule refuses is
  not copied because its file spells it, and the rename of the ones already there is a change of its own.
  The short names in place are the index, or the key and value, of a `for`, and `o` in `local o =
  self:new()` inside `:__call`, which `inet` and `unix` spell. `lua-style.sh` names a parameter or a local
  of one letter that a change adds. None takes the name of a built-in, `error`, `type`, `select`.
* A function is named by its operation, an imperative verb taken from Lua's library, the platform or the
  tree, `execute`, `read`; a predicate by the question it answers, `isdirectory`, `allowed`, never by a noun
  that reads as a getter, `file:directory()`.
* A prefix several names share, or a compound function name, is asked whose it is, since it often names a
  module or an object not made yet: `scan_start` and `scan_poll` beside a `pending` field are a `Scan`,
  `PORT_MIN` and `PORT_MAX` are `port.min` and `port.max`, `net.encode_hex` is `hex.encode`. So are four
  values passed together between functions, one table, and a string that packs two facts, `"ipv4-udp"`,
  two fields.
* An instance field and a method share one namespace, so no field takes a method's name: after
  `self.close = true`, `object:close()` raises.
* A failure raises, by `error` or `assert`, and is caught once, by a `pcall` at the entry point that has
  to survive it, an event loop or a parser of untrusted input, not handed up as `nil, err` at every step.
  A call that answers `nil, err` has its `nil` handled or asserted.
* A resource that one block opens and drops is `local socket <close>`, which a raise closes too; one held
  past its block is closed by its owner's `close()`. `<close>` takes `nil`, `false` or a value with
  `__close` and raises on any other, as on Lunatik's `data`, which has none.
* A string the kernel reads as a C string is packed with `string.pack("z", s)` and read with
  `string.unpack("z", v)`, never a `"\0"` appended and trimmed by hand.
* A function that returns a table is preferred to a custom iterator, and a builder or a helper nothing
  calls is noise that the next reader has to rule out.

