---
paths:
  - "**/tools/**"
  - "**/.agents/**"
  - "**/.claude/**"
  - "**/AGENTS.md"
  - "**/CONVENTIONS.md"
---

# Where each thing goes

A project that mounts the harness holds the harness's files under its mount and none of them at a path
of its own tree. Each kind of change has one place, and the check that holds it:

* A behaviour every project shares, a check, a guard, a hook, a skill, an agent or a rule, goes to this
  repository, to the same path it has here, in a worktree and a pull request of its own, and reaches a
  project when the project moves its mount to the commit that carries it (`placement-guard.sh`,
  `copies.sh`).
* A value a shared script reads of one project goes to a key of that project's `.agents/harness.conf`,
  or, for a project of a workspace whose tree holds no file of the harness, of the workspace's
  `.agents/projects/<path>/harness.conf`, which `tools/checks/project.sh` names and reads. No check reads a
  shared script for a path or a name of one project; the review does.
* What speaks of one project alone goes to its own `AGENTS.md`, rules, checks or skills, under names
  the mount does not use. A file the project keeps its own at a path the mount tracks, its
  `tools/checks/pre-commit` that runs the mount's first, is listed in the `own` key of its
  `.agents/harness.conf`, an extended regex over its paths.
* What a layer adds goes under names of its own, in the layer's tree. A copy it still converges into the
  mount's file is listed under the `converging` key of its `.agents/harness.conf`
  (`tools/checks/project.sh`, `converging.sh`).
* What belongs to one machine, a path in a home directory, a credential, a private repository's name,
  goes to its untracked files, `CLAUDE.local.md` or the environment, which `machine-leak.sh` holds.

A change of the harness is the least that meets its problem: before it merges, the session cuts from the
diff what the problem does not need, with no word of the maintainer's.

## What a passage holds

The harness's text is loaded by sessions of every project, which were at none of the work that taught it:

* A passage says what to do and why, in English. Where it came from, an issue, a pull request, a date, a
  decision's number, who asked for it and in which words, goes in the commit that adds it, and
  `tools/checks/provenance.sh` refuses it in the text. An issue is named after "waits for" alone, where it
  changes what the reader does.
* What a script prints is in English too. What it lays out for the maintainer to read, the decisions and a
  session's spend, is in Portuguese, or in English where the machine's environment sets `HARNESS_LANG=en`.
* A passage changes what a session would do without it. What a capable agent does anyway is not written, nor
  is a case that carries no rule.
* What a program can hold is a check, a guard or a hook, whose message says what to do, and the text names it
  at most.
* A thing is said once, in the file its reader has open, and any other file names that one.
* A bound is one the maintainer stated or the machine imposes. A number a session measured is no rule.
