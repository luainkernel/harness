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
* A check ships with its cases, written from the mistake it is for and proved in both directions, a case it
  names and a case it passes (`tools/checks/cases.sh`), and its commit names the pull request or the commit
  whose review it came from.
