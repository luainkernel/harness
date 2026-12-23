# harness

What the projects that mount it share, Lunatik and luaebpf among them: the process of commits, pull
requests and review in `AGENTS.md`, the conventions of Lunatik and luaebpf past it, how a commit is
titled, how a decision is brought, what a pull request carries, who merges it and a file's header, in
`CONVENTIONS.md`, the rules for Lua, comments, tests and checks under `.agents/rules/`, the
workflows and agents under `.agents/`, the command guards and the checks under `tools/checks/`, the
tools of the host both run their suites on under `tools/`, and the Claude Code hooks under
`.claude/hooks/`. It was taken from luainkernel/lunatik at
db6e9860093655e0282f3b069fbc8a9e7c106de0, where the history of these files stays.

A project mounts it as a git submodule, `git submodule add https://github.com/luainkernel/harness
<mount>`, and then:

- its `CLAUDE.md` imports `<mount>/AGENTS.md` beside its own `AGENTS.md`, which points here and states
  the project's build, its suite, its kernel readings and its contract, which the prompts of the shared
  workflows name and do not restate, and `<mount>/CONVENTIONS.md` where it keeps those conventions in
  place of its own: `bash <mount>/tools/claude-md.sh` writes those lines and nothing else, the commit that
  moves the mount runs it, and `pre-commit` fails a commit whose `CLAUDE.md` differs;
- its `.claude/settings.json` holds the hooks `bash <mount>/tools/settings.sh` writes from the headers of
  the scripts of the mount and of the project, `placement-guard.sh` among them,
  `bash "$CLAUDE_PROJECT_DIR/<mount>/tools/checks/placement-guard.sh"` under `Write|Edit`, and then the
  hooks of its `.agents/hooks.json`, for a command no script declares; the commit that moves the mount runs
  it, and `pre-commit` fails a commit whose settings differ;
- its `.claude/skills/` and `.claude/rules/` link into its own `.agents/` and `<mount>/.agents/`:
  `bash <mount>/tools/checks/unlinked.sh --write` makes the links, the commit that moves the mount runs it,
  and `pre-commit` fails a commit that lacks one. Its `.claude/agents/` link into `<mount>/.agents/`;
  `bash <mount>/tools/checks/wired.sh`, run from the project's root, names each hook a script of the mount
  declares that the settings leave out, but one the project's `omits` key names;
- its `.github/workflows/checks.yml` checks the repository out with its submodules, installs what its own
  checks need and runs the steps every project repeats with `uses: ./<mount>/.github/actions/checks`, beside
  the steps of its own;
- its `.agents/harness.conf` gives what the shared scripts read of it, the keys
  `tools/checks/project.sh` names, `replaces` among them, the conventions of `CONVENTIONS.md` it keeps
  its own in place of, whose checks it skips and whose steps the workflows it launches drop, and `own`,
  the paths where it keeps a file of its own at one the mount tracks, a `tools/Readme.md` or a
  `pre-commit` that runs the mount's, which `placement-guard.sh` refuses an edit of where none matches;
- its AGENTS.md names its host cycle, which the shared `harness-host` agent reads there and follows;
- its own checks, their cases and its own rules and skills live at the same paths of its tree, and
  `<mount>/tools/checks/cases.sh`, run from the mount, runs the cases of both;
- a change here reaches it as a pull request of its own that moves the mount (the merged skill).

A project can mount the harness through a layer instead, a repository that mounts the harness and carries
checks, rules and skills of its own beside it, and whose `.agents/harness.conf` says `layer=yes`: the
project mounts the layer, `<mount>` above is the harness's path in the project, under the layer's, and the
shared scripts read the project as the project, with its own `.agents/harness.conf`, and the layer as
part of its harness. The three commands above write such a project's wiring from what it, the layer and the
harness declare: the hooks of their scripts and of their `.agents/hooks.json`, a script the layer's
`converging` key lists run from the layer's copy; the imports of the harness's `AGENTS.md` and
`CONVENTIONS.md`, not the layer's `AGENTS.md`, which speaks of the layer; and the links to the rules and
skills of the three. The project's `omits` key leaves out a hook of either mount as it does of one mounted
directly.

A workspace mounts the harness and, beside it, as submodules, projects of its own that mount none, and its
`.agents/harness.conf` names their paths under `projects`: the shared scripts read a checkout of one of
them, any clone of its repository, as that project, with its own `.agents/harness.conf` or, where its tree holds
none, the workspace's `.agents/projects/<path>/harness.conf`, the post
guards read its pull requests and issues as the workspace's, a launch of the implement-issue workflow from
the workspace names it as `project`, and its commits take the commit gate through its own hooks, as
`tools/checks.md` says.

A change to the harness is written and reviewed from a project's mount, in a session opened on that
project: this repository carries no `CLAUDE.md` and no `.claude/skills/`, `.claude/agents/` or
`.claude/rules/`, so a session opened here runs the guards of its `.claude/settings.json` and loads no
`AGENTS.md`, no skill and no agent type, the `harness-body-reader` and `harness-host` its review needs and the
`harness-decision-reader` a decision needs among them.
