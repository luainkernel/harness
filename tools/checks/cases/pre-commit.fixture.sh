#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the checkouts pre-commit.cases runs the hook in, each with its
# index staged and nothing committed:
#   gitlink  only the gitlink of a mount, as a commit that moves a pin stages it
#   clean    a text file that carries nothing of its machine
#   leaky    a text file that names a home directory
#   none     nothing
#   unmarked an empty commit and a staged AGENTS.md whose one bullet names nothing of the project
#   unlinked a staged .claude/rules/own.md, a file of the project's own, and no link to a rule of the harness
#   settings, settingsok  a hook in tools/checks/a-guard.sh, left unstaged, and the staged settings, which hold
#            no hook in the first and the one the script declares in the second
#   with/workspace, without/workspace  the workspaces of workspace.sh, each with lib/c.c staged, a file
#            with a header and no trailing blank line, in plain, which holds no .agents/, in project,
#            whose own .agents/harness.conf gains replaces=blank, and in project-wt, a worktree of it
#            whose tree holds no .agents/ and whose project's file is read. In with/, the workspace's file for plain
#            states replaces=blank, and its file for project states replaces=title, which the project's own
#            file is read over; in without/, the workspace states nothing
#   layer    the layers of converging.fixture.sh
# and beside them stderr.sh, which a case names as its BASH_ENV, so that bash reads it before the
# hook: what the hook prints on stderr is then part of what the case reads, and its children, which
# bash starts with no BASH_ENV, are left as they were.
#
# Usage: bash tools/checks/cases/pre-commit.fixture.sh <dir>

dir=$1
cases=$(cd "$(dirname "$0")" && pwd)
for name in gitlink clean leaky none unmarked unlinked settings settingsok; do
	git init -q "$dir/$name" && cd "$dir/$name" || exit 1
done
cd "$dir/gitlink" && git update-index --add --cacheinfo 160000,1111111111111111111111111111111111111111,mount
cd "$dir/clean" && echo 'nothing of a machine' > notes.txt && git add notes.txt
cd "$dir/leaky" && printf "see /%s/someone/work\n" home > notes.txt && git add notes.txt
cd "$dir/unmarked" && git -c user.name=cases -c user.email=cases@example.invalid commit -q --allow-empty -m base && printf '* A lesson about the kernel that holds for any project.\n' > AGENTS.md && git add AGENTS.md
cd "$dir/unlinked" && mkdir -p .claude/rules && echo 'a rule of the project' > .claude/rules/own.md && git add .claude
for name in settings settingsok; do
	cd "$dir/$name" && mkdir -p tools/checks .claude || exit 1
	printf '#!/bin/bash\n# SPDX-License-Identifier: MIT\n# PreToolUse (Bash) hook: a guard of a shell call.\n' > tools/checks/a-guard.sh
done
printf '{"hooks":{}}\n' > "$dir/settings/.claude/settings.json"
printf '{"hooks":{"PreToolUse":[{"matcher":"Bash","hooks":[{"type":"command","command":"bash \\"$CLAUDE_PROJECT_DIR/tools/checks/a-guard.sh\\""}]}]}}\n' > "$dir/settingsok/.claude/settings.json"
for name in settings settingsok; do git -C "$dir/$name" add .claude/settings.json || exit 1; done
cat > "$dir/stderr.sh" <<'STDERR'
exec 2>&1
unset BASH_ENV
STDERR
for name in with without; do
	mkdir "$dir/$name" && (. "$cases/workspace.sh" "$dir/$name") || exit 1
	printf 'replaces=blank\n' >> "$dir/$name/workspace/project/.agents/harness.conf"
	for project in workspace/plain workspace/project project-wt; do
		printf '// SPDX-FileCopyrightText: (c) 2026 cases\n// SPDX-License-Identifier: MIT\nint c;\n' > "$dir/$name/$project/lib/c.c"
		git -C "$dir/$name/$project" add lib/c.c || exit 1
	done
done
mkdir -p "$dir/with/workspace/.agents/projects/plain" "$dir/with/workspace/.agents/projects/project"
printf 'replaces=blank\n' > "$dir/with/workspace/.agents/projects/plain/harness.conf"
printf 'replaces=title\n' > "$dir/with/workspace/.agents/projects/project/harness.conf"

mkdir "$dir/layer" && bash "$cases/converging.fixture.sh" "$dir/layer" || exit 1

