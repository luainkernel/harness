#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PostToolUse (Write|Edit) adapter: run the tools/checks file checks over the
# edited file, the harness's and those the edit key of the project's
# .agents/harness.conf names under its own tools/checks, and hand their findings
# back through the hook protocol, so the model is nudged at edit time. The checks
# are plain path-taking scripts (tools/checks.md); this wrapper only translates.

input=$(cat)
file=$(printf '%s' "$input" | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)
[ -n "$file" ] && [ -f "$file" ] || exit 0

. "$(dirname "$(readlink -f "$0")")/../../tools/checks/project.sh"
. "$(dirname "$(readlink -f "$0")")/../../tools/checks/added.sh"

# the checks of the tree the file belongs to, which in a worktree is not the session's: the harness's
# where the tree holds it, at its path in the first superproject up from the harness, the layer or the
# project, whose submodule toward the harness the tree holds too, or the ones beside this hook where the
# tree holds its mount empty, as a worktree added without its submodules does, or where it is of a
# project of the workspace, which mounts none (project_sub), or at its top in a tree older than the
# mount or in the harness itself
dir=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2>/dev/null)
[ -n "$dir" ] || exit 0
harness=$(harness_root)
shared=$dir/tools/checks
mount=$harness
if [ -n "$(project_sub "$dir")" ]; then
	shared=$harness/tools/checks mount=
	# the checks read the keys of the checkout they run in, the project's here and not the session's
	[[ $file == /* ]] || file=$PWD/$file
	cd "$dir" || exit 0
fi
while [ -n "$mount" ] && super=$(git -C "$mount" rev-parse --show-superproject-working-tree 2>/dev/null) && [ -n "$super" ]; do
	if [ -d "$dir/${mount#"$super"/}" ]; then
		shared=$dir/${harness#"$super"/}/tools/checks
		[ -d "$shared" ] || shared=$harness/tools/checks
		break
	fi
	mount=$super
done
[ -d "$shared" ] || exit 0
own=$dir/tools/checks
# an ignored file reaches no commit, and CLAUDE.local.md, one, is where a machine's paths and credentials belong
git -C "$dir" check-ignore -q "$file" && exit 0

# a tree older than a check lacks it, and runs the checks it has
findings=$(for check in machine-leak comment-style comment-siblings lua-style luals inline-code shadowed-readers cppcheck-tests guard-removed test-harness kthread copied hardcoded deferral core-helper unmarked; do
	[ -f "$shared/$check.sh" ] && bash "$shared/$check.sh" "$file" 2>&1
done
for check in $(project_conf edit "$dir"); do
	[ -f "$own/$check.sh" ] && bash "$own/$check.sh" "$file" 2>&1
done)

# a tracked file carries what earlier edits left; nudge only on the lines this one added
git -C "$dir" ls-files --error-unmatch ":(literal)$file" > /dev/null 2>&1 && {
	added=$(filediff "$file" HEAD | awk '/^@@/ { split($3, h, /[+,]/); n = (h[3] == "" ? 1 : h[3]); for (i = 0; i < n; i++) print h[2] + i }')
	# the path is matched as it is, at the start of the finding: it may hold a colon or what a regex reads
	findings=$(printf '%s\n' "$findings" | f="$file" awk -v added="$added" '
		BEGIN { f = ENVIRON["f"] ":"; split(added, a, "\n"); for (i in a) if (a[i] != "") ok[a[i]] = 1 }
		index($0, f) == 1 && match(rest = substr($0, length(f) + 1), /^[0-9]+:/) && !(substr(rest, 1, RLENGTH - 1) in ok) { next }
		{ print }')
}
[ -z "$findings" ] && exit 0

escaped=$(printf '%s' "$findings" | tr '"\t' "' " | sed ':a;N;$!ba;s/\n/\\n/g')
printf '{"decision":"block","reason":"%s"}\n' "$escaped"
exit 0

