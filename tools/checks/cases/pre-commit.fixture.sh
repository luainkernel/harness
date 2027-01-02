#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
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
#   versioned  a document staged in a directory of doc/design named for a version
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
#   renkept  a text file of two conflict markers committed, renamed and staged with one removed
#   wstrail, wsend, wsnonl  a text file of a project whose .agents/harness.conf replaces blank, staged with a
#            trailing space, with an empty last line or with no last newline
#   wsblank, wsown  an empty last line, which passes where the project keeps blank, and a file with no last
#            newline there
#   wsold, wsrename  a committed trailing space, beside a staged line that adds none and under a pure rename
#   wsvendor, wsbytes  a file of vendor/, which the vendored key matches, with each of them, and a binary and an
#            empty file with no last newline
#   ste, steoff, steold  a line past a bound of its prose, staged with the gate on and off, and committed
#   typetarget  a file committed and staged as a link whose target names a home directory
#   linkadded, linked, linkedmarker  a link to a script with its header staged beside it, in place of a copy
#            of it, and in place of a file of a setext heading
#   submodule  a script committed and staged as a gitlink, beside a clean file
#   binname, bintree, binstaged  a script with its header and no trailing blank line, staged: named binary.sh,
#            written over as binary in the working tree, and holding a byte no text does
#   undiffed a text file that holds a conflict marker, staged, whose attributes mark it -diff
#   hooked/  the checkouts of hook.sh, which commit through their hook
#   oddleak, oddmarker, oddblank, oddlicense, oddclean  a file at each of a path with a space, one with a byte
#            past ASCII, one that opens with 0: and one with a *, which only another file of the work tree then
#            matches, staged: each
#            naming a home directory, holding a conflict marker, lacking its trailing blank line or its license
#            line, or nothing of these
#   yearold, yearrange, yearheld  a script whose copyright ended in a year gone, one whose range reaches this year,
#            and one of two holders, the second's range reaching it
#   yearkept, yearedited  a script whose copyright ended in a year gone, committed: left as it was in the first,
#            which stages another file, and edited and staged in the second
#   licence  a licence whose name holds a space and a byte past ASCII, its copyright ending in a year gone
#   removal  a file committed and its removal staged
#   releases/  crater, a repository with the releases v0.1.0 and v0.9.0, tagged lightweight, the release v0.10.0,
#            annotated, which sorts between them as text, and a commit past it; and projects whose releases key
#            names its submodule crater of it, at a commit no release names: released moves it to v0.9.0,
#            annotated to v0.10.0 and past to the commit past it, ignored there too under an
#            ignore of the submodule, unmoved stages a text file alone, unread moves it where its url names no
#            repository, and nokey moves it past the releases with no releases key
#   keyed    a project whose copyright key names a holder, a script with no header staged
#   keyedlicence  the same key and replaces=license, with a licence whose copyright ends in a year gone
#   unkeyed  no copyright key: replaces=license and a licence whose copyright ends in a year gone
#   copied   a file of the harness as HEAD holds it, since copies.sh reads the history and not the working
#            tree, under a name with a byte past ASCII, staged
# and beside them names.sh, which a case names as its BASH_ENV: of what the hook prints, the paths of its
# indented lines are compared with the lines EXPECT holds as it ends, so a case reads each path as printed, as
# its verdict `status 1` where they are the same
# and stderr.sh, which a case names as its BASH_ENV, so that bash reads it before the
# hook: what the hook prints on stderr is then part of what the case reads, and its children, which
# bash starts with no BASH_ENV, are left as they were; and releases/said.sh, which compares all the hook prints on
# stdout, a commit it names read as SHA, with the line EXPECT holds, as names.sh does.
#
# Usage: bash tools/checks/cases/pre-commit.fixture.sh <dir>

dir=$1
cases=$(cd "$(dirname "$0")" && pwd)
for name in gitlink clean leaky none versioned unmarked unlinked settings settingsok; do
	git init -q "$dir/$name" && cd "$dir/$name" || exit 1
done
cd "$dir/gitlink" && git update-index --add --cacheinfo 160000,1111111111111111111111111111111111111111,mount
cd "$dir/clean" && echo 'nothing of a machine' > notes.txt && git add notes.txt
cd "$dir/versioned" && mkdir -p doc/design/v0.1 && echo 'a design' > doc/design/v0.1/spec.md && git add doc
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
printf '{"hooks":{"PreToolUse":[{"matcher":"Bash","hooks":[{"type":"command","command":"bash \\"$CLAUDE_PROJECT_DIR/tools/checks/a-guard.sh\\""}]}]},"env":{"CLAUDE_BASH_MAINTAIN_PROJECT_WORKING_DIR":"1"}}\n' > "$dir/settingsok/.claude/settings.json"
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
year=$(date +%Y)
script=$'#!/bin/bash\n# SPDX-FileCopyrightText: (c) '$year$' cases\n# SPDX-License-Identifier: MIT\necho one\necho two\n'
rule=$'* A lesson about the kernel that holds for any project.\n\n* Another lesson that holds anywhere.\n\n* And a third one, as wide.'
renamed renleak notes.txt moved.txt 'printf "see /%s/someone/work\n" home >> moved.txt' <<< "$notes"
renamed renmarker notes.txt moved.txt 'echo "<<<<<<< ours" >> moved.txt' <<< "$notes"
renamed renkept notes.txt moved.txt 'sed -i /theirs/d moved.txt' <<< "$notes"$'\n<<<<<<< ours\n<<<<<<< theirs'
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
changed submodule "$header" 'rm run.sh && mkdir run.sh && echo clean > notes.txt &&
	git update-index --add --replace --cacheinfo 160000,1111111111111111111111111111111111111111,run.sh'

# <repo> <path> <content>: <path> of the format <content> staged and not committed
staged() {
	git init -q "$dir/$1" && cd "$dir/$1" && printf "$3" > "$2" && git add "$2" || exit 1
}
bare='#!/bin/bash\n# SPDX-FileCopyrightText: (c) '$year' cases\n# SPDX-License-Identifier: MIT\necho one\n'
staged binname binary.sh "$bare"
staged bintree run.sh "$bare" && printf '\0\n' > run.sh
staged binstaged run.sh "$bare"'\1'
staged undiffed notes.txt '<<<<<<< ours\n' && echo '*.txt -diff' > .git/info/attributes || exit 1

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
# prints a script whose header has one copyright line for each <holder>, its years and its name
held() { printf '#!/bin/bash\n'; printf '# SPDX-FileCopyrightText: (c) %s\n' "$@"; printf '# SPDX-License-Identifier: MIT\necho one\n\n'; }
staged yearold run.sh "$(held '2000-2001 cases')\n\n"
staged yearrange run.sh "$(held "2000-$year cases")\n\n"
staged yearheld run.sh "$(held '2000 another' "2001-$year cases")\n\n"
changed yearkept "held '2000 cases' > run.sh && echo x > notes.txt" 'echo y > notes.txt'
changed yearedited "held '2000 cases' > run.sh" "sed -i 's/one/two/' run.sh"
staged licence 'LICENSE é' 'Copyright (c) 2000 cases\n\n'
git init -q "$dir/copied" && git -C "$cases" show HEAD:tools/checks/links.sh > "$dir/copied/é.sh" && git -C "$dir/copied" add é.sh || exit 1
changed removal 'echo x > notes.txt' 'rm notes.txt'
# the project <name>, its conf the copyright key and the lines <line>...
keyed() {
	local name=$1
	shift
	git init -q "$dir/$name" && cd "$dir/$name" && mkdir .agents || exit 1
	printf '%s\n' 'copyright=Example Company Ltd' "$@" > .agents/harness.conf
}
keyed keyed && printf 'echo one\n\n' > run.sh && git add run.sh || exit 1
keyed keyedlicence replaces=license && printf 'Copyright (c) 2000 cases\n\n' > LICENSE && git add LICENSE || exit 1
git init -q "$dir/unkeyed" && cd "$dir/unkeyed" && mkdir .agents && echo replaces=license > .agents/harness.conf &&
	printf 'Copyright (c) 2000 cases\n\n' > LICENSE && git add LICENSE || exit 1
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
		printf '// SPDX-FileCopyrightText: (c) %s cases\n// SPDX-License-Identifier: MIT\nint c;\n' "$year" > "$dir/$name/$project/lib/c.c"
		git -C "$dir/$name/$project" add lib/c.c || exit 1
	done
done
mkdir -p "$dir/with/workspace/.agents/projects/plain" "$dir/with/workspace/.agents/projects/project"
printf 'replaces=blank\n' > "$dir/with/workspace/.agents/projects/plain/harness.conf"
printf 'replaces=title\n' > "$dir/with/workspace/.agents/projects/project/harness.conf"

mkdir -p "$dir/releases/crater" && cd "$dir/releases/crater" && git init -q || exit 1
# an empty commit of crater, whose SHA it prints
commit() { git -c user.name=cases -c user.email=cases@example.invalid commit -q --allow-empty -m "$1" && git rev-parse HEAD; }
commit first > /dev/null && git tag v0.1.0 && stood=$(commit stood) && released=$(commit released) && git tag v0.9.0 && annotated=$(commit annotated) &&
	git -c user.name=cases -c user.email=cases@example.invalid tag -a -m v0.10.0 v0.10.0 && past=$(commit past) || exit 1
# <name> <to> <conf> <url>: the project <name>, whose .agents/harness.conf holds <conf> and whose submodule crater
# of <url> stands at a commit no release names, moved to <to> and staged
moved() {
	git init -q "$dir/releases/$1" && cd "$dir/releases/$1" && mkdir .agents && echo "$3" > .agents/harness.conf &&
		printf '[submodule "crater"]\n\tpath = crater\n\turl = %s\n' "$4" > .gitmodules && git add . &&
		git update-index --add --cacheinfo "160000,$stood,crater" &&
		git -c user.name=cases -c user.email=cases@example.invalid commit -q -m base &&
		git update-index --cacheinfo "160000,$2,crater" || exit 1
}
moved released "$released" releases=crater ../crater
moved annotated "$annotated" releases=crater ../crater
moved past "$past" releases=crater ../crater
moved ignored "$past" releases=crater ../crater && printf '\tignore = all\n' >> .gitmodules && git add .gitmodules || exit 1
moved unmoved "$stood" releases=crater ../crater && echo 'a note' > notes.txt && git add notes.txt || exit 1
moved unread "$past" releases=crater ../nowhere
moved nokey "$past" '' ../crater
cat > "$dir/releases/said.sh" <<'SAID'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <(printf "%s\n" "$EXPECT") <(sed -E "s/ [0-9a-f]{9},/ SHA,/" "$printed"); rm -f "$printed"' EXIT
unset BASH_ENV
SAID

mkdir "$dir/layer" && bash "$cases/converging.fixture.sh" "$dir/layer" layers || exit 1
bash "$cases/hook.sh" "$dir" || exit 1

