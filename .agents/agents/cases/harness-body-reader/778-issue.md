---
verdict: pass
issues: AGENTS.md
source: >-
  luainkernel/harness#778, the body it was opened with: two gh subcommands the push and merge guards
  let through, and what each is to refuse. AGENTS.md, "Deciding what to change", holds the rules this
  repository states for an issue.
---
> [!NOTE]
> This issue was written by an LLM, not a human.

Two `gh` subcommands write a branch through GitHub's API, and neither `push-guard.sh` nor `merge-guard.sh` refuses them when that branch is the trunk.

Fed the hook's input at luainkernel/harness 85bb30a738c2b9203b0307e868f0a4fccc0cf50d, the head of pull request luainkernel/harness#743, both guards exit 0 on each:

- `gh repo sync <owner>/<repo> --source <other>/<repo>` updates the default branch of the destination from the source, and `--force` resets it.
- `gh pr update-branch 7` merges the base into the head of the pull request, which writes the trunk where the head is the trunk.

Neither was sent to GitHub: what each writes is read in `gh`'s help. luainkernel/harness#451 is the same hole through `gh api`.

Requirements:

- `gh repo sync` onto the default branch of a repository on GitHub is refused with no marker, and one that names another branch with `--branch` passes.
- `gh pr update-branch` is refused where the head of the pull request is the default branch, and passes elsewhere.
- A case holds each verdict, and `tools/checks.md` no longer lists the two as passing.

Severity: medium. The trunk of a project moves with no order of the maintainer and no message.
Contract: undocumented: tools/checks.md names both as spellings that pass.

