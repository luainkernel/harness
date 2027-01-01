#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what bump.cases reads: under remote/, the repositories GitHub holds, a
# harness of the name this checkout's origin gives, whose release v0.1.0 has a hook of old.sh and whose v0.2.0
# drops it, adds the rule b.md and the hook of new.sh, and has beside them a branch no release holds, side; a layer
# over it, example/layer, whose release v0.1.0 mounts the harness at v0.1.0 and whose v0.2.0 at v0.2.0; and the
# projects, each a checkout <dir>/<name> of a remote example/<name> with its hooks linked and wired as the mount
# at v0.1.0 writes them:
#   project   mounts the harness, its movegate key a gate that passes
#   plain     the same with no movegate key
#   bare      plain, a layer that tracks no CLAUDE.md
#   stale     plain, its CLAUDE.md short of an import
#   moved     plain, its last commit a move of the mount from side back to v0.1.0, that commit's pull request and
#             push each with runs of workflows, checks.yml's among them
#   layermoved moved behind the layer, its last commit a move of layer/ from v0.2.0 back to v0.1.0
#   gate      project, its gate failing with a line of its own, which holds the token where the gate has it, and
#             a line of a Markdown fence
#   drop      settings.json holds, beside what settings.sh writes, a hook at tools/live.sh with an argument at two
#             events, an inline command, the harness's kept.sh under one tool more than its header names and its
#             old.sh, which v0.2.0 removes
#   own       .claude/rules/b.md is a file of its own, which unlinked.sh --write leaves
#   refused   its commit hook refuses, as a check a release adds refuses a tree, and says where it has the token
#   aside     mounts the harness at the commit of the branch no release holds
#   current   mounts the harness at v0.2.0
#   past      mounts the harness at a commit of its master past v0.2.0
#   layered   mounts the layer at layer/
#   layergate the same, its gate failing
# Beside them, data/<owner>/<name>/, what the stub of gh answers from for a repository: release, the latest
# release's tag, and runs.pull and runs.push, the JSON of the workflow runs of a pull request's head and of any other
# commit, which this script writes; and pulls and issues, the JSON of its open pull requests and issues, and down, a
# file that makes the lookup of a commit's pull requests fail while it is there, which a case writes;
# stub/gh; and lines.sh, which a case names as its BASH_ENV: it runs BEFORE, keeps of what the script prints the
# lines that say what it did and the writes it asks for, names each commit by its release, or a last move by its
# project, and the harness example/harness, adds what AFTER prints and, as the script ends, prints the difference
# from the lines EXPECT holds.
#
# Usage: bash tools/checks/cases/bump.fixture.sh <dir>

checkout=$(cd "$(dirname "$0")/../../.." && pwd)
. "$checkout/tools/checks/project.sh"
name=$(project_repo "$checkout")
[ -n "$name" ] || exit 1
cd "$1" || exit 1
top=$PWD
export GIT_CONFIG_GLOBAL=/dev/null GIT_ALLOW_PROTOCOL=file
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
g() { git -c protocol.file.allow=always "$@"; }

# the file <path> of the text <text>, its directory made
file() { mkdir -p "$(dirname "$1")" && printf "$2" > "$1"; }
# the script <path>, with the header and the trailing blank line pre-commit asks of one
script() { file "$1" '#!/bin/sh\n# SPDX-FileCopyrightText: (c) '"$(date +%Y)"' cases\n# SPDX-License-Identifier: MIT\n'"$2"'\n\n'; }

# <dir> commits what it holds and, where <tag> is given, tags it
commit() { git -C "$1" add -A && git -C "$1" commit -q -m "${2:-change}" && { [ -z "${2:-}" ] || git -C "$1" tag "$2"; }; }

# the remote of the repository <owner>/<name>, pushed from src/<name>
publish() {
	git init -q --bare -b master "remote/$2.git" && git -C "$1" push -q "$top/remote/$2.git" master --tags &&
		git -C "$1" remote add origin "$top/remote/$2.git" && mkdir -p "data/$2"
}

git init -q -b master src/harness && cp -r "$checkout/tools" src/harness/ || exit 1
file src/harness/AGENTS.md '# Harness\n'
file src/harness/CONVENTIONS.md '# Conventions\n'
file src/harness/.agents/rules/a.md 'one rule\n'
script src/harness/tools/checks/old.sh '# SessionStart hook: the hook of v0.1.0.\nexit 0'
script src/harness/tools/checks/kept.sh '# PreToolUse (Bash) hook: a hook of both releases.\nexit 0'
commit src/harness v0.1.0 || exit 1
git -C src/harness checkout -q -b side && file src/harness/side.md 'side\n' && commit src/harness &&
	git -C src/harness checkout -q master || exit 1
file src/harness/.agents/rules/b.md 'another rule\n'
git -C src/harness rm -q tools/checks/old.sh || exit 1
script src/harness/tools/checks/new.sh '# Stop hook: the hook of v0.2.0.\nexit 0'
commit src/harness v0.2.0 && publish src/harness "$name" && git -C src/harness push -q origin side || exit 1
file src/harness/late.md 'late\n' && commit src/harness && git -C src/harness push -q origin master || exit 1
harness=$top/remote/$name.git

# mounts <url> at <mount> in <dir>, at <commit>
mounting() { g -C "$1" submodule add -q "$2" "$3" && git -C "$1/$3" checkout -q "$4" && g -C "$1/$3" submodule update -q --init --recursive; }

git init -q -b master src/layer && mounting src/layer "$harness" harness v0.1.0 || exit 1
file src/layer/AGENTS.md '# Layer\n'
file src/layer/.agents/harness.conf 'layer=yes\n'
commit src/layer v0.1.0 || exit 1
git -C src/layer/harness checkout -q v0.2.0 && commit src/layer v0.2.0 && publish src/layer example/layer || exit 1
layer=$top/remote/example/layer.git

# the project <name>, its mount <url> at <mount> at <commit>, its harness.conf <conf> beside the budget, wired
# by the harness at <under> and pushed, then what <extra> does to it, committed with no hook
project() {
	local dir=src/$1 under=$5
	git init -q -b master "$dir" && mounting "$dir" "$2" "$3" "$4" || return
	file "$dir/AGENTS.md" '# Project\n'
	file "$dir/.agents/harness.conf" "budget=1000000\n$6"
	(cd "$dir" && bash "$under/tools/settings.sh" && bash "$under/tools/claude-md.sh" &&
		bash "$under/tools/checks/unlinked.sh" --write) && commit "$dir" || return
}

# clones the project <name>, its mounts filled, its hooks linked, as <top>/<name>
clone() {
	publish "src/$1" "example/$1" && g clone -q --recurse-submodules "$top/remote/example/$1.git" "$1" &&
		ln -s "$top/$1/$2/tools/checks/pre-commit" "$1/.git/hooks/pre-commit"
}

project project "$harness" harness v0.1.0 harness 'movegate=git log -1 --format=%%s\n' && clone project harness || exit 1
project plain "$harness" harness v0.1.0 harness '' && clone plain harness || exit 1
project bare "$harness" harness v0.1.0 harness 'layer=yes\n' && git -C src/bare rm -q CLAUDE.md && commit src/bare &&
	clone bare harness || exit 1
project stale "$harness" harness v0.1.0 harness '' && file src/stale/CLAUDE.md '@AGENTS.md\n' && commit src/stale &&
	clone stale harness || exit 1
project moved "$harness" harness v0.1.0 harness '' && git -C src/moved/harness checkout -q side && commit src/moved &&
	git -C src/moved/harness checkout -q v0.1.0 && commit src/moved && clone moved harness || exit 1
project layermoved "$layer" layer v0.1.0 layer/harness '' && git -C src/layermoved/layer checkout -q v0.2.0 &&
	commit src/layermoved && git -C src/layermoved/layer checkout -q v0.1.0 && commit src/layermoved &&
	clone layermoved layer/harness || exit 1
project gate "$harness" harness v0.1.0 harness 'movegate=bash tools/gate.sh\n' &&
	file src/gate/tools/gate.sh 'echo the gate says ${GH_TOKEN:-no}\nprintf "\\140\\140\\140\\n"\nexit 1\n' && commit src/gate && clone gate harness || exit 1

project drop "$harness" harness v0.1.0 harness '' || exit 1
file src/drop/tools/live.sh 'exit 0\n'
jq '.hooks.PreToolUse += [{matcher: "Bash", hooks: [{type: "command", command: "bash \"$CLAUDE_PROJECT_DIR\"/tools/live.sh hook"},
		{type: "command", command: "bash \"$CLAUDE_PROJECT_DIR/harness/tools/checks/old.sh\" arg"}]}]
	| .hooks.PreToolUse += [{matcher: "Bash|Read", hooks: [{type: "command", command: "bash \"$CLAUDE_PROJECT_DIR/harness/tools/checks/kept.sh\""}]}]
	| .hooks.Stop += [{hooks: [{type: "command", command: "bash \"$CLAUDE_PROJECT_DIR\"/tools/live.sh hook"},
		{type: "command", command: "cd \"$CLAUDE_PROJECT_DIR\" && [ -d harness ]"}]}]' \
	src/drop/.claude/settings.json > settings.new && mv settings.new src/drop/.claude/settings.json
commit src/drop && clone drop harness || exit 1

project own "$harness" harness v0.1.0 harness '' && file src/own/.claude/rules/b.md 'a rule of its own\n' &&
	commit src/own && clone own harness || exit 1
project refused "$harness" harness v0.1.0 harness '' && clone refused harness || exit 1
file refused/.git/refuse '#!/bin/sh\necho the commit hook refuses${GH_TOKEN:+ with the token}\nexit 1\n' && chmod +x refused/.git/refuse &&
	ln -sf ../refuse refused/.git/hooks/pre-commit || exit 1
project aside "$harness" harness origin/side harness '' && clone aside harness || exit 1
project current "$harness" harness v0.2.0 harness '' && clone current harness || exit 1
project past "$harness" harness origin/master harness '' && clone past harness || exit 1
project layered "$layer" layer v0.1.0 layer/harness '' && clone layered layer/harness || exit 1
project layergate "$layer" layer v0.1.0 layer/harness 'movegate=bash tools/gate.sh\n' &&
	file src/layergate/tools/gate.sh 'echo the gate says no\nexit 1\n' && commit src/layergate &&
	clone layergate layer/harness || exit 1

# the latest release of the harness and of the layer
printf 'v0.2.0\n' > "data/$name/release"
printf 'v0.2.0\n' > data/example/layer/release
# the workflow runs of the last move of moved, on the head of its pull request and on its push
run() { printf '{"path": ".github/workflows/%s", "event": "%s"}' "$1" "$2"; }
printf '{"workflow_runs": [%s, %s]}\n' "$(run checks.yml pull_request)" "$(run build.yaml pull_request)" > data/example/moved/runs.pull
printf '{"workflow_runs": [%s, %s, %s, %s]}\n' "$(run test.yml push)" "$(run build.yaml push)" "$(run checks.yml push)" \
	"$(run doc.yml release)" > data/example/moved/runs.push
cp data/example/moved/runs.p* data/example/layermoved/

# the commits of the releases, which a case's lines name
for tag in v0.1.0 v0.2.0; do
	printf 's/%s[0-9a-f]*/%s/g\n' "$(git -C src/harness rev-parse --short=9 "$tag")" "$tag"
	printf 's/%s[0-9a-f]*/layer-%s/g\n' "$(git -C src/layer rev-parse --short=9 "$tag")" "$tag"
done > shas
printf 's/%s[0-9a-f]*/side/g\n' "$(git -C src/harness rev-parse --short=9 side)" >> shas
for name_moved in moved layermoved; do
	printf 's/%s[0-9a-f]*/%s/g\n' "$(git -C "src/$name_moved" rev-parse --short=9 HEAD)" "$name_moved" >> shas
done
# the name this checkout's origin gives the harness, a fork's another
printf 's#%s#example/harness#g\n' "$name" >> shas

cat > lines.sh <<'LINES'
unset BASH_ENV
here=$(cd .. && pwd -P)
printed=$(mktemp) named=$(mktemp)
( set -e; eval "$BEFORE" ) > /dev/null 2>&1
[ $? -eq 0 ] || exit 9
exec 3>&1 > "$printed" 2>&1
finish() {
	exec >&3 2>&1
	{ grep -E '^(bump: |git -C |gh api |LAYER_OK=1 gh |fatal: transport |the gate says no|the commit hook refuses)' "$printed" | grep -v '^bump: step '; eval "$AFTER" 2>&1; } |
		sed -f "$here/shas" -e "s#$here#.#g" > "$named"
	diff <(printf %s "${EXPECT:+$EXPECT$'\n'}") "$named"
	rm -f "$printed" "$named"
}
trap finish EXIT
LINES

mkdir -p stub
cat > stub/gh <<'STUB'
#!/bin/bash
# the answers GitHub gives bump.sh, from the bare repositories of remote/ and what data/ holds
top=$(cd "$(dirname "$0")/.." && pwd)
[ "$1" = api ] || { echo "stub: an unexpected call: $*" >&2; exit 1; }
path=$2 filter=. prev=
for arg; do
	case $arg in -X|--method|-f|-F|--field|--input|--raw-field) echo "stub: a write: $*" >&2; exit 1 ;; esac
	[ "$prev" = --jq ] && filter=$arg
	prev=$arg
done
repo=$(cut -d/ -f2,3 <<< "${path%%\?*}")
git="git -C $top/remote/$repo.git" data=$top/data/$repo
case ${path#repos/"$repo"} in
"") json='{"default_branch": "master"}' ;;
/releases/latest) json="{\"tag_name\": \"$(cat "$data/release")\"}" ;;
/commits/*/status) json="{\"statuses\": [{\"context\": \"agent-review\", \"state\": \"${STUB_REVIEW:-success}\"}]}" ;;
/commits/*/pulls) [ ! -e "$data/down" ] || exit 1
	json='[{"head": {"sha": "1111111111111111111111111111111111111111"}}]' ;;
/commits/*) json="{\"sha\": \"$($git rev-parse "${path##*/}^{commit}")\"}" ;;
/compare/*)
	pair=${path##*/}
	base=${pair%...*} head=${pair#*...}
	if [ "$base" = "$head" ]; then how=identical
	elif $git merge-base --is-ancestor "$base" "$head"; then how=ahead
	elif $git merge-base --is-ancestor "$head" "$base"; then how=behind
	else how=diverged; fi
	json="{\"status\": \"$how\"}" ;;
/actions/runs\?head_sha=1111*) json=$(cat "$data/runs.pull") ;;
/actions/runs\?*) json=$(cat "$data/runs.push") ;;
/pulls\?*) json=$(cat "$data/pulls" 2> /dev/null || echo '[]') ;;
/issues\?*) json=$(cat "$data/issues" 2> /dev/null || echo '[]') ;;
*) echo "stub: an unexpected call: $*" >&2; exit 1 ;;
esac
jq -r "$filter" <<< "$json"
STUB
chmod +x stub/gh
for case in ssh unreviewed green again origin pull current aside plain bare stale moved changed down read layermoved gate gate-again hooks keep kept own refused layered layergate past; do
	printf 'token\n' > "token.$case"
done

