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
#   taught, untaught  a checkout of luainkernel/harness, a committed rule that names an issue and a staged line of
#            it that names another in the first and none in the second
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
#   renleak, renmarker  a text file committed, renamed, given a home directory or a conflict marker and staged
#   renblank, renlicense  a script committed, renamed, staged without its trailing blank line or its license line
#   renscript  a script committed, renamed and staged with another line of it edited
#   renpure, renclean, renadded  a rule of passages that name nothing, committed and renamed: as it was, with a
#            passage that names lib/own.c, and with one more that names nothing
# and none of the files renamed there is in its working tree, so a gate reads the index
#   typeleak, typemarker, typeblank, typelicense  a link committed and staged as a file that names a home
#            directory, holds a conflict marker, or lacks its trailing blank line or its license line
#   unmarker, unsetext  a committed conflict marker, and a committed Markdown heading underlined with seven
#            equals signs, each removed by the staged change
#   marktarget  a link whose target reads as a conflict marker and ends in a space
#   wstrail, wsend, wsnonl  a text file of a project whose .agents/harness.conf replaces blank, staged with a
#            trailing space, with an empty last line or with no last newline
#   wsblank, wsown  an empty last line, which passes where the project keeps blank, and a file with no last
#            newline there
#   wsold, wsrename  a committed trailing space, beside a staged line that adds none and under a pure rename
#   wsvendor, wsbytes  a file of vendor/, which the vendored key matches, with each of them, and a binary and an
#            empty file with no last newline
#   typetarget  a file committed and staged as a link whose target names a home directory
#   linkadded, linked, linkedmarker  a link to a script with its header staged beside it, in place of a copy
#            of it, and in place of a file of a setext heading
#   submodule  a script committed and staged as a gitlink, beside a clean file
#   binname, bintree, binstaged  a script with its header and no trailing blank line, staged: named binary.sh,
#            written over as binary in the working tree, and holding a byte no text does
#   hooked/  the checkouts of hook.sh, which commit through their hook
#   oddleak, oddmarker, oddblank, oddlicense, oddclean  a file at each of a path with a space, one with a byte
#            past ASCII, one that opens with 0: and one with a *, which only another file of the work tree then
#            matches, staged: each
#            naming a home directory, holding a conflict marker, lacking its trailing blank line or its license
#            line, or nothing of these
#   licence  a licence whose name holds a space and a byte past ASCII, its copyright ending in a year gone
#   removal  a file committed and its removal staged
#   copied   a copy of a file of the harness under a name with a byte past ASCII, staged
# and beside them names.sh, which a case names as its BASH_ENV: of what the hook prints, the paths of its
# indented lines are compared with the lines EXPECT holds as it ends, so a case reads each path as printed, as
# its verdict `status 1` where they are the same
# and stderr.sh, which a case names as its BASH_ENV, so that bash reads it before the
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
for name in taught untaught; do
	git init -q "$dir/$name" && cd "$dir/$name" && git remote add origin https://github.com/luainkernel/harness &&
		mkdir -p .agents/rules && echo '* A lesson #12 taught.' > .agents/rules/some.md && git add . &&
		git -c user.name=cases -c user.email=cases@example.invalid commit -q -m base || exit 1
done
cd "$dir/taught" && echo '* A lesson #13 taught.' >> .agents/rules/some.md && git add .
cd "$dir/untaught" && echo '* A lesson that names nothing.' >> .agents/rules/some.md && git add .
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
# <repo> <from> <to> <edit>: <from>, holding stdin and committed, renamed to <to>, edited by <edit> there, staged
# and then gone from the working tree
renamed() {
	git init -q "$dir/$1" && cd "$dir/$1" && mkdir -p lib "$(dirname "$2")" && cat > "$2" &&
		echo 'int own;' > lib/own.c && git add "$2" lib/own.c &&
		git -c user.name=cases -c user.email=cases@example.invalid commit -q -m base &&
		git mv "$2" "$3" && eval "$4" && git add "$3" && rm "$3" || exit 1
}
notes=$(printf 'the %s line of notes long enough to stay a rename once edited\n' first second third)
script=$'#!/bin/bash\n# SPDX-FileCopyrightText: (c) 2026 cases\n# SPDX-License-Identifier: MIT\necho one\necho two\n'
rule=$'* A lesson about the kernel that holds for any project.\n\n* Another lesson that holds anywhere.\n\n* And a third one, as wide.'
renamed renleak notes.txt moved.txt 'printf "see /%s/someone/work\n" home >> moved.txt' <<< "$notes"
renamed renmarker notes.txt moved.txt 'echo "<<<<<<< ours" >> moved.txt' <<< "$notes"
renamed renblank run.sh moved.sh "sed -i '\$d' moved.sh" <<< "$script"
renamed renlicense run.sh moved.sh "sed -i '/SPDX-License/d' moved.sh" <<< "$script"
renamed renscript run.sh moved.sh "sed -i 's/echo one/echo three/' moved.sh" <<< "$script"
renamed renpure .agents/rules/a.md .agents/rules/b.md : <<< "$rule"
renamed renclean .agents/rules/a.md .agents/rules/b.md 'printf "\n* lib/own.c is read first.\n" >> .agents/rules/b.md' <<< "$rule"
renamed renadded .agents/rules/a.md .agents/rules/b.md 'printf "\n* One more lesson for everyone.\n" >> .agents/rules/b.md' <<< "$rule"

# <repo> <before> <after>: what <before> writes committed, and what <after> makes of it staged
changed() {
	git init -q "$dir/$1" && cd "$dir/$1" && eval "$2" && git add -A . &&
		git -c user.name=cases -c user.email=cases@example.invalid commit -q -m base && eval "$3" && git add -A . || exit 1
}
header='printf "%s\n" "$script" > run.sh'
changed typeleak 'ln -s t notes.txt' 'rm notes.txt && printf "see /%s/someone/work\n" home > notes.txt'
changed typetarget 'echo x > notes.txt' 'rm notes.txt && ln -s "$(printf "/%s/someone/work" home)" notes.txt'
changed typemarker 'ln -s t notes.txt' 'rm notes.txt && echo "<<<<<<< ours" > notes.txt'
changed typeblank 'ln -s t run.sh' 'rm run.sh && printf %s "$script" > run.sh'
changed typelicense 'ln -s t run.sh' 'rm run.sh && printf "echo one\n\n" > run.sh'
changed linkadded "$header" 'ln -s run.sh link.sh'
changed linked "$header && cp run.sh copy.sh" 'rm copy.sh && ln -s run.sh copy.sh'
changed linkedmarker 'printf "Title\n=======\n" > notes.md' 'rm notes.md && ln -s title notes.md'
changed unmarker 'printf "<<<<<<< ours\n" > notes.txt' 'echo nothing > notes.txt'
changed unsetext 'printf "Title\n=======\n" > notes.md' 'echo "# Title" > notes.md'
changed marktarget 'echo nothing > notes.txt' 'ln -s "<<<<<<< " marked'
changed submodule "$header" 'rm run.sh && mkdir run.sh && echo clean > notes.txt &&
	git update-index --add --replace --cacheinfo 160000,1111111111111111111111111111111111111111,run.sh'

# <repo> <path> <content>: <path> of the format <content> staged and not committed
staged() {
	git init -q "$dir/$1" && cd "$dir/$1" && printf "$3" > "$2" && git add "$2" || exit 1
}
bare='#!/bin/bash\n# SPDX-FileCopyrightText: (c) 2026 cases\n# SPDX-License-Identifier: MIT\necho one\n'
staged binname binary.sh "$bare"
staged bintree run.sh "$bare" && printf '\0\n' > run.sh
staged binstaged run.sh "$bare"'\1'

# <repo> <extension> <content>: a file of the format <content> at each of four paths, c*.<extension> in the index
# alone, with cx.<extension> in the work tree for its * to match
odd() {
	local name
	git init -q "$dir/$1" && cd "$dir/$1" || exit 1
	for name in "0:d.$2" "a b.$2" "c*.$2" "é.$2"; do
		printf "$3" > "$name" && git add ":(literal)$name" || exit 1
	done
	rm "c*.$2" && echo > "cx.$2" || exit 1
}
home=home
odd oddleak txt "see /$home/someone/work\n"
odd oddmarker txt '<<<<<<< ours\n'
odd oddblank sh "$bare"
odd oddlicense sh 'echo one\n\n'
odd oddclean sh "$bare"'\n'
staged licence 'LICENSE é' 'Copyright (c) 2000 cases\n\n'
git init -q "$dir/copied" && cp "$cases/../links.sh" "$dir/copied/é.sh" && git -C "$dir/copied" add é.sh || exit 1
changed removal 'echo x > notes.txt' 'rm notes.txt'
# <repo> <conf> <path> <format>: <path> holding <format>, staged, beside <conf> in .agents/harness.conf
written() {
	git init -q "$dir/$1" && cd "$dir/$1" && mkdir -p .agents "$(dirname "$3")" && printf "$2" > .agents/harness.conf &&
		printf "$4" > "$3" && git add "$3" || exit 1
}
own='replaces=blank\n'
written wstrail "$own" notes.txt 'one \n'
written wsend "$own" notes.txt 'one\n\n'
written wsnonl "$own" notes.txt 'one'
written wsblank '' notes.txt 'one\n\n'
written wsown '' notes.txt 'one'
written wsvendor "${own}vendored=^vendor/\n" vendor/notes.txt 'one \n\nlast'
written wsbytes "$own" blob.bin '\0\1x'
: > "$dir/wsbytes/empty.txt" && git -C "$dir/wsbytes" add empty.txt || exit 1
changed wsold 'printf "one \n" > notes.txt' 'echo two >> notes.txt'
renamed wsrename notes.txt moved.txt : <<< 'one '
# 26 words, one past the bound of a sentence
long='a b c d e f g h i j k l m n o p q r s t u v w x y z.'
written ste "$own" notes.md "$long\n"
written steoff 'replaces=blank ste\n' notes.md "$long\n"
changed steold 'printf "%s\n" "$long" > notes.md' 'printf "\nA short line.\n" >> notes.md'

cat > "$dir/names.sh" <<'NAMES'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") <(sed -n "s/^  \([^:]*\).*/\1/p" "$printed"); rm -f "$printed"' EXIT
unset BASH_ENV
NAMES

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

mkdir "$dir/layer" && bash "$cases/converging.fixture.sh" "$dir/layer" layers || exit 1
bash "$cases/hook.sh" "$dir" || exit 1

