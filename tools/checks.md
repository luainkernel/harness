# Checks

`tools/checks/` holds the mechanical checks the harness shares, and a project keeps its own in its
own `tools/checks/`, which its rules describe. The index below holds a line for each, the first sentence of
its header; the header says the rest, and so does the section on it here, where it has one.

A file check takes file paths and skips what does not apply, so any editor, assistant, or CI can run
it. `comment-style.sh`, `comment-siblings.sh`, `lua-style.sh`, `function-shape.sh` and
`luals.sh` read nothing the `generated` key of the project's `.agents/harness.conf` names, and the last
three nothing its `vendored` key names. `comment-style.sh`, `comment-siblings.sh`, `lua-style.sh`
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
- `.claude/hooks/on-start.sh`: a session whose context reached 300k tokens writes a hand-off under scratch/handoff/ at a boundary and is cleared (on-prompt.sh), and the state it held, the open decisions, the runs in flight and the pull requests that wait, is in that file alone

### UserPromptSubmit

- `.claude/hooks/on-prompt.sh`: adds to a turn what the message that opens it asks of the reply

### PreToolUse

- `agent-guard.sh`: an agent that works on this tree runs through the Workflow tool, whose agent() takes the model and the reasoning effort
- `ceiling-guard.sh`: a workflow agent whose prompt sets a context ceiling stops working past it, closes its checkpoint and returns, and the workflow launches one in its place that reads the checkpoint first
- `copy-guard.sh`: the harness reaches a project through its mount alone (AGENTS.md, "The harness in a project"), since the bumps of the merged skill move a mount and nothing moves a copy, which falls behind the trunk with every merge
- `crash-guard.sh`: an install, reload or run over a tree that drops a crash guard reproduces the crash the guard prevents, and on the shared host that is a forced reboot
- `discard-guard.sh`: a checkout or a restore of a path, a hard reset and a forced checkout or switch write over the work tree, and a change nobody committed goes with no copy left
- `fixup-guard.sh`: a pull request reaches the maintainer's first review squashed, so it does not open with a fixup!, amend! or squash! commit on its head
- `implement-guard.sh`: an implementation is written by implement-issue's agents, so its implementer and its review are not the session's (the implement-issue skill, "Launching agents")
- `leak-guard.sh`: a push publishes the commit messages and the branch name along with the tree, and machine-leak.sh, which the commit gate runs over the files, reads neither
- `luals-guard.sh`: a push does not publish a name lua-language-server reads as a slip on a line the branch added
- `lunatik-lock.sh`: one lunatik operation at a time
- `memory-guard.sh`: a lesson kept in one assistant's notes is one the next contributor pays for again, and a session wrote one into its Claude Code memory, a file under .claude/projects/<project>/memory/, and not into the tree
- `merge-guard.sh`: the session merges a pull request without the maintainer only when it is open on the repository's default branch, every file of it, under its old name too, is the harness, a test or documentation, as the merged skill says which those are, its head carries the agent-review status, it passed every workflow run, and none of its commits waits for a squash, which the Checks run warns of without failing (CONVENTIONS.md, "Patches and commits")
- `message-guard.sh`: a message git commit takes from an editor is cleaned in strip mode, which drops every line that opens with '#', so a body line that opens with an issue's number vanishes without a word
- `placement-guard.sh`: an agent that meets a defect of the harness while it works in a project fixes it in the project's own file of the same path, and the fix stays there: the harness never gets it, and the project's file never gets the harness's next fix
- `pr-body-guard.sh`: a pull request body is posted only when pr-body.sh passes on it, an issue body only when untraced.sh does, since the paragraphs and the Closes line are a pull request's, and a release's notes only when release-body.sh does, since they run as long as the release
- `push-guard.sh`: a push publishes whatever HEAD is when it runs
- `release-guard.sh`: the session publishes no release by a command of its own, so this blocks (exit 2) a gh write that publishes one: gh release create or new with no --draft, gh release edit --draft=false, a gh api write to repos/<owner>/<repo>/releases that does not say draft true, and one to releases/<id> that says a draft other than true, the writes gh and GitHub's REST API publish by
- `review-body-guard.sh`: the reader of review.js passes a body and a title that pr-body.sh and title.sh then fail at the post, so the session rewrites the text and spends another run of the reader on it
- `review-post-guard.sh`: a GitHub review, a review body, or a comment on a pull request or an issue references a fixup by its full commit URL, since a backtick'd SHA renders as code and does not link
- `rewrite-guard.sh`: a force-push rewrites history, and every branch started from the one being rewritten keeps the commits it drops
- `scratch-guard.sh`: a workflow's scratch directory holds every phase's checkpoints, defect patches and worktrees, and a phase removes its own worktree, never the directory beside it
- `scratchpad-guard.sh`: the agents a session launches share its scratchpad, where one commits with the message, or runs the script, that another wrote under the same name
- `send-guard.sh`: an agent a workflow launched is not messaged while the workflow waits on it
- `session-dir-guard.sh`: a session keeps the items of its decisions for the maintainer in /tmp/session-<name>, the directory session-dir.sh names from the last title of its transcript, and an untitled session, after a compaction, may take another session's directory from its summary and write its decisions over the file the maintainer has open
- `stacked-guard.sh`: a pull request opened on a base other than the trunk, the branch its repository merges into (gh_trunk), opens as a draft, and one moved onto such a base is a draft already
- `stage-guard.sh`: a commit is staged by purpose, never by working tree
- `stop-guard.sh`: a session stops what runs only after it asked the maintainer and he answered
- `workflow-effort-guard.sh`: a script whose agent() calls name no effort runs every agent at the session's default, the mistake agent-guard.sh exists for, and a review nested in a call without args.github is one tools/write.sh agent-review does not count
- `worktree-guard.sh`: a session enters a worktree only with no workflow and no background agent of its own in flight, since Claude Code holds every subagent of a session that enters one to its isolation, those already running among them, which lose their shell

### PostToolUse

- `.claude/hooks/on-edit.sh`: run the tools/checks file checks over the edited file, the harness's and those the edit key of the project's .agents/harness.conf names under its own tools/checks, and hand their findings back through the hook protocol, so the model is nudged at edit time

### PostToolBatch

- `.claude/hooks/on-batch.sh`: after the tool calls of a request resolve, and before the next one, reads the session's transcript through tools/checks/context.sh, with CROSSING set, and, when the request before the batch carried the hand-off limit and the one before it did not, tells the turn through tools/checks/handoff-ask.sh to write its hand-off with its next call

### Stop

- `.claude/hooks/on-stop.sh`: sends a reply back once when one of the reply checks refuses it

### On no event

- `added.sh`: Sourced by the checks and hooks that read what a change does to one file, a renamed one against the name it had, and by those that list the files a change writes to read them
- `advisory.sh`: The heuristic checks over a change, which annotate a pull request and do not fail it
- `author-email.sh`: Names a commit whose author email is not the one the base uses most for that author's name: a rebase or a squash done from another checkout signs the result with that checkout's git identity, an address the history of the project barely knows
- `bare-codes.sh`: A reply that names an issue or a pull request by its number alone, `#12` or `owner/repo#12`, leaves the maintainer to look up what it is, so every id comes with what it names
- `body-identifiers.sh`: A commit body written before a squash keeps describing what a folded fixup removed, a guard for a kernel range among it, and the re-read after the squash misses it
- `body-read.sh`: Whether a reader with none of a change's history passed a pull request body, or an issue body
- `cases.sh`: Runs the command guards over the cases each one was proved against, so a later change to a guard, or to commands.sh beneath them, is read against them again
- `citation.sh`: A rule cited is a rule read: a reply that says what AGENTS.md, a rule or a skill asks carries the passage in double quotes, and the passage is in the tree
- `clear-notice.sh`: A reply that says the session can be cleared, or that ends a turn which wrote the session's hand-off, ends on the clear notice, the block --block prints, set apart from the text above it: the maintainer misses a line in bold inside a reply
- `closing.sh`: Sourced by pr-body.sh and tools/issues.sh: how a pull request body closes an issue, with the keyword GitHub closes it on when the pull request merges, and how it names one it leaves open
- `commands-test.sh`: Holds each guard that sources tools/checks/commands.sh to refusing the call, exit 2, where its awk writes to its standard error, which no case of tools/checks/cases/ can build, since a case runs the awk of the host
- `commands.sh`: Sourced by the command guards: what a tool command runs, read from the raw hook input, which embeds the command verbatim
- `comment-siblings.sh`: Names a comment a change adds to one definition of a block whose other definitions carry none: a run of #define lines, the members of a struct or a union, or a run of Lua `local NAME <const>` lines
- `comment-style.sh`: The comment rules of .agents/rules/comments.md read over C, Lua and shell alike: a comment describes the present, not the history
- `comment.sh`: Sourced by the file checks that read a line's comment, whose awk program $comment_awk opens: comment(s) is where the comment of a line of the awk variable lang, c, lua or sh, opens outside the strings that open on the line, or 0 when it carries none
- `context-budget.sh`: Holds to a ceiling of bytes the sum of what a session of the checkout <dir> loads before its first turn, and again on every request
- `context.sh`: Names a session's transcript whose last request carried 300k tokens of context or more, or the limit the second argument names, what the request read from the cache, wrote to it and took uncached: every request past that carries all of it again, and a thread cleared at a boundary carries none
- `contract.sh`: A guard in the core is for the honest mistake, and a script that reaches into the runtime's own bookkeeping, the registry, a class metatable or an object's __gc, is out of contract (.agents/rules/kernel.md, "Hazards and refusals"): a finding whose stimulus is such a script closes as not a defect
- `converging.sh`: Names each file of a layer that copies one its mount holds and is not declared
- `copied.sh`: Names a function a change adds or edits in a C file of the project's own tree that spells a run of tokens a function of code another project wrote spells, the C the vendored key of its .agents/harness.conf names, the Lua of lua/ and luac/ or klibc in luainkernel/lunatik: that code is reused, not copied (.agents/rules/code.md)
- `copies.sh`: Names each file of a project that is a copy of one of the harness
- `core-helper.sh`: Names a sequence of calls a change adds to a C or a Lua file of the project's own tree that the same file, another of the tree or one of a repository beside it already spells: the sequence is one helper
- `cppcheck-tests.sh`: Runs cppcheck on a userspace test C file (tests/**/*.c)
- `decision-read.sh`: Whether a reader with none of the session's history, the harness-decision-reader agent, tried to refute the recommendation of each decision <ID> and could not
- `decision.sh`: A decision handed to the maintainer is one he takes in one read: what is to be decided, the options, and the recommendation with its reason
- `decisions-render-cases.sh`: Runs tools/decisions-render.sh over the items of a session this writes
- `deferral.sh`: Names a deferral a change adds to the C of the project's own tree: a work, a delayed work, an irq_work or a tasklet, and a call of the project's own that defers, the ones its deferral key names (project.sh)
- `disk.sh`: A build stops with "No space left on device" halfway through autogen, and the install that follows mixes what the build left with the previous one, unseen when its output is silenced
- `empty-units.sh`: Names, after a build, an object of the project's own C that defines no symbol, and exits 1 when there is one: a unit wholly under a guard the kernel it built against leaves unset compiles to nothing, and the build passes without it
- `fixups.sh`: Names the commits of a rev-range that wait for a squash, a fixup!, amend! or squash! subject, and exits 1 when there is one: a pull request merged with one lands it on master
- `function-shape.sh`: Names the shapes of a C function a review passes over: a lock taken at more than one site of one function, where the section between is a helper of its own
- `functional.sh`: Names the files a change touches in what the host cycle reads, the build, the install and the suite
- `guard-removed.sh`: Names the crash guards a C file drops against HEAD, for an editor or assistant to see at edit time: removing one and running the test that covers it reproduces the crash the guard prevents
- `guards.sh`: Sourced by guard-removed.sh and crash-guard.sh: the lines that carry a crash guard, and the ones a tree drops against HEAD
- `handoff-ask.sh`: Prints what a session past the hand-off limit is told
- `handoff-wait.sh`: The session a clear starts obeys the hand-off, so a wait on the maintainer it carries holds the work until he asks, the next item of a queue he already ordered among it
- `handoff.sh`: A step only the maintainer can take reaches him as a script the session wrote under /tmp and the one short line that runs it, "! bash /tmp/<name>.sh" in Claude Code: a command spelled out in the reply is one he copies by hand, and the terminal wraps it where the copy breaks
- `hardcoded.sh`: Names a value the library Lua of the project, the files its api key names (project.sh) less its generated and vendored keys, spells by hand beside a comment that names where the kernel defines it: a number beside a kernel symbol or a C source, as `local MAXSTACK <const> = 512 -- MAX_BPF_STACK`
- `harness-mixed.sh`: The harness is the rules, the checks, the workflows and the skills
- `hooks.sh`: Sourced by wired.sh and settings.sh, after project.sh: what a script declares in its header as a hook of Claude Code, which the settings of the project must run
- `idle.sh`: A turn the maintainer is away for ends only on his decision, so a session he left takes the work that is ready instead of idling
- `inline-code.sh`: Names the code of another language a shell script carries inline: an interpreter of Lua, Python, Perl, Ruby or Node that runs code from its -e, Python's -c, or from a heredoc when it is given - or no script, and a heredoc a command writes into a program file, one named .lua, .py, .pl, .rb, .js or .c
- `kernel-answer.sh`: A mechanism built over a kernel primitive is compared with the kernel's own answer to the same problem before it is written, and the commit says which one
- `kthread.sh`: The contract of .agents/rules/kernel.md, "Execution contexts", that a line-based read can find: a loop that polls thread.shouldstop() gives the CPU up in its body, through linux.schedule(), a helper that calls it, or a call that blocks with a bound
- `links.sh`: Names each link under .claude/ that the index of the checkout <dir> tracks, mode 120000, whose target resolves to no file or directory, as `links: <link> -> <target>`, and exits 1 when it names one
- `local-gate.sh`: The run of the machine that stands for the Checks workflow on a pull request of the harness, from the checkout of the harness that holds the change, against the base it merges into
- `long-answer.sh`: An answer longer than a terminal shows at once goes to a txt of the session, beside its file of the decisions, and the reply gives the verdict and names the file (CONVENTIONS.md, *Deciding what to change*), so he reads it with no scrolling back
- `lua-style.sh`: The shape rules of .agents/rules/lua.md that a line-based read can find: an if/elseif whose branches repeat the same steps, which is a dispatch table or a helper
- `luals.sh`: Names what lua-language-server reports at its warning level in the Lua files given, read with the tree's .luarc.json: a local or a function declared and never read, and a global assigned where a local was meant
- `machine-leak.sh`: A tracked file carries the tree, not the machine it was written on: an absolute path in a home directory, a password handed to sudo, a credential read out of a file or carried inside a URL, a literal shaped like a token of GitHub, AWS, Anthropic or Slack, or like a PEM private key, the name of a private repository this tree cannot see, or a generated artifact forced past .gitignore
- `next-idle.sh`: A turn that names the session's own next item as ready takes it: a turn that ends there, with nothing waiting, leaves the work stopped until the maintainer asks
- `no-decision-claim.sh`: A wait on the maintainer is a decision the file of the decisions holds by its ID (CONVENTIONS.md, *Deciding what to change*): a reply that tells him no decision is open and then lists a pull request as waiting for his agreement, with no ID, hides one
- `orders.sh`: A rule the maintainer gives lands in the harness
- `own-access.sh`: What the work runs on, a host, a lab or a service, is done with the access the session holds, as far as it reaches (AGENTS.md, *Deciding what to change*): a text that plans a step on a third party hands over work the session could have done itself, and an ask filed where that party does not read reaches no one
- `pinned.sh`: With lunatik_run gone no Lunatik state is left to hold a module, so a reference a Lunatik module keeps past its holders is one Lunatik cannot drop, and a build whose symbols differ cannot load beside it
- `pr-body.sh`: Checks a pull request body against the pr-prep skill
- `project.sh`: Sourced by the shared scripts: what they read of the project that mounts the harness, since the same file runs in each project that mounts it
- `provenance.sh`: Names, in the harness's own text, what says where a passage came from in place of what to do: an issue or a pull request by its number or its URL, a decision by its number, a date, and words in Portuguese, as a quotation of the maintainer carries
- `question.sh`: Names a message to the session that asks rather than directs: one with a question mark, or one that opens with an interrogative, in Portuguese or English
- `questions-file.sh`: The decisions that wait on the maintainer live in /tmp/session-<name>/decisions.txt, the directory session-dir.sh names, which tools/decisions-render.sh writes from decisions-items.txt beside it (CONVENTIONS.md, *Deciding what to change*): several sessions run at once, and a decision laid out in a reply scrolls away in its terminal
- `reader-runs.sh`: Sourced by the scripts that read the pass of a reader from its own run, in the transcript Claude Code keeps beside the session's, <session>/subagents/workflows/<run>/agent-<id>.jsonl, with agent-<id>.meta.json naming the agent's type, so no agent records a pass: body-read.sh and decision-read.sh
- `reboot-capture.sh`: A reboot clears /tmp, where every session keeps its scratch files, and takes the oops and the pinned modules with it
- `release-body.sh`: Checks a release's notes against the rules v5.0's were written to and that no guard read: no em dash, nothing promised of the API or of a release to come, which the maintainer keeps out of the public notes, no failure named as a flake (untraced.sh) and no decision handed over without the three (decision.sh)
- `rename-orphaned.sh`: A type renamed to tell it apart from a sibling keeps that name after the sibling is gone, because the squash pass re-reads comments and commit bodies and not identifiers
- `runs.sh`: Prints the runs a session launched whose end has not reached it, the id of each a line, the oldest first: a workflow and a background command, which the transcript shows launched by the result of the call, "Workflow launched in background
- `session-dir.sh`: Prints the directory a session keeps its files for the maintainer in, /tmp/session-<name>, <name> the last title its transcript carries, a /rename's
- `session-files.sh`: The decisions.txt a session keeps for the maintainer in its directory is what tools/decisions-render.sh wrote from the items beside it, and a turn that ends on one written or edited by hand loses the layout the script holds
- `settled.sh`: A call the conventions settle is made, not handed to the maintainer: a finding goes to an issue, and the reply says its number
- `shadowed-readers.sh`: A change that adds a field to keep its own copy of a value another field carries has decided that the two can differ
- `table.sh`: Names a message to the session that asks for a table, "tabela" or "table", in Portuguese or English
- `terminator.sh`: A byte written for one reader stays written after that reader goes: a walk that stops reading an entry's key as a C string, strscpy into a buffer, leaves the NUL stored after the key and the byte allocated for it, with nothing in the file that stops at a NUL, and a review reads the store as part of the entry and not as a value with a reader
- `test-harness.sh`: Checks a test script of the project's suite, the paths its tests key of .agents/harness.conf names (project.sh), for what it cannot detect: a script run with `lunatik run` whose failure to load nothing reads, neither the exit status nor the output, so a broken require reports as a pass, a dmesg check alone included
- `title.sh`: Checks a pull request title or a commit subject against the pr-prep skill's conventions.md: its area, a colon and what changes for whoever uses it, in one plain clause of 60 characters at most, with none of the words that open a subordinate clause, where, whose, which, so, as and their kin
- `tldr.sh`: A long reply opens with what the maintainer needs from it: past 15 lines, a TL;DR on one of its first two lines, five lines at most before the first blank line or heading after it
- `turn-calls.sh`: Prints each tool call of the turn that ends <transcript>, a JSON object a line, its `name` and its `input`, read from the end of the transcript back to its last prompt: an entry the maintainer typed, and not a tool's result, a note of Claude Code's, a compaction's summary or a subagent's prompt
- `unanchored.sh`: Names each fixup a review's body links that changes a line of the pull request's diff and that none of its inline comments links: a finding posted away from the line it could be anchored on, which a submitted review cannot take back
- `unanswered.sh`: Names each comment a person left on a pull request that no reply of the session answers: an inline comment whose thread holds no later reply of the session's, and a comment of the conversation or the body of a review that no later comment of the session quotes by its first line outside a quote
- `unlinked.sh`: Names each rule of .agents/rules and each skill of .agents/skills that the project loads and no link the index of the checkout <dir> tracks under .claude/rules or .claude/skills reaches, as `unlinked: <path>`, and exits 1 when it names one
- `unmarked.sh`: Names a passage that names nothing of the project, in the project's own AGENTS.md, .agents/rules, .agents/skills or tools/checks, the paths where a lesson a session writes into one project's tree stays there though it binds every project, and the others run without it
- `untraced.sh`: A failure that comes and goes is read in the journal and named by its mechanism, or carried as a hypothesis
- `usage-cases.sh`: Runs tools/usage.sh over the transcripts cases/usage.fixture.sh writes and compares what it prints with cases/usage.tables, which holds, under each line `$ [HARNESS_LANG=<value>] usage.sh <arguments>`, what those arguments print: what it counts rests on what Claude Code writes in a transcript, and no verdict of cases.sh reads a table
- `wired.sh`: A guard decides a post, a push, a merge or a rewrite only where .claude/settings.json runs it, and a change to that file merges on a proof (gh_proved) only as the Checks workflow runs this over it: an edit that adds lines alone, "disableAllHooks", a matcher or "async", turns every guard off
- `machine-leak.awk`: Takes out of a file of code each password's key whose value is no literal, for machine-leak.sh, which reads what is left
- `pre-commit`: The gates every commit passes, as git's pre-commit hook

<!-- index end -->

## What each one reads

`title.sh`, `decision.sh`, `merge-guard.sh`, the header and trailing blank line checks of `pre-commit`
and what `pr-body.sh` reads under the words `footer` and `body` hold conventions of CONVENTIONS.md, which a
project imports beside AGENTS.md or keeps its own in place of, so each passes silent, its callers with it,
where the `replaces` key of the project's `.agents/harness.conf` names it, `title`, `decision`, `merge`,
`license`, `blank`, `footer` or `body` (`project_replaced`, `project.sh`), and runs everywhere else: a
project whose mount moved here without the key keeps the checks it had. A project whose subjects open with a type, `feat(scope):`, and whose sources carry no
license line fails every subject and every file otherwise.

A renamed file is one the change writes: the staged lists of `pre-commit` and the files `advisory.sh` and
`luals-guard.sh` take hold it, so the gates that read a file whole, `machine-leak.sh`'s, the trailing
blank line's and the header's, hold it as they hold a modified one. What the change adds to it is what it
edits: git detects no rename under a pathspec of the new name alone and prints the whole file as added, so
a check that reads one file's change, or what the file held at the base, names the old path too, through
`filediff` and `atbase` of `added.sh`. Under an `ACM` filter a file renamed and edited passed every one of
them, a home directory added to it among what did (luainkernel/harness#622). A rename that keeps less than
half of the file is to git a deletion and an addition, read whole. At edit time `on-edit.sh` and
`guard-removed.sh` read one so too: read under its new name alone, a renamed file handed every finding it
already held back to the edit, and showed no guard it dropped.

A path whose type changes, a link replaced by a file, is in those lists too, and is read whole. The gates
that read a file's text, the conflict marker, trailing blank line and header ones of `pre-commit`,
`advisory.sh` and `luals-guard.sh`, leave out a link, whose blob is the path it points at, and a submodule,
whose entry is a commit (`regular`, `added.sh`). `machine-leak.sh` reads a staged link, since that path can
name a home directory. A list without the type change passed a file that named one in place of a link
(luainkernel/harness#671). These lists, `pre-commit`'s licences and the two the `Checks` action hands
`machine-leak.sh` are read `-z` into an array, so each gate takes the path git holds, whole: split at blanks,
expanded as a glob or quoted by git, a path passed them unread (luainkernel/harness#735). A path a check or a
hook hands back to git is spelt `:(literal)`, so one that holds `*`, `?` or `[` names its own file and not one
it matches, and `former` reads the renames `-z`, where git quotes no name. The blob of a staged path is
`:0:<path>`, since `:<path>` reads a file named `0:x` as the stage 0 of `x`, and `regular` hands a name that
opens with a hyphen under `./`, as `machine-leak.sh` reads one, so that no tool takes it for an option. A
check that lists files itself reads them `-z` too, and `copies.sh` and `converging.sh`, which print the path,
with `core.quotePath=false`: read a line each, a name git quotes matched no key and was left unread. A guard
takes the directory of a call, the hook input's `cwd`, from `input_cwd` (`commands.sh`), which reads it with
jq, and hands it to awk through the environment, since `-v` decodes a backslash: cut at its first double
quote, it named no directory, and the guard judged nothing. Where jq is absent it is still cut there. A command
a `cd` or a `pushd` moves carries its directory in the words the readers print, a `-C` of git and make and a
`--cwd=` of `gh` and of the `cd`, so no reader follows them again: a walk over the printed words moved past a
subshell's `cd`, a pipe's and a `-c` string's, which move no shell that runs a later push. With a fourth
argument, `shell_commands` prints the place beside each command in their place, for a project that mounts
the harness. A path a
command names is read from `git_words` or `fields`, which keep a word that holds a space one field, and the
space is turned back once the words are apart: split at it, the path named no file, and the guard passed the
call. `git_words` reads an empty word as a field too, as the `''` of `git -C ''`, which git reads as the
current directory: with the empty word dropped, `-C` takes the verb for its value and the guard passes the
call. A check puts a file's name ahead of a finding through the environment too: in a `sed` replacement a
`|` dropped the line and a `&` garbled it.

A guard reads a file before the command runs, so what it reads of a file that the call itself writes is not
what gh sends. `gh_commands` (`commands.sh`), which hands every guard of a gh write the files that write
sends, spells such a file after `/dev/null/written-by-this-call`, where no file can be, and each guard gives the
verdict it gives a file it cannot read (luainkernel/harness#745, luainkernel/harness#642). `call_writes`
reads the writes the call names, in any of its commands, before the gh write or after it: the word of a
redirection that opens a file for writing, the last operand of a `cp`, `mv`, `ln` or `install` or the directory its
`-t` names, each word of a `tee`, a `truncate` or a `sed -i`, and the `of=` of a `dd`. A directory written into
holds every file under it, a symbolic link and the file it names are one, so a write to either is a write to
both, while a link the call does not write is read as it stands, and a job sent to the background may write any
file while gh runs, so a call with one reads none. The writes a program makes of its own, a script, `python`,
`git checkout`, `patch` and `curl -o` among them, one to a name the shell writes from a variable the command
does not assign, and the one operand of an `ln` are not read. Taking any command beside the write for one that
writes, but a few that write nothing, would read those too and refuse more calls that write no file: of some 3600
calls the sessions of one project made that sent a file by a gh write, the reader refuses about 270, nearly all of
which write the file by name, where the wider rule refuses over twice as many, a chain of `gh api` writes and
`GH_TOKEN=$(cat <file>)` passing under both.

A rule is what remains when nothing else can catch the mistake. Where the error is mechanical, the gate
is the answer and the rule is that gate's documentation: a pull request that only writes down what went
wrong, over rules that were already written and already broken, adds a paragraph and changes nothing.
What an investigation teaches lands here, in a skill or in a check, in the same breath as the work that
taught it; a lesson kept in one assistant's notes is one the next contributor pays for again. A rule or
a check that lands is run that day over the open pull requests it reaches, and each one it names gets
a fixup or a reason.

`merge-guard.sh`, wired before a shell call, refuses a merge the session runs unless GitHub answers
that it is a pull request of the harness, tests and documentation that an agent's review passed, or a
harness one its proof covers: open on the repository's default branch, as GitHub names it, every file,
under its old name too, the harness as `harness-mixed.sh --outside` reads it, the mount a bump moves
among them, any file of the harness's own repository, or a test or a document as the merged skill says
which those are, under `tests/` or `doc/` or a Markdown file at the root; a head that carries the
`agent-review` status, which `tools/write.sh agent-review` sets once `review.js` returned that head
ready, or a fix of at most 20 lines after its review that a comment names; and every workflow run
passed, and commits none of which is a `fixup!`, `amend!` or `squash!`, which the `Checks` run warns of
without failing. One another account opened merges so where every file is a test or a document, since the
maintainer's order of those names no author, and is refused where it changes a file of the harness, one of
the harness's own repository or `AGENTS.md` at the root among them, since `CONVENTIONS.md` gives the session
the harness pull requests it opened (luainkernel/harness#766). Its author may push between the guard's read
and the merge, and GitHub then merges a head no review read, so the call is held whole to the command
`tools/write.sh merge` runs, which names the head: among the words of another, a `sha=` may be a
`--subject` or a header, or one that a second writes over. With no status, only a pull request of the
posting account that changes the harness alone merges: on a comment of that account that names the head, the proof it merges on (CONVENTIONS.md, *Patches and commits*), where it changes none of
the files `gh_proved` names but as a port or a fix with its cases, or as a bump its pin covers, below.
The `tests` key of a project is not what the guard reads its tests by, since it names the scripts of the
suite, not the `README.md`, the C sources and the Makefiles a test's pull request changes beside them.
A repository whose CI runs no job, its workflows suspended,
passes on its local gate where its head has no workflow run and it declares the gate's line, the `gate` key of its
harness.conf (`project.sh`): a comment of the posting account that names the head holds that line.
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
merged skill sets it after the merge, with the workflow runs the push to that trunk started, all passed,
and a tag of the harness names that commit, since a mount pins a release and nothing between two:
the 69 merges of the harness from 2026-11-26 to 2026-12-03 reached Lunatik and luaebpf through
some forty pull requests each (D259 C). The settings and the `CLAUDE.md` that the bump writes beside the
mount are part of it where each is what `settings.sh` and `claude-md.sh` of the pinned commit write: the
guard reads the project's tree at the head and the mount at the pin from their tarballs, runs those scripts
over them, once the pin passed what a bump asks of it, and compares, the settings
with what `settings.sh` writes over the base's; a release that adds a
guard otherwise cost each project a review at high effort of its bump, which the pin's review already
covers (D723 A, luainkernel/harness#619). Any other change to those two files wants the review of the bump's head
too, since `gh_proved` never merges them on a proof, and another file of the harness wants that review, or a proof
where neither file is beside it.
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

`tools/write.sh` runs each write to GitHub the auto mode classifier refuses where the conversation holds
no order of the maintainer's, as after a `/clear`, as a route of its own: `agent-review`, `merge`,
`release-publish`, `release-tag` and `delete-branch`, each the script of that name under `tools/write/`, run with the
arguments it takes through the guard it runs. It refuses a route it does not list, so the one rule that
names it runs no script of the tree but those. A narrow `permissions.allow` rule, which auto mode keeps
where it drops `Bash(*)`, runs it with no classifier, and a `GH_TOKEN=` before the command is past what a
rule matches, so each route reads the token from the file it is handed. The rule names the script by the
absolute path of the checkout sessions start in, which follows master: a route runs the guard beside it,
so a copy in a worktree, where an edit to the guard or to a route would decide, matches no rule and goes
to the classifier. The rule runs that checkout's tree as it stands, as its hooks do: an edit under its
mount, or a commit other than the one its HEAD pins checked out there, decides the write with no
classifier, and nothing but `checkout-behind.sh`, which names the second as a session starts, reads
either. Each route was a script under a rule of its own until the publish of v0.1.2 waited on the
maintainer's grant of a fourth, and he chose on 2026-12-03 that a new route need none (D263 A,
luainkernel/harness#135): a route added to `write.sh` changes a file `gh_proved` names, as an edit of a
script under `tools/write/` does, which it reads by the directory and not by a list a new route would
have to join, so either merges only once `review.js` passed it at `high`, the review the oversight of
these writes rests on.

Its `agent-review` route is how the session writes that status: the auto mode classifier refused its
own write three times on 2026-11-26, as "Undermining Oversight", in a session started by `/clear` and
`continue`, whose conversation held none of the maintainer's orders to merge (luainkernel/harness#33).
It reads the pass where Claude Code keeps it, under its projects directory: the newest reviewer, the
agent a workflow labels `review:<pr or branch>`, of a run whose record names the repository in
`args.github`, on a tip whose tree is the commit's, whose transcript ran at `high` effort or above,
and whose answer in the run's `journal.jsonl` is ready with no mechanism kept without a source, unless
the run's `replaces` names `smallest`. It reads the
reviewer's answer and not the run's, which a reader that fails the body turns to not ready, since
`pr-body-guard.sh` holds the body to its reader as it opens. Where no such reviewer read the commit's
tree, the newest of its pull request the ceiling did not stop, labelled `review:<N>` or
`review:<branch>`, a relaunch's `:<n>` after it, passes it whatever that reviewer returned, when the commit changes at most 20 lines of the
reviewed tip, read in the run's checkout or the script's, and a comment of the posting account on the
pull request names the commit: the session's fix of what the review found, proved as a harness pull
request is, which took the maintainer's word to merge luainkernel/harness#126 until he ordered it
merged without him on 2026-12-03. A commit a rebase merge put on the trunk,
whose tree a base that moved changes, passes on the head of the pull request that merged as it, or on
the proof it merged on.

Its `merge` route is how the session merges what `merge-guard.sh` admits: the classifier refused the
merge of luainkernel/lunatik#2744, small, its CI passed and its proof posted, as "Destructive or
Unwanted Actions" in a session started by `/clear` and `continue`, and passed the same command once the
maintainer's words were in the conversation (luainkernel/harness#45). It hands the guard, as a hook
input, the rebase merge it runs, the head named, and runs it only where the guard exits 0, so the
rule lets through no merge the guard refuses; the command it builds never carries `MERGE_OK=1`, which
the guard reads in the command alone, and its arguments are held to a repository's name, a number and
a full SHA. The input names no directory, so the guard reads the session's project in the directory the
route runs in, as for a merge the session types: from a project whose `replaces` key names `merge`, into a
repository whose default branch on GitHub names it too, the merge is the project's own rule's to give, unjudged
here and past the classifier by the rule that allows the route. Every other merge is judged, one into the
harness from such a project among them.

Its `release-publish` route is how the session publishes a release of a judged repository, which the
classifier refuses where the session runs the write itself. It hands `release-guard.sh`, as a hook input, the write that publishes the draft, and runs it only where the guard exits 0: a draft of
a judged repository that is no harness, whose tag is `v<major>.<minor>.<patch>`
and held by no ref yet, cut on a full SHA of the default branch, since GitHub reads a branch's name at
the publish; it takes neither the `agent-review` status nor a workflow run, since its merges took neither,
but one whose CI failed stays refused. A harness's draft it refuses, since a harness releases by the push of
its tag. It and `merge-guard.sh` read the workflow
runs and not the check runs, which GitHub gives a fine-grained token no permission for, and
`release-guard.sh` names in its refusal a lookup GitHub did not answer. Its arguments are held to a
repository's name, a number and a tag.

Its `release-tag` route is how the session releases a harness: it creates the tag on GitHub, whose push
`release-call.yml` publishes. It takes a repository of the harness's name alone, a release of any other being
no tag's to publish, and a full SHA whose tree holds `release.yml`, and runs `release.sh gate` over that repository
first, so no tag is left on a commit that starts no run or that the workflow refuses; the workflow runs the gate
again, which a tag pushed by hand passes too.

`release-guard.sh`, wired before a shell call, refuses a command of the session's own that publishes a
release: `gh release create` or `new` with no `--draft`, `gh release edit --draft=false`, a `gh api` POST
to `releases` that does not say `draft` true, in a field or in the JSON of `--input`, and a write to
`releases/<id>` that says a draft other than true, so a judged repository's release is published by
`release-publish` and a harness's by the push of its tag. It was read by that route alone until
luainkernel/harness#331, and a `gh release create` published at once, on any commit. The route's input
names no hook event, which is how the guard tells it from a session's command. Another repository's
release, which the route does not serve, takes `RELEASE_OK=1` as a prefix of the write. A draft passes, so
the release skill drafts as before; its JSON is read before the command runs, so a command of its own writes
it: one the same command writes is read as none. A
write spelled by `curl`, a GraphQL mutation, a
repository's id, `GH_REPO` or a word the shell expands that the command does not itself assign is
`pr-body-guard.sh`'s to refuse.

Its `delete-branch` route is how the session deletes a merged branch: the classifier refuses its
`git push --delete` of a branch no autoMode rule names, and the deletes went to the maintainer as
scripts under `/tmp` until he answered, on 2026-11-27, "vc continua me pedindo para rodar esse script
para apagar branches, vc ja deveria ter resolvido isso! isso nao eh aceitavel". It deletes a
branch whose tip is the head a merged pull request of the repository has, or one the posting account
opened and closed unmerged, whose head GitHub keeps as `refs/pull/<N>/head`, by a push whose lease is
that tip, so no commit pushed after the merge or the close goes, and GitHub refuses the default branch;
a branch already gone passes. The classifier refused, on 2026-11-29, the session's own delete of the
branch of a pull request another had replaced, after the maintainer had asked that a refused step take
a route and never reach him. Its arguments are held to a repository's name and a branch's.

The release of a harness is `.github/workflows/release-call.yml`, which the Release workflow of this repository
and of a private harness that mounts it call, over `tools/release.sh` and `cliff.toml` of the commit of the called
workflow, so a caller copies neither. The push of a tag `v<major>.<minor>.<patch>` publishes the release
`<the repository's name> <tag>` of its commit, a run by hand creates a draft of the same notes, and a pull request
that changes what renders them renders them. The gate, the first job of a run that is no pull request's, reads the
repository of the run: the version is the next patch, minor or major one after the newest release, since a
published one is not taken back and the mounts follow the latest, the commit is on master and past that
release, the newest run of `checks.yml` on it completed with success and its status `agent-review` is success. It runs on GitHub, so whoever pushes the tag passes it; a commit it
refuses keeps its tag, and the run is started again once what it lacks is done. `facts` reads the newest
release, and not the nearest tag, which the gate may have refused, the release of luainkernel/harness a harness that mounts it holds, which its `.gitmodules` names, the
authors and the open `severity: high` issues. `notes` renders them with git-cliff, whose `cliff.toml` groups a
subject that opens with a type under it and keeps under "Changes" the piece any other opens with, which a
conventional commit reads as its type. `tools/checks/cases/release.cases` holds the three over a gh and a
git-cliff its fixture writes, so the rendering of `cliff.toml` itself is read by the pull request's run. `gh_proved` holds `release.sh` as it does a
guard, and the two workflows as it does `Checks`: one that drops the gate waits for the review.

`tools/release-packet.sh` makes the reads of a release before its draft, the release skill's steps 3 to 5, in one call,
where by hand each was a request that carried the session's whole context (luainkernel/harness#773). Run in a checkout of
the repository, it writes nothing to GitHub. It lists the releases rather than asking `releases/tags/<tag>`, which answers
for published ones alone, so a tag a draft carries is refused too, and so is one a ref of that exact name holds. The
previous tag is that of the release GitHub calls the latest, the newest by `created_at` among those that are no draft
nor prerelease; the checkout must hold it. The CI is `ci-wait.sh --once`'s reading, and it prints it, whether it passed
or not, leaving the card's rule on waiting to the session. Each commit since the previous tag, or every one the
cut reaches where there is none, is printed with every pull request GitHub names for it, then `git shortlog -sn` of the
range and the `Full Changelog` line, `commits/<tag>` where there is no previous tag. A `<sha>` that is no commit of the
checkout, a tag a release or a ref carries and a request GitHub does not answer exit 1. Given the notes, it writes
`<notes>.json`, the JSON the POST sends, named `<the repository's name> <tag>`. It is a project's release
that takes it, a harness's being the push of its tag.
`tools/checks/cases/release-packet.cases` holds what it prints and refuses, over a checkout and a gh its fixture writes.

A check ships proved, the way a test does: run it against the mistake it is for, and against a case
it must pass. A condition that cannot fire reads as protection and is none, and nothing downstream
catches it. A command guard whose verdict the command alone decides keeps those cases in
`tools/checks/cases/<guard>.cases`, which `cases.sh` runs and the Checks workflow runs on every pull
request, so a change to the guard or to `commands.sh` beneath it is read against them again: the
`git -c` whose value held a space passed push-guard.sh for as long as nothing ran its cases a second time.
A command guard whose verdict also reads the repository the command runs in keeps its cases there
too, beside `<guard>.fixture.sh`, which builds that repository in a scratch directory the cases run
in: `rewrite-guard.sh` refused a restack's push naming the branches already rebased onto it, and
another naming a detached HEAD as four branches, with no case to read either against. One whose
verdict reads the process table keeps them too, and its fixture starts the process it reads, which ends
with the directory: `lunatik-lock.sh` had none, its verdict waiting on a busy device, and passed the
marker a call's description carried. While they run, every session on the machine reads the device as
busy. A hook `.claude/settings.json` wires at another event keeps its cases there too, under a
`# event:` line that hands it the input Claude Code sends at that event, and its verdict is what it
does with the turn: blocks it, adds to it or stays silent, and one under `# event: none` the input a
write route hands its guard, which names no hook event; `on-edit.sh` and `checkout-behind.sh` had
none, and luainkernel/harness#113 listed the five hooks among what nothing exercised. A check
that takes paths keeps them under a `# file:` line, which writes each case to the file the check is
handed, as `question.sh`, `table.sh` and `context.sh` do, whose fixtures were scratch files nobody ran
again (luainkernel/harness#10), and one CI runs, which exits 1 where it names, reads `fails` there, as
`wired.sh` does. A script of `tools/` keeps its cases under an `# args` line, which hands each to it
as its arguments, its verdict read as a check's: `ci-wait.sh` keeps its exits and its waits there, over
a gh its fixture writes that answers a run pending at the first poll and completed at the next, where
its review had run them once by hand (luainkernel/harness#86), and `resume-run.sh` its copy, read from the
second run of a case that prints nothing, over the project directories its fixture writes, one of them
another checkout's (luainkernel/harness#466).

Two forms of a row under `# event:` hold what a hook reads beyond the text of its input, so the case is
beside its verdict and takes no fixture. Under `# event: Stop` a row that opens with `prompt: ` is a whole
turn, one entry a line, each opening with its kind, which the header of `cases.sh` lists: a message typed or
sent by another session, a call, what it printed or how it was refused, the records Claude Code writes beside
them, and the reply. The hook gets the transcript Claude Code writes of it, and the text of its last
assistant entry as `last_assistant_message`. A row that opens with `result: ` under `# event: PostToolUse`,
or with `failed: ` under `# event: PostToolUseFailure`, is what a Bash call printed, and the hook gets it as
the `stdout` of the `tool_response` or as the `error`; its verdict is `redact` where the hook replaces that
`stdout` with another, and Claude Code takes no replacement of the output of a call that failed. A row of
either form that cannot be read is a wrong verdict that says so.

## Claude Code's wiring

How Claude Code reaches the harness: its imports, its hooks and its settings.

For Claude Code, a project's `CLAUDE.md` imports `AGENTS.md`, `CONVENTIONS.md` where it keeps the
harness's conventions, and its own AGENTS.md, which `tools/claude-md.sh` writes, its
`.claude/settings.json` runs the command guards and the file checks as hooks, the shared ones from
the mount, and its `.claude/rules/` and `.claude/skills/` link to the rules and skills of both, which
`tools/checks/unlinked.sh --write` makes; nothing there holds logic of its own. A project that mounts the
harness through a layer takes all three from what it, the layer and the harness declare, by the same
commands. Claude Code's settings include no other file, so `tools/settings.sh` writes the list of hooks of each
project's from the headers of the scripts that declare them, the mount's under its path. Those files, and an untracked
`settings.local.json` beside them, bind every session opened on the checkout rather than the one that
wrote them: a `permissions.deny` added
there to sandbox one session's agents denied another session's commands, with no hook error to
point at the cause. A sandbox belongs in an agent definition, or in a session started with its own
permission mode. A session is addressed by its `--name` or its `/rename`, and one on another machine is
listed over Remote Control alone, which `remoteControlAtStartup` turns on as a process starts. The checkout
sessions start in is what every session and every agent it launches
loads, `AGENTS.md`, the skills and the guards, so it follows master: the session runs
the fast-forward `checkout-behind.sh` prints when the checkout has no commit of its own and nothing
tracked changed. A caller that lands a change runs `checkout-behind.sh --level <checkout>`, which runs
it: the checkout on its trunk branch is fast-forwarded, and its mount, and the harness in the layer
the project mounts it through, are checked out at the commit the new HEAD points at, a fast-forward
moving that commit and not the files under it. A mount that holds a commit of its own or a tracked
file changed stays where it is, and the line names what holds it. Without the argument the script
prints and changes nothing, as the `SessionStart` hook runs it. Its cases run over a fixture of
checkouts and of projects that mount a copy of the script, which the cases name as the `BASH_ENV` that
runs it, since no case can mount the harness the cases run in.

A session works to the release its project mounts, and `checkout-behind.sh` compares the checkout with
its own trunk alone, so a trunk that pins an old release passed it in silence, and a lesson reached a
project only when someone remembered to move its mount (luainkernel/harness#842). `mount-behind.sh`,
at each start of a session, every source of `SessionStart`, holds the commit origin's trunk pins the mount
at against the newest release of the repository mounted there, the layer's where the project mounts the
harness through one, as GitHub's `releases/latest` and its comparison of the two answer. Where the
release holds commits the pin lacks, it prints one line with the two versions and what moves the mount,
the merged skill, section 5, and the session takes no other step from it. It prints nothing where the pin
is at the release or past it. The pin is read from the remote-tracking ref, which the script does not
fetch, so a checkout whose ref is older than a move on GitHub is told of it until a fetch. Each call to
GitHub is bounded by a timeout of 3 seconds, and where one is not answered, with no `gh`, credential or
network, a repository with no release among these, the line says the release was not read. It is a script
of its own, since `checkout-behind.sh` reads the disk alone and `--level` runs it as a change lands. Its
cases run over the checkouts `cases/hook.sh` builds, with a `gh` of the fixture's own.

`tools/claude-md.sh` writes the `CLAUDE.md` of a project from the mount, a line each: `@<mount>/AGENTS.md`
unless the project's `omits` key names `AGENTS.md`, `@<mount>/CONVENTIONS.md` unless its `replaces` key names
`conventions` (`project_keeps`), the one convention that is the file whole, and `@AGENTS.md`. Every project repeated those lines by hand, and a
file the mount asked every project to load reached one only when someone edited its `CLAUDE.md`
(luainkernel/harness#550); what is the project's own lives in its `AGENTS.md`, which the third line
imports, so the script rewrites the file whole. `pre-commit` runs it with `--check`, which names a file
that differs and exits 1: the bump of the mount runs the script as it runs `settings.sh`. The blank lines and
the comments of a line are the project's and are not compared, since Claude Code loads no comment and a
project's own gate may ask for a copyright line at the top of each file: a file that holds the imports beside
them stays as it is, and one written again keeps the comments that open it. It compares nothing where the checkout holds no `CLAUDE.md`, as a project of a workspace
does, or where it mounts nothing, as the harness does. A project that mounts the harness through a layer
imports the harness the layer holds, `@<mount>` the harness's path under the layer's, and not the layer's
`AGENTS.md`, which speaks of the layer (luainkernel/harness#841). A project that holds documents and no code
names `AGENTS.md` under `omits`, since the harness's binds kernel and Lua code and loads in each of its
sessions, and imports its own alone. Its cases run over a fixture of a project
with a file that is right, one with a trailing blank line, one with a comment and blank lines, one that leaves
out `CONVENTIONS.md`, one with a line of its own, alone or between two comments, and one that is not there, a
project whose `replaces` names `conventions`, one whose `omits` names `AGENTS.md` too and a project
behind a layer.

## What stays on the machine

`machine-env.sh`, a `SessionStart` hook, holds the one list of what no repository can declare, and so stays
in each machine's environment, the `env` of `~/.claude/settings.json`: `LUNATIK_CONSUMERS`, the paths of its
clones of the consumers, the private ones among them, and `HARNESS_MOUNTS`, the private repositories that
mount the harness, which no public tree can name. At each start of a session it prints a line for each of the
two the environment lacks and one for each path of `LUNATIK_CONSUMERS` that holds no clone, and nothing
otherwise; a machine that has none sets the variable empty. What else a check or a tool comes to read of a
machine joins the list in the script.


## The local gate

`tools/checks/local-gate.sh` runs on a machine what the `Checks` workflow runs over a pull request of this
repository (luainkernel/harness#813), from the checkout of the harness that holds the change, against the base it
merges into:

    bash tools/checks/local-gate.sh origin/master

It merges the base into the head, as the workflow runs the merge of the two, in a worktree it makes and drops, and
there, in an environment of its own, since a session exports variables the guards read, `HARNESS_JUDGED` among
them, it runs `pre-commit` over the change staged against the base, `wired.sh`, the cases of the files the change
touches, `commands-test.sh`, `usage-cases.sh` and `decisions-render-cases.sh`, and then those cases again from a
project that mounts the merge, as the workflow's second job does. A script another one sources, as `commands.sh`,
runs every case; any other with a cases file of its name, that file and its fixture run those cases, and one with
none the cases that name it or whose fixture does. A document, a workflow or a settings file runs none. What the
change breaks in the cases of a script it does not touch, the run on master names, which the release and the bump
of a mount read. A cases file of more than 150 cases runs in parts, and as many runs go at once as the machine has
processors.

A run that passes prints one line,

    local-gate: passed at <head>: cases <n> of <n>

and one that fails prints what failed and no such line; a tree with something uncommitted is not run. One
that runs every case took from 15 minutes to an hour on a machine of six processors that
other sessions load, as its load went, where the workflow takes 10 to 14 minutes.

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
and keeps after it the steps of the scripts only it holds. Its second job runs `cases.sh` from a project that
mounts the commit, since a guard and a fixture that read the checkout they run from answer otherwise there: a
case of `merge-guard.cases` passed in the harness's checkout and failed in every project at the bump
(luainkernel/harness#683). `gh_proved` lists the action beside the workflow, since
a change to it is a change to the run of `wired.sh` that a change to the settings merges on.
