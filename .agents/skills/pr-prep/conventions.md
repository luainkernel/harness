# Conventions of a commit and a pull request

Read before a commit or a pull request where a project keeps the harness's conventions; those of a merge
stay in `CONVENTIONS.md`.

* A subject line or a title is `<area>: <what changes for whoever uses it>`, one plain clause of 60 characters
  at most (`tools/checks/title.sh`), or the form `body.md` gives a project whose conf lists `types`. A commit has a
  body only where the diff does not say what it holds.
* A commit of a harness that asks a step of the project that moves its mount says it in a paragraph of its
  body that opens with `BREAKING CHANGE: `: the notes of a release are written from the commits, and put that
  paragraph under Before upgrading.
* No session link and no assistant footer in a commit or a pull request beyond the `Co-Authored-By`
  trailer; one that slipped in is removed with a reword. A project whose `replaces` key names `footer`
  keeps the footer its tool writes in a body.
* A pull request carries the `complexity:` label `bash tools/complexity.sh --set <N> <token file>` writes, `small`,
  `medium` or `large` by the lines it adds: the maintainer picks what he reviews by that label, the
  small first. An implement-issue run returns it among its writes, one opened otherwise takes it as it opens,
  and one a push moves past its tier, a review's fixups among them, takes the new one in place of the old.
* A pull request is one mechanism, read in one screen of diff and one paragraph of body. A body that
  needs a section per mechanism describes several pull requests: stack them, each on the one below.
  A commit that can land on its own, for files the change does not need, or a fix of a defect master
  carries, is one of those: it opens on master, so it lands without waiting on the change's review,
  and the change stacks on its branch, so its diff is its own commits alone.
  The harness is the exception: the checks, rules and skill steps one incident produces travel in one
  pull request, because they carry one reason and the CI line that runs them is one push. They travel with
  each other, never inside an implementation: a rule that rides in a feature's commit lands unread,
  and a maintainer who wants the fix and not the rule has nothing to pick.
  `tools/checks/harness-mixed.sh` names a commit that mixes them.
* Copyright years: a new file carries the current year; a modified file extends its range to include
  it; and a file that factors code out of another carries that file's first year, found with
  `git log -S` on the moved lines. Every source file opens with `SPDX-FileCopyrightText` and
  `SPDX-License-Identifier`, the holder being who created it, and a file that cannot carry a header,
  Markdown, data or a font, is declared in `REUSE.toml`; `pre-commit` refuses a staged source
  file that has no header, or whose copyright years end before the current one. In a project whose `copyright`
  key names a holder, a source file carries that holder's line and no license identifier, and its years are kept
  by hand where neither the project nor its layer has a check of them: `pre-commit` reads no header there.
* A C, Lua or shell source and a Makefile end with a blank line (`pre-commit`).
* Prose a commit adds to a Markdown file keeps the bounds of `tools/checks/ste.sh` (`pre-commit`).
