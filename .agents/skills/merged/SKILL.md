---
name: merged
description: After a pull request merges, the maintainer's or a harness one the session merged once an agent's review passed it, retarget the pull requests stacked on its branch to the default branch, restack them onto it, delete the merged branch, open the bump of each project's mount after a merge of the harness, retire the memory's notes the merge settled, and report the queue and the issues the merge closed. Use when told a pull request was merged, to merge a harness pull request review.js returned ready, or to merge one the maintainer approved in his own words.
---

AGENTS.md and CONVENTIONS.md, "Patches and commits", and the review-pr skill's process.md, "Comments and the verdict", are the authority; this card orders
the steps. A merge reported by the maintainer is taken as given.

Before a merge, by hand or through `land.js`, the session reads the runs in flight on the host and on a
lab. Where one measures code that the merge changes, at a head that must take the merge before it lands,
the merge waits for that run, or goes in with the rerun it costs named in the same reply
(luainkernel/harness#386).

A session that holds the order to merge a pull request and the proof that section 0 asks, its fixups
folded or the fold decided, launches `land.js`, which the implement-issue skill keeps beside `implement.js`,
in place of running the CI wait, the merge and sections 1 to 4 in its own context:

    Workflow({scriptPath: '<checkout>/<mount>/.agents/skills/implement-issue/land.js',
              args: {pr: <N>, github: '<owner>/<repo>', repo: '<checkout>', mount: '<mount>',
                     scratch: '<absolute dir>', write: '<write.sh>', fold: <true or false>,
                     permission: '<the rule or the words that give the merge>',
                     machine: '<how this machine authenticates gh>'}})

`permission` is the text that gives the merge, the rule of CONVENTIONS.md, "Patches and commits", or
the maintainer's words, and a launch with none merges nothing; `fold: true` folds the fixups, and
without it a `fixup!` subject on the branch stops the run. A pull request of a project a workspace mounts
beside the harness launches from the workspace with `project` its path there, as implement.js takes it. A
pull request whose base is not the default branch waits for its base, and the run refuses it. The run
stops at the first step that does not go as asked, naming it and what it printed, and returns the head
it merged, the trunk after it and each pull request it restacked with its verdict. The fold and the
repository's own steps run in one worktree of the branch at its head, its mounts filled, which the run
removes as it ends. The bumps of section
5, the memory and the report stay with the session, which runs them from that result.

# 0. Merge a harness pull request

A harness pull request the session opened that changes a file `gh_proved` names merges without the
maintainer (CONVENTIONS.md, "Patches and commits") once `review.js`, the review-pr skill's workflow, ran
over it at `high` and returned it ready, its fixups folded and pushed, and the CI passed on the head
that carries them. The review's
pass goes on that head as a commit status, and the merge names the head, so a push after either is
refused, by `merge-guard.sh` and by GitHub:

    bash <write.sh> agent-review <owner>/<repo> <head> <file that holds the token>
    bash <write.sh> merge <owner>/<repo> <N> <head> <file that holds the token>

The CI is waited for by `bash <checkout>/<mount>/tools/ci-wait.sh <owner>/<repo> <head> <file that holds
the token>`, run in the background, and its exit 0 makes the merge the next call; a wait spelled by hand
is a filter nobody ran. Its exit 3, a head with no workflow run and no check run, makes the merge the next
call too, and `merge-guard.sh` reads that head, which it passes on the local gate or the evaluation named below.

A pull request of luainkernel/harness runs no workflow, whoever opened it. Where this card asks for a CI passed
on the head of one, the session runs `bash tools/checks/local-gate.sh origin/<default branch>` from a checkout
of the harness at that head, and the proof, or a comment of the posting account that names the head, carries the
line it prints there (`tools/checks.md`, *The local gate*). A head pushed again takes a run of its own, so a
launch of `land.js` with `fold: true` names, in its `steps`, that run after the fold and the comment that carries
its line.

The `agent-review` route of `tools/write.sh` sets the status only on the review's own record, the newest reviewer at `high`
effort or above of a tip whose tree is the head's, when it returned ready, so a fold, which moves the
head and not the tree, keeps it, and a later review that returns it not ready withdraws it. Where no
such reviewer read the head's tree, the newest one of the pull request the ceiling did not stop, by its label `review:<N>` or
`review:<branch>`, passes a head that changes at most 20 lines of its tip once a comment of the session
on the pull request names the head with its proof, whatever that review returned: the fix of what it
found needs no second review, and the status names the review, the lines and the proof.
Its `merge` route hands `merge-guard.sh` the merge it runs,
`gh api -X PUT repos/<owner>/<repo>/pulls/<N>/merge -f merge_method=rebase -f sha=<head>`, and runs it
only where the guard passes it, never with `MERGE_OK=1`, and prints GitHub's answer, whose `sha` is the
commit the merge put on the trunk. `<write.sh>`, here and in the sections below, is the one the session's
`permissions.allow` rule names, by the absolute path the rule spells: `tools/write.sh` of the harness in the
checkout the session starts in, whichever repository the write is on. Each runs as a command of its own, with
no `GH_TOKEN=` before it, which no rule matches past: the auto mode classifier refuses the session's own write of the status,
and its merge of a pull request on a proof, where the conversation holds no order of the
maintainer's, as after a `/clear`. That checkout follows master, and each route runs the
guard beside it, so a copy in a worktree, where an edit to the guard or to a route decides, matches no
rule and goes to the classifier. Any other merges on a proof in place of the review: a
comment on it, opened by GitHub's note that an LLM wrote it, naming its head beside the command that
shows the defect before, its result after and the case still refused, or, for text no command reads,
the passage it replaces beside the new one, and the merge names that head. A repository whose CI runs
no job, which `HARNESS_LOCAL_GATES` names beside the line its local gate prints on a pass, merges in
place of that CI on a comment that names the head beside the line, its gate run at that head first
(`tools/checks.md`, of `merge-guard.sh`). What the review left as
issues is filed before the merge, as implement-issue's last stage files it. A pull request the
maintainer orders merged in his own words takes `MERGE_OK=1` on the `gh api` merge, run without
`tools/write.sh`, which never carries it. One of a repository where he ordered the session's harness
pull requests merged on its own evaluation, which a line of `HARNESS_JUDGED` in the machine's
environment names, merges through `tools/write.sh merge` on a comment of the session that names its head
with what it evaluated, the pull request labelled `harness` unless the repository is the harness's
own. The steps below follow either merge,
and the report reaches him as it does for his own.

A pull request of tests and documentation alone merges without the maintainer (`CONVENTIONS.md`,
*Patches and commits*): every file it changes or moves lies under `tests/` or `doc/`, or is a Markdown
file at the root. The session that reviewed it merges it, its own or a contributor's, once nothing that
review asked is open, its fixups are folded and the CI passed on its head, by rebase, the head named,
through the `merge` route above and with no mark: `merge-guard.sh` passes it on that CI and the
`agent-review` status of the head, which the `agent-review` route sets. One of its own may change files of
the harness beside them; a contributor's that changes one, or the harness alone, waits for him. One file of
anything else, a `Makefile` at the root or a comment in a source among them, and it waits for his review,
and so does a test of a change that is still open: "vc não faz merge de código (a não ser harness) sem
que eu revise antes". He gave both on 2026-12-22.

A pull request the maintainer approved in his own words, once he reviewed it himself (`CONVENTIONS.md`,
*Patches and commits*), merges the same way, by rebase, the head named, `MERGE_OK=1` on the
merge in place of the review's status: its fixups folded, with `git rebase -i --autosquash`, into a
head whose tree is the one he read, the messages re-read against it, waiting for no CI and running no
suite, "o que aprovar, pode seguir sem CI e sem suite" (2026-11-15). One of his own account carries no
GitHub approval, so his word is the approval: "o que eu aprovar, vc pode mergear vc mesmo". An approval
posted on GitHub at his order, as the answer `D40A` had one posted on luainkernel/lunatik#2846, is no
word of his on the merge (luainkernel/harness#761). A project whose `replaces` key names `merge` keeps a
rule of its own in place of these two, and a merge that rule gives and `merge-guard.sh` refuses runs
without the `merge` route, and so without `land.js`, since the guard judges the route from any project
(luainkernel/harness#410). The steps below then run as after any merge.

# 1. Read the merge

    git fetch <url> +refs/heads/master:refs/remotes/origin/master
    gh api repos/<owner>/<repo>/pulls/<N> --jq '[.merged_at, .head.ref, .head.sha] | @tsv'

The pull request merges by rebase: its commits land on master with new SHAs, and every branch
stacked on it still carries the old ones. The recorded `head.sha` is the old tip, the base every
restack below starts from. The checkout sessions start in follows the new master, with
`git merge --ff-only origin/master` there when it has no commit of its own and nothing tracked
changed; `checkout-behind.sh` names it at the next session's start when it does not.

# 2. Retarget first

    gh api "repos/<owner>/<repo>/pulls?base=<head.ref>&state=open" --jq '.[].number'
    gh api -X PATCH repos/<owner>/<repo>/pulls/<M> -f base=master --jq .base.ref

Each pull request based on the merged branch moves to master before anything else touches it.
Left on the merged branch it merges into that branch and never reaches master, which is what #1041
did one merge after #1040; and a merged branch deleted before its stacked pull requests move closes
them.

A stacked pull request opens as a draft, which GitHub does not merge; on master it is marked
ready, through GraphQL since REST has no endpoint for it:

    gh api repos/<owner>/<repo>/pulls/<M> --jq .node_id
    gh api graphql -f query='mutation { markPullRequestReadyForReview(input: {pullRequestId: "<node_id>"}) { pullRequest { isDraft } } }'

with the `node_id` the first call prints spelled out in the second: `pr-body-guard.sh` refuses a GraphQL call
whose words the shell may expand, since it reads the command before the shell writes it.

# 3. Restack

From a checkout of the repository, for each pull request `<M>` section 2 moved:

    bash <checkout>/<mount>/tools/restack.sh <owner>/<repo> <M>

It moves `<M>` and each pull request stacked on it onto the present head of its base, in a worktree
of its own, says of each branch whether its patch is the same, names each local branch that keeps a
commit the pushes drop, and prints the pushes, which it never makes: each runs as a command of its own,
once those branches are read. It runs with no merge too, after a branch a stack stands on was rebased,
folded or took a fixup, and that push reached GitHub, `<M>` then the pull request right above it.

A conflict stops it and keeps the worktree: it is resolved hunk by hunk, never with a whole file's
`--ours` or `--theirs`, then `git rebase --continue` and the same command. Where it cannot read the old
head of a base, it takes `<pr>=<old head>`. A patch that differs is said in the report, with what master
changed under it.

The report names the ref it moved and, apart, what it was rebased onto.

The body of each moved pull request is read again: a sentence that names the merged base as the one it
stacks on now names a dependency already on master, which a reviewer reads as still pending, so it goes
or says the base is in, through `gh api -X PATCH repos/<owner>/<repo>/pulls/<M> -F body=@<file>`, and the
report says the body was edited. #2119 and #2129 kept their "stacks on #N" after the retargets of
2026-10-23.

# 4. Delete the merged branch

Once no open pull request is based on it, the merged branch goes, from this repository and from the
checkout, unless a worktree holds it checked out:

    bash <write.sh> delete-branch <owner>/<repo> <head.ref> <file that holds the token>
    git branch -D <head.ref>

The `delete-branch` route deletes the branch on GitHub only where its tip is the head the pull request
merged with, and runs as the `merge` route does, a command of its own by its absolute path in the
checkout sessions start in, under the same `permissions.allow` rule: the auto mode
classifier refuses the session's own `git push --delete` of a branch no autoMode rule names, and the
delete is the session's, never a script handed to the maintainer. Its commits are on master under new
SHAs, and GitHub keeps the old head as `refs/pull/<N>/head`. The branch of a pull request the posting
account opened and closed unmerged, one another merged in its place among them, goes the same way, at
the head GitHub keeps for it.
`bash <checkout>/<mount>/tools/stale-branches.sh <owner>/<repo>` lists the branches a merge left, each for this route.

A repository whose `delete_branch_on_merge` is set, as luainkernel/harness and luainkernel/luaebpf
are, deletes the branch itself at the merge, and GitHub moves the pull requests based on it to the
base (https://github.blog/changelog/2020-05-19-pull-request-retargeting), which section 2's query
shows. There the script reports the branch gone, and the checkout's branch still goes.

# 5. The bumps a harness merge opens

A pull request of the harness's own repository reaches a project only through the commit its mount
points at. Once one merges, its `agent-review` status goes on the commit the merge put on the harness's
trunk, the `sha` the merge answered, which the `merge` route prints: the rebase gave the reviewed head a new SHA, and a bump is read on
that one. One merged on its proof takes the status too, its description naming the proof.
The `agent-review` route reads which of the two the merged pull request was, through the record of the
review of its head or the comment that proves it, and refuses a commit that merged on neither:

    bash <write.sh> agent-review <owner>/<harness> <merged commit> <file that holds the token>

A mount pins a release of the harness and nothing between two (D259 C, 2026-12-03): once the session's
queue of harness pull requests is empty, the batch ends with a patch release, cut as the
release skill's harness arm says, and each project that mounts the harness then takes a pull request of
its own that moves the mount to that release's tag, with the settings and the `CLAUDE.md` the scripts below write from it and
nothing else, a harness pull request of that project. A merge that unblocks work in progress, as
luainkernel/harness#81 did, which stopped
`implement-guard.sh` refusing the session's commits in another repository's checkout, is released and
bumped at once. A bump of the trunk's tip at the end of each batch spent a pull request and a CI run of
each project on every batch: the 69 merges of the harness from 2026-11-26 to 2026-12-03 reached Lunatik
and luaebpf through some forty each.
The projects are the ones `tools/mounts.sh` lists, each with the commit its mount points at and how
far behind the latest release it is, and a repository it says carries no mount holds the harness as a
copy, which no bump moves, and takes a pull request that mounts it in its place:

    bash <checkout>/<mount>/tools/mounts.sh <file that holds the token>
    git -C <project checkout>/<mount> fetch origin --tags && git -C <project checkout>/<mount> checkout <tag>
    git -C <project checkout> add <mount>
    (cd <project checkout> && bash <mount>/tools/settings.sh && bash <mount>/tools/claude-md.sh && bash <mount>/tools/checks/unlinked.sh --write) && git -C <project checkout> add .claude CLAUDE.md

The last line writes the project's hooks from the headers of the mount at the release, so the bump carries
the guards the release adds, the imports of its `CLAUDE.md` and the links to the rules and skills it adds,
and `pre-commit` fails the commit of a bump that leaves them out. In a project that mounts the harness
through a layer, the mount that moves is the layer's, to a release of the layer. There `<mount>` is the
layer's path in the lines that fetch, check out and add it, and the checkout is followed by
`git -C <project checkout>/<mount> submodule update --init`, without which the harness under it stays at
the old release. In the last line `<mount>` is the harness's path under the layer's, and the scripts write
what the project, the layer and the harness declare. A project's `Checks` workflow takes the steps the
release adds through the mount's `.github/actions/checks`, which the bump moves with it.

The bump merges as section 0 merges a harness pull request, through `tools/write.sh merge`, on the project's CI, which runs the shared
checks from the new mount over it, and on the review and the CI of the commit it pins (luainkernel/lunatik#2598,
D102 B): `merge-guard.sh` reads that commit on the harness's trunk, named by a tag, carrying the
`agent-review` status and passing the workflow runs its push to the trunk started, and asks no status of
the bump's own head, where the mount is the bump's one file, or the mount with the settings and `CLAUDE.md`
the scripts above write for it: `merge-guard.sh` reads those two files as part of the pin when each is what
`settings.sh` and `claude-md.sh` of the pinned commit write over the project's tree at the head, and every
key of the settings but `hooks` is the base's (luainkernel/harness#619). A bump whose settings or
`CLAUDE.md` is anything else, a hook written by hand or another key changed, wants the
`agent-review` status of its own head beside its pin's, and no proof takes it, since `gh_proved`
holds a project's settings and `CLAUDE.md`.

The bump's body says what the release changes for the project, from its notes, and the line that names
the move of the mount to its tag; its reader, as the pr-prep skill runs it, reads it once, `reads: 1`
beside the args the skill gives, and a body it fails is fixed on each point the failure names and posted
with `BODY_OK=1`. The two bumps of luainkernel/harness#90 took three reads and two writer's rounds that
failed on one point each time, 189k tokens, and the bumps of #91, read once, 10k (D221 B, 2026-11-29).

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
push; the branches deleted, and a branch a worktree kept with whose it is; `bash tools/pr-status.sh`
for the queue that follows; the issues the merge closed, with any it names only as "Part of" that
it finished; the issues whose wait it ends, a phase of an epic's plan whose "Waits on" it cleared
among them, each one whose approach the maintainer decided, the decision recorded in the issue,
launched through the implement-issue skill in the same turn and named as launched, or as queued past
the bound the implement-issue skill, *Launching agents*, sets on what runs at once, and one that
still waits on a decision of his named with it, since luainkernel/harness#106 cleared a phase of an
epic's plan on 2026-11-29 that nothing launched until the maintainer asked why the work had stopped;
the memory's notes retired and archived; and, after a merge of the harness, each project's bump with
its number, or the harness pull requests it waits for, and once the bumps merged, the lines
`tools/mounts.sh` prints.

