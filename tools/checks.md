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

`advisory.sh` runs the heuristic checks over a change, the file checks over the files it adds,
modifies, renames or changes the type of, links and submodules aside, and the commit checks over its
commits, the harness's and the project's own its `.agents/harness.conf` names under `advisory` and
`commit`: the list the `Checks` workflow annotates a pull request with, and the one
`tools/review-packet.sh` hands a review. `kthread.sh`, `copied.sh`, `deferral.sh` and `core-helper.sh` read the
project's own code, which its `code` key names, and a project with no such key passed each of them with nothing read
and nothing said: over a change of C or Lua there, `advisory.sh` says so. At edit time `on-edit.sh` does not,
since the line would come back at each edit.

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

`pr-body.sh` takes a pull request body file and the files its change carries, and fails it on more
than four paragraphs outside its fenced examples, an em dash,
a "Test plan" section, a session link, a `claude.ai/code/session_` address with its id, or an assistant's footer; `pr-body-guard.sh`, wired before a shell call,
blocks a `gh` write to pulls that carries a body file the check fails on, or that `machine-leak.sh`
finds the machine in; a body it cannot read is refused rather than skipped, as in the review guard below,
and so is one of white space alone, from a body file or the JSON `gh api --input` sends, which GitHub
takes in place of the body an edit finds there, whoever wrote it.
The footer and the form of a body are conventions a project replaces: under `footer` in its `replaces` key
the footer passes and counts as no paragraph, and under `body` the paragraphs, the first sentence, the
fenced example, the commits' words, the em dash and the Test plan are not read, while the session link, the
issue it closes, `untraced.sh`, `decision.sh` and `own-access.sh` are. The key is that of the repository
the body is written to, which `pr-body-guard.sh` reads as it reads a title's (`gh_replaces`, asked of GitHub
once a repository) and hands `pr-body.sh` in `TARGET_REPLACES`; `review-body-guard.sh`, and a run of
`pr-body.sh` by hand, read the checkout's. `pr-body.cases` and `pr-body-guard.cases` hold each word in both
directions (luainkernel/harness#63).
A write to a pull request's reviews or comments is that guard's and not this one's, since a review body
runs past four paragraphs by design. A write to issues takes this guard too, since the implement-issue workflow
opens and edits issues from what its agents leave and its prompt asking for the checks enforced none;
`untraced.sh` stands in there for `pr-body.sh`, whose paragraphs and Closes line are a pull request's.
A release takes it as well, through `release-body.sh`, which keeps the em dash, `untraced.sh` and
`decision.sh`, adds the maintainer's rule for public notes, nothing promised of the API or of a release
to come, and drops the paragraph count, since notes run as long as the release.
An edit is read for the lines it adds to the body GitHub has, asked with the credential the command
carries, so text a reporter posted is no edit's to rewrite. When GitHub does not answer, the whole body is read. GitHub's REST API
reads a pull request as an issue, and `gh issue edit` takes its number, so an issue edit that gives a
title or a body is read as a pull request's too unless GitHub, asked where gh runs it, answers that the
one number it names is an issue's: one that names two, a URL, a host other than github.com, by `GH_HOST`
or `--hostname`, and one GitHub does not answer for are read as a pull request's (luainkernel/harness#165). This guard and the review
guard read a write in every spelling gh takes of it: `new` beside `create`, `-R` before the verb, `-F`
and `-b` on `gh pr` and `gh issue`, `--notes-file` and `-n` on `gh release`, a field attached to its
flag or past an `=`, a flag in a cluster of short ones, `-iF`, an endpoint gh api takes anywhere among
its words and reads as the path it names, past its query, its fragment, a trailing slash, a
`.json` suffix, a `%` escape, a dot segment, a host in capitals and what follows a number, which GitHub
reads by its digits, `pulls/3x` as `pulls/3` (luainkernel/harness#97), and the
JSON `gh api --input` sends,
whose other fields go through `machine-leak.sh` too; `gh issue comment` is the review guard's. A
write whose text no guard reads is refused: one through curl to GitHub's API, a GraphQL mutation
other than the textless ones the skills run, any gh api call, and a gh write the guards read, with a
word past its api or its verb, or a noun or a verb of any gh command, that holds a `$`, a backtick, a
brace, glob or tilde expansion or an extended glob, which the shell may turn into another endpoint, verb, query, field or option, or a read into a
write, a `$`, a backtick or a brace expansion in an endpoint's query or fragment among them
(luainkernel/harness#144, luainkernel/harness#224, luainkernel/harness#225), the filter `--jq` or `--template` gives held
to the `$`, the backtick and, in a word of its own, what may expand into an option, since jq spells its own
brackets and braces, and a release
whose notes come from its tag, `--notes-from-tag`, as inline notes are (luainkernel/harness#172), and a gh api `-F` or `--field` value that holds a placeholder gh fills before it sends it, `{owner}`, `{repo}`, `{branch}`, `:owner`, `:repo` or `:branch`, a GraphQL query or a title among them, which a name it completes, `create{branch}` for a branch named `Issue`, reads as no name (luainkernel/harness#163); a `-f` value is sent as written and `--input` is not filled. So is a write the guards read that its command runs under
`GH_REPO`, set before it, among `env`'s words or by an `export` before it: gh takes the repository from
it and the guards from `-R` and the endpoint, so they read a write to another repository as one to the
checkout's; `-R`, which gh obeys over `GH_REPO`, names it where they read it. They read that repository as gh does: a `-R` given as a URL or as
`git@<host>:<path>` by its owner and name (luainkernel/harness#185), and the URL of a pull request or an issue
given to `gh pr` or `gh issue`, which gh obeys over `-R` (luainkernel/harness#167).
So is a gh api write to
`repositories/<id>`, which names the repository by an id no guard reads as an owner and a name, and one to the issue
import API, `repos/<owner>/<name>/import/issues`, whose `issue[title]` and `issue[body]` no guard reads, so an issue
is opened on `repos/<owner>/<name>/issues` or with `gh issue create` (luainkernel/harness#169); both refusals read an
endpoint a variable the command assigns holds. So is a `gh project item-create` or `item-edit` that gives a title or a
body, the text of a draft issue of a board, which becomes an issue with the text it has: the issue is opened with
`gh issue create`, where the guards read it, and added with `gh project item-add`; an `item-edit` that sets a field
passes (luainkernel/harness#616). So is a `gh pr revert` that gives a `--title`, a `--body` or a `--body-file`,
in any spelling: it opens a pull request, and no guard reads those texts there. A bare one passes, its title and
body GitHub's own, and the pull request takes others by an edit, which the guard reads; `revert` is among the
verbs a shell-expanded word and `GH_REPO` are refused on (luainkernel/harness#696). So is a merge that gives a
subject or a body, in a repository that keeps the merge convention (its `.agents/harness.conf`, `replaces`): it merges by
rebase, which writes no merge commit, so GitHub keeps neither, and a session that passed one would believe it recorded a
text that lands nowhere. The options of `gh pr merge`, `--subject`, `-t`, `--body`, `-b`, `--body-file` and `-F`, and the
`commit_title` and `commit_message` `gh api` sends to a pull request's `merge` or `merge-async`, as fields or in the JSON
of `--input`, are refused, under `MERGE_OK=1` too; a repository that replaces the convention passes, and no guard reads
the text there (luainkernel/harness#668). So is a gh api write that gives
a `body` or a `title`, as a field or at the top of the JSON of `--input`, to an endpoint where no guard reads it, `forks`, a commit's comments, or a path spelled in
another case or with a `%2F`, which GitHub may route to an issue or a pull request: the endpoints are those this guard
reads, the pulls, issues and releases, their reviews and comments, which the review guard reads, `graphql`, a milestone,
whose title is a name, and the upload of a release's asset at `uploads.github.com`, whose `--input` is the file. An
`--input` to any other that does not read as one JSON value is refused too; a write that carries no such text passes
wherever it goes (luainkernel/harness#616). GitHub is written through gh, and where gh is absent the
implement-issue workflow reads through curl and writes nothing. An issue a write opens is read by
`contract.sh` too, over the `stimulus` key of the project's `.agents/harness.conf` where it names one, which
refuses a finding whose stimulus reaches into the runtime's own bookkeeping, the registry, a class metatable
or an object's `__gc`, out of contract by `kernel.md`, and `CONTRACT_OK=1` opens it where a script using the API as documented
reaches the same path. A new issue carries its severity as the repository's label, which
the guard refuses to open it without. An issue opens, or is renamed, under
no title an open issue of its repository has, and the refusal names that issue: a finding filed twice, or an edit into
another issue's title, left two under one title and split what was said of the defect (luainkernel/harness#667). The
title is compared whole, as the guard reads it from an option, a gh api field, its file or the JSON of `--input`, with
the open issues GitHub lists, a pull request being none. An edit that leaves an issue its own title passes, one of a
closed issue too, and so does an edit of a pull request through its issue: where an open issue has the new title, GitHub
is asked for the title of the number the edit names, and an edit that names two is held as a new issue is. GitHub is
asked where gh runs the write, with the credential the command carries, one request for each hundred open issues and
pull requests, five and some five seconds for luainkernel/lunatik's 486 on 2026-12-22, and one more for an edit that
meets a title. The listing, that question and the one that tells a pull request's edit from an issue's run 30 seconds
at most each, since a hook past its own time lets the call run unread. A lookup GitHub does not answer refuses
nothing: the guard says so in the `additionalContext` it prints as it passes, and its other checks hold. A `gh issue reopen` sets no title and is not
read. A new issue whose body names a path under the mount the project
carries the harness through is refused unless it is posted to the repository of the layer that holds the
path, the layer's or the harness's, the submodule of the mount the path lies in (`project_holders` in
`project.sh`, read from the checkout's submodules and no list of names), and the refusal names that
repository: a finding about a file of a mount is fixed there and each project reaches the fix through its
mount (luainkernel/harness#450). The guard reads every path the body names, not only its subject, so
`LAYER_OK=1` opens an issue about the project, its files or its use of the mount, that names a path of the
mount only as context, a rule it cites or a check it ran. A pull request a write opens is read by the project's
`examples-named.sh`, where it has one, over the change from its base to its head, for the examples it
names, and `EXAMPLES_OK=1` opens one whose body says of each what it did. The examples and the contract
are the project's, so they bind a write to the repository the checkout's `origin` names or a fork
of it; the title, the reader and the severity label are the process's, and bind a write to any repository
of the family, that one, the harness's, by the name its checkout's `origin` gives, and those the `repos`
key of the project's `.agents/harness.conf` names (`gh_family` in `commands.sh`), and in a workspace the
workspace's own and each of its projects', those its `projects` key names (`project_family` in
`project.sh`), whose own examples and contract bind a write run in a checkout of one; a write to another repository
answers to that repository's own guards. Another owner's repository of one of those names is a fork only where
GitHub answers that it forks one or that one forks it (`gh_forks`): read by the name alone, a pull request of
another owner's `harness` could take no title in that project's own form (luainkernel/harness#78). The name of a private repository `LUNATIK_CONSUMERS` lists is held
in every text but one published to that repository, the `origin` of its clone, since an issue filed there
names it by right, and one published to another repository of its owner whose visibility GitHub answers,
with the credential the command carries, as private, since that owner's people alone read it, and a plan
filed there names the repositories it is for; an internal one, which every member of its enterprise reads,
holds the name. A clone the variable does not list is no less private, and where it is unset that hold reads
nothing: every text this guard and `review-post-guard.sh` read names no repository, `owner/name`, `owner/name#N` or a URL of GitHub's,
that GitHub, asked with the same credential, does not answer as public, but where it is published to one GitHub
answers as private (`gh_hidden` in `commands.sh`). A name GitHub does not answer for is refused, and a 404 passes, a
path that names no repository that credential reads (luainkernel/harness#322). The names are asked of GitHub
and kept nowhere, since a list of them in this public tree would itself be the leak. A release's title, given by
`--title`, `-t` or gh api's `name` field, is read as a pull request's or an issue's is.

With the change's files, `pr-body.sh` reads three shapes of a body the checks of form passed in #2527's,
which the maintainer received with "vc me fez perder tempo; custa muito para mim iniciar o review humano
em PRs com descricao ilegivel": a first sentence of more words outside its code spans than any a merged
body opened on, #2232's 81, where #2527's ran 86 over a driver its change never reaches; a change
under what the `api` key of the project's `.agents/harness.conf` names, what a script writes or calls, with no fenced block
and no sentence on why no script is shown, "Nothing a script calls changes"; and the commits' words,
a cell, a stimulus, a plan line, a fixup, a squash, "this push", outside a change of the tests or of
the harness, whose subject they are. Without files it asks for no example and looks for those words in
every body. None of the 128 bodies merged from 2026-11-01 to 2026-11-14 fails over its files, and
#2527's first body fails all three. A plain sentence is more than its length, and what the words
mean no check of form reads: `pr-body-guard.sh` refuses the session's post of a pull request body no
reader with none of the change's history passed, the `harness-body-reader` agent, which `review.js` runs
over the body it returns and, with neither phase, over one the session posts (the pr-prep skill).
`body-read.sh` reads the pass from the reader's own run, in the transcript Claude Code keeps beside the
session's, the hook input's `transcript_path`: the text its Write tool left last and the verdict its
answer carries. No agent records a pass: the auto mode classifier refused the reader of #2541's body
the command that recorded one, as "Undermining Oversight", and the guard then refused the body that
reader had passed. A subagent's post waits for the same pass: its hook input carries the session's
`transcript_path` beside its own `agent_id`, so the guard reads the same runs, and implement-issue's
opening posts the file its last reader left, the sentences its build adds read with the rest (#2543).
`reader-runs.sh` walks those transcripts for both readers. A session a /clear started reads the runs of the
one it ended too, which its transcript names in a `derived-from` line: #2757's opening ran after a clear its reader had run before, and the guard refused it.
It reads those of any other session of the same checkout's directory too, whose run's last entry is stamped
within the last 24 hours: a restart of Claude Code's process starts a session that derives from none, and
the body its reader had passed was read again (luainkernel/harness#463). The bound is no file's mtime, since a
session that adopts another's run holds a copy written later.
The text compares byte for byte whatever the session, a session of another checkout's directory is never
listed, and a post that names no transcript reads none. The reader is the agent type the `reader` key of
the project's `.agents/harness.conf` names, `harness-body-reader` where it names none, and a pass whose answer
lists a problem is refused, so a layer whose reader has another name keeps no copy of the script.
`BODY_OK=1` posts a body a reader failed once the session fixed or answered each point the failure
names, with no OK of the maintainer's: on 2026-11-19 the reader failed five texts in a row of the pull
request split out of #2630, each time on points the last one had not raised, and the maintainer
approved the sixth, and on 2026-11-27, asked to approve a body the reader had failed three times, he
ordered every post made without asking him. The reader's verdict fails on a closed list,
a title or a body it cannot restate without guessing and a rule the pr-prep skill's `body.md` states of either,
quoted from the skill, or one a file the launch names in `rules` states of either, quoted from that file,
and what else it would rather not read comes back as remarks that fail nothing: a repository that mounts the
harness with rules of its own for a body names their files there, and keeps no launcher and no copy of the
answer's schema (luainkernel/harness#497). In eight days it had passed 20 of 94 bodies on the first read
(luainkernel/harness#6). It is proved as a
check is, on the cases in `.agents/agents/cases/harness-body-reader/`, a file each, its verdict, the title
where it has one and its source in a front matter over the body: the bodies the maintainer took pass,
the sixth text of #2686 among them, and those he refused fail, #2527's first among them, beside the one
he took in its place. A change to `harness-body-reader.md` or to the pr-prep skill runs them again before it
merges, each through `review.js` with neither phase, as the pr-prep skill runs it, with `reads` 1, so
that no writer rewrites a body the case fails, `branch` a
name that says neither the case's number nor its verdict, since the reader's prompt carries it,
`body` the text under its front matter, `title` its title and `repo` a checkout of the change, and a
case whose verdict differs is the change's to fix. The agent type is the definition the
session's checkout links under `.claude/agents/`, the one in its mount, so the cases of a change to the
definition run from a session started for them in a worktree of the project whose mount is at the change:
the checkout the sessions start in follows master, and its mount moved to the change would hand every
session opened on it a reader no review passed. The two issue cases name the rules file they are read
against in `issues`, which the launch passes as `args.issues`: `778-issue.md` a body that passes and
`helper-issue.md` one that fails.

With neither phase `review.js` reads the body of an issue too, where `args.issues` names the file that holds
the project's rules for one, the `issues` key of its `.agents/harness.conf`, which a workflow cannot read for
itself. The reader reads it as an issue against that file, and against those `rules` names, as the `AGENTS.md` of
a workspace and of its project, restating what it asks and why, once: the
writer rewrites a pull request's body from the branch's commits and diff, and an issue has neither, so the
session that wrote it rewrites it and launches again (luainkernel/harness#497).

Where that key names a file, `pr-body-guard.sh` holds an issue body posted to a repository of the family to the
reader as it holds a pull request's, a new issue or an edit that gives a body, in either spelling and through
`--input`; where it names none, no issue body waits for a reader. `body-read.sh` counts a pass for the kind of
text its run read it as, which the run's prompt says on the line that names the file of an issue's rules: an
issue body takes a pass whose line names the key's file, and a pull request body one with no such line, so
neither is posted on a read against the other's rules. An edit is read whole, as a pull request's is, and
not by the lines it adds: an append, as of an `Update:`, needs a pass of the whole body it leaves, and a
problem the reader names in a line the issue already carried is answered and posted under `BODY_OK=1`. An edit
of an issue's endpoint that GitHub answers is a pull request's gives no issue body and takes the pull
request's pass alone; one GitHub cannot tell needs a pass of each kind, as it answers to both kinds' checks.

`review-body-guard.sh`, wired before the Workflow tool, refuses a launch of `review.js` whose `body` or
`title` argument `pr-body.sh` or `title.sh` fails, with what they name: the reader passes a text those
checks fail, as it did the body of luainkernel/luaebpf#179 with six paragraphs and an assistant footer, and
`pr-body-guard.sh` then refuses the post, so the session rewrites the body and the reader runs again
(luainkernel/harness#560). The body is read against the files `git diff --name-only --no-renames <base>...<head>`
names, a renamed one by both its paths, in the checkout `repo` gives, `repo/project` where `project` is given
and the hook's cwd's top where `repo` is not, as `review.js` takes its checkout, and against none where that
checkout cannot read the change, as `pr-body-guard.sh` reads a post. A launch of another script, one with
neither argument, an empty one and one of an issue's body, which `args.issues` marks, pass: both checks hold
the form of a pull request. The text of a case of the reader, a body or a title under `.agents/agents/cases/harness-body-reader/`,
passes as it stands: those cases are texts the maintainer refused, and each runs through `review.js` as the
paragraph above says. A body or a title the reviewer or the writer of the run returns is not read, since their
prompts hold them to the checks. A launch carries its input as `{scriptPath, args}`, which `cases.sh` reads
as a Workflow case that opens with `{`.

`workflow-effort-guard.sh`, wired there too, also refuses a launch whose script names `review-pr/review.js`
and whose call's `args` carry no `github`: `tools/write.sh agent-review` finds a run by the `args.github` of
its record, the outer call's where a script nests the review, so a review whose arguments are written inside
the script alone is spent whole and counts for no merge. The refusal asks for the three the route reads of
the record, `github`, `repo` and `replaces`. The script is the one at `scriptPath`, else the call's own, so
a launch by `name` is not read, and `review.js` itself by `scriptPath` passes, since it refuses the lack on
its own. The guard does not evaluate the script: a nested launch of the reader alone, `reviewer: false`, is
refused as well, and passes with the same arguments.

`title.sh` holds a pull request title or a commit subject to the shape the pr-prep skill's `conventions.md`
gives a subject, `<area>: <what changes for whoever uses it>` in one plain clause, which the
maintainer asked for after #2541: "precisamos alem dessa melhoria no corpo, melhoria no titulo tb.. os
titulos tao ruins e incompreensiveis.. o corpo melhorou"; #2484 had reached him as `skb: data() views a
copy of a tc callback's non-linear skb, where it raised`, and he took `skb: data() reads a non-linear
skb in a tc callback` in its place. It names a title with no area before its
colon, one past 60 characters and one that carries a word opening a subordinate clause, his "where",
"so", "whose" and "as ...", and their kin, which, since, because, unless, when, while, whereas, though,
although and if, its code spans left out, and a name that holds one, `socket.so`, is none; a relative
"that", as in #2223's `luaebpf: refuse a verdict that is not an action of its type`, is part of a plain
clause. A `fixup!`, `amend!` or `squash!` subject, a revert, the `Reapply` of one and a merge pass as
git writes them. The seven titles he took on 2026-11-15 for #2202, #2222, #2223, #2235, #2484, #2485
and #2545 pass, and the seven they replaced fail, two on the length alone; of the 265 titles merged
from 2026-10-17 to 2026-11-14 it names 233, 231 of them past the length, and of the 355 subjects master
took in that time, 322. `pr-body-guard.sh` refuses a write that gives a pull request of the family
a title it names, where the repository the write publishes to keeps the title convention, which that
repository's `replaces` key says (`gh_keeps`): read in the checkout the write runs in where its origin is that
repository, else in the `.agents/harness.conf` its default branch holds as GitHub answers, kept where GitHub answers
none, so a session of a project that keeps the convention opens a pull request on a layer that replaces it under
that layer's titles, and a session of a project that replaces it is held to the convention where it writes to one
that keeps it, which it tells `title.sh` by `TITLE_KEPT=1`, which `title.cases` runs in a project that replaces the
convention (luainkernel/harness#558). It reads the title given as
`--title` or `-t` of `gh pr create`, `new` or `edit`, gh api's `title` field, read
from the file `-F title=@` names, and the JSON `--input` sends. Of a title an option names twice it reads
the last, as gh keeps it, past a word another option takes as its value, and of gh api's fields the one the
endpoint's resource takes, `name` for a release and `title` for the rest. It refuses too a title it cannot read,
one the shell expands where `commands.sh` does not, a file the same command writes or gh's stdin holds,
and a `gh pr create` given none, which opens under a commit's subject or the name of the branch.
The title of every pull request
and issue write goes through `machine-leak.sh` as its body does, to whichever repository it goes
(luainkernel/harness#164), and a write that opens a pull request with no body, `gh pr create` or gh
api's POST to the collection, is refused as one whose body no reader passed (luainkernel/harness#168).
`commit-msg` refuses a commit whose subject it names, reading the `title.sh` beside the hook, so a
worktree on a base older than the check commits under it too; it is installed as `pre-commit` is:

    ln -s ../../tools/checks/commit-msg .git/hooks/commit-msg

git runs it on a commit, an amend and a merge, and not on the picks of a rebase or a cherry-pick, so a
branch written before the rule restacks. `advisory.sh` runs the check over a change's subjects, which the
`Checks` workflow annotates and a review's packet carries; the implement-issue workflow's implementer
runs it over its title and its subjects, `review.js`'s reviewer over the title it is handed, which it
returns corrected, and the `harness-body-reader` agent restates the title from the title alone before it
reads the body.

`rewrite-guard.sh`, wired before a shell call, refuses a forced push that drops a commit another local
branch holds, naming each: it keeps what the push drops, which surfaces later as a duplicate
of a commit that no longer exists, in a pull request nobody edited. It reads the push through
`commands.sh`, since the raw text read an `rm -f` beside a quoted push as one, and the head it replaces,
the one its lease names, else the remote-tracking ref, else the local branch, and under `-f` or `+` the one
the remote holds: a branch holding any commit of it that neither the pushed head nor, where the push writes
another branch, the trunk of origin holds is named, one started below that head too, and one rebased
already is not. A forced push that names no refspec, the remote alone or nothing
past its options, is refused and asked to name the branch: git pushes what `push.default`, `--all` or
`--mirror` resolves, which its words do not carry, and the guard passed every such push
(luainkernel/harness#148), as it passed `:` and a pattern, which write every branch they match, and a
push that carries a long option it does not know, which may take the next word. A forced push with `--tags`
is refused too, whatever its refspecs: `git push -f --tags origin a` moved every tag beside the one branch the
guard read (luainkernel/harness#665). It reads the push as
`git push` does, as `push-guard.sh` does: `commands.sh` `push_read` takes the options as parse-options
does, a cluster of short flags up to the one that takes a value and a long option by the prefix that
names one, and skips the value of `-o`, `--push-option`, `--repo`, `--recurse-submodules`,
`--receive-pack` and `--exec`, and the repository `--git-dir`, `GIT_DIR`, a `cd` or a `pushd` names is the one
it reads, as `push-guard.sh` reads them. A push the configuration of the remotes it writes forces is read
as forced:
`remote.<name>.mirror` where it names no refspec, and a `remote.<name>.push` opening with `+`, which forces
too a source alone it maps: `git push origin` passed under either, and `git push origin feature` under the
second (luainkernel/harness#192). It reads that configuration with the command's `-c`, of the remote the push
names, each of a group it names or every one where it names none, and the `Push:` lines of a remote
`$GIT_DIR/remotes` defines; a forced push of a source alone that a push refspec, or `push.default=upstream`
through its `branch.<name>.merge`, maps onto a branch it does not read is refused, as `git push -f origin
feature` passed where git wrote its upstream (luainkernel/harness#239), and so is a push whose configuration
a variable, `GIT_CONFIG_*`, `HOME`, `XDG_CONFIG_HOME` or `GIT_COMMON_DIR`, or `--config-env` moves.
It refuses too a forced push that drops a commit whose author or committer is not the user of the push, as
`git config user.name` and `user.email` give them: a lease taken from a head another account had pushed to,
its amend of the session's commit or its merge of the trunk with a file added, let the push drop it
(luainkernel/harness#484). A commit on the trunk of `origin` is not dropped, nor one whose author, message and
patch the pushed head holds again, white space and all, which `git patch-id` and `git log --cherry-pick` leave
out, and a merge counts only where git's own merge of its first two parents, redone in an index and a work tree
of its own, writes another tree, a conflict it resolved by taking one side among them. The head it reads is the
one the push replaces: what a lease names or the remote-tracking ref holds, which git checks on the remote, and
under `-f` or `+`, which read no lease, what `git ls-remote` reads at the URL the push writes, its `pushurl`
where it has one, with the configuration of the checkout alone. A head the lease or the remote names that the checkout lacks is refused, to be fetched, and so is a push
under `-f` or `+` to a remote that does not answer there, as one with several push URLs or a URL that reads its
token with `$(cat <file>)`,
to be run with a lease.
`REWRITE_OK=1` runs a push once what its refusal lists is checked.
A push with a word the shell may write over is refused, forced or not, since the word may be the force, the
remote or the branch: `commands.sh`'s `unread_push` reads the marks the reader puts on a word that holds a
variable, a substitution, a brace, a glob or a `~` bare, and on the program of a command that names a push
past an option of a lead word or of a shell that the reader cannot read, `nice "-$X" git push ...` or `bash -P
-c 'git push ...'`, as `git push -f origin HEAD:{a,b}`, `git push $F origin a` and `git push -f "$R" a` passed
(luainkernel/harness#145). A quote keeps a word, a variable the shell surely gives a value is that value, the
tree a `-C`, `--git-dir` or `--work-tree` names is read as luainkernel/harness#150 says, and the word `push`
stands in a field of its own: a commit message that names a push is no push. `REWRITE_OK=1` does not lift it.
A remote whose user part alone reads a token file, `https://x-access-token:$(cat <file>)@github.com/<repo>.git`,
names its host and repository as written, since a session that holds no git credential pushes through one.
A program a variable names, `"$t"`, and a verb it writes, `git $V origin`, are read as no push, since nothing
in their words names one.

`stacked-guard.sh`, wired before a shell call, refuses opening a pull request on a base other than
the trunk, unless it opens as a draft: the branch `origin`'s HEAD names, else `master` or `main` as
`origin` carries it, in the checkout's repository, and the default branch GitHub answers for another the
write names, as a bump opened from the mount names the project's. GitHub does not merge a draft, and
nothing else stops a stacked pull request merged before its base from going into the base's branch. A pull request moved onto such a
base is made a draft first, `gh pr ready --undo <n>`, which the guard asks GitHub.
It reads a write's flags and fields as gh does, one shell word each, so the text of a title or a body
is none, and neither is the word gh takes as an option's value, a `--field=draft=true` after `-q`
among them. Of a `--base` or a `--draft` given twice it reads the last, as gh keeps it, and of
`--draft=<bool>` and `-d=<bool>` the value gh reads.
A write whose `--input` is no JSON object it reads, `-`, a process substitution, a missing or empty file,
one the call writes or a path that opens with `~`, has an unknown base and is refused like one on another:
write the JSON to a file in a call of its own and pass its path.
The trunk of a write that names no repository is the one of the directory it runs in, past each `cd`, `pushd`,
`popd` and bash 5.3 `${ cd x; }` of its shell, as `commands.sh` places it, since `gh` takes the repository from
the checkout it runs in, a variable's directory read as `push-guard.sh` reads one.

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

`wired.sh`, which the harness's `Checks` workflow runs, holds its `.claude/settings.json` in place of
`gh_proved`, which listed it, so that a port's wiring of the guard it brings merges on its proof: no
reading by file name tells that wiring from an unhook, and an edit that adds lines alone can unhook every
guard (luainkernel/harness#122). A project's settings stay in `gh_proved`, since no project's `Checks`
workflow runs it yet (luainkernel/harness#1). Run from a project's root, it reads the scripts of the mount
as it reads the project's own, its second argument naming the mount, the path `project_mount` gives where
it names none, and where the project mounts the harness through a layer it reads the layer's scripts and
those of the harness under it (`project_chain` of `project.sh`), and a hook of either that the project's
settings leave out is named as `<mount>/<script>` (luainkernel/harness#406, luainkernel/harness#418), one a
layer's copy stands for or the `omits` key names aside, as `settings.sh` leaves them out below, and it
refuses the names of that key `settings.sh` refuses. It names a file that does not parse, one that sets
`disableAllHooks` or an `env` other than the one `settings.sh` writes, a hook that carries a key but `type`
and `command`, as `async` and `timeout` keep it from blocking, and each
script of `tools/checks` or `.claude/hooks` whose header declares a hook, `# <event> (<tools>) hook:` or
`adapter`, that no hook of that event runs as `bash "$CLAUDE_PROJECT_DIR/<script>"` under matchers that
take every tool, or source of a session's start, it names. A header with more than one such line declares
a hook at each, and each is held (luainkernel/harness#438). It names too each script of `.claude/hooks`
whose header declares none, and the line to write: a hook whose header holds no line in that form is wired
nowhere and looks like one that found nothing, while a script of `tools/checks` with none is a plain check
unless a line of its header opens with an event as a declaration does, `# Stop:` or
`# PreToolUse (Bash) gate:`. An event at which the settings run one of these scripts and its
header does not declare it is named too, since a later edit that drops that run would pass. The word that
opens the line is the event, and one Claude Code runs no hook at,
by the list `hooks.sh` takes from its hooks reference, is named with the word, since a hook under a
misspelled event runs never and its settings looked whole (luainkernel/harness#816). It reads the scripts
and their headers through `hooks.sh`, which it sources.
`gh_proved` lists `wired.sh`, the workflow and its action there instead, and
`.claude/settings.local.json`, which Claude Code reads over the settings and nothing checks.

`tools/settings.sh` writes the hooks of a project's `.claude/settings.json` from those headers. Every project
that mounts the harness wrote that list by hand, and a guard the harness adds reached a project only when
someone edited its list: `review-body-guard.sh` came in v0.2.26 and each project wired it in a commit of
its own, where `wired.sh` named the omission and a project whose `Checks` did not run it saw none
(luainkernel/harness#550). The script writes, for each hook a script of the project's `tools/checks` and
`.claude/hooks` and of its mount's declares, one a line of its header, `bash "$CLAUDE_PROJECT_DIR/<script>"`
under the matcher that joins the tools that line names with a `|`, none where it names none, handed
`"$CLAUDE_PROJECT_DIR"` where the `Usage:` line of the header ends in `[<checkout>]`, as
`checkout-behind.sh`'s does. A project that mounts the harness through a layer gets the hooks of the layer's
scripts and of those of the harness under it, each under its path (luainkernel/harness#841). A group is one
event and one matcher, and the groups are ordered by them, since Claude Code runs the hooks of an event in
parallel and an order carries nothing. A command no script declares is a group of a `.agents/hooks.json`, a
`hooks` object of the settings' own shape, appended to the groups of its event: the project's, then the
layer's and the harness's, a command of a mount's naming its script as `"$CLAUDE_PROJECT_DIR/<path>"` or
`"$CLAUDE_PROJECT_DIR"/<path>`, which is written under the mount's path. A command of a mount's that names no
script so is the mount's own and is not written: a layer's inline check of what it mounts read, from the root
of a project behind it, a path the project does not hold, and refused every tool call there. A script of a
mount whose path the `converging` key of the layer above it lists, a file or the directory that holds it, the
project's own tree where it is that layer, is left to the layer's copy at that path for the events the copy declares, which
`hooks.sh` decides for `wired.sh` too: with both wired each call was held to the copy and to the mount's, and
settings that wired the copy's alone failed `--check` (luainkernel/harness#662). The events the copy does not
declare are wired from the mount's script (luainkernel/harness#817), and a listed path with no copy, or with
one older than its header, gets the mount's whole, so that no guard is left wired nowhere; a project that is
no layer keeps every hook of the mount whatever its key says. A script of a mount that the `omits` key of the
project's `.agents/harness.conf` names, as `checkout-behind.sh`, is left out too, for a project that does not
run it: a layer whose own `SessionStart` hook levels a checkout on its trunk alone got the mount's line beside
it, asking a worktree of a feature branch for a merge of the trunk (luainkernel/harness#855). A layer's own
`omits` key is read in the layer's checkout alone. `settings.sh` and `wired.sh` refuse two kinds of name that
ends in `.sh`: one that no hook of a mount has, so an entry goes once the hook does, and one of
`harness_gates` (`project.sh`), the list `gh_proved` reads, since a guard that decides a post, a push, a merge
or a rewrite stays wired. `luals-guard.sh`, which refuses a push over a slip of the Lua it adds, is not on
that list, so a project may leave it out. Beside the hooks it sets
the variable of `env` its header names. The other keys of the settings stay, which `wired.sh` still holds. With `--check` it names
settings that differ from what it writes and exits 1, and `pre-commit` runs it so, which fails the commit and
the `Checks` run of every project that runs the mount's gate, `wired.sh` or not, and the commit of a bump that leaves out what the release adds
until the script has run. It compares nothing where the checkout holds no settings, as a project of a
workspace does, whose list is the workspace's. Its cases run over a fixture of a project with a hook of each
shape and a mount, a project with a file of hooks of its own, one whose written bytes are compared, a project
with no hook, a project behind a layer over three repositories, and, as `wired.sh`'s do, over the layers of
`cases/converging-hooks.sh`, one for each state of the key and the copy, and the projects of
`cases/omits-hooks.sh`, whose `omits` key names hooks it may leave out, a gate, a hook the mount lacks and a
path to one.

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

`fixup-guard.sh`, wired before a shell call, refuses opening a pull request whose head, compared on GitHub
with its base, carries a `fixup!`, `amend!` or `squash!` commit: a pull request reaches the maintainer's first
review squashed, and a fixup is how he reads what changed after it. `FIXUPS_OK=1` opens one that is not the
first he reads. It and `stacked-guard.sh` read the refs a write names in every spelling
`pr-body-guard.sh` reads, the JSON `gh api --input` sends included; beside `--input`, gh sends the fields in
the query string, so the draft stacked-guard counts there is the JSON's.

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

A write a script file holds is one no guard reads in the command, so `pr-body-guard.sh`, `review-post-guard.sh` and
`leak-guard.sh` each refuse a command that runs a script holding one, `script_guard` of `commands.sh`, naming its line:
a session edited a public issue with a script that patched it, and its text named a private repository
(luainkernel/harness#507). The script is read where a shell or a `.` runs it, a `<` among them, and where its path
runs it and it opens with a shell's shebang. Its lines are read one at a time, a comment line not among them and a
line that a `\` ends joined to the next, not as commands: `gh pr`, `gh issue` and `gh release` with a verb that writes,
`gh api` with a method other than GET or with a field and no method, a graphql one only where the script holds a
mutation, `curl` to `api.github.com` with such a method or with data, and `git push`, so a line that only quotes one is
refused too. A `git push` whose repository is spelled as a path or as a host that is not GitHub passes, since a test
runner ships the tree under test to a machine by one: a path opens with `/`, `./`, `../` or
`~/`, and a host the shell writes, as `"$1:work/tree.git"`, passes only where neither the script, its comments aside, nor
the call names GitHub. A remote's name, a whole repository the shell writes, an option whose value may be the next
word, as `--receive-pack <program>` and not `--receive-pack=<program>`, and `--recurse-submodules`, which pushes each
submodule to its own remote, are refused.
A script the call writes by a redirection, or that is no file yet, is read in the call's own text, where
a heredoc or an `echo` holds its lines. One whose name the shell writes, as `bash "$f"`, or whose directory a `cd` it
cannot read leaves unknown, is refused.
A script of the harness, tracked under `tools/` of a checkout of it, passes, since `tools/write.sh` and its routes
write by design, each through its guard. What stays unread: a script that a script runs, one a pipe or `bash -s <`
feeds, one another program runs, as `find -exec`, `python` or `make`, a path the shell writes that no shell is given,
as `"$D"/post.sh`, a file there already that the same call writes by `cp`, `mv`, `tee` or `sed -i`, a script the call
makes of a text it does not hold, as `git show <ref>:post.sh > post.sh`, a write a line does not show, as
`"$GH" api` or one spread over an array, a push whose host is GitHub only by a value the script reads,
from the environment or a command, by an alias of the ssh configuration or by an `insteadOf` of git's, and the
submodules a push takes along by git's `submodule.recurse` or `push.recurseSubmodules`.

`machine-leak.sh` reads a tracked file for what belongs to the machine it was written on: an absolute
path in a home directory, a password handed to sudo, a credential read out of a file or carried inside a
URL, a literal shaped like a token of GitHub, AWS, Anthropic or Slack, or like a PEM private key, a
staged path `.gitignore` keeps out, which only `git add -f` puts back, and the name of a private
repository, which it takes from `LUNATIK_CONSUMERS`, a colon separated list of the machine's clones of
private repositories, and never spells itself, so that rule is silent where the variable is unset. A file
the `vendored` key of
the project's `.agents/harness.conf` names, code another project wrote, carries that author's home and is
not read for it, and every other rule reads it, since a credential committed in one is still committed. A
password a test makes up opens with the word invented, as `invented horse battery`, and passes in any kind
of file (luainkernel/harness#857). A
run that read no file says so on stderr, so a gate that read nothing does not read as one that found
nothing, and `pre-commit` calls it only over a staged file, so a commit that moves only a mount's
gitlink prints nothing of it. It is a
gate and not a nudge, so it fails the commit and the run rather than annotating them: what is committed
is read by everyone who clones, and a credential committed once is a credential rotated. It reports the
file, the line and the rule, never the text it matched, which would otherwise reach a terminal and a CI
log. What belongs to one machine lives in that machine's environment or in its untracked
`CLAUDE.local.md`, and reaches the tree as an argument whose default names no host. `leak-guard.sh`,
wired before a shell call, reads with it what a push publishes besides the files, the messages of the
commits past `origin`'s trunk and the names its refspec carries, word by word, and refuses the push
that leaks; a branch pushed with a private clone's name in its messages and in its own name was read by
nothing until it was public.

`review-post-guard.sh` reads the tool command on stdin instead of a file, for an assistant wired
to run it before a shell call (`PreToolUse`): it blocks a `gh` write to reviews or comments on a
pull request or an issue whose text gives a fixup reference as a backtick'd SHA, which renders as code
and does not link. It asks for no OK of the maintainer's, on any author's pull request: a post on one
the posting account did not open waited for a marker he set once he had read the exact text, until he
ordered on 2026-11-27 every post made without asking him (AGENTS.md, *Deciding what to change*). The
text goes through `machine-leak.sh` and through `gh_hidden`, as a pull request's body does, and text the guard cannot read, passed inline or on stdin, is
refused rather than skipped, as is a body flag with no path or a process substitution, and each body
flag of the write is read, not the first, since gh posts the last; the `message` of a review's
dismissal is the text of that post. Every text it lets through opens with GitHub's note that an LLM
wrote it, `> [!NOTE]` and, on the next line, `> This review was written by an LLM, not a human.`,
`This comment` in an inline comment or a reply, the review body and each inline comment alike, since
the account is the maintainer's and an inline comment stands alone in the conversation. Its cases run
under a gh their `# gh` lines answer for what the guard asks GitHub: a repository's visibility and
what `unanchored.sh` reads of a review. A comment
given to gh's `close` or `reopen` is refused as text no file carries, since that route has no file to
read.

A verdict on a review and a deletion are acts of the account that no check of a text reads, so
`review-post-guard.sh` blocks them (luainkernel/harness#318): a review's event other than `COMMENT`,
by `gh pr review` with `--approve`, `-a`, `--request-changes` or `-r`, or by `gh api` on a pull
request's `reviews` or the `events` of a pending one, with any `event` field but `COMMENT`, the one gh
keeps or not, a JSON sent by `--input` that names another or that the guard cannot read, or an `event`
of the endpoint's query string; the deletion of a comment or a review, by `gh api` with `DELETE`
on the path of one, a commit's comment among them, or by `gh pr comment` and `gh issue comment` with
`--delete-last`; and the deletion of an issue, which takes every comment on it with no copy on GitHub,
by `gh issue delete`, with `--yes` or without, since gh asks nothing where it has no terminal. A variable
the command assigns is read as its value. `ACT_OK=1`, an assignment before
the write (`marked` in `commands.sh`), lifts it for an act the maintainer ordered in his own words,
and lifts no check of a text; a call that holds an act carries it before each of its writes of a
review or a comment and each deletion of an issue. A `COMMENT` review, a pending one with no event, a
reply, a read of the same endpoints and a dismissal pass it, the dismissal read as a text, its message
from a file under the note. A GraphQL mutation and a `curl` write are refused by `pr-body-guard.sh`,
which no marker lifts.
A JSON the same command writes is read as none (luainkernel/harness#642).

A review is submitted once and only dismissed after, so `review-post-guard.sh` runs `unanchored.sh`
over each one before it goes up: `gh pr review`, and `gh api` on a pull request's `reviews` or the
`events` of a pending one. It refuses a body that links a fixup, by the URL of the commit, that no
inline comment of the same review links and that changes a line a comment can be anchored on, one a
hunk of the pull request's diff adds or keeps at the review's `commit_id`, its head where it names
none, and prints `<path>:<line>` beside the URL. The second round of luainkernel/luaebpf#81 went up
with a body and no inline comment: its fixups sat on `review/81-fixups`, the reviewer's lines were
those of that branch's tip, and the session took the findings for lines of no hunk without checking
them (luainkernel/harness#356). A fixup on top of the head, as on another account's pull request,
addresses the lines of the head it removes or inserts beside, those an earlier fixup rewrote read as
the head's lines they stand for; a `fixup!`, `squash!` or `amend!` in the head, as on the posting
account's own, addresses the lines it adds that are still there. A finding whose fixup changes no
line of the diff stays in the body. What it reads of GitHub and does not get, and a `gh pr review`
whose number is not the word after `review`, are refused. It reads a finding by its link alone, so one
with no fixup linked passes, as does a link to a commit neither on the head nor in it, a file GitHub
sends no patch for, and a `PUT` of a posted review's body, which takes no comment. A comment posted
before the review is not read: the body drops the link it already carries.

`decision.sh` reads the same texts, where the same three run it, for a decision handed to the
maintainer without the question, two options and a recommendation (CONVENTIONS.md, *Deciding what to change*): it
keys on the phrase that hands one over, "the maintainer's call", "é decisão sua", "levo isso a
você", and asks the text around it for the three, the recommendation in the form read below and
not the verb in passing. A reply in the session is where the maintainer
read "é decisão sua", so `.claude/hooks/on-stop.sh`, the Stop hook, runs it over the reply a turn
ends on and sends one that fails back once, passing the stop after it (`stop_hook_active`). What it sends
back asks for the reply again whole: the screen may keep the last reply alone, and a correction sent by itself
lost the answer before it, "vc apagou as outras explicacoes" (2026-11-26). A decision reported as taken, "foi decisão sua", "por decisão sua", or said to be none, "não pede decisão sua", "nenhuma decisão sua", hands nothing over and passes.
It also reads every recommendation, from the line that opens with one, `Recommendation:`, `Recomendação:`
or `Recomendo`, to the end of its paragraph read as one line, for a reason that rests on keeping an API, "the
existing contract", "não muda a API", "não mexe no contrato", "preserva o contrato", "o contrato fica como
está": that is a cost the other options pay, not what the recommended one buys (CONVENTIONS.md, *Deciding what to
change*), and #1965's recommendation of a positional read rested on it, as the luaebpf session's D715 for
luainkernel/luaebpf#164 did in words the check did not list, "o contrato da #78 e os casos do scripts.sh ficam como estão" (luainkernel/harness#552). One that
spells the break as the cost of the option that makes it, "B breaks `bpf.map`'s API, which one test
uses", passes. It also names a recommendation that leaves unnamed an option offered above it, by its letter in a
comparison, "over A", "sobre A": the reason is what the option buys over each other, and #2202's D19
recommended one function under two names, the maintainer then asking what it bought over one name.
Where no option is lettered above it, one other named is enough.
It names too a recommendation that rests on what its option leaves undone or a path nothing uses,
whatever stands beside it: "adds nothing", "changes nothing", "não muda nada", "nothing in the tree runs
it", "ninguém usa", "leaves the root as it stands", "fica como está". Each holds for every option, so it buys none (luainkernel/harness#626, #393): the first body of
luainkernel/lunatik#2879 recommended documenting a limit because over B it "adds nothing to the root for
two sequences nothing in the tree runs", and one of those sequences was a package upgrade that removes a
kernel script while it runs, which the option left to a stop that exits 0 with the runtime registered.
The maintainer asked "o merito eh soh nao mudar o cli?", then "deveria ter um hook para questionar o
merito sempre". The check is that hook where each path already runs it, the reply `on-stop.sh` reads, the
options and the recommendation `decisions-render.sh` hands it from each item, and a body, a review or a
comment, a run's returns posted among them, and its message carries the three questions of the merit: what
reaching the defect takes, and whether a run reproduced it or only a reading found it; who uses the path,
in the tree and in the known consumers; and what the option buys over each other, beside what each costs.
The rows of the phrases are a table in the script, a family a row, and a reason that says what the option
does, "the stop takes down the runtime the run started", passes.
A tie and a size buy none either, and no list of phrases holds their words: "catches the same defect with
no new file, in 26 lines" passed the check, and the maintainer asked whether a new file was all the merit
(luainkernel/harness#719). So the reason is read for what is left once both are taken out: a tie, "buys
the same", "pega o mesmo defeito", and a size, a count of lines, files, scripts, functions, commits or
calls, or a comparison of one, "one file fewer", "tem 26 linhas contra 60", "the smallest change". Where
one was taken out and only words that say no gain are left, articles, prepositions, "it needs", "custa",
the recommendation is named; where any other word is left, "catches the deadlock B misses, in 26 lines",
it passes, whatever size it states. The reason over each rival, from its "over A" or "sobre A", is read
apart, the first with what stands before it, so a merit over one rival does not carry a size over another.
A span quoted counts there as a word, "adds `RCU_LOCKDEP_WARN` in one line" naming what it adds. The
reading errs to passing: a wording of the tie or a word of no gain it does not know is read as a gain.
That the option meets the need, keeps a contract or leaves the tests as they are ties it too.
An option is put ahead in words no recommendation opens with, "escolho (b), é a menor mudança", "I'd pick
(b), the minimal change", "(b) The one-line fix.", so the size is also read on three more lines
(luainkernel/harness#801): one with a verb of choosing, "recomendo", "escolho", "prefiro", "recommend",
"prefer", "choose", "I'd pick", from that line to the end of its paragraph; one that opens with an option's
letter, to the next such line; and the line of a merit, which ends an option's. The other readings of a
recommendation, the ID and the `🔎` line among them, are not asked of these. A line with no verb names its
option ahead only by a size that praises it, the smallest, the minimal, less, fewer, half, one line:
"(a) Two functions." describes, and "(a) Custa uma linha no Makefile." states a cost and passes, as does any
such line that says an option costs, needs, takes or adds. A label with such a size and nothing else,
"(a), the smallest change.", is named, since it says nothing of what the option changes; one that says it
is the smallest change that makes the defect unreachable, with what it changes, passes.
No phrase shows the incidence and the users, so the first two are asked of every decision, whatever its
words: a line above its recommendation that opens with `🔎` answers each question
of a row of a second table, whether a run reproduced it or only a reading found it, and who uses the path in
the tree and in the known consumers, by the words that say it, "ran", "a reading", "the tree", "consumers".
The line opens with the decision's kind, `defect:`, `limit:`, `need:`, `process:` or `text:`, or their
Portuguese words, which is one more row of that table, the word and its colon right after the mark: a
word further along, "the limit is", mentions a kind and declares none. A recommendation that documented a
defect a script run twice reaches passed, its line saying who reached it and no word saying it was no
limit (luainkernel/harness#748), so one of the kind defect is refused where the option its letter names
only documents it: the option opens with the act of documenting, "document it", "a clause", "a note", "a
sentence", "documentar", "uma cláusula", "uma nota", "registrar no", and joins no other act to it, "and
refuse the call", "e corrigir". An act said not to be done, "nothing changes in the code", and one whose
object is a piece of writing, "and add a note", join nothing. A limit nobody reaches passes with the
clause, and a defect of a page or of a doc block, which writing it fixes, is of the kind `text:`. The
reading errs to passing: an option worded as keeping what stands and saying so, or with the page as its
subject, is not read as documenting, and the kind is the session's word, which the check does not verify.
A decision without the line, or whose line leaves a question unanswered, is named with the question, and
each decision of a text carries its own, so a second decision does not borrow the first's. The check reads
that the answers are given, not that they are true: the line says what the session found, and the maintainer
reads it. A decision of `decisions-items.txt` carries it as a line beside `📌` and `❗`, which
`decisions-render.sh` lays out in `decisions.txt` under the legend "🔎 alcance e uso".
A decision, two lettered options and a recommendation, that carries no ID `D1` is named,
and so are two or more brought without a table whose rows open with their IDs: the maintainer answers
by the ID, `D3 B`, and asked for both after a reply that made him spell out which decision he meant.
In a text that carries an ID, a recommendation that does not open with its decision's ID and the
letter, `Recommendation: D3 B, because over A it ...`, is named too, since the answer he copies is the
ID with the letter (luainkernel/harness#348).

The form is read there, and whether a reason is true is not: two decisions of one day passed it with a `🔎` line
and a reason over each rival, and the maintainer found each reason false by asking who used what the option kept
and what already gave what it bought (luainkernel/harness#730). So where `DECISION_TRANSCRIPT` names the
session's transcript, as `on-stop.sh`, `review-post-guard.sh`, `pr-body-guard.sh` and `decisions-render.sh` export
it, `decision.sh` asks `decision-read.sh` for a pass of the item of each ID a text decides. The pass is of the
`harness-decision-reader` agent, a reader with none of the session's history that looks in the tree, in the open
pull requests and in the answers already given for what refutes each reason (the maintainer's D727 A).
`tools/decision-packet.sh` writes what it reads, the item of `decisions-items.txt` as it stands and, gathered with
`gh` at no token, what GitHub says: the threads the item names, the issues and pull requests that name the files
it names, the open pull requests with their files and the comments that answer a decision; it prints the launch
of `tools/decision-read.js`, one agent a decision. `decision-packet.cases` holds it to a diff larger than a pipe
holds, to one past the size GitHub gives a diff at, said so in the packet, and to a thread GitHub does not answer
for, which leaves no packet. `decision-read.sh` reads the pass from the reader's own run, as
`body-read.sh` reads the body reader's, through `reader-runs.sh`: the run read the packet named for the sum of the
item's lines, so an item edited after it is one nobody read, one unchanged is not read again, and a render or a
reply that names a decision of the file waits on no agent. The answer is read reason by reason, never for a last
word, since a reader measured on the issue answered that a decision held whose lines left it no gain over one
option. A decision is refuted where an earlier answer or a rule settles it, a claim of the `❗` line is false, or
an option other than A keeps no gain that holds. The session then changes the item, or answers under it, in a
`checked <letter or ❗>:` line, what it checked, which stays in the items file and, the item being another, is read
with the rest: no line of the session's passes an item. A refuted read of an item stands whatever another says of
the same lines. A render of an item with no pass writes nothing, as for any item it refuses; the Stop hook sends a
reply back once, so a decision an outage cannot wait for reaches the maintainer in the reply, said unread. A
project that keeps its own `decision` convention runs none of this, and a text no session posts, a `pr-body.sh`
run by hand, is read for its form alone. On the cases of `cases/decision-read/` a packet took 15 to 26 s and a
read 58 to 165 s and 0.3 to 1.0 M input tokens, cache reads included (2026-12-22); the agent's `maxTurns` bounds
it, and a run that spends them answers nothing, so the item stays unread. A change to
`harness-decision-reader.md` runs the reader again over those items before it merges, from a session that holds
the definition at the change, as the body reader's cases run: `D19`, `D18` and `D9` of `items.md` are refuted and
`control.md` holds, its packet without the line that names what GitHub says, where its question is answered now.

`push-guard.sh`, wired before a shell call, refuses a `git push` in a command that also runs a
rebase, a merge, a cherry-pick, an am, a revert or a pull, which runs a merge or a rebase, and one
from a tree with any of those in progress:
the one that stops on a conflict leaves HEAD on the base with the branch's commits still to apply,
and a push chained after it publishes that base as the branch. The push is a command of its own, after `git status` has
been read; `PUSH_OK=1` overrides the guard for a push meant while a rebase stays paused in another
tree. It refuses too a push that follows a `git commit` of the command unless `&&` alone joins every
command between them, `commands.sh`'s `joined` reading the join of each: a commit the pre-commit gate
refuses leaves HEAD where it was, and a push joined to it by `;`, a newline, `||`, `|` or `&`, which run
it whatever the commit returned, publishes the branch without it and reports it pushed, as
`git commit -m x; git push` did (luainkernel/harness#149). `git commit -m x && git log -1 && git push`
passes, and so does `git commit -m x && git log -1 | cat && git push`, since a pipe drops the status of the
command before it alone and only one right after the commit loosens the chain; a group, an `if` or a subshell between them is read by its own joins, so the push in it is
refused, and an alias, looked up as the one that runs push is, that runs commit is a commit. No
marker lifts it, `PUSH_OK=1` included. It also refuses a lease whose expected value is a full hash the
push's tree resolves to no commit, `git rev-parse --verify` read in that tree: git sends a full hash it
does not hold, and the remote refuses it as stale info, "failed to push some refs", with no word of the lease. On 2026-11-06
and 2026-11-10 a session completed a branch's head from the nine characters it had seen, twice a hash
that does not exist; the value is read from the checkout, `git rev-parse origin/<branch>`, and written out
in the lease, which the refusal spells. A lease with no value, or one spelled as a ref or an
abbreviated hash, git resolves before it sends, and refuses there when it cannot, and the guard leaves
it to git; `PUSH_OK=1` does not pass a lease it refuses.

It refuses too a push that writes the trunk, master or main, since `AGENTS.md` says "Do not commit
directly to `master`" and a change reaches it through the merge of a pull request, and no marker lets
one through, `PUSH_OK=1` included. It reads each refspec as git push maps it: the destination is what
follows the last colon, a `+` and the `heads/` or `refs/heads/` of a branch's full name taken off, and
`--all`, `--mirror`, `--branches` and the prefixes git takes of them, `:` and a pattern, which write every
branch the remote shares, are refused whatever they name. A destination under `refs/tags/` is no
branch, so `git push origin 'refs/tags/*:refs/tags/*'` passes, and so does `git push origin tag master`,
which git reads as `refs/tags/master`; `master` alone stays a branch, a word git resolves
(luainkernel/harness#664). A push with no refspec, or with `HEAD`,
writes the branch of its tree, read where the command names the tree with a `cd`, `pushd`, `-C`,
`--git-dir` or `GIT_DIR`, a `cd`, a `pushd` or an export of `GIT_DIR` moving the commands of its own shell
alone, as `commands.sh` places them: not those past a subshell, a pipe, a list a `&` ends or a `-c` string it
runs in, nor past one to no directory that no command before may have made, and an `env -C` or `--chdir`
moving the command it runs. `GIT_DIR` stands for the repository it names, `export GIT_DIR=` included and an
`export GIT_DIR` after an assignment of its own, which `commands.sh` reads as one written with the value
(luainkernel/harness#211), its path
literal or a variable an earlier command of the same shell surely gives a literal value, by an
assignment alone or an `export`, and no other word names, as `commands.sh` expands it; a tree named by
another variable, unset, given by a substitution or by a command the shell may not run before the push
or in its shell, is read as the directory the command runs from or not at all
(luainkernel/harness#150). A push with no refspec, or with a source and no destination, goes where the
tree's configuration maps it, as `builtin/push.c` reads it: the push refspecs of a remote, read over every
remote so that a group, `remote.pushDefault` and `branch.<name>.pushRemote` need no reading, its
`mirror` flag and `push.default=matching`, refused as `--mirror` and `:` are, and under
`push.default=upstream` or `tracking` the branch's `branch.<name>.merge`; `HEAD` git maps through none
of them. A pattern among a remote's push refspecs refuses a branch named alone, which it may map onto
the trunk. What the guard reads in no tree is refused: a `-c` or `--config-env` of a key under `push`,
`remote`, `remotes` or `branch` given to a push, one under `alias` or `include` and a `GIT_CONFIG`
variable given to any git, which an alias makes a push, and an alias, looked up in the tree git runs it
in, that runs push, itself or through another alias (luainkernel/harness#208). An alias the same call
writes is in no tree when the hook runs, so `git config alias.p push && git p origin HEAD:master` passed
(luainkernel/harness#687): what a `git config` or a `git clone -c` of the call gives a key `alias.<name>`
is read beside the tree's values, handed to the lookup as `-c`, and every value is read and followed through
the aliases it names, so a later write in the call hides none. A call that writes an alias and runs no push through it passes. An alias the
lookup cannot be handed is read nowhere: that of the file an `include` or `includeIf` key names, of a
section `git config --rename-section` turns into `alias` or `include`, under a key of another form, as
`alias.<name>.command`, or with a value the shell writes. A call that makes one is refused where it also
runs a word git has no command of, `git --list-cmds=main`, which that alias may define. A tree that does
not exist yet is looked up from `/`.
A push with a word the shell may write over, or whose program the reader leaves unknown, is refused as
`rewrite-guard.sh` refuses it, and no marker lifts it: the destination or the option the word becomes is
not the one the guard read (luainkernel/harness#145).

The hook runs before the command, so the branch and the configuration it reads are not those a push finds
after a command of the same call changed them: `git checkout master && git push origin HEAD` on a feature
branch, `git worktree add <dir> master` or `git clone` before a push from the new directory, which is no
repository yet, and `git config push.default upstream && git push origin a` passed, each writing the trunk
(luainkernel/harness#663). The guard reads each git command before the push, and `gh pr checkout` and
`gh repo clone`, `create` or `fork`, one in a substitution, a loop or a function among them wherever it
is written. A push of `HEAD`, `@` or no refspec is judged by the branch of its tree and by every branch
those commands name,
`checkout`, `switch`, `branch -m`, `symbolic-ref`, `stash branch` and `bisect reset`, and, where its tree
is no repository yet, `worktree add`, `clone` and `init`, so it is refused where one of them is the trunk or
where the guard cannot read it, as after `checkout -`, `--track`, `gh pr checkout`, a `clone` or an `init`
with no `-b`, or a name the shell writes. A push of no refspec or of a source alone is refused after a
`git config` that sets or removes a key under `push`, `remote`, `remotes`, `branch` or `include`, after
`git remote add --mirror`, and, under `push.default=upstream` or `tracking`, after a `checkout`, `switch`,
`branch` or `worktree add`, which may set an upstream. A push that names its destination,
`<src>:<dst>`, passes each of them, as do a source alone after a branch change under another
`push.default` and a push after a command that names a branch that is not the trunk,
`git checkout -b claude_x && git push -u origin claude_x`. The guard does not tell one tree from another,
so `git -C <other> checkout master` refuses a push of `HEAD` beside it, and it reads no `&&`: a branch a
command names stands beside the one its tree has when the hook runs, so a push of `HEAD` from a tree on
the trunk is refused however the call leaves it.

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
