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
of its own tree: a fix made in a project's copy of a harness file stays there, the harness never gets
it, and the copy never gets the harness's next fix (luainkernel/harness#395). Each kind of change has
one place, and the check that holds it:

* A behaviour every project shares, a check, a guard, a hook, a skill, an agent or a rule, goes to this
  repository, to the same path it has here, and reaches a project when the project moves its mount to
  the commit that carries it. A project's file at a path the mount tracks under `tools/`, `.agents/` or
  `.claude/hooks/`, or a skill directory, an agent or a rule of a name the mount's use, at any path
  below a `.agents/`, is refused on Write and Edit by `tools/checks/placement-guard.sh`, and a copy of a
  harness file by its content by `copies.sh`, which `copy-guard.sh` and `pre-commit` run.
* A value a shared script reads of one project goes to a key of that project's `.agents/harness.conf`,
  or, for a project of a workspace whose tree holds no file of the harness, of the workspace's
  `.agents/projects/<path>/harness.conf`, which `tools/checks/project.sh` names and reads. No check reads a shared script for a path or a name
  of one project; the review does.
* What speaks of one project alone goes to its own `AGENTS.md`, rules, checks or skills, under names
  the mount does not use. A file the project keeps its own at a path the mount tracks, its
  `tools/checks/pre-commit` that runs the mount's first, is listed in the `own` key of its
  `.agents/harness.conf`, an extended regex over its paths, which `placement-guard.sh` reads. In a
  layer the key matches no other path of the mount that the layer does not carry at HEAD, as
  `converging.sh` holds, so it is no way to keep a copy of a skill.
* What a layer adds goes under names of its own, in the layer's tree. A file it still converges into
  the mount's, a skill by its directory, is listed under the `converging` key of its
  `.agents/harness.conf`, a path each, which `placement-guard.sh` reads, and passes while listed, its
  copy's hook wired by `settings.sh` in place of the mount's at each event the copy declares, in the layer
  and in the projects behind it;
  `converging.sh`, run by `pre-commit`, refuses an unlisted one at commit and a line added under a
  listed one, and the list only shrinks.
* What belongs to one machine, a path in a home directory, a credential, a private repository's name,
  goes to its untracked files, `CLAUDE.local.md` or the environment, which `machine-leak.sh` holds.

A defect of the harness met while working in a project is fixed in the mount, in a worktree of the
harness and a pull request of its own, and the project then moves its mount. The guard passes the
harness's own checkout and a file edited inside the project's mount.

## What a passage holds

The harness's text is loaded by sessions of every project, which were at none of the work that taught it:

* A passage says what to do and why, in English. Where it came from, an issue, a pull request, a date, a
  decision's number, who asked for it and in which words, goes in the commit that adds it, and
  `tools/checks/provenance.sh` refuses it in the text. An issue is named after "waits for" alone, where it
  changes what the reader does.
* A passage changes what a session would do without it. What a capable agent does anyway is not written, nor
  is a case that carries no rule.
* What a program can hold is a check, a guard or a hook, whose message says what to do, and the text names it
  at most.
* A thing is said once, in the file its reader has open, and any other file names that one.
* A bound is one the maintainer stated or the machine imposes. A number a session measured is no rule.
