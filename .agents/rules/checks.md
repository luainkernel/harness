---
paths:
  - "**/tools/**"
  - "**/.claude/**"
  - "**/.github/**"
  - "**/.agents/harness.conf"
  - "**/.agents/rules/**"
  - "**/.agents/agents/harness-body-reader.md"
  - "**/.agents/agents/cases/**"
---

# Checks

`tools/checks.md` says what each shared check, hook and guard reads, the mistake it is for and
the guard it backs, and how Claude Code reaches the harness. A change to one of them reads its section
there before the edit and changes the section in the same commit, and a new one adds its own.

The catalogue lives beside the checks, and not in this rule, because a rule with `paths:` loads whole
on the first read of a file it names and again after each compaction, with the files Claude Code
restores: at 1,100 lines it raised a session that had read a rule file from about 93 thousand tokens
to about 148 thousand at each compaction, where the next one starts, and the session compacted 19
times (#425).

