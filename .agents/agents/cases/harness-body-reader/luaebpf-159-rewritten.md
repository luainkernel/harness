---
verdict: pass
title: "luaebpf: each type declares its own opcode handlers"
source: >-
  luainkernel/luaebpf#159, the body that replaced the one of luaebpf-159-first.md on 2026-12-20, as
  the maintainer ordered (D492 A): what extending the compiler costs, what a contributor writes now
  and the work that waits on it.
---
Adding a kind of value to the compiler means adding an arm for it to the `if` chain of every opcode that reads a value as a table, a receiver, a callee or the operand of `#`, eleven opcodes in all. The struct key of #121 is one more such kind.

A type now declares, where it is defined, what each opcode does with a value of it, and an opcode whose type declares nothing does what it does today:

```lua
local frame = require("luaebpf.emit.frame")
local keyreads = {}
local KEY = frame.type("map key", keyreads) -- "map key" is the name a refusal gives it
function keyreads.SETFIELD(f, pc, ins, state)
	-- what `k.saddr = s` compiles to when k is a map key
end
```

Values of one type that read in different ways, a map, a codec and a runtime among the compile-time values, declare their own handlers with `frame.kind`, under a test on the value. Nothing a script writes changes: compiled by master and by this branch, the program files of Lunatik's luaebpf, tc and xdp tests (448 compiles), the programs its scripts build (200) and 117 probes, one per arm, gave the same objects and the same refusals, byte for byte. It needs no kernel and no build step; #160 stacks on it, and #50, #51 and #57 rebase onto it.

Closes #147

