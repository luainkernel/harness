# Conventions of a commit and a pull request

Read before a commit or a pull request where a project keeps the harness's conventions; those of a merge
stay in `CONVENTIONS.md`.

* A subject line is `<area>: <what changes for whoever uses it>`, one plain clause of about 60
  characters at most, with no subordinate clause, "where", "so", "whose", "as ...": the why goes in the
  body. `tools/checks/title.sh` holds a subject or a title to the length and the clauses. A body only
  when there is something the diff does not say: a new API, a behaviour change, a non obvious
  rationale. No bullet list of every detail.
* No assistant footer in a commit or a pull request beyond the `Co-Authored-By` trailer; one that
  slipped in is removed with a reword. A project whose `replaces` key names `footer` keeps the footer its
  tool writes in a body.
* A pull request carries the `complexity:` label `bash tools/complexity.sh --set <N>` writes, `small`,
  `medium` or `large` by the lines it adds: the maintainer picks what he reviews by that label, the
  small first, and asked on 2026-11-05 that every pull request take it. An implement-issue run returns
  it among its writes, one opened otherwise takes it as it opens, and one a push moves past its tier,
  a review's fixups among them, takes the new one in place of the old.
* A pull request is one mechanism, read in one screen of diff and one paragraph of body. A body that
  needs a section per mechanism describes several pull requests: stack them, each on the one below.
  A defect master carries that the change fixes on the way, because it reaches the code the defect
  sits in, is one of those: the fix opens on master, so it lands without waiting on the change's
  review, and the change stacks on the fix's branch, so its diff is its own commits alone.
  luainkernel/luaebpf#51 carried luainkernel/luaebpf#50's commit on master, and the maintainer
  asked "why basing this PR on master? it should have bases this on the branch of the first commit".
  The harness is the exception: the checks, rules and skill steps one incident produces travel in one
  pull request, because they carry one reason and the CI line that runs them is one push. They travel with
  each other, never inside an implementation: a rule that rides in a feature's commit lands unread,
  and a maintainer who wants the fix and not the rule has nothing to pick.
  `tools/checks/harness-mixed.sh` names a commit that mixes them.
* Copyright years: a new file carries the current year; a modified file extends its range to include
  it; and a file that factors code out of another carries that file's first year, found with
  `git log -S` on the moved lines. `common/class.lua` took the `:new` that `lib/socket/inet.lua` had
  carried since 2023. Every source file opens with `SPDX-FileCopyrightText` and
  `SPDX-License-Identifier`, the holder being who created it, and a file that cannot carry a header,
  Markdown, data or a font, is declared in `REUSE.toml`; `pre-commit` refuses a source file staged without one.
* A C, Lua or shell source and a Makefile end with a blank line; `pre-commit` refuses one staged
  without it.
* The prose a commit adds to a Markdown file keeps the bounds `tools/checks/ste.sh` reads, and
  `pre-commit` refuses a line past one.
