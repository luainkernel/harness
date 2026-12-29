# Conventions of Lunatik and luaebpf

The conventions Lunatik, luaebpf and this repository keep beside the rules of `AGENTS.md`, each under the
section of it that it belongs to. A project that mounts the harness imports this file beside `AGENTS.md`, or
keeps conventions of its own in place of the ones the `replaces` key of its `.agents/harness.conf` names
(`tools/checks/project.sh`).

## Deciding what to change

What keeps a mechanism past the small shape: `.agents/rules/shape.md`, read before code is
written or judged.

* A decision brought to the maintainer is one he takes in one read: an ID, `D1`, `D2`, kept until it is
  answered, and the question in a line; a `🔎` line that opens with its kind, `defect:`, `limit:`, `need:`,
  `process:` or `text:`, and says what reaching the defect takes, whether a run or only a reading showed it,
  and who uses the path; the options, `D1A)`, `D1B)`, each with what it changes; and
  `Recommendation:` with the option and its reason (`tools/checks/decision.sh`). The options include the
  smallest change that makes the defect unreachable, or, for a need a consumer states, the one that changes
  nothing in this tree, or, for a limit nobody reaches, the clause that documents it, its issue kept open.
* A recommendation's reason is what the option buys over each other, by its letter, `B, because over A ...
  and over C ...`. That it keeps an API, is small or changes nothing is no reason: a break is a cost, weighed
  by the API's users in the tree and the known consumers. An option that defeats the API's purpose is out.
* The decisions that wait on the maintainer live in one file a session, `/tmp/session-<name>/decisions.txt`,
  in his language, which `tools/decisions-render.sh` writes from the `decisions-items.txt` beside it, and the
  reply names the file and the IDs, not the questions. An answer past 30 lines goes the same way to
  `/tmp/session-<name>/<subject>.txt`.

## Patches and commits

A subject line, a pull request's label and its scope, the copyright years and the last blank line: the
pr-prep skill's `conventions.md`, read before a commit or a pull request.

* A harness pull request the session opened, `.github/` alone included, merges without the maintainer, on its
  CI and the review `implement.js` runs by default, or a proof if no reviewer read it. One that changes what
  decides a post, a push, a merge or a rewrite passes `review.js` at `high` first, unless it is a port or a
  fix that brings its cases. The merged skill, section 0, says how each merges.
* A pull request of code reaches master only once the maintainer has reviewed it and approved it in his own
  words. The answer to a decision, an approval he orders posted, a green CI and a clean `review.js` are not
  that review: the session lists it as waiting for his, and does not ask whether to merge it. One of tests,
  documentation and additions of specs alone, the session that reviewed it merges on its CI.
