---
verdict: fail
issues: AGENTS.md
source: >-
  written for this case: an issue that states no need a script or a session meets and prescribes a
  helper, the global it keeps and its callers, which the solution rule of the pr-prep skill's issues.md
  leaves to whoever implements the issue.
---
> [!NOTE]
> This issue was written by an LLM, not a human.

`pr-body-guard.sh` reads the file of a body in more than one place.

Requirements:

- A function `read_body`, above `check`, reads it, and `check`, `examples` and `layer` call it.
- `read_body` takes the write as `$1` and leaves the path of the file in a global, `BODY_FILE`.

