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
  table.insert`. In the Lua that runs once on the host, which the `host` key of the project's
  `.agents/harness.conf` names, a module's function is called through the module, `table.insert(list, v)`,
  and never aliased, where the alias is a cache no run asked for; a constant a module exports may be a named
  `<const>`.
* `require("x")` with parentheses, once, into a local: `local genl = require("linux.genl")`, then `genl.id`
  and `genl.ctrl`, never `require("foo").method()` nor a `require` per field.
* Use `table.insert`, not `t[#t+1] = v`.
* Use `string.format("%d", v)`, not `("%d"):format(v)`, tests and generators included (`lua-style.sh`).
* No nested function definitions; helpers go at module level.
* A function past thirty lines, nested past two blocks or branching more than four ways is split: its steps
  are helpers, and a dispatch is a table of handlers (`function-shape.sh`).
* A step two places spell is one function: a helper or a method where one file repeats it, a module both
  require where two do, as the data suite's buffer checks live in `tests/data/zeroing.lua`
  (`core-helper.sh`).
* Hooks and callbacks are named `local function`s referenced by name, never anonymous functions inline
  in a table field. A closure of one statement stays where it is used, as a sentinel's `__gc` that
  stops its child does: named, it only moves that statement away from the one place it is read.
  A function is declared `local function name` or `function module.name`, never `local name = function`.
* Named constants at the top: `local PORT <const> = 5562`. No magic numbers, and no literal a file
  spells twice: the script path `runner.run` and `runner.stop` both name is one local, or a rename
  of the script leaves a dangling runtime behind. What runs as the file loads, a hook's registration,
  sits below the definitions.
* A kernel constant is read from the `linux.*` table the build generates, its header added to crater's
  `generator/specs.lua` where no table carries it, never a literal beside a comment naming the kernel's
  symbol, nor a set the C defines picked from such a table by name (`hardcoded.sh`).
* CAPS `<const>` marks a scalar constant; a table used as a lookup, dispatch, or allow-list is a
  lowercase name by role — `codecs`, `tokens`, `fields` — never caps, even when it is `<const>`.
* Dispatch over a type or a key uses a table whose handlers are declared in place —
  `function codecs.string(format)` — not an if/elseif chain. Look the handler up once and guard the
  result with `== nil`; a looked-up constructor is named `new`, never the same name as what it builds.
  A step only some rows take is a function each row names, `kinds[kind].keyof(spec)`, never a flag of the
  row an `if` in the caller tests, `if not kinds[kind].keyless`: a kind that differs then adds a row and
  leaves the caller as it is. `lua-style.sh` names the test.
* A value with a default is `x or d`, wherever `x` cannot be `false`: where `false` reaches `x` and means
  something other than nil, the `if` stays. An `if` that sets one target in each arm, and two returns that
  differ in one value, are one assignment or one return whose value is that choice, `x and a or b` where `a`
  cannot be false, and an `if` that only clears a local its condition turns down is `x and keep and x`, where
  no reader tells false from nil (`lua-style.sh`).
* Name variables by role, not by structure: `proxy`, not `tbl`; `openproxy` to pair with `openqueue`,
  not `opentable`.
* A module that makes objects returns a class or namespace table named for the module, never `M` and
  never a bare function; that return is for builders like `class` and `struct`. The object holds its
  underlying handle in a named field — `socket`, `tfm` — not one prefixed with an underscore, and its
  constructor is the one `api.md` gives it, never a metatable wrapped around the module to make it callable.
  The instance metatable is named for what it is, not `mt`. A module that holds only its objects' methods
  and fields is the class itself, as `socket.inet`; one with functions or constants of its own keeps the
  class in a local, as `MailBox` in `mailbox`, never in a field of the module nor in a file apart.
* A packet path builds no closure, concatenation or table per packet, and returns early on what it does
  not handle.
* A proxy's metamethods do not allocate per access. `bpf.map`'s `view` resolves a key in one lookup;
  an `__index` that builds a closure on every method fetch, or composes `"get" .. key`, pays that on
  every packet in a softirq path, and the composed name collides with a real method spelled the same.
  A fixed set of fields is a table looked up once, not a name assembled each time.
* An object's operations are methods, `function inet:send(...)` called as `sock:send(...)`, never free
  functions that take the object as their first argument, `M.call(sock, ...)`. A module that wraps one
  object has no helper whose only work is to create that object, `new_socket`: the constructor is it.
* A variable, a parameter and a local function are named for what they hold, in a word: `sock`, not `s`,
  `route`, not `r`, and `frame`, not `f`, whatever the idiom of the file the change lands in; the rename of
  the ones already there is a change of its own. The short names in place are the index, or the key and
  value, of a `for`, and `o` in `local o = self:new()` inside `:__call`. None takes the name of a built-in,
  `error`, `type`, `select`.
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

