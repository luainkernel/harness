# Checks

`tools/checks/` holds the mechanical checks the harness shares, and a project keeps its own in its
own `tools/checks/`, which its rules describe. The index below holds a line for each, the first sentence of
its header; the header says the rest, and so does the section on it here, where it has one.

A file check takes file paths and skips what does not apply, so any editor, assistant, or CI can run
it. `comment-style.sh`, `comment-test.sh`, `lua-style.sh`, `function-shape.sh` and
`luals.sh` read nothing the `generated` key of the project's `.agents/harness.conf` names, and all but
`comment-style.sh` nothing its `vendored` key names. `comment-style.sh`, `comment-test.sh`, `lua-style.sh`
and `inline-code.sh` know a file's language by its extension, and a script with none, as `bin/lunatik`
is, by the interpreter its shebang names. The `Checks` workflow runs them over a pull request's diff:
`pre-commit` and `machine-leak.sh` fail the run, the heuristic checks annotate it. Install the commit
gate with:

    ln -s ../../tools/checks/pre-commit .git/hooks/pre-commit

git hands the hook the repository that commits in its environment, `GIT_INDEX_FILE`, which names what the
commit stages, a temporary index under `git commit -a` and `git commit <path>`, and in a worktree
`GIT_DIR`, and `git -C <other>` obeys them over the directory it names, so a gate read the committing
repository in place of the mount's: `context-budget.sh` counted none of the mount's files, `copies.sh` passed
a copy in a worktree and `converging.sh` named every file of a layer under `git commit -a`
(luainkernel/harness#623). A script that sources `project.sh` with either variable set runs git as the hook
handed it at the top it started in, elsewhere in the committing repository with the index and no `GIT_DIR`,
which takes `-C`'s directory for the top of the work tree, and in any other repository with none of the
variables `git rev-parse --local-env-vars` names; a gate that reads another repository sources it. Outside
a hook nothing is set and git runs as it is.

A worktree's commit runs the hook the main checkout links, and `pre-commit` then runs the one of the mount
the worktree itself holds, so a tree that pins an older release passes the gates of that release and none a
later one added (luainkernel/harness#625). A gate that compares with the harness compares with the one the
committing checkout holds: `copies.sh`, `unmarked.sh`, `context-budget.sh` and `unlinked.sh` read the mount at
the path the project mounts it, of a checkout of the project's repository (`project_harness`), and
`converging.sh` the one among its submodules. Where that mount is not checked out, the gates that run are the
main checkout's: each says on stderr what it did not compare and passes, `links.sh` fails on a link into it
and `settings.sh --check` on the hooks of it that it cannot write. The gates' cases of both commit through a
linked hook, over the checkouts `cases/hook.sh` builds.

A workspace, a checkout that mounts the harness and beside it, as submodules, projects of its own that
mount none, names their paths under the `projects` key of its `.agents/harness.conf`, and the scripts
read a checkout of one of them, any clone of its repository, as that project (`project.sh`): its
origin, its trunk, its commits and its keys, of its own `.agents/harness.conf` and never the
workspace's own. A project whose tree holds no file of the harness states its keys in the workspace, in
`.agents/projects/<path>/harness.conf` under the path `projects` names, which is read where its tree holds
no `.agents/harness.conf`. A commit there runs the hooks of the project's repository, so the gate goes in
its hooks too, from the workspace's top:

    ln -s "$PWD/<mount>/tools/checks/pre-commit" "$(git -C <project> rev-parse --path-format=absolute --git-path hooks)/pre-commit"

## Index

<!-- index: bash tools/checks-index.sh writes it -->

### SessionStart

- `checkout-behind.sh`: the checkout a session starts in is where that session and every agent it launches read AGENTS.md, the skills and the guards, so one left behind its trunk works to rules the trunk has changed
- `machine-env.sh`: what stays on the machine, since no repository can declare it, is listed here and nowhere else, and a session that starts where one is missing is told which
- `mount-behind.sh`: a session works to the rules and the guards of the release its project mounts, and checkout-behind.sh holds the checkout to its own trunk alone, so a trunk that pins an old release passes it in silence
- `.claude/hooks/on-compact.sh`: what the session corrected before it survives only in the summary, and a compacted session removed a crash guard on the host, recommended a model by precedent, cited a rule it had not read and asked the maintainer what the conventions settle
- `.claude/hooks/on-start.sh`: tells a starting session which hand-off under scratch/handoff/ it continues, the file a session writes before it is cleared (on-prompt.sh), with its open decisions, its runs in flight and the pull requests that wait

### UserPromptSubmit

- `.claude/hooks/on-prompt.sh`: adds to a turn what the checks under tools/checks/ find its message and the session's transcript ask of the reply

### PreToolUse

- `agent-guard.sh`: an agent that works on this tree runs through the Workflow tool, whose agent() takes the model and the reasoning effort
- `ceiling-guard.sh`: a workflow agent whose prompt sets a context ceiling stops working past it, closes its checkpoint and returns, and the workflow launches one in its place that reads the checkpoint first
- `copy-guard.sh`: the harness reaches a project through its mount alone (AGENTS.md, "The harness in a project"), since the bumps of the merged skill move a mount and nothing moves a copy, which falls behind the trunk with every merge
- `crash-guard.sh`: an install, reload or run over a tree that drops a crash guard reproduces the crash the guard prevents, and on the shared host that is a forced reboot
- `discard-guard.sh`: a checkout or a restore of a path, a hard reset and a forced checkout or switch write over the work tree, and a change nobody committed goes with no copy left
- `fixup-guard.sh`: a pull request reaches the maintainer's first review squashed, so it does not open with a fixup!, amend! or squash! commit on its head
- `implement-guard.sh`: an implementation is written by implement-issue's agents, so its implementer and its review are not the session's (the implement-issue skill, "Launching agents")
- `leak-guard.sh`: a push publishes the commit messages and the branch name along with the tree, and machine-leak.sh, which the commit gate runs over the files, reads neither
- `lua-style-guard.sh`: a push of a project that sets the luastyle key adds no Lua style finding
- `luals-guard.sh`: a push does not publish a name lua-language-server reads as a slip on a line the branch added
- `lunatik-lock.sh`: one lunatik operation at a time
- `memory-guard.sh`: a lesson kept in one assistant's notes is one the next contributor pays for again, and a session wrote one into its Claude Code memory, a file under .claude/projects/<project>/memory/, and not into the tree
- `merge-guard.sh`: the session merges a pull request without the maintainer only when it is open on the repository's default branch, every file of it, under its old name too, is the harness, a test, documentation or a list of specs it only adds to, as the merged skill says which those are, its head carries the agent-review status, it passed every workflow run, and none of its commits waits for a squash, which the Checks run warns of without failing (CONVENTIONS.md, "Patches and commits")
- `message-guard.sh`: a message git commit takes from an editor is cleaned in strip mode, which drops every line that opens with '#', so a body line that opens with an issue's number vanishes without a word
- `placement-guard.sh`: an agent that meets a defect of the harness while it works in a project fixes it in the project's own file of the same path, and the fix stays there: the harness never gets it, and the project's file never gets the harness's next fix
- `pr-body-guard.sh`: a pull request body is posted only when pr-body.sh passes on it, an issue body only when untraced.sh does and, in the checkout's repository, the harness's or another the project names (gh_family), solution.sh too, and a release's notes only when release-body.sh does
- `push-guard.sh`: a push publishes whatever HEAD is when it runs
- `release-guard.sh`: the session publishes no release by a command of its own, so this blocks (exit 2) a gh write that publishes one: gh release create or new with no --draft, gh release edit --draft=false, a gh api write to repos/<owner>/<repo>/releases that does not say draft true, and one to releases/<id> that says a draft other than true, the writes gh and GitHub's REST API publish by
- `review-body-guard.sh`: blocks (exit 2) a launch of the review-pr skill's review.js whose body or title would fail at the post
- `review-post-guard.sh`: a GitHub review, a review body, or a comment on a pull request, an issue or a commit references a fixup by its full commit URL, since a backtick'd SHA renders as code and does not link
- `rewrite-guard.sh`: a force-push rewrites history, and every branch started from the one being rewritten keeps the commits it drops
- `rule-guard.sh`: Claude Code loads a rule of .claude/rules when the Read or the Edit tool opens a file its paths match, and a shell command loads none
- `scratch-guard.sh`: a workflow's scratch directory holds every phase's checkpoints, defect patches and worktrees, and a phase removes its own worktree, never the directory beside it
- `scratchpad-guard.sh`: the agents a session launches share its scratchpad, where one commits with the message, or runs the script, that another wrote under the same name
- `secret-read-guard.sh`: refuses a command that would print a secret file
- `send-guard.sh`: an agent a workflow launched is not messaged while the workflow waits on it
- `session-dir-guard.sh`: a session keeps the items of its decisions for the maintainer in /tmp/session-<name>, the directory session-dir.sh names from the last title of its transcript, and an untitled session, after a compaction, may take another session's directory from its summary and write its decisions over the file the maintainer has open
- `stacked-guard.sh`: a pull request opened on a base other than the trunk, the branch its repository merges into (gh_trunk), opens as a draft, and one moved onto such a base is a draft already
- `stage-guard.sh`: a commit is staged by purpose, never by working tree
- `stop-guard.sh`: a session stops what runs only after it asked the maintainer and he answered, a task of its own that no longer serves aside
- `workflow-effort-guard.sh`: a script whose agent() calls name no effort runs every agent at the session's default, the mistake agent-guard.sh exists for, and a review nested in a call without args.github is one tools/write.sh agent-review does not count
- `worktree-guard.sh`: a session enters a worktree only with no workflow and no background agent of its own in flight, since Claude Code holds every subagent of a session that enters one to its isolation, those already running among them, which lose their shell
- `write-guard.sh`: a route of tools/write.sh gets past the auto mode classifier only as the bare command the permissions.allow rule spells

### PostToolUse

- `.claude/hooks/on-edit.sh`: run the tools/checks file checks over the edited file, the harness's and those the edit key of the project's .agents/harness.conf names under its own tools/checks, and hand their findings back through the hook protocol, so the model is nudged at edit time
- `.claude/hooks/secret-output.sh`: a string shaped like a credential is redacted from what a shell call printed before the model reads it

### PostToolUseFailure

- `.claude/hooks/secret-output.sh`: a string shaped like a credential is redacted from what a shell call printed before the model reads it

### PostToolBatch

- `.claude/hooks/on-batch.sh`: after the tool calls of a request resolve, and before the next one, reads the session's transcript through tools/checks/context.sh, with CROSSING set, and, when the request before the batch carried the hand-off limit and the one before it did not, tells the turn through tools/checks/handoff-ask.sh to write its hand-off with its next call

### Stop

- `.claude/hooks/on-stop.sh`: sends a reply back once when one of the reply checks refuses it

### Libraries

- `added.sh`: Sourced by the checks and hooks that read what a change does to one file, a renamed one against the name it had, and by those that list the files a change writes to read them
- `closing.sh`: Sourced by pr-body.sh and tools/issues.sh: how a pull request body closes an issue, with the keyword GitHub closes it on when the pull request merges, and how it names one it leaves open
- `commands.sh`: Sourced by the command guards: what a tool command runs, read from the raw hook input, which embeds the command verbatim
- `comment.sh`: Sourced by the file checks that read a line's comment, whose awk program $comment_awk opens: comment(s) is where the comment of a line of the awk variable lang, c, lua or sh, opens outside the strings that open on the line, or 0 when it carries none
- `decision-lines.sh`: Sourced by the checks that read a decision in a text, decision.sh, decision-size.sh, questions-file.sh and idle.sh: the lines of one, each a pattern of grep -iE, and the paragraph a recommendation runs over
- `flight.sh`: Sourced by the checks that read in a reply that a run is in flight, idle.sh, queue-idle.sh, merge-idle.sh and orders.sh, or that an item waits, next-idle.sh and orders.sh: `flight` and `waits`, the words a reply says each in, patterns of grep -iE
- `guards.sh`: Sourced by guard-removed.sh and crash-guard.sh: the lines that carry a crash guard, and the ones a tree drops against HEAD
- `hooks.sh`: Sourced by wired.sh and settings.sh, after project.sh: what a script declares in its header as a hook of Claude Code, which the settings of the project must run
- `issue-edit.sh`: Sourced by the guards that read what an edit of an issue adds to the text the issue has on GitHub, a layer's own among them
- `merges.sh`: Sourced, after turn.sh and commands.sh, by a check that reads the merges a turn landed: `merges` prints the command of each call of the turn that merged a pull request, one a line
- `project.sh`: Sourced by the shared scripts: what they read of the project that mounts the harness, since the same file runs in each project that mounts it
- `reader-runs.sh`: Sourced by the scripts that read the pass of a reader from its own run, in the transcript Claude Code keeps beside the session's, <session>/subagents/workflows/<run>/agent-<id>.jsonl, with agent-<id>.meta.json naming the agent's type, so no agent records a pass: body-read.sh and decision-read.sh
- `shapes.sh`: The shapes of a credential, by patterns that both grep -E and jq take, sourced by each script that reads one
- `toolchain.sh`: The least version of each tool the harness runs on, those of Ubuntu 24.04 LTS, and what a machine below one of them is told
- `turn.sh`: Sourced by a check or a Stop hook that reads more of a turn than its last message: the turn a transcript ends on, in parts
- `unquoted.sh`: Sourced by the checks that read what a reply says and not what it talks about, next-idle.sh and merge-idle.sh: `unquoted` prints the lines of a file, its fenced blocks, quoted lines and text in double quotes or backticks left out
- `machine-leak.awk`: Takes out of a file of code each password's key whose value is no literal, for machine-leak.sh, which reads what is left

### Git hooks

- `commit-msg`: refuses a commit whose subject title.sh names, as the pr-prep skill's conventions.md asks
- `pre-commit`: The gates every commit passes, as git's pre-commit hook

### Checks

- `added-passage.sh`: Names each passage a change adds to a Markdown file that sessions load as instructions, which each session that loads it pays for: an AGENTS.md, a CLAUDE.md, a CONVENTIONS.md, or a file under the rules, the skills or the agents of .agents/ or .claude/, but their cases
- `advisory.sh`: The heuristic checks over a change, which annotate a pull request and do not fail it
- `author-email.sh`: Names a commit whose author email is not the one the base uses most for that author's name: a rebase or a squash done from another checkout signs the result with that checkout's git identity, an address the history of the project barely knows
- `bare-codes.sh`: A reply that names an issue or a pull request by its number alone, `#12` or `owner/repo#12`, leaves the maintainer to look up what it is, so every id comes with what it names
- `body-identifiers.sh`: A commit body written before a squash keeps describing what a folded fixup removed, a guard for a kernel range among it, and the re-read after the squash misses it
- `body-read.sh`: Whether a reader with none of a change's history passed a pull request body, or an issue body
- `cases.sh`: Runs the command guards over the cases each one was proved against, so a later change to a guard, or to commands.sh beneath them, is read against them again
- `citation.sh`: A rule cited is a rule read: a reply that says what AGENTS.md, a rule or a skill asks carries the passage in double quotes, and the passage is in the tree
- `clear-notice.sh`: A reply that says the session can be cleared, or that ends a turn which wrote the session's hand-off, ends on the clear notice, the block --block prints, set apart from the text above it: the maintainer misses a line in bold inside a reply
- `commands-test.sh`: Holds each guard that sources tools/checks/commands.sh to refusing the call, exit 2, where its awk writes to its standard error, which no case of tools/checks/cases/ can build, since a case runs the awk of the host
- `comment-style.sh`: The comment rules of .agents/rules/comments.md that a read of the line can check, over C, Lua and shell: a comment describes the present, not the history
- `comment-test.sh`: Refuses, in each comment a change adds, what a program can tell of the one test of .agents/rules/comments.md, in every language comment.sh names: push-guard.sh stops the push that carries one
- `context-budget.sh`: Holds to a ceiling of bytes the sum of what a session of the checkout <dir> loads before its first turn, and again on every request
- `context.sh`: Names a session's transcript whose last request carried 300k tokens of context or more, or the limit the second argument names, what the request read from the cache, wrote to it and took uncached: every request past that carries all of it again, and a thread cleared at a boundary carries none
- `contract.sh`: A guard in the core is for the honest mistake, and a script that reaches into the runtime's own bookkeeping, the registry, a class metatable or an object's __gc, is out of contract (.agents/rules/kernel.md, "Hazards and refusals"): a finding whose stimulus is such a script closes as not a defect
- `converging.sh`: Names each file of a layer that copies one its mount holds and is not declared
- `copied.sh`: Names a function a change adds or edits in a C file of the project's own tree that spells a run of tokens a function of code another project wrote spells, the C the vendored key of its .agents/harness.conf names, the Lua of lua/ and luac/ or klibc in luainkernel/lunatik: that code is reused, not copied (.agents/rules/code.md)
- `copies.sh`: Names each file of a project that is a copy of one of the harness
- `core-helper.sh`: Names a sequence of calls a change adds to a C or a Lua file of the project's own tree that the same file, another of the tree or one of a repository beside it already spells: the sequence is one helper
- `cppcheck-tests.sh`: Runs cppcheck on a userspace test C file (tests/**/*.c)
- `decision-read.sh`: What the optional read of a decision <ID> goes by: its item, the sum of its packet, whether a read is due and the objection that stands
- `decision-size.sh`: The size of a change and what it does the same as another option are no merit of it: a recommendation says what its option buys, as a defect it catches or a cost the other pays
- `decision.sh`: A decision handed to the maintainer is one he takes in one read: what is to be decided, the options, and the recommendation with its reason
- `decisions-render-cases.sh`: Runs tools/decisions-render.sh over the items of a session this writes
- `deferral.sh`: Names a deferral a change adds to the C of the project's own tree: a work, a delayed work, an irq_work or a tasklet, and a call of the project's own that defers, the ones its deferral key names (project.sh)
- `design-version.sh`: Names each directory under doc/design or docs/design that the index adds under the name of a version, as v1, v0.4.4 or 1.2, as `design-version: <directory>`, and exits 1 when it names one
- `disk.sh`: A build stops with "No space left on device" halfway through autogen, and the install that follows mixes what the build left with the previous one, unseen when its output is silenced
- `empty-units.sh`: Names, after a build, an object of the project's own C that defines no symbol, and exits 1 when there is one: a unit wholly under a guard the kernel it built against leaves unset compiles to nothing, and the build passes without it
- `findings.sh`: Prints the issues of the harness a session opened and no one has triaged, for the session named `harness`
- `fixups.sh`: Names the commits of a rev-range that wait for a squash, a fixup!, amend! or squash! subject, and exits 1 when there is one: a pull request merged with one lands it on master
- `function-shape.sh`: Names the shapes of a C function a review passes over: a lock taken at more than one site of one function, where the section between is a helper of its own
- `functional.sh`: Names the files a change touches in what the host cycle reads, the build, the install and the suite, or, with --content, the files it changes in more than comments, headers and spacing
- `gh-auth-test.sh`: Holds each script that takes the file of the token of gh as its last argument to handing gh that token
- `guard-removed.sh`: Names the crash guards a C file drops against HEAD, for an editor or assistant to see at edit time: removing one and running the test that covers it reproduces the crash the guard prevents
- `handoff-ask.sh`: Prints what a session past the hand-off limit is told
- `handoff-copy.sh`: A command handed to the maintainer is one he copies, with what stands beside it, into a shell of his own
- `handoff-wait.sh`: The session a clear starts obeys the hand-off, so a wait on the maintainer it carries holds the work until he asks, the next item of a queue he already ordered among it
- `handoff.sh`: A step only the maintainer can take reaches him as a script the session wrote under /tmp and the one short line that runs it, "! bash /tmp/<name>.sh" in Claude Code: a command spelled out in the reply is one he copies by hand, and the terminal wraps it where the copy breaks
- `hardcoded.sh`: Names a value the library Lua of the project, the files its api key names (project.sh) less its generated and vendored keys, spells by hand beside a comment that names where the kernel defines it: a number beside a kernel symbol or a C source, as `local MAXSTACK <const> = 512 -- MAX_BPF_STACK`
- `harness-mixed.sh`: The harness is the rules, the checks, the workflows and the skills
- `idle.sh`: A turn the maintainer is away for ends only on his decision, so a session he left takes the work that is ready instead of idling
- `inline-code.sh`: Names the code of another language a shell script carries inline: an interpreter of Lua, Python, Perl, Ruby or Node that runs code from its -e, Python's -c, or from a heredoc or a here-string when it is given - or no script, and a heredoc a command writes into a program file, one named .lua, .py, .pl, .rb, .js or .c
- `kernel-answer.sh`: A mechanism built over a kernel primitive is compared with the kernel's own answer to the same problem before it is written, and the commit says which one
- `kthread.sh`: The contract of .agents/rules/kernel.md, "Execution contexts", that a line-based read can find: a loop that polls thread.shouldstop() gives the CPU up in its body, through linux.schedule(), a helper that calls it, or a call that blocks with a bound
- `links.sh`: Names each link under .claude/ that the index of the checkout <dir> tracks, mode 120000, whose target resolves to no file or directory, as `links: <link> -> <target>`, and exits 1 when it names one
- `local-gate.sh`: The run of the machine that stands for the Checks workflow on a pull request of the harness, from the checkout of the harness that holds the change, against the base it merges into
- `long-answer.sh`: An answer longer than a terminal shows at once goes to a txt of the session, beside its file of the decisions, and the reply gives the verdict and names the file (CONVENTIONS.md, *Deciding what to change*), so he reads it with no scrolling back
- `lua-style.sh`: The shape rules of .agents/rules/lua.md that a line-based read can find: an if/elseif whose branches repeat the same steps, which is a dispatch table or a helper
- `luals.sh`: Names what lua-language-server reports at its warning level in the Lua files given, read with the tree's .luarc.json: a local or a function declared and never read, and a global assigned where a local was meant
- `machine-leak.sh`: A tracked file carries the tree, not the machine it was written on: an absolute path in a home directory, a password handed to sudo, a credential read out of a file or carried inside a URL, a literal shaped like a token of GitHub, AWS, Anthropic or Slack, or like a PEM private key, the name of a private repository this tree cannot see, or a generated artifact forced past .gitignore
- `merge-idle.sh`: A merge often unblocks the next piece of work: a turn whose own calls merged a pull request (merges.sh) and launched nothing, no Workflow and no Agent call that ran, says why, or the work waits for the maintainer to ask
- `next-idle.sh`: A turn that names the session's own next item as ready takes it: a turn that ends there, with nothing waiting, leaves the work stopped until the maintainer asks
- `no-decision-claim.sh`: A wait on the maintainer is a decision the file of the decisions holds by its ID (CONVENTIONS.md, *Deciding what to change*): a reply that tells him no decision is open and then lists a pull request as waiting for his agreement, with no ID, hides one
- `one-mechanism.sh`: Names the commits of a rev-range that each change code and a test, where two or more do, with the lines each adds and removes in every file of code, and exits 1
- `order-read.sh`: Reads whether the maintainer's own sentences order the merge of a pull request, by a model that sees them alone
- `orders.sh`: A rule the maintainer gives lands in the harness
- `own-access.sh`: What the work runs on, a host, a lab or a service, is done with the access the session holds, as far as it reaches (AGENTS.md, *Deciding what to change*): a text that plans a step on a third party hands over work the session could have done itself, and an ask filed where that party does not read reaches no one
- `pinned.sh`: With lunatik_run gone no Lunatik state is left to hold a module, so a reference a Lunatik module keeps past its holders is one Lunatik cannot drop, and a build whose symbols differ cannot load beside it
- `pr-body.sh`: Checks a pull request body against the pr-prep skill
- `prose.sh`: Names the files where a change adds or rewrites what a person reads, a comment in code or a passage of a README or of a page under doc/
- `provenance.sh`: Names, in the harness's own text, what says where a passage came from in place of what to do: an issue or a pull request by its number or its URL, a decision by its number, a date, and words in Portuguese, as a quotation of the maintainer carries
- `prs-render-cases.sh`: Runs tools/prs-render.sh over a checkout this writes, of the repository example/one with example/two in its repos key, and a gh that answers from a GitHub this writes: pull requests in each state the list sorts them by
- `prs-reply.sh`: The pull requests that wait on the maintainer are listed by tools/prs-render.sh, prs.txt in the directory session-dir.sh names, and a reply sends him to none that the list has as not ready
- `question.sh`: Names a message to the session that asks rather than directs: one with a question mark, or one that opens with an interrogative, in Portuguese or English
- `questions-file.sh`: The decisions that wait on the maintainer live in /tmp/session-<name>/decisions.txt, the directory session-dir.sh names, which tools/decisions-render.sh writes from decisions-items.txt beside it (CONVENTIONS.md, *Deciding what to change*): several sessions run at once, and a decision laid out in a reply scrolls away in its terminal
- `queue-idle.sh`: A session that continues a hand-off takes its queue: a turn that ends with nothing in flight, on a reply that reports the first item and forgets the others, leaves the work stopped until the maintainer asks
- `reboot-capture.sh`: A reboot clears /tmp, where every session keeps its scratch files, and takes the oops and the pinned modules with it
- `release-body.sh`: Checks a release's notes against the rules v5.0's were written to and that no guard read: no em dash, nothing promised of the API or of a release to come, which the maintainer keeps out of the public notes, no failure named as a flake (untraced.sh) and no decision handed over without the three (decision.sh)
- `rename-orphaned.sh`: A type renamed to tell it apart from a sibling keeps that name after the sibling is gone, because the squash pass re-reads comments and commit bodies and not identifiers
- `runs.sh`: Prints the runs a session launched whose end has not reached it, the id of each a line, the oldest first: a workflow and a background command, which the transcript shows launched by the result of the call, "Workflow launched in background
- `secret-read-guard-test.sh`: Holds tools/checks/secret-read-guard.sh to the lists secret-paths it reads and to the files a glob matches
- `session-dir.sh`: Prints the directory a session keeps its files for the maintainer in, /tmp/session-<name>, <name> the last title its transcript carries, a /rename's
- `session-files.sh`: The decisions.txt and the prs.txt a session keeps for the maintainer in its directory are what tools/decisions-render.sh and tools/prs-render.sh wrote, and neither is written or edited by hand
- `session-prs.sh`: A file that lists pull requests for the maintainer is read against GitHub as it is handed to him, since he picks what to review from it
- `settled.sh`: A call the conventions settle is made, not handed to the maintainer: a finding goes to an issue, and the reply says its number
- `shadowed-readers.sh`: A change that adds a field to keep its own copy of a value another field carries has decided that the two can differ
- `solution.sh`: Prints each heading or bold label of an issue's body that names a solution
- `table.sh`: Names a message to the session that asks for a table, "tabela" or "table", in Portuguese or English
- `terminator.sh`: A byte written for one reader stays written after that reader goes: a walk that stops reading an entry's key as a C string, strscpy into a buffer, leaves the NUL stored after the key and the byte allocated for it, with nothing in the file that stops at a NUL, and a review reads the store as part of the entry and not as a value with a reader
- `test-harness.sh`: Checks a test script of the project's suite, the paths its tests key of .agents/harness.conf names (project.sh), for what it cannot detect: a script run with `lunatik run` whose failure to load nothing reads, neither the exit status nor the output, so a broken require reports as a pass, a dmesg check alone included
- `title.sh`: Checks a pull request title or a commit subject against the form of its project: <area>: <what changes>, as the pr-prep skill's conventions.md has it, or <type>(<scope>)!: <subject> where the types key lists the types it admits (project.sh)
- `tldr.sh`: A long reply opens with what the maintainer needs from it: past 15 lines, a TL;DR on one of its first two lines, five lines at most before the first blank line or heading after it
- `turn-calls.sh`: Prints each tool call of the turn that ends <transcript>, a JSON object a line, its `name` and its `input`, read through turn.sh from the end of the transcript back to its last prompt: an entry the maintainer typed, and not a tool's result, a note of Claude Code's, a compaction's summary or a subagent's prompt
- `unanchored.sh`: Names each fixup a review's body links that changes a line of the pull request's diff and that none of its inline comments links: a finding posted away from the line it could be anchored on, which a submitted review cannot take back
- `unanswered.sh`: Names each comment a person left on a pull request that no reply of the session answers: an inline comment whose thread holds no later reply of the session's, and a comment of the conversation or the body of a review that no later comment of the session quotes by its first line outside a quote
- `unlinked.sh`: Names each rule of .agents/rules, each skill of .agents/skills and each agent of .agents/agents that the project loads and no link the index of the checkout <dir> tracks under .claude/rules, .claude/skills or .claude/agents reaches, as `unlinked: <path>`, and exits 1 when it names one
- `unmarked.sh`: Names a passage that names nothing of the project, in the project's own AGENTS.md, .agents/rules, .agents/skills or tools/checks, the paths where a lesson a session writes into one project's tree stays there though it binds every project, and the others run without it
- `untraced.sh`: A failure that comes and goes is read in the journal and named by its mechanism, or carried as a hypothesis
- `usage-cases.sh`: Runs tools/usage.sh over the transcripts cases/usage.fixture.sh writes and compares what it prints with cases/usage.tables, which holds, under each line `$ [HARNESS_LANG=<value>] usage.sh <arguments>`, what those arguments print, in the project of the fixture or, under `usage.sh@<project>`, in the one of that name: what it counts rests on what Claude Code writes in a transcript, and no verdict of cases.sh reads a table
- `wired.sh`: A guard decides a post, a push, a merge or a rewrite only where .claude/settings.json runs it, and a change to that file merges on a proof (gh_proved) only as the Checks workflow runs this over it: an edit that adds lines alone, "disableAllHooks", a matcher or "async", turns every guard off

<!-- index end -->

## What each one reads

`merge-guard.sh`, wired before a shell call, refuses a merge the session runs unless GitHub answers
that it is a pull request of the harness, tests, documentation and added specs that an agent's review
passed, or a harness one its proof covers: open on the repository's default branch, as GitHub names it, every file,
under its old name too, the harness as `harness-mixed.sh --outside` reads it, the mount a bump moves
among them, any file of the harness's own repository, or a test or a document as the merged skill says
which those are, under `tests/` or `doc/` or a Markdown file at the root, or a list of specs its `specs`
key names, a regular file that holds at the head every spec, and every name of its `include`, that the merge
base holds; a head that carries the
`agent-review` status, which `tools/write.sh agent-review` sets once `review.js` returned that head
ready, or a fix of at most 20 lines after its review that a comment names; and every workflow run
passed, and commits none of which is a `fixup!`, `amend!` or `squash!`, which the `Checks` run warns of
without failing. One another account opened merges so where every file is a test, a document or such a
list, since the maintainer's order of those names no author, and is refused where it changes a file of the harness, one of
the harness's own repository or `AGENTS.md` at the root among them, since `CONVENTIONS.md` gives the session
the harness pull requests it opened (luainkernel/harness#766). Its author may push between the guard's read
and the merge, and GitHub then merges a head no review read, so the call is held whole to the command
`tools/write.sh merge` runs, which names the head: among the words of another, a `sha=` may be a
`--subject` or a header, or one that a second writes over. With no status, only a pull request of the
posting account that changes the harness alone merges: on a comment of that account that names the head, the proof it merges on (CONVENTIONS.md, *Patches and commits*), where it changes none of
the files `gh_proved` names but as a port or a fix with its cases, or as a bump its pin covers, below.
Where a repository's harness.conf says `newfiles=yes`, a pull request that adds a file under `tools/`,
`.claude/hooks/` or `.agents/`, cases, fixtures and test suites aside, merges only with the `new-files`
status on its head, whatever else it merges on, a judged repository's comment and the project's own merge
rule among them; an edit of such a file, or a rename within those directories, asks none.
The `tests` key of a project is not what the guard reads its tests by, since it names the scripts of the
suite, not the `README.md`, the C sources and the Makefiles a test's pull request changes beside them.
A repository whose CI runs no job, its workflows suspended,
passes on its local gate where its head has no workflow run and it declares the gate's line, the `gate` key of its
harness.conf (`project.sh`): a comment of the posting account that names the head holds that line, and a key of
`none` asks for no comment.
Such a repository's
harness pull requests failed the check runs every time, and went to the maintainer as scripts once
the classifier refused the session's `MERGE_OK=1` merge after his "ok". A judged repository
is one whose harness pull requests the maintainer ordered merged on the session's own evaluation,
with no word of his and no CI: there one of the posting account labelled `harness`, or of a repository
named as the harness's, passes on a comment of the posting account that names its head, in place of the paths, the
review and the CI, since the guard cannot read as the harness the tree a project carries it under, and one
with no such label merges as in any repository, but on the status alone. Such
a merge went to him as a script once the classifier refused the session's `MERGE_OK=1` in a session a
`/clear` had started, which held none of his order, and he answered "vc deveria ter feito a estrutural de
inicio e nao tentar contorna-la me empurrando trabalho" (2026-11-29). A bump of the mount, a pull request whose one file is the
submodule, carries no status of its own: the commit it pins does, on the harness's trunk, where the
merged skill sets it after the merge, with the workflow runs the push to that trunk started, all passed, or,
where it has none, a comment on it that holds the line of the local gate its repository declares (`gh_gated`),
and a tag of the harness names that commit, since a mount pins a release and nothing between two:
the 69 merges of the harness from 2026-11-26 to 2026-12-03 reached Lunatik and luaebpf through
some forty pull requests each (D259 C). The settings and the `CLAUDE.md` that the bump writes beside the
mount are part of it where each is what `settings.sh` and `claude-md.sh` of the pinned commit write: the
guard reads the project's tree at the head and the mount at the pin from their tarballs, runs those scripts
over them, once the pin passed what a bump asks of it, and compares each of the two files with what its script writes
over the base's. Without that, a release that adds a guard would cost each project a review at high effort of its bump,
which the pin's review already covers. Leave both as the scripts write them: a bump where either differs, by a line
added by hand or a comment in the `CLAUDE.md` too, merges only once the head of the bump is reviewed as well, since
`gh_proved` never merges those files on a proof. Another file of the harness in the bump wants that review too, or a
proof where neither of the two is beside it. Where the project mounts a layer, a
repository that itself mounts the harness, the pin is a commit of the layer and holds neither script: the guard runs
those of the harness the layer mounts, at the commit the layer's tree records, once that commit too passed what a bump
asks of a pin. It unpacks each tree as a submodule of the one above it, since the scripts find the project through git.
Where the guard cannot compare a file with what its script writes, its refusal says so and why.
Outside a bump no proof merges a project's `CLAUDE.md` or `.claude/CLAUDE.md` either, which decide what its sessions
load (luainkernel/harness#703); the harness's own repository tracks neither, and its sessions load its `AGENTS.md`,
which merges on a proof.
What a bump asks of its pin it asks whatever file is beside the mount: read as any pull request, a bump off the
harness's trunk merged on the review of its head in a project, while the harness's own checkout, which knows no
mount, refused the path `harness` and hid it from the cases (luainkernel/harness#683).
It refuses a merge other than by rebase too, the way the maintainer's merges land and the merged skill
reads them. A commit status is GitHub's answer to a merge gated on a reviewed
head, the check branch protection requires; the guard reads it itself, since branch protection is the
maintainer's setting and would gate his own merges. `MERGE_OK=1` merges one he ordered merged in his
own words.
No pull request merges where the default branch changed, since its head forked from it, a file the head changes
too: each side may have passed its CI alone and the two fail together. The files are those GitHub lists for the
comparison of the two in each direction, a renamed one under both names, a mount both move among them, and a
Markdown file is left out, which no build and no suite reads; a document a check does
read, as the index of this file, is missed by that rule, and so are two changes that break each other and share
no file. A comparison of 300 files is refused, the most GitHub lists of one. The branch then moves onto the
default branch and waits for its CI. The maintainer may type his approval on the moved head, so his approval too
merges a head whose CI has not passed only where the default branch changed none of the head's files since any head
the pull request had from its opening on forked from it, read from the pushes GitHub records of its branch, and not
where those or a comparison cannot be read. So one moved or folded off no such change waits for no CI, and one folded
once the CI of the moved head passed waits for its own. No command merges two pull requests, since the guard judges
both before either merges, and the second would be judged on a default branch the first has not changed yet.
A pull request the maintainer approved passes in place of the paths, the review and the CI, on the one
command `tools/write.sh merge` runs, since a session a `/clear` started holds no word of his, and there the
classifier refuses the session's own `MERGE_OK=1` merge. His approval is read in the transcripts Claude Code
keeps, not in the `orders.txt` of `orders.sh`, which takes entries the session writes, and the head is held to
the patch the pull request had when he typed it, from the heads GitHub records of its branch and of the base it
had then. A message that is no list of approvals is read by a model (`order-read.sh`), since no pattern tells the
words that set a condition from those of a remark beside an order. One read as ordering the merge after a change
holds the head to the patch of the first push that changed it, and the guard reads nothing of what that change is.
A transcript entry written by hand, a prompt a session puts to an interactive `claude` it runs, as its
argument or through a pty, which the transcript marks as typed, or a `CLAUDE_CONFIG_DIR` or a `HOME` set before
the route, passes this guard: what stands before each is the auto mode classifier, which judges that command.
It refuses too a branch merge, a `gh api` write of `repos/<owner>/<name>/merges`, which puts a merge commit on its
`base` with no pull request and under whatever message it is given: where that base is the default branch GitHub
answers for the repository, or one it cannot read: a call that holds a `$` or a backtick, whose word the shell may
write as the base, a base gh fills or reads from a file, as `-F base={branch}`, no base at all, and an `--input`
that is no JSON with one it can open. It reads every `base` field beside the JSON's, since gh sends the fields of a
call with `--input` in the query string. One whose repository gh fills, `repos/{owner}/{repo}/merges`, is refused
whatever its base, since gh takes it from `GH_REPO`, `GIT_DIR` or the directory. A merge into another branch
passes, as does a read of the endpoint, and `MERGE_OK=1` lifts the refusal of the command it stands before, and of
no other beside it. It is this guard's and not `push-guard.sh`'s: a merge, which this one already reads from gh,
asks GitHub for the trunk, takes the maintainer's order as `MERGE_OK=1` and is off where the merge convention is
replaced (luainkernel/harness#727).
It judges those spellings alone, `gh pr merge` and a write of `repos/<owner>/<name>/pulls/<N>/merge` or `/merges`,
with no query string, whose base or method GitHub may read in place of the fields (luainkernel/harness#747), no
`--input` on a pull request's merge, whose file names the method in place of the fields (luainkernel/harness#780), and
no `--auto`, which merges whatever head the branch holds once its checks pass. It refuses every other spelling it knows,
to be written as one of those or run under `MERGE_OK=1`: a write to `merge-async`, to either endpoint by
`repositories/<id>`, to `merge-upstream` or to `agent-merge` (luainkernel/harness#504); `gh stack merge`, an extension's
`merge` run by `exec`, and an alias whose expansion names a merge or comes from stdin; and a `gh api graphql` call of
`mergeBranch`, `mergePullRequest`, `enablePullRequestAutoMerge` or `enqueuePullRequest` (luainkernel/harness#503),
read from its query fields, from the file a field or `--input` names and from the command's own text, so one it reads
from stdin with no heredoc, or with one that opens with what the shell expands, is refused too. It reads the words as
the shell does, so a redirection, a variable that names the endpoint and a quoted `-X GET` hide no merge
(luainkernel/harness#682). A spelling none of this names passes it: an alias gh's configuration already
holds, a `gs merge` of `gh stack alias`, `gh repo sync`, `gh pr update-branch` on a pull request whose head is the
trunk, and a client other than `gh` and `curl`, whose writes `pr-body-guard.sh` refuses.

## What no check holds

An effect of code that an issue, a body or a run's report states, a suite that fails, a merge that conflicts, a
release held, is read at its source in the turn or said as unchecked (`AGENTS.md`, what a text says), and no hook
refuses a reply for it. A check that reads the words of a reply and the calls of its turn cannot tell the relayed
claim from a sound reply, so most of what it refuses is sound. The words of an effect are those of a session's
report of its own run, and of a run's return. Whether a claim is a text's, or one the session read or ran in an
earlier turn, is not in the turn's calls, and neither is whether a call read the code the claim is about: a turn
that reads an issue nearly always reads some file or runs a command besides, so a check that asks for a turn with no
such call passes the relay. One that asks for a read of a source file by its path refuses reports of runs.

## Claude Code's wiring

How Claude Code reaches the harness: its imports, its hooks and its settings.

For Claude Code, a project's `CLAUDE.md` imports `AGENTS.md`, `CONVENTIONS.md` where it keeps the
harness's conventions, and its own AGENTS.md, which `tools/claude-md.sh` writes, its
`.claude/settings.json` runs the command guards and the file checks as hooks, the shared ones from
the mount, which `tools/settings.sh` writes from the headers of the scripts that declare them, and its
`.claude/rules/`, `.claude/skills/` and `.claude/agents/` link to the rules, skills and agents of both, which
`tools/checks/unlinked.sh --write` makes; nothing there holds logic of its own. A project that mounts the
harness through a layer takes all three from what it, the layer and the harness declare, by the same
commands. The harness's own checkout tracks links in place of a project's links and of its import of
`CONVENTIONS.md`, so that a clone loads what the harness gains with no step: `.claude/agents` to its agents,
`.claude/commands` to its skills, `.claude/rules/harness-clone` to its rules and `.claude/AGENTS.md` to
`CONVENTIONS.md`. A
project that mounts the harness loads nothing through them: Claude Code reads no `.claude/agents`,
`.claude/commands` or `.claude/AGENTS.md` of a directory below the one a session starts in (it would read a
`.claude/skills` or a `CLAUDE.md`, so the checkout tracks neither), and the project's settings exclude
`harness-clone`, which it would read too (`tools/settings.sh`).

Those files, and an untracked `settings.local.json` beside them, bind every session opened on the checkout
rather than the one that wrote them: a `permissions.deny` added there to sandbox one session's agents denies
another session's commands, with no hook error to point at the cause. A sandbox belongs in an agent
definition, or in a session started with its own permission mode. The checkout sessions start in is what every
session and every agent it launches loads, so it follows master, as the header of `checkout-behind.sh` says.

A session is addressed by its `--name` or its `/rename`, and one on another machine is listed over Remote
Control alone, which `remoteControlAtStartup` turns on as a process starts.

## The local gate

`tools/checks/local-gate.sh` runs on a machine the form checks and the suites over a pull request of this
repository, from the checkout of the harness that holds the change, against the base it
merges into:

    bash tools/checks/local-gate.sh origin/master

It merges the base into the head, as the workflow runs the merge of the two, in a worktree it makes and drops, and
there, in an environment of its own, since a session exports variables the guards read, `HARNESS_JUDGED` among
them, it runs `pre-commit` over the change staged against the base, `wired.sh`, the cases of the files the change
touches, `commands-test.sh`, `gh-auth-test.sh`, `secret-read-guard-test.sh`, `usage-cases.sh` and
`decisions-render-cases.sh`, and then those cases again from a project that mounts the merge. A script another one
sources, as `commands.sh`,
runs every case; any other with a cases file of its name, that file and its fixture run those cases, and one with
none the cases that name it or whose fixture does. A document, a workflow or a settings file runs none. What the
change breaks in the cases of a script it does not touch, a run of `cases.sh` with no file names. `cases.sh` runs the cases in parts, as many at once as the machine has processors.

A run that passes prints one line,

    local-gate: passed at <head>: cases <n> of <n>

and one that fails prints what failed and no such line; a tree with something uncommitted is not run. One
that runs every case took from 15 minutes to an hour on a machine of six processors that
other sessions load, as its load went. No merge asks for it where the `Checks` workflow runs.

Of what the workflow runs it leaves out the install of `gawk` and `jq`, which the machine carries; the leak gate's
own step, since `pre-commit` runs `machine-leak.sh` over the same files; the warning of a pending fixup, since
`merge-guard.sh` refuses the merge of one; and `advisory.sh`, whose annotations fail nothing and which a review's
packet carries.

## The Checks workflow

The steps of `.github/workflows/checks.yml` every project that mounts the harness repeated are
`.github/actions/checks/action.yml`, a composite action that runs from the root of the checkout: it
installs `gawk` and `jq`, stages a pull request's diff and runs `machine-leak.sh` over it, over the tracked
files of a push, then the project's own `tools/checks/pre-commit` where it keeps one and the mount's where
it keeps none, `fixups.sh`, `wired.sh`, `cases.sh` and `advisory.sh`, each from the mount the action sits in,
so a step the harness adds reaches a project with the bump of the mount, as a hook does through
`tools/settings.sh` (luainkernel/harness#550). A project's workflow checks itself out with its submodules,
since nothing of the mount exists before that step, installs what its own checks need and calls
`uses: ./<mount>/.github/actions/checks`, a path of its checkout, which keeps the one pin the bump of the mount
moves where a reusable workflow, `luainkernel/harness/...@<tag>`, would add a second; the steps that are the
project's own, a check of its own tree, follow. The harness's own workflow calls it as `./.github/actions/checks`
with `cases: 'false'`, so no pull request, bump or patch release of the harness waits for a run of its suites: the
session runs `cases.sh` over the cases file of the guard it changes. A minor or a major release waits for them all,
which `release.yml` runs on the push of its tag (the release skill). `gh_proved` lists the action beside the
`Checks` workflow, since a change to it is a change to the run of `wired.sh` that a change to the settings merges on.
