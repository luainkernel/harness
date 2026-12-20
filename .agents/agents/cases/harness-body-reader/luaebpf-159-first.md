---
verdict: fail
title: "luaebpf: each type declares its own opcode handlers"
source: >-
  luainkernel/luaebpf#159, the body it opened with on 2026-12-19, which the maintainer found out of
  line with the bodies before it: it speaks of the opcodes, a moved file and the LDoc, and never says
  which work waits on the refactor. Its reader passed it, naming that as remarks.
---
Each opcode that reads a value as a table, a receiver, a callee or the operand of `#` tests the value's type in its own `if` chain. So every new kind of value adds an arm to several lowerings, and a method call is split once more in `packet.method`.

`frame.type` now takes, beside a type's name and classes, the handlers of the opcodes that read a value of that type, keyed by the opcode's name, plus `method` for a call of a method that `SELF` read off the value. Some values share a type but read differently: a map, a codec and a runtime are all compile-time values, and a lookup into a struct map is a map value like any other lookup. The new `frame.kind` gives such values handlers of their own: it takes a type, a test on the value and the handlers of the values that pass it, which the opcodes use in place of the type's. The types, the names a refusal gives them and their joins stay as they are.

GETTABUP, SETTABUP, GETFIELD, SETFIELD, GETI, GETTABLE, SETI, SETTABLE, SELF, LEN and CALL look the handler up through `frame.handler`, and fall back to their own default only for a value whose type or kind declares none, including a join. Since the context's `packet` method creates the packet proxy, `context.lua` moves into `packet.lua`. Every function an emit module exports to another now carries an LDoc block, and the module page of `luaebpf.emit` states once the call that every lowering of an opcode answers. No script changes: what compiles, the objects it compiles to and the refusals are the same.

Closes #147

