# Checks

`tools/checks/` holds the mechanical checks the harness shares, and a project keeps its own in its
own `tools/checks/`, which its rules describe. The index below holds a line for each, the first sentence of
its header; the header and the section on it here say the rest.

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

`context-budget.sh` holds to a ceiling of bytes the sum of what a session of a checkout loads before
its first turn, and again on every request, and `pre-commit` runs it, so it fails the commit and the
`Checks` run of every tree that runs the mount's gate: its `CLAUDE.md`, or its `AGENTS.md` where it
tracks none, as Claude Code reads them, each file they import with `@` followed to its end, and each
rule `.claude/rules` holds that names no `paths`, through the links into the mounts, a file reached
twice counted once, each as the index of the repository that tracks it holds it. From 2026-10-09 to
2026-11-22 the one AGENTS.md the harness's and a project's replaced grew from 42268 bytes to the 66014
the two weigh (luainkernel/harness#6, D172 D), and a ceiling on each file moved no total:
luainkernel/lunatik@ca96f6ffe took Lunatik's AGENTS.md from 24121 bytes to 3915 and left the 40906 of
the harness's files every project carried, and a layer's rules that name no paths, 60058 bytes, were
read by nothing (luainkernel/harness#361). In the harness's own checkout the sum is of what a project
loads of it, its AGENTS.md, its CONVENTIONS.md and its rules that name no paths, a worktree of it too, held
to a line of the check; a project's ceiling is the `budget` key of its `.agents/harness.conf`, and 24576 where it names
none. When it fails it lists each file by its bytes, largest first. A lesson that needs room moves an
older passage to the check, the skill or the path rule that holds its subject, and a pull request that
moves a ceiling says why.

`links.sh` names each link under `.claude/` that the index of a checkout tracks, mode 120000, whose
target resolves to no file or directory, beside the target it records, and `pre-commit` runs it, so it
fails the commit and the `Checks` run of every tree that runs the mount's gate. A project links its
rules, agents and skills into the mount file by file, and a move of the mount across a release that
removes or renames one leaves the link pointing at nothing: Claude Code skips it without a word, the
rule stops loading for every session and agent of the project, and no gate failed until a review read
the release's notes and listed the directory (luainkernel/harness#448). It reads every tracked link and
not the ones a commit changes, since the commit that moves the mount changes the mount and no link, and
resolves each target against the checkout, through the mount at the commit the checkout holds, as a
session reads it. A link no index tracks is not read, and a checkout with no tracked link under
`.claude/`, the harness's own, passes. The hook holds each commit made with it, and the `Checks` run,
which stages a pull request's diff over the head's tree, the head: a commit made past the hook, in the
middle of a pull request whose head repairs it, is read by neither. Its cases run over a fixture of a
project with a link to a rule and one to a skill the mount holds, one to a rule and one to a skill it
does not, one the mount dropped after the commit and one by an absolute path.

`unlinked.sh` names each rule of `.agents/rules` and each skill of `.agents/skills` that a project loads and
no link the index of a checkout tracks under `.claude/rules` or `.claude/skills` reaches, as
`unlinked: <path>`, and `pre-commit` runs it, so it fails the commit and the `Checks` run of every tree
that runs the mount's gate. Claude Code loads a rule or a skill of a project through the link `.claude/`
holds to it, and one the harness gains after the project linked its files loads in no session of it,
without a word: `c.md`, `api.md` and `design.md` loaded in neither Lunatik nor luaebpf, and `links.sh`
names a link that points at nothing and not the one that was never made (luainkernel/harness#546, "a
forma como foi separado o harness prejudicou a todos os projetos"). What a project loads is the rules and
skills of its own tree, of the layer that mounts the harness where it mounts it through one, and of the
harness, the nearest first: a file of the layer under the name of one of the harness's stands for it, as a
`converging` copy does, and the harness's is not asked (luainkernel/harness#841). A link to a file of the
project's own counts under any name, and one to a mount's when it has that file's name and resolves to it:
a name that matches does not, since a file of the project's own under the name of a mount's, as Lunatik's
`c.md` and `api.md`, or a copy of one, loads in place of the mount's, and the `omits` key of the project's
`.agents/harness.conf` declares it, a rule by its file name and a skill by its directory, as it does a rule
of a mount the project does without, and a hook of a mount it does not run by its script, which
`settings.sh` reads, below. No key leaves out a file of the project's own. With `--write` it makes
the links, relative: each one missing or dangling, and for a mount's file one that resolves into another
mount, as to the harness's where the layer came to carry a copy. It leaves a file or a directory that
stands there, a link to anything else and a `.claude/rules` or `.claude/skills` that is itself a link,
which it would write through, names what it left and exits 1, and a second run writes nothing. The bump of
the mount runs it, as it runs `settings.sh` and `claude-md.sh`. Of a checkout of the project's repository it
reads the mount that checkout holds, at the path the project mounts the harness at, a layer's mount of it
included, so the commit that bumps the mount fails until it links what the bump adds or names it. A
commit in a worktree runs the hooks of the repository, the main checkout's scripts, while the worktree's
links resolve into its own mount, so read against the script's own mount every rule and skill of a
worktree was unlinked and every commit in one failed (luainkernel/harness#598). Of another repository's
checkout, as a project of a workspace's, it reads the harness this script is in. Where the checkout holds no mount there, a worktree whose
mount is not checked out or one of a branch from before the project mounted it, it compares nothing,
says so on stderr and passes: a mount left out under links that point into it is `links.sh`'s to fail. A
project that tracks nothing under `.claude/rules` and `.claude/skills`
loads its rules by no link, and the harness's own checkout loads none, so each passes silent. Its cases
run over a fixture of a project that links every rule and skill, one that names a file of its own under
`omits`, one that names what it lacks, one that lacks a rule, one that lacks a skill, one with a file of
its own under a rule's name, one with the skills copied, one whose link no index tracks and one that links
rules and no skill, a layer that links a rule of its own beside the mount's with and without `omits`, and a
project of a workspace whose `omits` comes from its own `.agents/harness.conf`, from the file of the
checkout of it the workspace holds and from the workspace's `.agents/projects/<path>/harness.conf`; and over
a project that mounts a harness holding a copy of the check, run with the `GIT_DIR` a hook exports and
without it, its worktrees with every link and with one removed, with a mount bumped past a rule, with a
mount not checked out and from before the mount, a worktree of a project over a layer, of a project that is
itself a submodule and of the harness's own checkout, and another repository's checkout; and, for
`--write`, a project that lacks one link and projects over a layer that track none, or hold a link to the
harness's copy of the layer's rule, a dangling one and a copy where a link goes.

`unmarked.sh` names a passage of the project's own `AGENTS.md`, `.agents/rules`, `.agents/skills` and
`tools/checks` that names nothing of the project. The split of the harness classified each file whole, a
rule that mixed what binds every project with what speaks of Lunatik alone stayed in Lunatik's tree, and
nothing on the machine stopped the next lesson a session wrote into one tree from staying there
(luainkernel/harness#546). A passage is a bullet or a paragraph of a Markdown file, and any other file,
a check script among them, whole. It names something of the project when it carries the project's name
as a word, a path of its tree that the harness holds none of or a directory of one with its slash,
`lib/`, the name of a file under `tools/` or `.agents/` that the harness has none of, a path that the
`code`, `api`, `tools`, `unread`, `generated`, `vendored`, `host` or `own` key of its `.agents/harness.conf`
matches, or a check its `edit`, `advisory`, `commit` or `range` key names; `AGENTS.md` and the paths both
trees hold name nothing of it. A passage that names none binds every project, so it goes in the harness
or names what makes it the project's. A Markdown passage is read over the lines the change adds,
against `CHECK_BASE`, since a sentence appended to a bullet that names the project is a passage that
names nothing, and a file whole over its text. An edit that leaves its lines with no more letters than those
it replaces adds no passage: a cut that takes the project's name out of a passage already there writes no
lesson. The check counts letters alone, so a new passage written over a longer one passes too, and the review
reads it. Where the base does not resolve, as in the first commit of
a repository, every line is one the change adds, since `added()` of `added.sh` answers `all` there, for
each check that sources it (luainkernel/harness#557).

The change that adds such a passage fails: the check prints `<file>:<line>: unmarked: ...` at the line it
adds and exits 1. `pre-commit` runs it over the index, `CHECK_STAGED=1`, which prints those passages alone,
so a file edited after staging is not what is read and the commit and the `Checks` run of every tree
that runs the mount's gate fail; `on-edit.sh` hands the finding back at edit time, on the lines the
edit added. A passage already there is printed too, and fails nothing, in the annotations of
`advisory.sh` over a pull request, for the audit of a tree to move to the harness or mark. It skips
the harness's own checkout, a file outside those four paths and one in a directory of `tools/checks`,
and it reads words, so a passage that names a word of the project's is not read as generic: the check
leaves to the review what it cannot tell, and names what names nothing at all. What the harness holds is
read in the mount the file's checkout holds, so a worktree with its mount at another commit is judged against
that one. At the pin Lunatik
holds it names, among others, passages of its `kernel.md`, `c.md` and `api.md`. Its cases run over
projects with a bullet that names nothing, one that names the project, a file, `lib/`, a path its `api`
key matches, a check and a file of its tools, one that names what the harness holds too, a bullet
already there, one the change appends to, one it makes longer, one it makes shorter, new files of each of the four paths, the
index against the working tree, the first commit of a project, a project of a workspace read through its own
`.agents/harness.conf`, through its worktree's and through the workspace's file for it, a layer whose `own`
key marks a path the harness holds too, and the harness's own checkout.

`provenance.sh` names, in the harness's own Markdown and in the comment lines of its scripts and workflows,
what says where a passage came from in place of what to do: an issue or a pull request, a decision by its
number, a date and words in Portuguese. A reference after `waits for`, `waits on`, `until` or `blocked by`
passes, as do a code span, a fenced block and the cases of a check. `pre-commit` refuses the lines a commit
adds, and `on-edit.sh` hands back the ones an edit adds, so a line already there fails nothing until it is
edited, while a run over a file by hand names every one it holds. The text of any other repository is not
read. It reads words, so it does not see a story told with none of these.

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

`body-identifiers.sh` reads commits rather than files, commits or a rev-range, and names the
identifiers a body carries that appear neither in the commit's diff nor in the code at that commit: what a folded fixup removed, the body
written before the squash still explains. A kernel symbol a body cites
for what the code does not do is named too, so the report is read, not obeyed.

`terminator.sh` reads a C file for a store that terminates an array, `x[n] = '\0'`, and names it when
no call in the file that reads a C string takes that array: a byte written for one reader stays
written after the reader goes. It annotates, since the reader
can sit in another file behind a pointer the array is handed to.

`function-shape.sh` reads a C or a Lua file for the shapes of a function that is more than one job, in the functions the diff against `CHECK_BASE` touches: a lock taken at
more than one site of one function, where the section between is a helper of its own; an allocation
and a raise in one function, where a buffer a raise passes is freed on every raise path and a
userdata the collector frees is the shape; a function past thirty lines or nested past two blocks,
which is more than one job; a per-item buffer sized by a maximum, `n * LUARCU_MAXKEY`, which is packed by each item's length;
a function that existed before the change and grows by five lines or more of it, whose new step is
a helper of its own; and one condition tested at two sites of one function, the bracket of a guard,
which is a pair of helpers that mirror. A Lua function is held to the same length and depth and
to four branches, and named where the change adds it or grows it, in lines or in branches, past them: #2202
grew `call.CALL` by a fifth arm in 24 lines and #948 grew `declare` to 38 lines and ten branches, and
the maintainer asked that both be modularized and that the harness stop the flaw coming back. Its
`if`, `elseif`, `for`, `while` and `repeat` count as branches, and a function the change edits without
growing it is not named. The check annotates: a lock
retaken after a wait is a shape the reader decides on, and the review answers each line it prints with
the function's jobs listed and the fixup that splits them or the reason they are one.

`comment-style.sh` reads a comment line inside a function past the width as it reads a trailing one, and a C or
a Lua file for one statement that carries two comments, a line above it and one on its line, a braceless
`if` and the line under it being one statement. #2729 carried both in `lunatik_defer`, where the
maintainer found the comments "ruins", and its review passed them; Lunatik's tree held two other
lines of them. A comment on a condition that says what it tests is a predicate not named yet
(`.agents/rules/comments.md`), which no read of the line tells from one that gives the branch its
reason: 20 of the 31 comments on a condition in Lunatik's core and bindings give it, #2729's among them,
so the review reads each.

`comment-siblings.sh` reads the lines a change adds, against `CHECK_BASE`, for a comment on one
definition of a block whose other definitions carry none: a run of `#define` lines, the members of a
struct or a union, or a run of Lua `local NAME <const>` lines. Either each has a reason worth a line
or none does, and the reason they share goes in the commit body. It runs at edit time
and over a pull request's diff and annotates, since a definition can hold the one constraint its
siblings do not.

`comment-style.sh` reads a line's comment, and `comment-siblings.sh` a Lua line's, from its first opener
outside the strings that open on the line, as `comment()` of `comment.sh`, which both source, finds it: a
`--` in a Lua string, a `/*` in a C one and a `#` in a shell one are text (luainkernel/harness#249).
`lua-style.sh` sources it too and reads a line's code up to that comment, so a block, a require or an
append is read past a `--` inside a string (luainkernel/harness#276).

`lua-style.sh` reads a Lua file for the shape rules of `.agents/rules/lua.md` a line-based read can find: an `if`/`elseif` whose branches repeat the same steps, which is a dispatch table
or a helper; one table of arguments spelled at two call sites, which is declared once, named where
the change adds or edits one of them, since a pair the change leaves is not its to fix; and a
function of more than one statement written inline as a table field, which is a named local
function. It runs at edit
time and over a pull request's diff and annotates rather than fails, since two registrations that
share three fields can be two different hooks. It also names a block of four lines or more that a
change adds, read against `CHECK_BASE`, and a script beside it already carries, which is a module they share.
It names a module a file requires twice, which one local holds, as `.agents/rules/lua.md` asks of `linux.genl`,
and an append spelled `t[#t + 1] = v`, which is `table.insert`. It reads the file's own requires: one inside
a long string or comment is text, or a chunk the file hands elsewhere, as `bin/lunatik` hands two to `dostring`.
It names a local at the top of a file of the Lua that runs once on the host, as the `host` key of the
project's `.agents/harness.conf` names it, that a change adds against `CHECK_BASE` and that
takes nothing but functions or tables of a module the file requires into a local, or of the standard
library, `local format = string.format`, `local alu, jump = insn.alu, insn.jump`: a cache of what the
module names, which every compiler pull request of the 2026-11-11 round carried and the maintainer
asked of, "why caching?", of the compiler, which runs once on the host; the Lua the kernel runs keeps
its localized stdlib. A constant the module exports, a field in capitals, a module taken as
`require("linux.xdp").action` and a value computed from a field are not aliases and pass.
It names an `if` that a change adds over one value whose arms are one assignment each: `if not x then x = d end` and
`if x == nil then x = d end`, which are `x = x or d`, and `if x then t = a else t = b end` over one target, in
three lines or five and in one, as `local n = counts[k]; if n then counts[k] = n + 1 else counts[k] = 1 end` is. An arm
that does more than assign, a test of more than the value and a return of the default, which the rule leaves to
the `if`, are not named. A line-based read cannot see where `false` reaches the value and means something, as a
license of `false` does where `programs.lua` keeps `if program.license == nil`, so the line it names is
answered with the reason the `if` stays (luainkernel/harness#592).
It names an `if` or an `elseif` that a change adds and that tests a field of a table's row for its truth,
`if not kinds[kind].keyless then`, or a local that holds one, `local indexed = kinds[kind].indexed` above
`if indexed and`: the row names the function that does the step. A field compared, called or indexed is not named, nor
is one read through a local that holds the row, `row.keyless`, which a line-based read cannot tell from a field of
an object. A row that keeps a state and not a kind, `runs[id].done`, is named too, and is answered with that.
It names a parameter or a local of one letter that a change adds, `local function register(f, pc)` and `local n = #list`
among them, which the rule names for what it holds: the index, or the key and value, of a `for` and the `o` of
`local o = self:new()` are not named, and a one letter name already in the file is not, since its rename is a
change of its own (luainkernel/harness#595). A parameter list split over several lines is not read.

`luals.sh` reads the Lua files given with lua-language-server and the tree's `.luarc.json`, over the
tree from its root as the editor opens it, so that a name another directory declares resolves, and names a
local or a function declared and never read and a global assigned where a local was meant; a `require` nobody reads loads its module into the kernel and keeps
it there for the runtime's life. The configuration turns off what the server infers about types the
bindings' C never declares to it, and says why beside each. It runs at edit time and over a pull
request's diff, and says so where the server is absent. A finding is matched to its file by the path as
the server spells it, percent-encoded, so a path that holds a space or a byte past ASCII is read as any
other (luainkernel/harness#306).

`inline-code.sh` reads the lines a change adds to a shell script, against `CHECK_BASE`, for the code of
another language it carries: an interpreter of Lua, Python, Perl, Ruby or Node that runs code from its
`-e`, Python's `-c`, or from a heredoc when it is given `-` or no script, and a heredoc a command writes into a
file named `.lua`, `.py`, `.pl`, `.rb`, `.js` or `.c`. That code is a file of its own beside the script,
as the maintainer decided in the review of luainkernel/lunatik#2724, "isso eh sujo e deveriamos ter
regras contra isso no harness.. claro que tem que ir prum arquivo proprio"; awk and sed one-liners stay.
It runs at edit time and over a pull request's diff and annotates, since it reads lines and not the
shell's grammar: a `|` inside a quoted message opens a command there that the shell never runs.

`shadowed-readers.sh` reads a C file for a struct field a change adds to keep its own copy of a value another
field carries, whose trailing comment names that field (`kp.addr`, `hook->nfops`), and lists the readers of the
other field the file still has, since a copy has decided that the two can differ and each reader then has to say
which of the two it wants. On luainkernel/lunatik#795 the copy was justified to the kernel line and the handler four lines above kept
reading the original. It runs at edit time and over a pull request's diff, against `CHECK_BASE`, and annotates:
it prints the readers and does not judge them. A file that is no C source or has no diff is skipped.

`cppcheck-tests.sh` runs `cppcheck` over a userspace test C file under `tests/`, `*.bpf.c` and the code of
the kernel left out, for the resource leaks, uninitialized variables and bounds that `-Wall` and a green test
miss, and prints what it finds, whose paths are read before they are trusted. It runs at edit time and over a pull
request's diff and says nothing where `cppcheck` is not installed.

`kernel-answer.sh` reads commits rather than files, commits or a rev-range, and names one that builds a mechanism
over a kernel primitive, RCU, a lock, a reference count, a module reference or deferred work, with a new function
or field, in a body that cites neither a `Documentation/` page nor one of that family's own facilities: the
kernel has usually answered the problem already, and the comparison belongs in the body where the reviewer
reads it. `Documentation/RCU/whatisRCU.rst` says "Will readers need to block? If so, you need SRCU", and
luainkernel/lunatik#1158 spent four review rounds and a crashed host on a snapshot and a deferred-free list
for it. It names too a field added beside an embedded kernel object that records the same fact itself, a
`bool` beside the `hlist_node` whose unlink already leaves `pprev` NULL, with what the object says. It
annotates, since a body can cite the page and still not read it; `advisory.sh` runs it over each commit of a
change.

`empty-units.sh` reads a built tree for an object of its own C that defines no symbol, `nm --defined-only` of
the `.o` beside each tracked `.c` the `code` key of the project's `.agents/harness.conf` names, less
`generated` and `vendored`, and fails naming it: a unit wholly under a guard the kernel it built against leaves
unset, `IS_REACHABLE(CONFIG_CRYPTO_ECDH)`, compiles to nothing and the build passes without it, so
luainkernel/lunatik#2360's `crypto.kpp` was compiled on no kernel the CI built until the job set the option. A
project's build runs it after the build, as `bash harness/tools/checks/empty-units.sh`; it takes the tree as its
argument, the current one by default, and reads a source whose object was not built as nothing.

`test-harness.sh` reads a test of the project's suite, a path the `tests` key of its `.agents/harness.conf` names,
for what the test cannot detect: a script that runs `lunatik run` and reads neither the exit status nor the
output, so a broken `require` reports as a pass, a dmesg check alone included; a skip on `srcversion` alone,
which proves the loaded module is the installed file and not that the file carries the fix; a message its
header says `check_dmesg` reads that the `KTAP_ERRORS` of the suite's `lib.sh`, the first one up from the test,
does not match; and, in a test's Lua script, a case run under a condition, which reports nothing when the
condition is false while the script's one KTAP line counts it as passed, and a case harness taken from a module
other than `tests.lib`. It runs at edit time and over a pull request's diff and annotates, since it reads lines:
luainkernel/lunatik's `tests/runtime/percpu_object` ran its failing case only on more than one CPU, and
`tests/linux/errname` took `test` from a module that no longer held it, in a merge that did not conflict.

`kthread.sh` reads the Lua of the project's own tree, the paths its `code` key names less `generated` and
`vendored`, for a loop that polls `thread.shouldstop()` and gives the CPU up nowhere in its body: through
`linux.schedule()`, a function of the file that calls it, or a receive, an accept, a wait or a sleep with a
bound (`kernel.md`, *Execution contexts*). A thread that polls and spins never lets the runtime stop it: the
reader and writer bodies of luainkernel/lunatik's `tests/rcu/object_grace` and `map_sync` looped on
`shouldstop()` and a deadline with no pause of their own until luainkernel/lunatik#1167. It runs at edit time and over a pull
request's diff and annotates, since it knows a pause by its name.

`copied.sh` reads the functions a change adds or edits in the C of the project's own tree, the files its `code`
key names less `tests`, for a run of 16 tokens that a function of the C its `vendored` key names spells too, in
sequences of eight no other C file of the tree spells: code another project wrote is reused, not copied
(`code.md`). A function under a
`based on <function>() @ <path>` note follows that method on purpose and is not named. It annotates, since a
run can be the one way to write a loop, and reads nothing where the project names no vendored code or the
submodules are not checked out.

`hardcoded.sh` reads the lines a change adds to the library Lua of the project, the files its `api` key names less
`generated` and `vendored`, for a value spelled by hand beside a comment that names where the kernel defines it, a
number beside a kernel symbol or a C source, or constants picked by name beside the C source that defines their set:
a kernel constant is read from the `linux.*` table the build generates (`lua.md`). On luainkernel/lunatik#2235
`local SKB_LOAD_BYTES <const> = 26 -- BPF_FUNC_skb_load_bytes` and on #2202 `MAXSTACK = 512 -- MAX_BPF_STACK`
drew "why hardcoded?" from the maintainer. It runs at edit time and over a pull request's diff and annotates,
since a comment can name the symbol a value was checked against.

`deferral.sh` reads the lines a change adds to the C of the project's own tree, the files its `code` key names less
`generated`, `vendored` and `tests`, for a deferral: a work, a delayed work, an irq_work or a tasklet, and a call of the
project's own that defers, the names its `deferral` key holds. A hazard is refused in its context before it is
engineered around (`kernel.md`, *Hazards and refusals*), and luainkernel/lunatik#1622 carried a thread's stop handed
to its deferral, a back reference and a flush at its module's exit until the maintainer asked why the flush was
needed. It runs at edit time and over a pull request's diff and annotates, since a deferral can be the kernel's
answer to a release in atomic context; the commit body names the refusal each line it prints was weighed against.

`core-helper.sh` reads the lines a change adds to the C and the Lua of the project's own tree, the files its `code` key
names less `generated`, `vendored` and `tests`, for three in a row inside a function, 30 characters or more and two of
them calls, that the same file, another of its language or one of a repository beside the tree already spells in the
same order, read with the arguments left out, but the constants a Lua call names, which say what the step does; the line that names a Lua
function counts as one of the three. A field of a table constructor is a value and no step, so its lines are passed over,
but for those of a function the table holds: two constructors that fill their fields by the same calls repeat
no step. The sequence is one helper, in C in the header its `helper` key names when its calls are the core's, as `lunatik_pushfail`
spells `lua_pushnil`, `lunatik_pusherrname` and `return 2` in luainkernel/lunatik, where three bindings
wrote them each on its own. In Lua, three handlers of luaebpf's compiler spelled a jump and the state it carries, which
one helper now holds. The repositories beside a tree are its submodules and,
in a session, the project that mounts the harness with its own submodules and projects: luainkernel/luaebpf's command
repeated `bin/lunatik`, of the repository that mounts it, which a CI that checks luaebpf out alone does not hold. It runs
at edit time and over a pull request's diff and annotates, since two encryptions that set up one request each are two
callers of the kernel's API and not a helper missing; the review answers each line it prints with the helper or the reason
the calls are the API's sequence. A file the change creates and has not staged is read beside the others it is handed
with.

`author-email.sh` reads a rev-range and names a commit whose author email is not the one the base
uses most for that author's name: a rebase or a squash done from another checkout signs the result
with that checkout's identity. A review and a pull request's preparation run it over
`origin/master..HEAD` before anything is pushed.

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
`release-publish` and `delete-branch`, each the script of that name under `tools/write/`, run with the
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

Its `release-publish` route is how the session publishes a release of the harness: the classifier
refused its publish of luainkernel/harness v0.1.1 twice on 2026-12-03, as "Destructive or Unwanted
Actions" and then "Undermining Oversight", where the maintainer had answered on 2026-11-22 "correcao, vc
que publica, nao eu", and the publish waited on his "publica a v0.1.1". It hands `release-guard.sh`, as
a hook input, the write that publishes the draft, and runs it only where the guard exits 0: a draft of
the harness's own repository, or of a judged one, whose tag is `v<major>.<minor>.<patch>`
and held by no ref yet, cut on a full SHA of the default branch, since GitHub reads a branch's name at
the publish, whose workflow runs all passed and which carries the `agent-review` status `merge-guard.sh`
asks of the pin of a bump; a judged repository takes neither the status nor a workflow run,
since its merges took neither, but one whose CI failed stays refused. Both guards read the workflow
runs and not the check runs, which GitHub gives a fine-grained token no permission for, and
`release-guard.sh` names in its refusal a lookup GitHub did not answer. Its arguments are held to a
repository's name, a number and a tag.

`release-guard.sh`, wired before a shell call, refuses a command of the session's own that publishes a
release: `gh release create` or `new` with no `--draft`, `gh release edit --draft=false`, a `gh api` POST
to `releases` that does not say `draft` true, in a field or in the JSON of `--input`, and a write to
`releases/<id>` that says a draft other than true, so the route above is the one way a release of the
harness, or of a judged repository, is published. It was read by that route alone until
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

`tools/stale-branches.sh` names the branches that route would take, over each `<owner>/<name>` it is
given: the route deletes the one branch it is handed, and a merge whose session skipped the delete left a
branch nobody listed again (luainkernel/harness#809). Its predicate is the route's, a name the route's
pattern takes and a tip that is the head of a closed pull request of the repository's own branch that
merged or that the account gh is authenticated as opened, the newest such one named, even where a later
pull request does not qualify. It adds what the route does not read and the merged skill asks, that no open
pull request has the branch as its head or base, and leaves the default branch out. A fork's pull request
names no branch of the repository. It reads the branches with their last commit dates by GraphQL and every
pull request by REST, a hundred a page, so it makes no request a branch: a run over luainkernel/lunatik
took 21 s on 2026-12-23. A page GitHub does not answer names the repository, and no list of it is printed. `tools/checks/cases/stale-branches.cases` holds each row over a gh
its fixture writes, which answers no other call.

`tools/restack.sh` moves an open pull request, and each open one stacked on it, onto the present head of
its base: the `merged` skill, section 3, spelled it as commands a session composed, and a stack cost a call
and a refusal for each branch it forgot (luainkernel/harness#827). The chain is read by GraphQL from the
bases of the open pull requests, one from a fork named and left to its author. The old head of a base is
the highest commit the branch holds of a head GitHub records for it: its present one, those the pull
requests of that branch merged with or had before a force push, and the same of each base the pull request
had before, a retarget by hand or by the deletion of the merged branch. A merge base on the default branch
is none, but for a pull request there that had no other base or holds the commit the merge of one put
there, so it stops, before it moves anything, rather than replay the commits of the old base, and takes
`<pr>=<old head>`, a commit the branch holds. It rebases in `scratch/wt/restack-<N>`, whose git directory
keeps the head the chain's base had and each new head, so the run after a conflict rebases no branch a
second time, and makes again a rebase git refused to start. A branch whose patch its base took whole gets
no push, which would leave its pull request empty. It moves each local branch of the chain that holds
nothing past its old head and that no worktree has checked out, since no order of the pushes passes
`rewrite-guard.sh` while one keeps a dropped commit, and names each other local branch that does. It reads
GitHub and pushes nothing. `tools/checks/cases/restack.cases` runs it over repositories its fixture builds,
with a gh that answers the two queries, and hands the printed pushes to `rewrite-guard.sh`.

`tools/ci-wait.sh` is how the session waits for a CI: it returns once every workflow run of the commit
and every check run, at least one, completed, prints the check runs with their conclusions, and exits 0
where each passed as `merge-guard.sh` reads a pass, and 1 at once on a request GitHub does not answer. A
workflow run that ends with no job, a startup failure or a run that waits on approval, creates no check
run: where the commit has none, the runs that did not pass are printed in their place, exit 1. A commit with
neither a workflow run nor a check run at six polls, 20 seconds apart, is one no workflow runs on, as where
each starts only by hand or is filtered by paths: it exits 3 and leaves the merge to `merge-guard.sh`. Until
luainkernel/harness#555 it waited for either commit with no end, and the lander of `land.js` with it: the
three runs of luainkernel/lunatik at c11c0f9d4 ended `action_required` with no check run. GitHub created the
first run of a head 4 to 14 seconds after its push, over the 131 pushes to an open pull request of
luainkernel/harness that got one, read on 2026-12-22, so the 100 seconds from the first poll to the sixth
outlast that start; a run GitHub creates later is `merge-guard.sh`'s to read at the merge, but where
it reads no CI, in a judged repository or for a merge it leaves to the project's own rule.
On 2026-11-28 three waits spelled by hand read their count through a jq filter that failed on every poll,
`[...] | length, (.check_runs | length)`, which hands the second term the array, and two bumps whose CI
had passed sat unmerged until the maintainer asked "nao eh vc quem mergeia?". It runs in the background,
and its exit 0, or 3, makes the merge the next call. With `--once` it reads the CI once and waits for nothing: a run
not ended prints as pending and exits 1, and so does a passed workflow run with no check run yet, while a commit with
neither run exits 3 at once.

`tools/worktree.sh` makes and removes a worktree of the repository it runs in, one call each, where by
hand they were `git worktree add`, `git submodule update --init`, `rm -rf` and `git worktree prune`, each
a request that carries the session's whole context (luainkernel/harness#771). It reads
`git worktree list --porcelain`, whose first entry is the main checkout: a name with no slash is
`scratch/wt/<name>` there, and a path with one is absolute. `add` makes the worktree detached at a ref,
or on a new branch created there, fills its submodules and prints its path alone on its standard output;
`rm` drops it with `git worktree remove --force`, which takes one with submodules, and prunes. Exit 1
where it refuses: to `add` a path that exists, an empty directory among them, and a new branch a worktree
has checked out, naming that worktree; to `rm` what git refuses there, the main checkout, a directory
that is no worktree and a locked one, and a worktree that holds a modified, a staged or an untracked file,
in a submodule too and whatever the configuration hides from `git status`, printing that status, unless
`--force` follows the name; and a name where the first entry is no checkout, as in a submodule. A
submodule that does not fill leaves the worktree there, exit 1. A commit made in a worktree's submodule
and pushed nowhere goes with the worktree, whose git directory holds it, as with `rm -rf`.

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
`<notes>.json`, the JSON the POST sends, named `<the repository's name> <tag>`, a harness release's name.
`tools/checks/cases/release-packet.cases` holds what it prints and refuses, over a checkout and a gh its fixture writes.

`tools/complexity.sh` prints the `complexity:` label of a pull request from `.additions`, the lines it adds as
GitHub counts them, and with `--set` writes it, where the session wrote it in calls of its own: 240 requests
past the first of an occasion over the 30 days to 2026-12-22 (luainkernel/harness#759). `--set` reads the
`complexity:` labels the pull request carries and, unless the computed one is the only one, removes each other,
adds it and reads them back, and it touches no other label. It refuses, exit 1, a read GitHub
does not answer, with nothing written where that read comes before the write, and labels read back that are not
that one alone, a write GitHub refused among the causes, and it says which; a usage error exits 2.
`tools/checks/cases/complexity.cases` holds what it prints and writes, over a gh its fixture writes.

`fixup-guard.sh`, wired before a shell call, refuses opening a pull request whose head, compared on GitHub
with its base, carries a `fixup!`, `amend!` or `squash!` commit: a pull request reaches the maintainer's first
review squashed, and a fixup is how he reads what changed after it. `FIXUPS_OK=1` opens one that is not the
first he reads. It and `stacked-guard.sh` read the refs a write names in every spelling
`pr-body-guard.sh` reads, the JSON `gh api --input` sends included; beside `--input`, gh sends the fields in
the query string, so the draft stacked-guard counts there is the JSON's.

`fixups.sh` names the `fixup!`, `amend!` and `squash!` commits of a rev-range, and the `Checks` workflow
warns of one on a pull request without failing the run: each round of the maintainer's review pushes a
fixup, and a red run per round filled his mail, 69 of the 96 failed runs from 2026-11-14 to 21.

`discard-guard.sh`, wired before a shell call, refuses a command that writes over a file holding a
change nobody committed, a checkout or a restore of a path, `git reset --hard`, and a checkout or a
switch that forces, naming the files: a session that meant to put back its head's version of two
guards typed `origin/master`, and the edit it had made over them went with no copy left. A defect
planted to prove a test is a patch reverted with `git apply -R`; `DISCARD_OK=1` writes over files
known to hold nothing to keep. It refuses too every `git stash` but `git stash list` and `git stash
show`, a bare one and one that opens on an option included, and `DISCARD_OK=1` does not lift that one:
the stack belongs to the repository and not to the worktree, and what a command takes from it may be
another session's (luainkernel/harness#797).

`unanswered.sh <pr>` reads a pull request on GitHub and names each comment a person left there that no
reply of the session answers: an inline one whose thread holds no later reply of the session's, and one
of the conversation, or a review's body, that no later comment of the session quotes by its first line
outside a quote. The session posts from the maintainer's account, so its posts are told from his by the
note each opens with. #2630's review asked whether the collector could be stopped in an `scx` callback,
and the answer reached the session's chat alone.

`stage-guard.sh`, wired before a shell call, refuses staging the whole tree, `git add -A`, `--all`, `-u`,
`--update`, `.` or `:/`, and `git commit -a`: a commit is staged by purpose, and a tree an edit left with
several changes in it otherwise fuses them under a message that explains one. `STAGE_OK=1` stages a tree
that holds one change only.

`copies.sh` names each file the index of a checkout adds or changes, and each blob it is handed,
whose content is that of a file the harness held under `tools/`, `.agents/` or `.claude/hooks/`,
or as its AGENTS.md or CONVENTIONS.md, at a commit of its history up to the mount's HEAD or its
trunk, naming each copy beside the file it copies: the merged skill bumps a mount, and a copy is
a pin nothing moves, which falls behind with each merge the bumps carry. `copy-guard.sh`, wired
before a shell call, refuses a `git commit` whose index, its `-a` or its paths, or a `git add` in
the same call, records one, in any repository the session commits in, and `pre-commit` refuses one
staged, so the `Checks` run of a project that mounts the harness names one that a merge, a
cherry-pick or a subtree brought into a pull request's diff; a checkout of the harness's own
repository is named by neither. The history read is that of the mount the checkout holds, a worktree's own, so
a copy of a file its pin alone holds is named there. A licence text and an ignore list that a project shares with the
harness are no copy of it, and neither are a mount, a link and the removal of a copy. A file read by
its content is read whatever path it was copied to and whichever pin it was copied at, where a read
by path would take a check of the project's own that shares a name with one of the harness's; across
the trees that mount the harness it names no file. Neither takes a marker: what a project needs of
the harness it runs from the mount.

`converging.sh` reads a layer, a checkout whose `.agents/harness.conf` says `layer=yes`, for what `copies.sh`
misses: a layer carries a skill, an agent, a rule, a check or a hook at a path its mount holds, edits it
once, and every session that runs there improves the copy and not the base. One layer carried four skills
of the harness that way, whose `implement.js` differed in most of its lines, and a fix made in one never
reached the other (luainkernel/harness#359). It names each file the index tracks at a path the mount
tracks under `tools/`, `.agents/` or `.claude/hooks/`, and each file inside a skill directory the mount
has, unless the `own` key matches it or the `converging` key lists it, a path a file or a directory,
as `placement-guard.sh` reads it. A listed path passes, and a commit that adds a line under one fails,
as one that adds an entry to the key for a path the layer does not carry at HEAD: the commit that
introduces the key lists what the layer carries, and the list only shrinks, by deleting the copy and its
entry together. The `own` key is read the same way, since a regex exempts every path it matches and
`own=^tools/` would exempt every check: a commit that makes it match a path the mount holds that its key
at HEAD did not match fails unless the layer carries that path at HEAD or it is `tools/checks/pre-commit`, so
the key introduced with the pre-commit that runs the mount's passes, and one added with a copy of a skill, or
widened to a directory, does not (luainkernel/harness#557). A link into the mount and a mount are no copy, a
deletion adds no line, and a checkout that is no layer is not read; one whose mount is not checked out says on stderr that nothing was
compared. The index is read against HEAD, which the `Checks` run of a layer stages a pull request's diff
over, so `pre-commit` holds each commit and each pull request. The edit time half is `placement-guard.sh`,
which refuses an edit of an unlisted file; the added lines need the file as it stood, which an edit's
input does not carry, so they wait for the commit. The finding says where the change belongs: the
mount's file, a key of the layer's `.agents/harness.conf`, or a rule, check or skill of the layer's own
under a name the mount does not use. Its cases run over a fixture of layers, each the change one case
reads, among them an own key widened to a directory, one introduced with a copy of a skill, one introduced
with the pre-commit it names, one introduced over what the layer carries and one narrowed, and
`pre-commit`'s over the same layers.

`placement-guard.sh`, wired before Write and Edit, refuses a file of a checkout that mounts the harness
whose path below the checkout's root is one the mount tracks under `tools/`, `.agents/` or
`.claude/hooks/`, and a skill directory, an agent or a rule under a `.agents/` of any depth whose name
is one of the mount's, and names the mount's file and `.agents/rules/placement.md`: `copies.sh` reads a
file's bytes, so a copy edited once passed it and every later fix went to the copy
(luainkernel/harness#395). It reads the checkout of the file edited and not the one the session runs
in, so a worktree and a layer are read as their own. It passes the harness's own checkout and its
worktrees, a file edited inside the mount, a path that resolves into it through a link, a checkout that
mounts none, a path the `own` key of the checkout's `.agents/harness.conf` matches, an extended regex
over the project's paths for what it keeps its own at a mount's path, and a path the layer lists under
its `converging` key, a file or a directory, as a skill's, which `project_listed` of `project.sh` reads
(luainkernel/harness#359). The root documents, `.claude/settings.json` and `.github/` are each
project's own and are not read. A write through the shell, a redirection, `sed -i` or `cp`, is no Write or Edit and is not
held. Its cases run over a fixture of a project, a layer, the harness's checkout and a checkout with no
mount, and read the exit status alone, so the message it prints is read by hand.

`scratch-guard.sh`, wired before a shell call, refuses a recursive `rm` of `scratch` itself, of a path one
component under it, or of everything such a path holds: that is a workflow's scratch directory, where every
phase of a batch keeps its checkpoints, defect patches and worktrees, and a phase removes its own worktree,
two components down, never the directory beside it. The build of #2080's run removed `scratch/b2066` whole
under the runs in flight, and the next build found its defect patches gone (#2123). `SCRATCH_OK=1`
removes one known to hold nothing of another run's.

`scratchpad-guard.sh`, wired before a shell call and before Write and Edit, refuses a subagent's write of a file at
the root of the session's scratchpad, the directory the hook input names as `scratchpad_dir`, and names the
directory of the agent's own to write under, its `agent_id` there. The scratchpad is the one every agent of a
session is told to use, so an agent that hands `git commit -F` a message, or runs a script by its path, may read
what another wrote under that name, and a sentence of the prompt does not keep it from doing so. It refuses the root and not every path outside the agent's own
directory: a root name, `msg` or `body.md`, is the one two agents pick alike, while a directory an agent makes is
named after its work, and the guard cannot tell that name from another. A write is a Write or an Edit's file and
what `call_writes` of `commands.sh` reads of a shell call, a redirection, a `cp`, `mv`, `ln`, `install`, `tee`,
`truncate`, `sed -i` or `dd`, a copy into the scratchpad directory itself among them, since its file lands at the
root, and a directory copied there is refused with it. A read, the session's own calls, which carry no `agent_id`,
a write a program makes of itself and an input with no `scratchpad_dir`, which Claude Code sends from
2.1.257, pass. Its cases give the guard that field with a
`# scratchpad:` line.
The prompts of `implement.js` and `review.js` name the unit directory under `args.scratch` for those files.

`message-guard.sh`, wired before a shell call, refuses a `git commit` whose editor copies a message in,
`GIT_EDITOR="cp <file>"`, or edits the file `-F` reads, when that file holds a line that opens with `#`:
git cleans a message an editor gave in strip mode, which drops such a line without a word, and an amend!
for #1917's design note lost "#1905 settles..." that way. `-F` alone keeps it, and so does
`--cleanup=whitespace`; `MESSAGE_OK=1` commits the message as git cleans it.

`stop-guard.sh`, wired before a TaskStop and a shell call, refuses a stop of what runs that the maintainer
did not answer a question about: a TaskStop of a task id, and a `kill`, `pkill` or `killall` of the pids
or patterns its words name, a signal 0 or a list left out, in the session's own thread, unless the
transcript shows a reply of the session that names the target and asks, with a question mark, followed
by a message of his, or a message of his that names the target beside a word that orders a stop
(AGENTS.md, *Deciding what to change*). On 2026-12-20 a session read "vamos terminar a implementacao,
mas nao vamos fazer a revisao" as an order to stop the review of #500 and stopped it with no question,
losing 1.36 million tokens read from the cache and a review that had written no finding
(luainkernel/harness#518). The guard reads the transcript from its end back, through `jq`, and stops at
the question; it reads that a question was asked and a message followed, not what the question says or
what he answered, which is the rule's and his. It sees no kill a script runs, nor one whose target a
variable names, which no question can name and which is refused, so a kill is by the pid or the name.
A call of a subagent, which has no one to ask, and a transcript that cannot be read pass. Its cases run
over the transcripts `cases/stop-guard.fixture.sh` writes.

`worktree-guard.sh`, wired before an EnterWorktree, refuses one in the session's own thread while a workflow
or a background agent of the session is in flight, naming each run. Claude Code holds every subagent of a
session that entered a worktree to its isolation, those already running among them
(code.claude.com/docs/en/worktrees, *How Claude Code enforces isolation*): an agent at work in the checkout
the session left has its next shell call refused, and its run ends with the work unfinished. It reads the
runs through `runs.sh --agents`: a workflow by the result of its call; a subagent by the fields Claude Code
keeps beside a result, `async_launched` for one the Agent tool launched, `background` for a forked skill
that runs in the background and `resumedAgentId` for one a SendMessage resumed, each ended by the
notification that carries a status or by a stop; and all of them over the transcripts a /clear or a
compaction ended (`session_chain` of `reader-runs.sh`), since the runs go on. A background command holds no
agent and passes. A call of a subagent passes: Claude Code 2.1.358 refused an EnterWorktree, by a name or by
a path, to a subagent started in the repository's checkout, and one pinned to a worktree switches alone, as
the tool says; a workflow's agent was not tried. It does not read a teammate of an agent team, an agent the
user resumed from its view, a run a subagent launched, whose record is in the subagent's own transcript, or
a transcript a /clear ended that stayed in another directory, the session having moved since. A run whose
end never reaches the transcript, its process gone, stays named, and `git -C` still works on the other tree.
Its cases run over the transcripts `cases/worktree-guard.fixture.sh` writes.

`implement-guard.sh`, wired before a shell call, refuses a commit in the session's own thread that
carries code, a path the `code` key of the tree's `.agents/harness.conf` matches, staged before the
call or by a `git add` in it: an implementation is written by
implement-issue's agents, whose calls carry the `agent_id` a main thread's never does, so its
implementer and its review are not the session's. A fixup, a squash and an amend pass, since they
correct a commit a review reads, and `IMPLEMENT_OK=1` commits one the maintainer asked the session to
write itself.

`luals-guard.sh`, wired before a shell call, refuses a push whose tree adds, on a line its branch
introduced against the merge base with `origin`'s trunk, what `luals.sh` reads as a slip; what the branch
inherited is not the push's to fix. `LUALS_OK=1` pushes a name that is the code's on purpose.

`memory-guard.sh`, wired before a shell call and before Write and Edit, refuses a call that leaves in
Claude Code's memory, a file under `.claude/projects/<project>/memory/`, a memory of type `feedback`
when what the call adds names no path of the repository where its lesson lives, `AGENTS.md` or a path
under `.agents/`, `tools/` or `doc/`. A session wrote a lesson there and not into the tree, and the
maintainer asked "pq para a memoria e nao para o repo?", then for a guard "para nao repetir esse erro de
deixar em memoria local apenas": the lesson goes into the tree first, through a pull request, and each
write to the memory names where. A `#N` is no such path: the append that prompted the guard named #2541,
to a memory that named `AGENTS.md` already, and the lesson it carried was in no file of the tree. A
lesson that belongs to no place of the public tree, the language of the conversation, the tone, a
private consumer, is a memory of type `user`, and naming `CLAUDE.local.md` does not pass it as a
`feedback` one. The other types pass. The index, `MEMORY.md`, carries none, and a Write or an Edit that
adds to it a link the index does not hold yet is refused when the directory holds no such file, or
holds a lesson whose own text names no path of the tree: a session wrote a lesson the guard refused
and, in the same turn, a `sed -i` that added its line to the index, which then pointed at a memory that
did not exist, and the maintainer asked "pq colocou no MEMORY.md? deveria ter guards contra isso".
A link to a `user`,
`project` or `reference` memory passes, and so does one the index holds already, so a line reworded
keeps its link; the index lists a memory once the call that writes it has landed, so a call that writes
both is refused, and the memory goes first, in a call of its own. The index is held to a ceiling
of 8192 bytes too, since every session and every workflow agent loads it before its first turn: on the
maintainer's machine it had grown to 18 KB, 37% of it the lines of notes whose lesson the tree held
already, and he asked for the "otimizacao da memoria" (luainkernel/harness#6, D178 B). A Write or an Edit
that leaves it past the ceiling and past what it holds is refused, so a new line displaces one and a line
still leaves an index past the ceiling; a shell write into the index is refused whatever it writes,
since its result is not read. What makes room is the merged skill: a `feedback` note is a lesson on its
way to the tree, deleted with its line once the pull request that carries the lesson merges, and a
`project` note is archived once its issue or its pull request closes. What a call adds is what Write
writes, the `new_string` of an Edit and the whole command of a shell write, a
redirection, a `tee` or a `sed -i` into a memory read through `commands.sh`, its path spelled whole,
through a variable the command assigns or under a directory it changes to, as
`cd <memory> && cat >> <file>` spells it, a relative path read under every directory the command
changes to: a path the command names anywhere passes it, and a write a script makes, `python3` over a
heredoc, is not read, nor one of a command other than these and the copies below, `rsync` or `perl -i`.
A `cp`, `mv`, `install`, `ln` or `dd` that lands in a memory directory, at its last operand, the
directory `-t` names, `of=` or the one an `ln` of one operand runs in, or under it at a source's name,
is refused whatever it carries, since the same command can write the source before it copies:
`cp big.md <memory>/MEMORY.md` passed whatever size it left the index, and a copy passed a `feedback`
memory whose text names no path of the tree (luainkernel/harness#17). The type is read in the front matter of the memory as the call leaves it, the
lines between a first line `---` and the next, at its top or under `metadata:`, its value as YAML
reads it, quotes and a trailing comment dropped, for a shell write in the here-document that opens
one, which a write that creates the file leaves, in the quoted string that opens one, its `\n`
escapes read as `printf` reads them (luainkernel/harness#220), where the file does not stand yet,
and in the file as it stands, which an append leaves, so an Edit that
makes a memory a `feedback` one is held too, and one that makes it a `user` one passes where a
`sed -i` of the same line is refused; a `type: feedback` line of the body, which a `reference` memory
quotes, is no type (luainkernel/harness#182). A memory that gives no
type is a lesson when it, or the command that writes it, carries a `How to apply:` line, which Claude
Code's memory instructions ask of a `feedback` memory alone, so leaving the type out takes no lesson
past the guard (luainkernel/harness#183); one that names another type passes whatever its body says.
Every later write to such a memory, a typo fixed included, names a path in its own text, and a Write of
a whole memory that names one passes whatever else it adds. Its cases give Write and Edit their whole
input as JSON, beside a fixture that holds the memories an edit and an append read, and two
indexes, one 75 bytes under the ceiling and one past it.

`session-dir-guard.sh`, wired before a shell call and before Write and Edit, refuses a call that writes under the
`/tmp/session-<name>/` of another session, the directory `session-dir.sh` names from the last title of the
transcript the hook's input carries, a subagent's call carrying its session's, and every call that writes under
one when the transcript carries no title, saying to `/rename` first. An untitled session, after a compaction,
took `/tmp/session-<name>/` from the summary it continued from, appended seven decisions of its own to the
`decisions-items.txt` there and ran `tools/decisions-render.sh`, which rewrote the `decisions.txt` the other
session hands the maintainer while he had it open: the render writes in the directory it is given, and a
script a shell runs does not know the transcript of the session that runs it, which only a hook's input
carries (luainkernel/harness#489). What a call writes is read through `commands.sh`, as `memory-guard.sh`
reads it: a Write or an Edit's file, a shell call's redirections, the files of `tee`, `touch`, `truncate`,
`rm`, `mkdir`, `mv` and `sed -i`, the last argument of `cp`, `install` and `ln`, and each argument after
`decisions-render.sh` in a command, its directory, which it renders in;
a path is read as `expand` and `landings` give it, `~` and a variable the call assigns expanded, a relative
one under each directory the call changes to and under its cwd, and resolved, so `..` and a trailing `/` name
the same directory. A call that only reads another session's directory, a `cat`, a `grep`, a `diff`, passes, and
so does a write to the session's own. A write by an interpreter or by a script it runs is not read, and nor
is `cp -t`, `dd of=` or a redirection built in a variable the call does not assign. Its cases give the guard
two transcripts, a session retitled and one never titled.

`question.sh` reads a message the maintainer sends for a question, a question mark or an opening
interrogative, and `.claude/hooks/on-prompt.sh`, run as the message arrives (`UserPromptSubmit`), tells
the turn that the reply opens on the answer to the question as he asked it, a "why" answered by the
cause, and that it takes no step the question opens, and reads no background task's notification, no
subagent's hand-back, `<agent-message from=...>`, and no other session's message,
`<cross-session-message from=...>`, which reach the turn as prompts the maintainer did not write:
"what is left?" drew seven implement-issue workflows that
had to be stopped, when it asked for the list. On 2026-11-27 another session's report on #2729, whose
line "O que a revisão do workflow deixou passar" opens with an interrogative, held the turn that took
it to answering. An order closed by a confirmation tag, "...; entendido?", is a
question too, and the check reads it as one: #1865 asked it to read such a message as an order, and the
maintainer closed it, since the tag asks whether the order was understood. Work an earlier order or a
convention gives the session goes on through a question about it, and the reminder says so: on
2026-11-28 a session read on "status" that the CI of two bumps of the mount had passed, reported it, and
on "nao eh vc quem mergeia?" waited for a go to merge what the conventions had it merge, and the
maintainer answered "nao tinha pq aguardar o meu 'vai' apos identificar o erro". The step comes after
the answer: on 2026-11-29 a turn met "pq ta parado?" with "falha minha, devia ter lançado" and went to
the launch, a reminder that named what not to do and which step to take having said nothing of how to
answer, and the maintainer wrote "vc nao respondeu a minha pergunta e isso tem sido um problema
recorrente; deve ser corrigido".

`table.sh` reads the same message for a request for a table, "tabela" or "table", and `on-prompt.sh`
tells the turn how much a cell holds: Claude Code wraps each cell to the width its column gets and, when
one runs past four lines or the table past the terminal, prints every row as `Header: value` lines. A
reply that answered "numa tabela" with a paragraph in each cell reached the maintainer as no table at
all, in four sessions.

`context.sh` reads a session's transcript, the hook input's `transcript_path`, for the context its last
request carried, what it read from the cache, wrote to it and sent uncached, and `on-prompt.sh` tells a
turn at 300k tokens or more to write a hand-off at the next boundary, a run returned or a pull request merged,
to the project's `scratch/handoff/` under its process and the session's id: the open decisions by their IDs, the runs in
flight with their scratch directories, the pull requests that wait, what the next session launches first and the
holds still in force, and then to end the reply on the
clear notice `clear-notice.sh` prints. Each request carries the whole thread again: from 2026-10-28 to 2026-11-25 the sessions' own
thread weighed 33.8% of all the project's requests, 77% of its requests past 300k tokens, and the
maintainer chose the hand-off over a compaction at the boundary, whose summary is all that survives of
what the session corrected (luainkernel/harness#6, D175). The limit is 300k, the maintainer's on
2026-12-15, "o handoff tem que ser em 300k no minimo, menos que isso fica impraticavel o trabalho":
the 140k before it (D243), chosen because a clear at 150k saved 27 to 40% of the tokens the sessions
read from 2026-11-26 to 29, left a session whose rules, tools and memory weigh near 90k as it starts
too little room to work before the next hand-off. The settings set no `autoCompactWindow`, so Claude
Code compacts at its own default, near 367k in 56 compactions on two machines from 2026-12-03 to 10:
a window of 183000 compacted near 150k from 2026-12-10 to 15, and the maintainer, on 2026-12-15,
"temos que descartar a configuracao do harness de mudanca do limite e usar a default do claude". A
process keeps the window it read as it started, so a change reaches a session when its process starts
again: one that started under 183000 still compacted near 150k after its settings lost the key.
The margin between the limit and the compaction is derived from what one request adds, and a hook reads
it at each request: Claude Code's documentation (model-config, "Default auto-compact thresholds") gives
the models whose window is `auto` one of 400K, "tuned per model", and compaction "at about 367K", the
two 367425 and 368338 the sessions without a window compacted at agreeing with it, so the pair 300k and
near 367k leaves 67k, a figure the documentation can change for a model and no setting of ours pins. What
a compaction reloads is far under the limit: the summary, 15 to 40k, and the rules and memory from disk
put a round at 92 to 110k, and the rules a `paths` line scopes, near 27k together, come back at the first
read of a file they name, one request that adds them to the step. A request adds, over the 27,041 of
this host's sessions' own thread, 887 tokens at the median and 7,704 at the 99th percentile, at most
51,054 but for two of 91,100 and 125,198, a resume among them; the margin holds when it is no less than
the largest step, reloaded rules among its terms, and 67k holds the 27,039 below the two. It does not
hold every turn: one whose requests add more than 67k with no message between reaches the window unasked,
and 6 of the 61 that began under the limit and ended past it also ended past 367k, with no message
between for `on-prompt.sh` to read the context at (4 of 68, counting a task's notification as a
boundary, which it is only while the maintainer is away) (luainkernel/harness#429). `.claude/hooks/on-batch.sh`, wired
at `PostToolBatch`, which runs once the tool calls of a request resolve and before the next request,
reads the transcript through `context.sh` with `CROSSING` set, which prints only for the request that
crossed the limit, the one before it under 300k, and tells the turn through
`handoff-ask.sh`, the text `on-prompt.sh` prints, to write the hand-off with its next call, since the
turn may reach the window before it ends; the next batches are silent. The hook leaves a subagent's
call to its own context, which `ceiling-guard.sh` reads, since the transcript a subagent's call
carries is the main thread's. The transcript is written asynchronously and may lag the hook by a
request: the crossing is then read at the next batch, and a crossing it never reads is read at the next
message as before. What rests on this host's measure and on that documentation alone: the 367k, the
reserve of 33k under the 400K window that follows from it, and the steps; a window of 183000 left no margin,
since it compacted under the limit, and the settings set none.
A compaction's boundary stands for the
request it replaced, with the context the compaction left, so the prompt after one is not read at the
size before it. `.claude/hooks/on-start.sh`, run as a session starts or is cleared (`SessionStart`,
matchers `startup` and `clear`), lists the hand-offs there, newest first, to the session that starts,
and says that a first message of only "continue" continues the newest its own Claude Code process
wrote, the `CLAUDE_PID` a hook is handed and a clear keeps, else the newest whose process no longer
runs: the maintainer resumes a cleared session with that one word, "prefiro dizer apenas 'continue'",
and on 2026-11-26 two sessions cleared within a minute of each other both continued the newest, one of
them the other's.

A run that returns after the session ended a reply on the clear notice wakes it, and the woken turn kept
working: on 2026-12-13 a session renamed decisions, edited its queue file and started the next step, "vc
pediu o clear e continuou fazendo algo" (luainkernel/harness#430). A turn that starts so, a task's
notification, a subagent's hand-back or another session's message after a reply that ended on the notice,
with no message of the maintainer's between, records what the run returned in the hand-off the notice
names, ends its reply on the same notice and takes no other step, and the session that continues the
hand-off reads the result there. `on-prompt.sh` tells it at the start of the turn, where
`clear-notice.sh --woken` reads the transcript, the notice being the last word of the session whether or
not the notification's own entry is written yet, through the `woken` text of `handoff-ask.sh`; and
`on-stop.sh` sends back, through `clear-notice.sh`, a woken turn that did not write the hand-off since the
notification or did not end on the notice, so a turn that only answers, which fires no `PostToolBatch`,
is held too. That a notification fires `UserPromptSubmit` is read in the transcripts of this host, Claude
Code 2.1.346, where a `hook_additional_context` attachment of that event follows each
`task-notification` entry, in the session 25551c7a six times of six; the documentation lists scheduled
tasks, background subagents and cross-session messages among what starts that event and is silent on a
background command or a workflow, which `on-prompt.sh` already relied on. The notice names the runs
in flight, which `runs.sh` reads from the transcript, since the return of one is what wakes the
session: a workflow and a background command, launched by the call's result and ended by a notification
that carries a status or by a stop. A monitor, whose events carry no status and whose expiry notice no
transcript of this host holds, and a background subagent are not named, and their wake is read as any
other. What no hook holds is the step itself: nothing refuses a call of the woken turn, the reminder and
the check at its end are what ask it to take none.

A message of only "auto" or "auto on", in any case, tells the session the maintainer is away until one of
only "auto off", which he asked for on 2026-12-03, "quando preciso me ausentar e que vc continue trabalhando... sem esperar o meu
clear" (D252 B): `on-prompt.sh` leaves a mark under the project's `scratch/auto/`, named by the process,
which a compaction and a clear keep, and removes it on "auto off" alone. A message of his before it is
answered, and the turn is reminded that the absence stands: removed on any message of his, the mark went
with a question or a request for the status, and a session past the limit then ended its turn on the
clear notice, waiting for him, "eu pedi algumas vezes e mesmo assim vc continua interrompendo o trabalho
e aguardando a minha intervencao em vez de seguir". While it stands, the
turn past the limit keeps its hand-off current and goes on working, with no clear notice, which
`on-stop.sh` then does not ask for; a task's notification carries that reminder too, since no message
of his comes while he is away; and Claude Code's compaction stands for his clear. A first message of
"auto" after a clear continues the hand-off as "continue" does.

`ceiling-guard.sh`, wired before every tool call, holds a workflow agent to the context ceiling its
prompt sets, a line `CONTEXT CEILING: <tokens> tokens, checkpoint <path>` that `implement.js` and
`review.js` write into the implementer's, a fix's and the reviewer's prompts when a launch names a
`ceiling`, and leave out where it names none (D272). Over the week to 2026-11-26 the requests of workflow agents at 250k tokens of
context or more were 29% of their requests and 54% of their input, 737M of 1356M tokens, and the
Workflow tool's `agent()` takes no limit of turns or of context (luainkernel/harness#6, D192). A
subagent's call carries its `agent_id` beside the session's `transcript_path`, and the agent's own
transcript sits under the session's, `subagents/workflows/<run>/agent-<agent_id>.jsonl`, read as
`context.sh` reads a session's. Past the ceiling the guard refuses every call but the agent's answer,
one whose input names the checkpoint and a shell call of git and cd alone, but for the `$(cat <file>)`
a push's URL reads its token with, so the agent writes where it is, commits and pushes what is done
and answers with `ceiling` true, and the workflow launches the same prompt again, three times at
most, for an agent that reads the checkpoint first. A call of a
session's own thread, of an agent whose prompt sets no ceiling and below it passes. Its cases run
over a fixture of three agents' transcripts, past the ceiling, under it and with none.

`usage-cases.sh`, which the `Checks` workflow runs, holds `tools/usage.sh` to the tables it prints over
the transcripts `cases/usage.fixture.sh` writes, which `cases/usage.tables` keeps under the arguments
that print each: what it counts rests on what Claude Code writes in a transcript, a request's usage on
each line of its answer, a record with no newline at its end and the `derived-from` record that names the
session a `/clear` ended, the `nested_memory` attachment of a rule a path match loaded, the `instructions`
attachment of the files of the start and the snapshot of the system prompt and the tools that
`--context` reads, and the transcripts it was proved on
are deleted 30 days after their session's last use (luainkernel/harness#18). A verdict of `cases.sh`
reads no table.

`decisions-render-cases.sh`, which the `Checks` workflow runs, holds `tools/decisions-render.sh` to what
it prints and to the `decisions.txt`, `decisions-respondidas.txt`, `decisions-items.txt` and `decisions.sum` it
leaves, kept in `cases/decisions-render.txt`, over the items of a session it writes, at a first render, after an
answer, after a decision written under the others, over an item whose recommendation rests on keeping an API,
over an item that breaks the layout, one with no `🔎` line or whose line leaves a question unanswered, and with nothing open:
the maintainer's layout of 2026-12-10, the rule above and under each question, the body at three spaces, the
recommendation that names every other option and an option never relettered once shown, is the script's and no
session's memory (luainkernel/harness#385), and so is the place a new decision takes, at the top of the items
and of the file, where a session that appended three under six older ones left them for him to find at the end.
Its last runs are a session's, over one item: unread, read, edited after the read, refuted and answered
(luainkernel/harness#730).

`session-files.sh` reads the directory of a session, `/tmp/session-<name>` as `session-dir.sh` names it from the last
title of its transcript, for the `decisions.txt` it keeps for the maintainer, and names one the render did not
write: one with no `decisions.sum` beside it, which is a file written by hand, one that no longer matches its
sums, and the items edited since the render. `.claude/hooks/on-stop.sh` runs it when a turn ends and sends the
finding back once. Sessions rebuilt the file by hand and lost, each time, the layout the maintainer had corrected:
the check is the machine's (luainkernel/harness#385).

`orders.sh` keeps what the maintainer says and holds the turn to a verdict on each message. A session was
given a rule, answered with a paragraph of a card and a note, and the next one did the opposite, and the
maintainer asked for "algum mecanismo que enforce", to guard against "vc não ter levado isso para base,
quando pedi explicitamente" (luainkernel/harness#784). `.claude/hooks/on-prompt.sh` hands it each message
of his, a question among them, but `auto`, `auto off` and `continue`, and no notification, hand-back,
message of another session or prompt Claude Code words for him, on a permission he grants or a usage
limit that resets: it appends an entry to `orders.txt` of the session's directory, mode 600,
since a message holds what he pasted, `O1 <date> <time>` over his words, each line behind `> ` so that
none reads as a verdict, and tells the turn the ID, and to write a decision the message takes in the
issue it decides, the document it changes or an issue of its own, before the conversation that holds it
is summarized. A session with no name keeps its entries under the
project's `scratch/orders/`, by its process, until it has one. The session writes one line under each
entry: `task`, work done once; `question`, answered in the reply; `rule <owner>/<repo>#<N>`, how work is
done from then on, with the pull request that lands it; or `rule text <owner>/<repo>#<N>: <reason>`, a
rule no script can hold. `on-stop.sh` runs the check, which sends the turn back while an entry has no
verdict, or one that is none of these; while a rule names a pull request of a repository that is not
named `harness`, one GitHub shows none of, one closed unmerged or, under `rule`, one that changes
Markdown alone; while no reply quotes a `rule text` line, so that he knows which of his rules text alone
holds; and while a session with no name holds an entry. The reply of a turn sent back is read by no
Stop, so a line it quotes is found in the transcript at the next one and marked `[told]`. A rule whose
pull request is open passes, `handoff-ask.sh` names it as one the hand-off carries, and one merged and
passed is marked `[merged]` and never asked again. GitHub is asked through `gh api` with the credential
gh has in a hook's environment: a call that fails but for a 404,
with no network, no login or past its 10 seconds, refuses nothing and marks nothing, and the entry is
read again at the next turn. A rule whose pull request is open costs two calls a turn, some 0.5 s each
on 2026-12-22. The check holds that each message has a verdict, not that the verdict is right: whether a
message is a rule is the session's word. A file that runs is any but a `.md`, so a pull request that adds
a case alone passes, and words of his that reach a turn as a tool's result, an answer to a question tool
or the reason of a refused call, run no prompt hook and are not recorded. Its cases run over a session's
directory for each verdict and refusal, the two messages above among them, and a gh that answers as
GitHub would, answers nothing or answers 404.

`commands-test.sh`, which the `Checks` workflow runs, holds what no case of `cases.sh` can build, since
a case runs the awk of the host: each guard that sources `commands.sh` refuses the call where its awk
fails to parse the program or writes a warning, and passes it under mawk too, which reads no newline
after a `:` of gawk's; the end `commands.sh` gives a substitution, a heredoc or a case in it
among them, is the end the bash of the host gives it; and the place `shell_commands` prints under its
fourth argument, the directory of each command, exact or empty, and its `GH_REPO` and `GIT_DIR`, exact or
`?`, against a table, since no check of this repository reads it and a project that mounts the harness does.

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

`lunatik-lock.sh`, wired before a shell call, refuses a command that touches the device, an install, a
reload, a run, a `list`, `-V`, the REPL on a pipe or with `-e`, or a suite, while another operation is on
it, naming the processes it found; a process in
D state among them is the wedged device, which no waiting clears. `LUNATIK_LOCK_OK=1` overrides it once
what it lists is known to be stale. Its refusal names the wait for a cycle that holds
`tools/lunatik-host`, `bash tools/lunatik-host true`, which returns once that cycle ends: the shell a
tool runs a command in carries its text, so a wait over `ps | grep` or `pgrep -f` finds itself, and three
builds of 2026-11-13 waited an hour in such loops.
What a command runs is read by `commands.sh`, which the command
guards share: a CLI verb, `make install`, a test script or `watchdog.sh` counts when it is the command,
read through `sudo` and `env` with their options, `tools/lunatik-host` and a shell's `-c` string, and
not when it is handed to `git`, `grep` or a check, to a shell's `-n`, which reads it and runs nothing,
or written into a file by a heredoc. The post guards read through it too, the `gh` command that writes and not the raw input. An approval marker
counts, in every guard, only as an assignment, `NAME=1`, before each command of the kind its guard refuses,
the last value given deciding, as `commands.sh`'s `marked` reads it through `assigned`: in the description
the raw input carries, a comment, an echo, another command's words or after an `export` it lifts nothing. A
consuming project's guard that refused the prefix before a forced push left a trailing comment as the one
spelling that passed both (luainkernel/harness#303). A cycle a script file runs names nothing a
text can read, so it goes through `tools/lunatik-host`, whose lock orders it against the cycles that
take it too.

A write a script file holds is one no guard reads in the command, so `pr-body-guard.sh`, `review-post-guard.sh` and
`leak-guard.sh` each refuse a command that runs a script holding one, `script_guard` of `commands.sh`, naming its line:
a session edited a public issue with a script that patched it, and its text named a private repository
(luainkernel/harness#507). The script is read where a shell or a `.` runs it, a `<` among them, and where its path
runs it and it opens with a shell's shebang. Its lines are read one at a time, a comment line not among them and a
line that a `\` ends joined to the next, not as commands: `gh pr`, `gh issue` and `gh release` with a verb that writes,
`gh api` with a method other than GET or with a field and no method, a graphql one only where the script holds a
mutation, `curl` to `api.github.com` with such a method or with data, and `git push`, so a line that only quotes one is
refused too. A script the call writes by a redirection, or that is no file yet, is read in the call's own text, where
a heredoc or an `echo` holds its lines. One whose name the shell writes, as `bash "$f"`, or whose directory a `cd` it
cannot read leaves unknown, is refused.
A script of the harness, tracked under `tools/` of a checkout of it, passes, since `tools/write.sh` and its routes
write by design, each through its guard. What stays unread: a script that a script runs, one a pipe or `bash -s <`
feeds, one another program runs, as `find -exec`, `python` or `make`, a path the shell writes that no shell is given,
as `"$D"/post.sh`, a file there already that the same call writes by `cp`, `mv`, `tee` or `sed -i`, a script the call
makes of a text it does not hold, as `git show <ref>:post.sh > post.sh`, and a write a line does not show, as
`"$GH" api` or one spread over an array.

`crash-guard.sh`, wired before a shell call beside `lunatik-lock.sh`, refuses an install, a reload, a run or a
suite while a tree it reads, against its HEAD, drops a line that carries a crash guard: removing a guard and
running the test that covers it reproduces the crash the guard prevents, and on the shared host that is a
forced reboot (`CRASH_AB_OK=1` lifts it for an experiment the maintainer authorized). It reads the tree each `make install` of the line runs
in, and every worktree of the project where the line installs nothing, runs before its install or moves a
directory by a spelling it does not follow, and it refuses a line that writes a C source and installs or runs in
one call, since the trees are read before the call runs. `guard-removed.sh` names the same lines in a C file at
edit time, from `on-edit.sh`. A guard that only moved, into a helper, onto another index or into a checker a
macro writes, is paired with the added line that took it in (`guards.sh`, which both source). The guards are
the Lua API's, `luaL_argcheck`, `luaL_argexpected`, `luaL_checktype` and `luaL_checkudata`, and the names the
project's `guards` key names, with `guardshape`, the `sed` expression that reduces a line to the guard it is
where a checker spells it differently, and `guardwild`, the identifier a checker's body names the object by
(`project.sh`). The marker forces the ask: it cannot check that the answer was yes, only that it was set on
purpose.

`functional.sh` takes a base and a head, reads the base from where the head forked from it, so a base that
moved past the fork point does not lend the change its later commits, and names the files of the change
that the host cycle reads, a moved one by its old path and its new one: a C
file whose tokens differ once the comments are gone, a Lua file whose stripped bytecode's listing does, read
without the lines its functions span, a shell script with a line other than a comment changed, a submodule
whose commit moved, and any other file whose bytes or mode moved, past the documents, the harness, its
mount and the scripts under `tools/` but what the `tools` key of the project's `.agents/harness.conf`
names, the `.gitignore` files and what its `unread` key names, which nothing the host runs reads. When it
names none the change is not run, and the review's build phase skips a head that moved only that way past
the validated head, or past the base on a first build, which has none: a comment shortened on #1903 went
through install, reload and two suites, which measured the module they had measured before, and a sentence
of a guide page on #2231 through a whole suite, its first build having no validated head to read past.

`tools/watchdog.sh` runs a script and stops it when the host loses the connectivity it had before the
run, comparing against the loopback and the default route's gateway and holding nothing against the
script that was already unreachable; a stop that does not return is a wedged device, which it reports
and only a reboot clears.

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

`tools/pr-status.sh` prints the open pull requests as GitHub has them: base and whether it still merges,
commits and how many are unsquashed fixups, the size, the CI conclusion, and the labels; `--ready` keeps
the ones a maintainer can pick up. What GitHub cannot see is whether anyone read one, so the review
workflow labels what it finished with `workflow-reviewed`, and a pull request without that label has
had no second reader. Which pull requests are open, reviewed or ready is read from it, not from memory.

`tools/issues.sh <epic>` prints the issues an epic tracks as GitHub has them: the epic and each issue
whose body says it is part of it or that the epic's task list names, its state, and the pull
requests whose body names it with what each does to it, flagging an open issue a merged pull
request names and a merged pull request that closes none. An issue closes, and its card on the
project board moves to Done, only when a merged pull request
says `Closes #N` or someone closes it by hand. A pull request that finishes a phase carries `Closes #<phase
issue>`, one that finishes none says `#<epic>, which it does not close`, and `pr-body.sh` fails a body
that says Part of, Top of, Bottom of, Answers or reported as and does neither. After the maintainer
reports a merge, the session runs `tools/issues.sh` over the epic, closes what the merge finished and
GitHub left open, an issue the pull request only named or an epic whose issues are all closed, and
hands him in the same message what closed and what stays open; the board moves a card with its issue.
What a release still lacks is read from the same report, the epic's task list included.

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

`untraced.sh` reads a text about to be published, a review, a comment, a pull request body, for the
word that names a failure nobody read: a failure that comes and goes is read in the journal around the
failing run, `tools/journal.sh` prints every unit's lines in that window, and the text names the
mechanism or carries a hypothesis with what was not captured. `pr-body.sh`, `review-post-guard.sh`
and, on an issue body, `pr-body-guard.sh` run it.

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

`questions-file.sh` reads the same reply in the same hook, with the session's transcript, for the file of
the decisions CONVENTIONS.md, *Deciding what to change*, places under `/tmp`: several sessions run at
once, and a decision laid out in a reply scrolls away in the terminal of each. It reads the turn the
reply ends, from the transcript's end back to its last prompt, an entry the maintainer typed and not a
tool's result, a note of Claude Code's, a compaction's summary or a subagent's prompt, for each write of
`/tmp/session-<name>/decisions.txt`, a Write, an Edit or a MultiEdit of it, or a shell call that names it
after a redirection, `tee`, `sed -i`, `mv` or `cp`, and for each run of `tools/decisions-render.sh`, which
writes it from the `decisions-items.txt` beside it, by `bash`, `sh` or as the command, and not a read of
it; an item written and not rendered reaches no file. It names a reply that lays out a decision, a
recommendation as `decision.sh` reads one beside two lettered options, in a turn that did none of these,
and a write of `decisions.txt` whose options follow a line that opens with no ID, `D<number>.`, the text
of its call being what it wrote; the layout of the items is the render's, which names an item with no
question. A reply already shown is not taken back, so a turn that wrote the file passes, and
`session-files.sh` names a `decisions.txt` the render did not write (luainkernel/harness#372). A write by
another route,
a script or an interpreter, is not read: the reply it ends is named once, and the IDs of what it wrote
are not. It is silent where the transcript cannot be read, and where the project replaces `decision`.

`long-answer.sh` reads the same reply in the same hook, with the session's transcript, for an answer the
terminal scrolls away: past 30 lines that are not blank, CONVENTIONS.md, *Deciding what to change*,
sends it to a txt of the session beside its file of the decisions, "jogue as respostas no txt para
evitar a rolagem aqui" (2026-12-13), in the maintainer's language, its lines of 78 columns at most, a
section for each question under a banner of `=` lines and each command he copies alone on its line, as
the check's message says. It names such a reply unless the reply names a
`/tmp/session-<name>/<subject>.txt` that the turn wrote, read back to the last prompt as
`questions-file.sh` reads it: a Write, an Edit or a MultiEdit of it, or a shell call that names it after
a redirection, `tee`, `sed -i`, `mv` or `cp`. A path that runs on past `.txt`, as `respostas.txt.bak`,
is not that txt, and a full stop after it ends the path. The reply is the turn's last message, so the
text between its calls, already shown, is not counted. It is silent where the transcript cannot be read,
and where the project replaces `decision`.

`reboot-capture.sh` reads the same reply in the same hook, for a request for a reboot the checkout
holds no capture for: the host is the one both projects run their suites on. `tools/prereboot.sh` saves what a reboot erases for every session on the host,
and the others learn of the reboot when it is done, so the session that asks runs it. It
keys on the phrase that asks, "preciso que você reinicie", "can you reboot"; one that says what only a
reboot clears, "só um reboot resolve", "needs a reboot", counts only while the host is stuck, a module
`pinned.sh` names or a `lunatik` process in D state, since on a sound host it describes what a bug
would leave. It passes when `scratch/reboot-*` holds a capture taken in the last hour. A restart of
Claude Code, of its process or of the session, "pode reiniciar o Claude Code", clears nothing of the
host and asks for no capture: on 2026-12-20 the reply that asked the maintainer to close and open
Claude Code again, so a process would read the settings it started before, was held twice for one.

`handoff.sh` reads the same reply in the same hook, for a command handed to the maintainer to copy: a
line opening with `! `, Claude Code's prefix for a command he runs in the session, longer than 60
characters or continued on the next. A step only he can take reaches him as a script under `/tmp` and
the one line that runs it (AGENTS.md, *Deciding what to change*); on 2026-10-11 a reply handed him the
delete of the 21 branches a merge left as one line of 600 characters. Of a command handed without the
prefix it reads only the two below that he cannot copy as written. It also reads the command a `! `
line spells, whatever its length, one behind a list or a quote marker and one a code span spells
(`` `! git push` ``) among them, opens the script under `/tmp` a `! bash` line runs, and every script
`/tmp/<name>.sh` the reply's prose names, not the session's own under a directory of `/tmp`, and names
one that deletes a branch, which is the session's through `tools/write.sh delete-branch`, and one that writes to GitHub with `gh` and runs nothing
under `sudo`, `gh auth` aside, which logs in with his credentials: a post is the session's, with no
OK of his on the text, and one the auto mode classifier refuses takes, in the same turn, a route it
passes, a route of `tools/write.sh`, whose guard decides. On 2026-11-29 the hook named a reply's `! bash`
line for a merge the classifier had refused, and the reply that named the same script in prose passed
it. What a route needs granted, the `permissions.allow` rule that names `tools/write.sh` or a name in
the `env` of the maintainer's settings, is his to set, once, where the classifier refused the session's
own edit of it, as "Undermining Oversight", and a route added to that script then runs every later step
of its kind with no word of his.

With the session's transcript, which `on-stop.sh` exports as `DECISION_TRANSCRIPT`, it names too a command
or a script handed to him that the session did not try (luainkernel/harness#798): the session takes such a
step itself, or, once its own call of it was refused, hands it to him. A call was refused when its result is
an error that opens with the words Claude Code 2.1.355 writes, read in its CLI: "Permission for this action
was denied", or "command" or "tool use", of the auto mode classifier, a built-in safety check and a session
with nobody to ask, "Permission to use <tool> has been denied", of a permission rule, "The user doesn't want
to proceed with this tool use", of the maintainer, or "Claude requested permissions to ..., but you haven't
granted it yet". So was one `sudo` or `sudo-rs` stopped at its prompt, since the machine gives the session no
root. Any other text a tool printed is no refusal, and a guard's, "PreToolUse:<tool> hook error", makes no step
his: a command he runs with `! ` runs outside every hook, so the finding says that a guard refused it. The
step passes when such a call holds its command, or its script's path, or a file either names by an absolute,
`~` or `$HOME` path outside `/tmp` and `/dev`, so a refusal on a file the two share passes it; `gh auth`, a
reboot and a `<name>` placeholder pass. It reads the calls of the whole session, not a subagent's, once, and
only where the reply hands a step, and reads as handed every script the rules above do, one the reply only
mentions among them. On 2026-11-29 a reply handed him a script that wrote a variable to the `env` of his
settings, and the session's own edit of that file then passed.

It names a command he cannot copy whole, or that runs as something else than what is written
(luainkernel/harness#799). One is `bash /tmp/<name>.sh`, with or without the `!`, anywhere but alone,
as the one line that is not blank of a fenced block: in a sentence the full stop comes
with the line he copies, and in a block with other lines a comment or a second command does, so he edits
it by hand before it runs, or runs what he did not mean to. A code span is read as the text it stands
in, since a reply hands a command in backticks inside a sentence, and no line read tells that from a
sentence that explains the rule; an explanation writes the path with no `bash` before it, or `<name>`
in the script's place, which names no script and passes, as a reply that quotes the line AGENTS.md
spells does. The other is an `scp` or an `rsync` whose remote operand, a word with a colon before any
slash or `*`, holds `*`, `?` or `[` after that colon, with no quote and no backslash: his shell expands
the glob against his own files before the command runs, so it asks the other host for other files than
the ones meant, and zsh refuses to run it where none matches. A local glob passes, a path whose colon
comes after a slash among them, as scp(1) reads it, and so does a bold label that ends in a colon, which
a sentence that names rsync may carry. A command continued with a backslash is read to its last line.

It names too a `! ` line or a script that runs `tools/write.sh`, through a mount path as well, `harness/tools/write.sh`:
a route is the session's own to run, bare, as the `permissions.allow` rule spells it. On 2026-12-10 a session whose
`MERGE_OK=1` prefix and `| tail` the classifier had refused wrote the route into a script under `/tmp` and handed
it as `! bash /tmp/<name>.sh`; the hook read nothing in it, since its `gh` call sat a level down, behind the route,
and the maintainer's run met the refusal of `merge-guard.sh`, that no comment named the head, which the session
would have met in its own run and answered by posting that comment (luainkernel/harness#367).

`citation.sh`, `tldr.sh` and `settled.sh` read the same reply in the same hook. `citation.sh` names a
line that says what AGENTS.md, a rule or a skill asks without the passage in double quotes, or with
one that no Markdown file the harness or the project tracks holds: a reply recommended a split because "the
AGENTS asks" for it, of a rule nobody had written. `tldr.sh` names a reply of more than 15 lines that
does not open with a TL;DR of five lines at most, since the maintainer asked for one after a plan of
20 and a report of 21. `settled.sh` names a decision line that asks whether to file a finding, which
the conventions settle: the finding is filed and the reply says its number. It names one that asks
whether to post too, a verb of posting before its object or the question mark, since the noun and
`-X POST` ask nothing, or whether to record the label or the `Update:` an implement-issue run
returned: the maintainer ordered those posted always, and every post on 2026-11-27. And it names a line of
any reply that asks whether to launch, "posso lançar", "disparo agora?", "may I launch", with no decision's ID:
on 2026-12-21 a session asked it of the next item of a queue he had ordered, and the next day, asked "pq nao
tem nada disparado aqui?", ended its answer on the same question, "ja devia ter lancado". Of a month's replies on
that host six asked it, one of them under a decision's ID.

`bare-codes.sh` reads the same reply in the same hook, for an issue or a pull request named by its number
alone, `#12` or `owner/repo#12`, which leaves the maintainer to look up what it is: he asked more than once
that every id come with what it names (luainkernel/harness#559). A number is described as "what it is (#12)"
or "what it is: #12", with two words or more before it on its line; as "#12 (what it is)" or "#12: what it
is", a dash in place of the colon, or with its title in quotes after it; as a list item or a heading that
opens on it and goes on; as a table cell that opens on it and goes on, or a row whose other cell says what it
is; and as a number the reply described before. A run, "#12, #13 and #14", is described as one. A word is a
token of letters, each part of a compound name counting, `links.sh` two, and a token with a digit, a SHA, a
version or a run's id, none, so "#12 (c06b087)" names it alone. Fenced blocks, quoted lines, URLs, code spans
and text in double quotes, which mention a number, are not read. It counts words and cannot tell what they
say: "#12: merged today" passes, and "I opened #12 with the failure and its fix" is named. Of the 2909
replies the sessions of one host ended on in the month to 2026-12-22, 2324 with a number, it names 2038, on
4440 lines: most replies there numbered an issue and did not say what it was. Of 100 of those lines read by
hand, four held a number described in a form it does not read, an apposition or a predicate, "#12 is the
land script". So the hook hands one such reply back a session, 123 at most in that month, which corrects the
session at its start, and a later one passes: he chose it on 2026-12-22 over a reply rewritten each time, whose
cost is the whole context read again.

`handoff-wait.sh` reads, in the same hook, the hand-off the session wrote, for a line that holds a step for the
maintainer's word, "com o OK dele", "espera o OK dele", "awaiting his go", with no `D<number>` on it: the question
above went into the hand-off as "Próximo passo, com o OK dele", beside a limit on the week's pull requests he had
lifted that evening, and the session the clear started obeyed both and launched nothing. What waits on him is a
decision the file of the decisions holds by its ID, and the rest is written as what the next session launches
first, which `handoff-ask.sh` asks a hand-off to carry, with each hold still in force in his words and what ends it.
Of the 110 hand-offs that host kept, it names four. It reads no limit written with no word of his, "teto semanal",
which only that text asks for. It passes silent where the project replaces the decision convention.

`clear-notice.sh` reads the same reply in the same hook, with the session's hand-off, the path
`on-prompt.sh` names for its process and its session, and its transcript: a reply that says the
session can be cleared, "a sessão pode ser limpa", "can be cleared", or that ends the turn which wrote
the hand-off, written since the transcript's last prompt, ends on the clear notice, a rule, the heading
`# 🧹🧹🧹 THE SESSION CAN BE CLEARED 🧹🧹🧹`, the steps `/clear` and `continue`, the hand-off's path and a
rule, the block its `--block` prints and `on-prompt.sh`'s `[handoff]` hands the session to copy. The
maintainer asked for the notice to be "algo mais visual", and then read it in bold inside a reply, "a
comunicacao visual do pedido de clear nao foi respeitada". It names a reply that says so of a hand-off
never written too, since the session the clear starts has nothing to continue. Of the 3456 replies the
sessions of the week to 2026-11-26 ended on, the phrase reads 13: eleven that announced the clear, none
of them on the block, and two decisions that described the mechanism.
A turn that a notification started after the notice must write the hand-off since the notification and end on
the notice again, and a notice that names the runs in flight, the line `In flight, whose return wakes the
session:` under the hand-off's path, is the one it is compared against.

`idle.sh` reads the same reply in the same hook, in place of `clear-notice.sh` and `next-idle.sh`
while the mark of the maintainer's absence stands, and sends back once every stop but one whose last
paragraph, its quotes and code left out, waits on his decision alone: it names a decision, `D3`,
`decisão sua`, `your call`, or a line of it opens a recommendation as `decision.sh` reads one,
`Recommendation:`, `Recomendação:` or `Recomendo`, and it names no run in flight, `rodando`, `running`,
a wait on a suite, a CI, a review or a notification, or the wake-up it waits for, `quando o CI passar`.
A decision answered, `D1 B`, reported taken, `foi decisão sua`, or said to be none,
`não pede decisão sua`, waits on nothing of his. The stop goes back to launch, in parallel with what runs
and while the host's load is not past its CPUs (the implement-issue skill, *Launching agents*), each item
of the hand-off or of the reply whose wait is met, an issue whose blocker merged, a pull request whose CI
passed, a run that returned, and where none is ready to read the open issues of the repositories the
session works on and launch the unblocked ones it can take through implement-issue, or to say in the
reply why none can be taken, and to say the wait each item left has; the stop that follows passes. A
task's notification wakes the session when the task ends, and a stop with nothing in flight is woken by
nothing until he returns. The check reads the reply and not the hand-off. `HARNESS_RUNS` in the machine's
environment names how many workflow runs the machine allows at once: a stop passes unread where the
session's transcript, which `on-stop.sh` hands it, shows that many the session launched whose
notification or stop has not come, a slot no stop can fill, and where it is unset no count of runs passes
a stop.

`next-idle.sh` reads the same reply in the same hook while he is here, beside `clear-notice.sh`, for
a line that names the session's own next item as ready, "minha próxima tarefa", "the next task",
"agora faço", and says nothing of what it waits for, a decision's ID, "espera", "aguardo", "waiting",
"blocked", or the event it starts at, "quando", "once", and sends the stop back once where the turn
took no step: a Write, an Edit, a Workflow, an Agent or a Monitor call, or a shell call run in the
background or that commits, pushes or writes to GitHub, a `gh api` with a field among them, since gh
sends it as a POST, read from the calls `turn-calls.sh` prints of the turn since its last prompt. A
session answered a status question, named the update of its guides as its next task with nothing
waiting, and stopped, and the maintainer asked "pq nao disparou a continuacao do trabalho?": a
question about the work stops no work an earlier order gave the session, and the stop that names such
an item is the one that left it.

`no-decision-claim.sh` reads the same reply in the same hook for a line that tells the maintainer no
decision of his is open, "não há decisão nova para você", "no decision is open", beside a line that
says an item waits for his agreement, approval or decision with no ID: a wait on him is a decision
the file of the decisions holds by its ID, and a reply that said none was open and then listed a
design pull request as waiting for his agreement drew "vc disse que nao tinha mais decisao aberta
para mim". It passes silent where the project replaces the decision convention.

`own-access.sh` reads the texts `decision.sh` reads where a session writes one, the reply in the Stop hook, a
pull request body, an issue's body, a review or a comment, and the `decisions-items.txt`
`tools/decisions-render.sh` runs it over before it lays an item out, for the plan `AGENTS.md`,
*Deciding what to change*, refuses, a step handed to a third party that the session's own access reaches. It
names a paragraph, a list item or an option of its own, that asks a
party, depends on one or waits for one, a rejection "because it depends on a third party" included, in a text
that names no access that failed, the error a call printed, `Permission denied`, `EACCES`, a 401 or a 403, or an
access, `ssh`, `sudo`, a credential, beside "failed" or "denied"; and a paragraph that asks one in a text that names
no addressee, a bare `@login`, an address or a `Channel:` line, since an issue of ours that names no one is no ask.
The parties are the table at the top of the script, third party, administrator, sysadmin, vendor and their words in
Portuguese, with a software noun after a third party and a privilege after an administrator left out; a fenced block,
a phrase in quotes and a code span are talked about and read for nothing, as `decision.sh` reads them. It cannot see
the tool result of the turn, so a text that names a failed access passes whatever that access was, and the reader of
the finding holds the result. The
render, and with it the cases of `decisions-render-cases.sh`, refuses an item the same way, naming it and writing no
file. A project that replaces the decision convention keeps it, since the rule is `AGENTS.md`'s and not
CONVENTIONS.md's.

`.claude/hooks/on-compact.sh`, run as a session starts again after a compaction (`SessionStart`, matcher
`compact`), prints into its context the rules a compacted session broke, each read from AGENTS.md or
`.agents/rules/` by the words it opens with, so the hook keeps no copy: what the session corrected
before the compaction survives only in the summary. A rule reworded past its opening is named
instead of printed, and the hook's list follows it. It then sends the session to where the maintainer's
decisions were written, since the summary does not keep them, and has a limit the summary gives as his
stand only with its source, since a summary listed the session's own caution among his limits.
It names too the hand-off the session wrote under
its process and its id, which a compaction keeps, to read before anything else. And it asks for the
hand-off and a restart of the process where the compaction came under the hand-off limit, which
`context.sh` reads with `COMPACTED` set: from the last request, which is the one the compaction replaced
when the hook runs, since Claude Code wrote the boundary 89 ms after the hook in the compaction that
showed it, or from the boundary's `preTokens` where it comes first, and never for a `/compact` the
session asked for. A process keeps the window it read as it started, and one that started under 183000
compacted near 150k 73 times from 2026-12-15 to 20, its settings having lost the key on the 17th, and
never reached the hand-off limit; the maintainer asked why the session had stopped proposing the
hand-off, and decided on a restart and this warning (D700 A).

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


`send-guard.sh`, wired before SendMessage, refuses a message to an agent that a workflow still waits on (the
implement-issue skill, *Launching agents*), and one to another session whose text names no issue or pull request,
by `#N` or by its URL. A message leaves no record that a third session can read, and a session that sent a
finding told the maintainer it had no confirmation of reading: "nao ter confirmacao de leitura eh uma
justificativa infantil" (2026-12-10). The issue holds what is handed over, who took it and how it ended, so an
acknowledgement names it too. A recipient is an agent of the session's own where a transcript under its
`subagents/` has the recipient's id, and `main` is its own conversation; any other is read as a session, an agent
addressed by a name among them, since the record beside the transcript of each of 122 workflow agents held no name;
the record of an agent launched otherwise was not seen. The guard reads that a number is there, not that the issue
holds the finding.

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
