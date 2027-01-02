---
paths:
  - "**/tools/**"
  - "**/.claude/hooks/**"
  - "**/.claude/settings.json"
  - "**/.claude/settings.local.json"
  - "**/.claude/rules/**"
  - "**/.claude/agents/harness-body-reader.md"
  - "**/.github/**"
  - "**/.agents/harness.conf"
  - "**/.agents/rules/**"
  - "**/.agents/agents/harness-body-reader.md"
  - "**/.agents/agents/cases/**"
---

# Checks

The header of each shared check, hook and guard says what it reads, the mistake it is for and the guard it
backs, and `tools/checks.md` holds a section on those whose header does not say it all yet, and how Claude
Code reaches the harness. A change to one of them reads its header, and its section there where it has one,
before the edit and changes them in the same commit. A new one opens its header with a sentence
that says what it does, up to a period or a semicolon, which `tools/checks-index.sh` writes into the index
of `tools/checks.md`, and says the rest in that header.

A project's workflows that build it, run its suite or publish its site ignore a change whose every file is the
mount, `CLAUDE.md` or under `.claude/`, on a pull request and on the push to the default branch: a move of the
harness changes nothing they read, and waits for the convention checks alone.

## Writing a check

* A file check takes file paths and skips silently what is outside its scope, so a caller passes any path;
  a check on a subject or a body takes commits or a rev-range, since those belong to a commit. It prints one
  finding a line and exits 1 where there is one.
* A heuristic annotates and the review answers each line with the reason or the fix: a check that fails the
  build is one whose every finding is a defect. A line-based read says in its text what it cannot see, the
  reader behind a pointer, a helper in another file.
* A check that passes because it compared nothing reads like one that found nothing: it says so where no
  file of its scope changed against the base, where the tool it runs is absent and where a submodule it
  reads is not checked out.
* The change is read from `CHECK_BASE`, `HEAD` by default and the pull request's base once its diff is
  staged, in the working tree, or, where `CHECK_HEAD` is set, at that commit through git: a hook runs in a
  checkout that holds another branch, whose working tree reads what the head changes as unchanged.
* A check that lists the files a change writes takes a renamed one and one whose type changed too, as the lists
  of `pre-commit` do, through `regular` of `added.sh` where it reads their text. What the change adds to one
  file, or what the file held at the base, it reads through `filediff` and `atbase` there, since under its new
  name alone a renamed file reads as added whole.
* A path is read as git holds it: a list of files with `-z`, a path handed back to git as `:(literal)<path>`, a
  staged blob as `:0:<path>`, and a name that is only printed with `core.quotePath=false`. A path or a name goes
  to awk through the environment, since `-v` decodes a backslash, and never into a `sed` replacement, where `|`
  and `&` change the line. A guard takes the directory of a call from `input_cwd`, and the words of a command
  from the readers of `commands.sh`, which keep a word that holds a space, or an empty one, a field.
* A check ships with its cases, written from the mistake it is for and proved in both directions, a case it
  names and a case it passes (`tools/checks/cases.sh`), and its commit names the pull request or the commit
  whose review it came from.
* A guard that reads what another program hands it has cases taken from what that program emits, a newline inside
  a command, a trailing space or a comma in a quoted argument among them, and not only from what a person types.
* The agent that reads a body, `harness-body-reader`, is proved as a check is: a change to its definition or to
  the pr-prep skill runs its cases again before it merges, as the header of `body-read.sh` says.
* A check or a rule that lands is run that day over the open pull requests it reaches, and each one it names
  gets a fixup or a reason.
