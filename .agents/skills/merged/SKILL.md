---
name: merged
description: After a pull request merges, the maintainer's or a harness one the session merged once an agent's review passed it, retarget the pull requests stacked on its branch to the default branch, restack them onto it, delete the merged branch, say that a release is ready after a merge of the harness, retire the memory's notes the merge settled, and report the queue and the issues the merge closed. Use when told a pull request was merged, to merge a harness pull request review.js returned ready, or to merge one the maintainer approved in his own words.
---

AGENTS.md and CONVENTIONS.md, "Patches and commits", and the review-pr skill's process.md, "Comments and the verdict", are the authority; this card orders
the steps. A merge reported by the maintainer is taken as given.

Before a merge, by hand or through `land.js`, the session reads the runs in flight on the host and on a
lab. Where one measures code that the merge changes, at a head that must take the merge before it lands,
the merge waits for that run, or goes in with the rerun it costs named in the same reply.

A session that holds the order to merge a pull request and the proof that section 0 asks, its fixups
folded or the fold decided, launches `land.js`, which the implement-issue skill keeps beside `implement.js`,
in place of running the CI wait, the merge and sections 1 to 4 in its own context:

    Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/implement-issue/land.js',
              args: {pr: <N>, github: '<owner>/<repo>', repo: '<checkout>', mount: '<mount>',
                     scratch: '<absolute dir>', write: '<write.sh>', fold: <true or false>,
                     permission: '<the rule or the words that give the merge>',
                     machine: '<how this machine authenticates gh>'}})

The header of `land.js` says what each argument means and what the run returns. The rest of section 5, the
memory and the report stay with the session, which runs them from that result.

# 0. Merge a harness pull request

A change of the harness is reviewed by default (the implement-issue skill). A harness pull request the
session opened merges without the maintainer (CONVENTIONS.md, "Patches and commits") once `review.js`, the
review-pr skill's workflow, ran over it at `high` and returned it ready, its fixups folded and pushed,
`git push origin <new head>:refs/heads/<branch>
--force-with-lease=refs/heads/<branch>:<head read>`, and the CI passed on the head that carries them. The CI
is waited for in the background:

    bash <checkout>/<mount>/tools/ci-wait.sh <owner>/<repo> <head> <file that holds the token>

and its exit 0, or 3 for a head with no run, opens the two calls below: the review's pass goes on that head as
a commit status, and the merge names the head:

    bash <write.sh> agent-review <owner>/<repo> <head> <file that holds the token>
    bash <write.sh> merge <owner>/<repo> <N> <head> <file that holds the token>

`<write.sh>`, here and in the sections below, is `tools/write.sh` of the harness in the checkout the session
starts in, by the absolute path its `permissions.allow` rule spells; each route runs as a command of its own,
with no `GH_TOKEN=` before it, which no rule matches past. A fix of what the review found, of at most 20
lines, needs no second review once a comment of the session on the pull request names the head with its proof
(`tools/write/agent-review.sh`).

A harness pull request no reviewer read, as one launched with `reviewer: false` or `inline: true`, merges on a
proof in place of the review, with no status. One that changes a file `gh_unproved` of `tools/checks/commands.sh`
names waits for the review instead, unless the change is a port or a fix that brings its cases, which merges on
its proof too. The proof is a comment on it,
posted by the pr-prep skill's `post.js`, which opens with a note that an LLM wrote it and names the head
beside the command that shows the defect before, its result after and a case still refused, or, for text no
command reads, the passage it replaces beside the new one. What the review left as issues is filed before the
merge, as the implement-issue skill files the `writes` of a run. The steps below follow either merge.

Where the repository's `.agents/harness.conf` says `newfiles=yes`, a pull request that adds a file under
`tools/`, `.claude/hooks/` or `.agents/`, cases, fixtures and test suites aside, merges only with the
`new-files` status on its head, however it merges otherwise:

    bash <write.sh> new-files <owner>/<repo> <N> <file that holds the token>

Run from a checkout of the repository that holds the head and the mount, it prints the Workflow call that
reads each added file, one reader a file, and, run again once that run returned, sets the status where it
refused none. A file it refuses changes, or is dropped, and the route is run again.

A pull request of tests, documentation and additions of specs alone merges without the maintainer
(`CONVENTIONS.md`, *Patches and commits*): every file it changes or moves is under `tests/` or `doc/`, is a
Markdown file at the root, or is a list of specs the `specs` key of the repository's `harness.conf` names,
which keeps every spec it held, names added to an `include` aside, and holds nothing but data. The
session that reviewed it, its own or a contributor's, merges it once nothing that review asked is open, its
fixups are folded and the CI passed on its head, through the `agent-review` and `merge` routes above. One of
the session's own may change files of the harness beside them. A contributor's that changes one, or the
harness alone, waits for the maintainer. One that changes any other file waits for him too, and so does a
test of a change that is still open.

A pull request the maintainer reviewed and approved in his own words (`CONVENTIONS.md`, *Patches and
commits*) merges through the `merge` route, in the session he wrote them in or any after it. A GitHub
approval is not that word: one posted at his order says nothing of the merge, and a pull request of his own
account can carry none. Its fixups are folded, `git rebase -i --autosquash`, into a head whose tree is the one
he read, the messages re-read against it, and it waits for no CI and runs no suite, unless the default branch
changed a file it changes too, a Markdown file aside, since a head it had from its opening on
forked from it. A head still behind that change `merge-guard.sh` refuses, as of any pull request: the branch moves
onto the default branch, and merges once its CI passed on the moved head, whenever he typed the approval. One
that waits, stacked on another, takes the label `approved`, which the list of `tools/prs-render.sh` reads.

    bash <write.sh> merge <owner>/<repo> <N> <head> <file that holds the token>

`merge-guard.sh` reads the approval in Claude Code's transcripts. The latest message he typed that names the
number is read as a list where it holds only approvals, one a line, after a bullet or none, each a pull
request, as `<N>`, `#<N>`,
`<repo>#<N>`, `<owner>/<repo>#<N>` or its URL, then `aprovado`, `aprovada` or `approved`, with or without
`->` between them, or, below a line that holds one of those words alone, a colon after it or none, a pull
request alone. Any other is a sentence, which `order-read.sh` reads with what he typed after it in that session:
an order to merge in it needs no second message, and a condition not met, a withdrawal or a question merges
nothing. A change his order waits for, as a fixup, goes out after his message in one push, with the rebase it
needs, since the guard merges the patch of the first push that changed it, and a rebase alone changes it where it
changes a line of context. The guard skips the
`<pasted_content>` lines Claude Code puts around what he pastes, and reads what he pasted as what he typed.
A number with no owner is read among the repositories of the checkout he typed it in, and not where another of
them had it open too. The head merged carries the patch the pull request had when he wrote, past a rebase, a
fold of fixups and the change his order waits for.
`MERGE_OK=1` before a typed merge remains for one he orders merged that the route does not read,
in the session that holds his words.

A project whose `replaces` key names `merge` keeps a rule of its own in place of this one and of that of tests
and documentation. A merge its rule gives into a repository whose default branch on GitHub names `merge` in its
`replaces` key too runs through the `merge` route, and so through `land.js`, run from a directory of the project,
since the route reads that project's key there. Into any other repository `merge-guard.sh` judges the merge
as it judges any, through the route or typed. The steps below then run as after any merge.

# 1. Read the merge

    git fetch <url> +refs/heads/master:refs/remotes/origin/master
    gh api repos/<owner>/<repo>/pulls/<N> --jq '[.merged_at, .head.ref, .head.sha] | @tsv'

The pull request merges by rebase: its commits land on master with new SHAs, and every branch
stacked on it still carries the old ones. The recorded `head.sha` is the old tip, the base every
restack below starts from. The checkout sessions start in follows the new master, with
`git merge --ff-only origin/master` there when it has no commit of its own, nothing tracked changed
and no run in flight reads it; `checkout-behind.sh` names it at the next session's start when it
does not.

# 2. Retarget first

    gh api "repos/<owner>/<repo>/pulls?base=<head.ref>&state=open" --jq '.[].number'
    gh api -X PATCH repos/<owner>/<repo>/pulls/<M> -f base=master --jq .base.ref

Each pull request based on the merged branch moves to master before anything else touches it.
Left on the merged branch it merges into that branch and never reaches master, and a merged branch deleted
before its stacked pull requests move closes them. Where `delete_branch_on_merge` is set, GitHub deletes the
branch at the merge and moves them itself.

A stacked pull request opens as a draft, which GitHub does not merge; on master it is marked
ready, through GraphQL since REST has no endpoint for it:

    gh api repos/<owner>/<repo>/pulls/<M> --jq .node_id
    gh api graphql -f query='mutation { markPullRequestReadyForReview(input: {pullRequestId: "<node_id>"}) { pullRequest { isDraft } } }'

with the `node_id` the first call prints spelled out in the second: `pr-body-guard.sh` refuses a GraphQL call
whose words the shell may expand, since it reads the command before the shell writes it.

# 3. Restack

From a checkout of the repository, for each pull request `<M>` section 2 moved:

    bash <checkout>/<mount>/tools/restack.sh <owner>/<repo> <M> <token file>

It runs with no merge too, after a branch a stack stands on was rebased, folded or took a fixup. Each push it
prints runs as a command of its own. A conflict is resolved hunk by hunk, never with a whole file's `--ours` or
`--theirs`. A patch that differs is said in the report, with what master changed under it, and the report names
the ref it moved and, apart, what it was rebased onto.

The body of each moved pull request is read again for a dependency that landed: a sentence that names the
merged base as the one it stacks on goes, or says the base is in, through
`gh api -X PATCH repos/<owner>/<repo>/pulls/<M> -F body=@<file>`, and the report says the body was edited.

# 4. Delete the merged branch

Once no open pull request is based on it, the merged branch goes, from this repository and from the
checkout, unless a worktree holds it checked out:

    bash <write.sh> delete-branch <owner>/<repo> <head.ref> <file that holds the token>
    git branch -D <head.ref>

The `delete-branch` route deletes the branch on GitHub only where its tip is the head the pull request
merged with and no open pull request has it as its head or its base, and runs as the `merge` route does, a
command of its own by its absolute path in the
checkout sessions start in, under the same `permissions.allow` rule: the auto mode
classifier refuses the session's own `git push --delete` of a branch no autoMode rule names, and the
delete is the session's, never a script handed to the maintainer. Its commits are on master under new
SHAs, and GitHub keeps the old head as `refs/pull/<N>/head`. The branch of a pull request the posting
account opened and closed unmerged, one another merged in its place among them, goes the same way, at
the head GitHub keeps for it.
`bash <checkout>/<mount>/tools/stale-branches.sh <owner>/<repo> <token file>` lists the branches a merge left, each for this route.

# 5. The release a harness merge waits for

A pull request of the harness's own repository reaches a project only through the commit its mount
points at. Once one merges, its `agent-review` status goes on the commit the merge put on the harness's
trunk, the `sha` the merge answered, which the `merge` route prints: the rebase gave the reviewed head a new SHA, and a bump is read on
that one. One merged on its proof takes the status too, its description naming the proof.
The `agent-review` route reads which of the two the merged pull request was, through the record of the
review of its head or the comment that proves it, and refuses a commit that merged on neither:

    bash <write.sh> agent-review <owner>/<harness> <merged commit> <file that holds the token>

A mount pins a release of the harness and nothing between two. The session cuts one itself where merged work
that no release holds stops work, as the release skill's section on a harness says. Where nothing is stopped,
it tells the maintainer that a release is ready once its queue of harness pull requests is empty, or at once
for a merge that closes an issue labelled `severity: high`, and his order covers the bumps too. The
propagate skill moves each project to it.

# 6. Retire the memory's notes

The session's Claude Code memory, `~/.claude/projects/<project>/memory/`, keeps what the tree does not
hold yet, and its index, `MEMORY.md`, loads in every session and every workflow agent, which is why
`memory-guard.sh` holds it to 8192 bytes. A note of type `feedback` is a lesson on its way to the tree:
each one that names a file the merged pull request changed is read against that file on master, and one
whose lesson the file now holds is deleted, its line taken out of the index. A note of type `project` is
work in flight: one that names an issue or the pull request the merge closed, and whose work is done
with it, is archived, its line moved from the index to `project_archive.md`, the note the index links
for them, and so is every other `project` note whose cited issues and pull requests are all closed,
whatever closed them. Notes of type `user` and `reference` stay.

    gh api --paginate repos/<owner>/<repo>/pulls/<N>/files --jq '.[].filename'
    grep -lF -e <file> -e '#<N>' -e '#<closed issue>' <memory>/*.md
    gh api repos/<owner>/<repo>/issues/<n> --jq .state    # each number a project note cites

The index is edited with Edit, which the guard measures; a shell write into it is refused.

# 7. Report

The new master tip; for each stacked pull request, retargeted, restacked, the patch verdict and the
push; the branches deleted, and a branch a worktree kept with whose it is; `bash tools/pr-status.sh <token file>`
for the queue that follows; the issues the merge closed, with any it names only as "Part of" that
it finished; the issues whose wait it ends, a phase of an epic's plan whose "Waits on" it cleared
among them, each one whose approach the maintainer decided, the decision recorded in the issue,
launched through the implement-issue skill in the same turn and named as launched, or as queued while
the host's load is past its CPUs (that skill, *Launching agents*), and one that
still waits on a decision of his named with it;
the memory's notes retired and archived; and, after a merge of the harness, the release that is ready, or
the harness pull requests it waits for.

Where the pull request is part of an epic or answers an issue, `bash <checkout>/<mount>/tools/issues.sh <N> <token file>`, over
that epic or issue, says what the merge closed, what stays open and what to flag. What the merge finished and
GitHub left open, an issue the pull request named without a closing keyword or an epic whose issues are all
closed, the session closes, with a comment that says what finished it.
