---
verdict: pass
issues: AGENTS.md
source: >-
  written for this case: an issue that states a need and its requirements, and whose Update: line carries
  the API the maintainer settled, which the solution rule of the pr-prep skill's issues.md lets in.
---
> [!NOTE]
> This issue was written by an LLM, not a human.

A netfilter script cannot tell which flow a packet belongs to: `skb` gives it the bytes and the interface, and no field that two packets of one connection share. A script that counts the packets of each connection parses the addresses and the ports of every packet itself.

Requirements:

- A script reads, in a netfilter callback, a value that is the same for each packet of a connection.
- The read answers nil where the packet belongs to no connection.
- A test sends two connections and reads two values, each the same over the packets of its connection.

Update: the maintainer settled the API on this issue. `skb:flow()` answers an integer, or nil where the packet belongs to no connection:

```lua
local flow = skb:flow()
if flow then
	count[flow] = (count[flow] or 0) + 1
end
```

Contract: undocumented: the documentation of `skb` names no field of a connection.

