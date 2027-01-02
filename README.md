# harness

What the projects that mount it share, Lunatik and luaebpf among them: the rules every session loads in
`AGENTS.md`, the conventions of Lunatik and luaebpf past them in `CONVENTIONS.md`, the rules for a kind of
file under `.agents/rules/`, the skills, workflows and agents that commit, review, merge and release under
`.agents/`, the command guards and the checks under `tools/checks/`, the tools of the host the suites run
on under `tools/`, and the Claude Code hooks under `.claude/hooks/`.

It runs on the `bash`, `jq` and `git` of Ubuntu 24.04 LTS or later, whose least versions and how to get them
`tools/checks/toolchain.sh` holds: on a machine below one, the guards refuse the calls they judge.

A project mounts it as a git submodule, `git submodule add https://github.com/luainkernel/harness
<mount>`, and then:

- writes its wiring with the three commands below, which the commit that moves the mount runs again and
  `pre-commit` holds it to: the imports of its `CLAUDE.md`, the hooks of its `.claude/settings.json`, and the
  links of its `.claude/rules/`, `.claude/skills/` and `.claude/agents/`;

      bash <mount>/tools/claude-md.sh
      bash <mount>/tools/settings.sh
      bash <mount>/tools/checks/unlinked.sh --write

- states in its own `AGENTS.md` its build, its suite, its kernel readings, its contract and its host cycle,
  which the prompts of the shared workflows and the `harness-host` agent read there;
- gives in its `.agents/harness.conf` what the shared scripts read of it, under the keys the header of
  `tools/checks/project.sh` names;
- names in that file, under `board=<owner>/<number>`, the GitHub project board of its sprint, where it runs one:
  `tools/board.sh` checks it, repositories that name one board share the sprint, and there is no default;
- runs `uses: ./<mount>/.github/actions/checks` in its `.github/workflows/checks.yml`, over a checkout with
  its submodules, beside the steps of its own;
- keeps its own checks, their cases, its rules and its skills at the same paths of its tree, where
  `<mount>/tools/checks/cases.sh` runs the cases of both;
- takes a change made here as a pull request of its own that moves the mount (the merged skill).

A project can mount the harness through a layer, a repository that carries checks, rules and skills of its
own beside it, and a workspace can mount it beside projects that mount none: the `layer` and `projects` keys
of `tools/checks/project.sh` say how the scripts read each.

A change to the harness is written and reviewed from a project's mount, in a session opened on that
project: this repository carries no `CLAUDE.md` and no `.claude/skills/`, `.claude/agents/` or
`.claude/rules/`, so a session opened here runs the guards of its `.claude/settings.json` and loads no
`AGENTS.md`, no skill and no agent type, the `harness-body-reader` and `harness-host` its review needs and the
`harness-decision-reader` a decision needs among them.
