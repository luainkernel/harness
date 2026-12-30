# The rules of an issue

Read before an issue is opened or its body edited. Where the project's `issues` key names a file of
its own rules, the reader of an issue body (`SKILL.md`, beside this file) holds a body to both. A
project keeps a rule of its own in place of one here where the `replaces` key of its
`.agents/harness.conf` names the word the rule opens with (`tools/checks/project.sh`).

* `solution`: an issue states the need, its contract and its requirements, and where it can the
  condition that closes it. A design, a file to change or a preferred option enters it only where the
  maintainer settled it, and then as the API, the types, names and calls a script sees, under an
  `Update:` line, the code's inner structure left to whoever implements it. A session's own proposal
  stays out: an implementer reads it as the spec, and a helper, a loop or a step two functions share,
  prescribed there, is weighed by no one. `tools/checks/solution.sh` refuses a heading or a bold label
  that names a solution. A decision brought to him as an issue is the exception: it takes the form
  `CONVENTIONS.md` gives one, its options and its recommendation.
* `scope`: an issue states the need one pull request delivers. Work that takes more than one, or whose
  parts can land apart, is an epic, and each part is a sub-issue that states one need. Tests that stand
  on their own are such a part from the moment the issue is written, not only when it is launched: an issue
  that moves or changes code asks for the case that proves the change, and a new suite, or the coverage of
  code that works already, is a sub-issue of it (the implement-issue skill).
* `links`: a wait or an epic the text of an issue names is also a link of GitHub, set in the turn that
  writes the text, since a board reads the link and not the text:
  `gh api -X POST repos/<owner>/<repo>/issues/<N>/dependencies/blocked_by -F issue_id=<id>` for a wait,
  `gh api -X POST repos/<owner>/<repo>/issues/<epic>/sub_issues -F sub_issue_id=<id>` for a part, where
  `<id>` is what `gh api repos/<owner>/<repo>/issues/<M> --jq .id` prints for the other issue, not its
  number. A wait no link records, as one on a person or a release, stays in the body. A wait on a person
  is also state: the label `waits: person`, the person assigned, the milestone that needs the action, and a
  line `Action for <login>: <question or step>` in the body, with no @. The session that reads the answer
  removes the label and the line in the same turn.
* `evidence`: the body holds the current state of the problem. The evidence that opens the issue goes
  into it and each later piece is a comment, and the session rewrites the body when the evidence changes
  the problem or the requirements.
