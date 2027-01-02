#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what merge-guard.cases reads: a gh on stub/ that answers, only
# with the token in key, that the repository's default branch is master and #7 is a pull request the
# guard merges, opened on master by the posting account, changing one check and the settings that
# wire the guards, its head carrying the agent-review status and passing its one workflow run, that #8
# is the same pull request with a fixup! on top of its commit, and that #9 is #7 opened on bump. #10,
# #11 and #12 bump the mount, harness, their heads carrying no agent-review status, to a commit of
# luainkernel/harness: #10's on its trunk and carrying the status, #11's on its trunk and carrying none,
# #12's carrying it and not on its trunk, the three named by tags, and #40 to a commit of its trunk carrying
# the status that no tag names. #13 is a pull request of luainkernel/harness that changes its
# README and a license with a check. #14, #15 and #16 change a check, their heads carrying no
# agent-review status: a comment of the posting account names the head of #14 and #16 and none names
# #15's, and #16 changes push-guard.sh in place of the check. #27 and #28 are #14 of luainkernel/harness
# adding push-guard.sh, #27 with its cases and #28 alone. #29 to #35 are #14 of luainkernel/harness changing
# machine-leak.sh, harness-mixed.sh, project.sh, tools/write.sh, tools/write/agent-review.sh,
# .claude/settings.json and luals-guard.sh, one each, #36 renames push-guard.sh, #37 and #38 change the
# Checks workflow and wired.sh, #39 adds .claude/settings.local.json, #41 changes
# tools/write/label.sh, a route no list names, and #34 is luainkernel/lunatik's too, a project's
# settings. #42 to #47 change push-guard.sh with its cases, commands.sh with push-guard.sh's, commands.sh
# alone, merge-guard.sh with its cases, machine-leak.sh with its cases and push-guard.sh with
# rewrite-guard.sh's, #48 removes push-guard.sh and its cases, #49 renames both, #50 removes
# tools/write/label.sh, #51 changes .claude/settings.local.json beside a cases file of its name, and #55 and #56
# change hooks.sh, the one wired.sh reads the headers through, #55 with settings.cases and #56 alone, and #57 the
# action the Checks workflow calls. #110 to #113 are #29 changing release.sh alone, release.sh with its cases,
# release-call.yml and release.yml. #120 to #124 are #29 changing review.js alone, review.js with
# implement-test.cases, new-files.js alone, new-files.js with implement-test.cases and review.js with
# merge-guard.cases. #125 is #29 changing shapes.sh, which machine-leak.sh sources. #53 is #7 and #54
# is #22, whose commits and comments, one each, gh fails to look up, printing the error's body where the answer
# would be. #17 to #20 change a check and their
# heads have no workflow run: #17's head carries the agent-review status and a comment names it beside a
# passing gate's line, #18's carries it and the comment that names it holds a failing gate's line,
# #19's carries it and the passing line is in a comment of another account or of another head, and
# #20's carries no status and one comment names it beside the passing line; #21 is #17
# with a failing workflow run on its head. #22 to #26 change a deps/ tree and a test, which are not the
# harness, their heads carrying no agent-review status and failing their one workflow run: #22 is labelled harness and
# a comment of the posting account names its head, #23 is the same unlabelled, #24 is labelled and the
# comment names another head, #25 is #22 with a fixup! on top of its commit, and #26 is #23 asked of a
# repository named harness. #52 is #7 with one of its two workflow runs pending, as a run its concurrency
# group holds waits. #58 to #65 bump the mount, harness, to the commit #10 pins, with the files the mount's scripts
# write: #58 carries its settings and its CLAUDE.md as those scripts write them over the project, #59 settings
# whose hooks are not the ones written, #60 settings
# that change a key the scripts do not write, #100 settings that set a variable a guard reads, #61 a CLAUDE.md that
# is not the imports written, #62 the CLAUDE.md alone, #63 is #58 with a check beside them, #64 changes both and not the mount,
# #65 is #58 of a project whose .agents/harness.conf replaces the conventions, #66 removes the settings, #67 is #58 pinning
# a commit that is not on the harness's trunk, which a bump is refused for, #68 changes the submodule lua, which is not the harness, beside the
# written files, and #69 is #58 whose tarball GitHub does not answer for, #68's and #69's heads carrying no agent-review
# status. #70, #73 and #74 bump the mount with a check in place of the written files, #70 to the commit #67 pins, #73 to
# the one #40 does and #74 to the one #10 does, and #75 is #74 with a source of the project in place of the check, the
# heads of the four carrying no status and named by a comment. #71 and #72 are #67 whose submodule and whose tree
# GitHub does not answer for, the heads of the three carrying the status. #76 to #82 change what a session loads, their
# heads carrying no status and named by a comment: #76 is #61 without the settings, #77 changes a project's CLAUDE.md
# alone, #78 its .claude/CLAUDE.md, #79 its AGENTS.md, #80 is #77 asked of luainkernel/harness, #81 removes the
# CLAUDE.md and #82 is #77 with a cases file of its name. #83 to #99 are of tests and documentation and of who
# opened a pull request, the head of each its number twenty times but #94's, opened by the posting account but
# #84, #93, #94 and #96 to #99, which other opened: #83 changes a test, a C source of the suite among it, a document of
# doc/, the README and a check, and #84 a test; #85 moves a source of the project under tests/, #86 changes one
# beside a test, #87 one under lib/tests/, #88 a Markdown file below the root and #89 the Makefile; #90 changes a
# test, its head carrying no agent-review status and named by a comment, #91 and #92 are #90 whose head carries
# the status, #91 failing its one workflow run and #92 with a fixup!; #93 is #90, #94 is #58, #97 changes a check
# beside a test, #98 moves a check under tests/ and #99 changes AGENTS.md. #95 changes a test, unlabelled, and
# #96 a check, labelled harness, its head carrying no status and named by a comment, both asked of a repository HARNESS_JUDGED names.
# Every tree holds the submodules harness and
# lua. The project's tree at each head and the mount at the pinned commit are tarballs, as GitHub answers for
# them, the mount's from the scripts of this checkout, and a request for the tarball of lua or of the commit #67 pins, whose
# scripts the guard must not run, leaves fetched, after which the gh fails. A filter handed to --jq runs over their comments.
# A repository declares no harness.conf but these, each on its default branch: example/gated a gate key, example/ungated one of none,
# example/adds none while the head of #204 and #205 declares a gate and judged=yes, example/loosened a gate the head
# of #203 loosens, example/judges judged=yes, example/unjudged judged=no, example/replaced replaces=merge, and
# example/workspace replaces=merge for its project plain, an answer GitHub does not give where CASES_DOWN is set, and,
# where CASES_OWN is set, for its project project, which then declares one of its own that replaces nothing; the
# lookup of example/unread's fails. #201, #202 and #203 change a check or the harness.conf, their heads with no
# workflow run and a comment naming each beside a gate's line, passing on #201 and failing on #202 and #203, and #204
# beside a passing one; #205 to #208 are as #22, #205 of example/adds and #206 to #208 of the other three. #210, #211,
# #215 and #216 change a check, their heads with no workflow run, the comment of #210 holding the line local-gate.sh
# prints on a pass over its head, that of #211 one that counts a case short, that of #215 the line of another head
# under its own and that of #216 the one of #210's kind. #212, #213 and #214 change .agents/harness.conf and #217 the
# one a workspace holds for a project, each head named by a comment and #214's alone carrying the status. The head of
# each of #201 to #217 is its number repeated, cut at forty. #301 to #311, their heads so too, are of repositories
# whose harness.conf says newfiles=yes, but #307's of example/nokey, each carrying the agent-review status: #301
# adds a check and its head carries the new-files status, #302 is #301 whose head carries none, #303 edits, renames
# and adds only what no reader reads, #304 moves a test into tools/, #305 adds a hook under .claude/hooks/ and #306
# a rule under .agents/, #307 is #302 with no key, #308 and #309 are #302 and #301 of example/replacednew, which
# replaces the merge convention too, #309's head with no agent-review status, #310 is #302 of example/newjudged,
# judged too, labelled harness and named by a comment, and gh fails to list the files of #311. #401 to #406 bump the
# mount, harness, to a released commit with the agent-review status, of layer/harness, whose harness.conf declares a
# gate, but #406's of keyless/harness, which declares none: a comment of the posting account on the pin holds the
# gate's line over it, but on #402's, where another account's does, on #403's, whose line names another commit, and on
# #404's, whose line is not one of a pass; the pins have no workflow run, but #405's, one of which failed. new/ is a checkout
# of example/new. #700 to #709 bump a layer, layer/harness, which the project mounts at harness/ and which mounts dep
# and, at harness/, the harness, their heads carrying no agent-review status. #700 to #703 and #707 to #709 pin a release
# of the layer that mounts the harness at the commit #10 pins: #701 carries the settings and the CLAUDE.md that the
# writers of that harness write in a checkout that mounts the layer, over the base's, whose comment its CLAUDE.md
# keeps, and the others of those are #701 changed by hand: #702 a hook in the settings, #703 an import in the
# CLAUDE.md, #707 a comment in it, #708 a brace after the settings' JSON, and #709 and #700 the CLAUDE.md and the
# settings as a link to the file the guard writes to compare it with. #704 pins a release that mounts the harness
# at a commit with the same writers and no agent-review status, #705 one that mounts it at the commit #67 pins, and
# #706 one with no harness.conf, so that it is no layer, and with no writer. Under replaced/, a checkout of
# example/replaced whose
# .agents/harness.conf replaces the merge convention, under added/ one of example/adds that does, and under workspace/
# the one of workspace.sh, whose checkout holds that key for its projects plain and project. The gh fails for the
# repository example/gone. #601 to #619 are of example/listed, whose harness.conf names the lists of specs under
# gen/, the head of each its number repeated, the list each holds there the one of the merge base, lists/fork,
# edited by the script beside its number, where it has one; master holds one spec more. #601 adds a name and a
# spec beside a test, a document and a check, #611 drops the list, another account's #612 adds a name, #613 and #614 one
# with no agent-review status, a comment naming its head, and with a failed workflow run, #615 adds a list the
# merge base lacks, #617 adds a name to a list its head holds as a symbolic link, #618 adds one beside code a NUL
# hides from a text read into a variable and #619 adds a list its head's truncated tree does not name. master.json,
# other.json and nobase.json are the bodies
# a branch merge sends with --input, and merge.graphql, read.graphql and merge.json the queries a GraphQL call reads.
#
# Usage: bash tools/checks/cases/merge-guard.fixture.sh <dir>

harness=$(cd "$(dirname "$0")/../../.." && pwd)
. "$harness/tools/checks/cases/workspace.sh" "$1"
printf cases > key
printf '{"base": "master", "head": "b"}\n' > master.json
printf '{"base": "other", "head": "b"}\n' > other.json
printf '{"head": "b"}\n' > nobase.json
printf 'mutation { mergePullRequest(input: {pullRequestId: "x"}) { clientMutationId } }\n' > merge.graphql
printf 'query { viewer { login } }\n' > read.graphql
printf '{"query": "mutation { mergeBranch(input: {}) { clientMutationId } }"}\n' > merge.json
# a checkout <dir> whose origin is <url> and whose .agents/harness.conf replaces the merge convention
replacing() {
	git init -q "$1" && git -C "$1" remote add origin "$2" && mkdir "$1/.agents" && echo replaces=merge > "$1/.agents/harness.conf"
}
replacing replaced https://github.com/example/replaced.git && replacing added https://github.com/example/adds.git || exit 1
git init -q new && git -C new remote add origin https://github.com/example/new.git && touch new/keyed || exit 1
for name in plain project; do
	mkdir -p "workspace/.agents/projects/$name" && echo replaces=merge > "workspace/.agents/projects/$name/harness.conf" || exit 1
done
# <number>: the head of the pull request <number>
head_of() {
	printf "$1%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 | cut -c 1-40
}
# <number> <text>: the comment of the posting account on the pull request <number> that names its head above <text>
commented() {
	local head
	head=$(head_of "$1")
	jq -n --arg body "On ${head:0:9}:"$'\n\n'"$2" '[{user: {login: "cases"}, body: $body}]' > "$1.json"
}
commented 201 'gates: pass:2 fail:0'
commented 202 'gates: pass:1 fail:1'
commented 203 'gates: pass:1 fail:1'
commented 204 'gates: pass:2 fail:0'
for n in 205 206 207 208; do
	commented $n 'Evaluated: its gate fails where the base fails'
done
commented 210 "local-gate: passed at $(head_of 210): cases 12 of 12"
commented 211 "local-gate: passed at $(head_of 211): cases 11 of 12"
commented 215 "local-gate: passed at $(head_of 210): cases 12 of 12"
commented 216 "local-gate: passed at $(head_of 216): cases 12 of 12"
for n in 212 213 214 217; do
	commented $n 'The defect before and the case after'
done
mkdir -p stub tars lists pin/tools/checks work/tools/checks || exit 1
cat > lists/fork <<'LIST'
-- Input of a generator; the { } in this comment is no spec.
--[[ return os.exit() ]]
return {
	{ header = "a.h", prefix = "A_", module = "a",
		desc = "A constants (`A_ONE`, ...).",
		include = { "ONE", "TWO" } },
	{ header = "b.h", struct = "b", module = "b", fields = { "size" } },
}
LIST
sed 's/^}$/\t{ header = "new.h", prefix = "N_", module = "new" },\n}/' lists/fork > lists/master
# <number> <script>: the list the head of the pull request <number> holds, that of the merge base edited by <script>
listed() {
	sed "$2" lists/fork > "lists/$1"
}
added='s/"TWO"/&, "THREE"/'
listed 601 "$added"'; s/^}$/\t{ header = "c.h", prefix = "C_", module = "c", strip = false, optional = true, },\n}/'
listed 602 's/, "TWO"//'
listed 603 '/header = "b.h"/d'
listed 604 's/"TWO"/"TOO"/'
listed 605 's/module = "b",/& exclude = "B_X",/'
listed 607 "$added"'; s/^return {$/os.exit()\n&/'
listed 608 's/^}$/\t{ header = "c.h", prefix = os.getenv("C"), module = "c" },\n}/'
listed 609 "$added"'; s/^-- Input.*/&\ros.exit()/'
for n in 610 612 613 614 617; do
	listed $n "$added"
done
echo 'return { { header = "d.h", prefix = "D_", module = "d" } }' > lists/615
{ printf -- '--\000[[\nos.exit()\n--]]\n'; sed "$added" lists/fork; } > lists/618
# the mount at the commit #58 to #66 pin: the scripts that write the settings and the CLAUDE.md, and one hook
cp "$harness"/tools/{settings,claude-md}.sh pin/tools/ && cp "$harness"/tools/checks/{project,hooks}.sh pin/tools/checks/ || exit 1
printf '#!/bin/bash\n#\n# PreToolUse (Bash) hook: a guard of a shell call.\n' > pin/tools/checks/mount-guard.sh
printf '#!/bin/bash\n#\n# PreToolUse (Write and Edit) hook: a guard of a write.\n' > work/tools/checks/own-guard.sh
printf '{"attribution": {"sessionUrl": false}, "hooks": {}}\n' > base.json
echo '<!-- of the project -->' > base.md
cp base.json work/settings.json
cp base.md work/CLAUDE.md
mkdir -p work/.claude work/harness && cp -r pin/. work/harness/ && mv work/settings.json work/.claude/settings.json || exit 1
(cd work && bash harness/tools/settings.sh .claude/settings.json harness && bash harness/tools/claude-md.sh CLAUDE.md harness) > /dev/null || exit 1
rm -rf work/harness
# <sha> <command>...: writes tars/<sha>.tgz, the project at the head <sha>, under one top directory as in GitHub's
# tarballs: a copy of the directory $from, default work, once <command> ran in it
variant() {
	local sha=$1
	rm -rf "tree/$sha" && mkdir -p "tree/$sha" && cp -r "${from:-work}" "tree/$sha/project" || return 1
	shift
	(cd "tree/$sha/project" && "$@") && tar -czf "tars/$sha.tgz" -C "tree/$sha" project
}
variant 5858585858585858585858585858585858585858 true
variant 5959595959595959595959595959595959595959 sh -c "jq '.hooks.PreToolUse = []' .claude/settings.json > s.new && mv s.new .claude/settings.json"
variant 6060606060606060606060606060606060606060 sh -c "jq '.attribution.sessionUrl = true' .claude/settings.json > s.new && mv s.new .claude/settings.json"
variant 6061606160616061606160616061606160616061 sh -c "jq '.env.HARNESS_JUDGED = \"o/r\"' .claude/settings.json > s.new && mv s.new .claude/settings.json"
variant 6161616161616161616161616161616161616161 sh -c "echo @NOTES.md >> CLAUDE.md"
variant 6262626262626262626262626262626262626262 true
variant 6363636363636363636363636363636363636363 true
variant 6565656565656565656565656565656565656565 sh -c "mkdir .agents && echo replaces=conventions > .agents/harness.conf && grep -v CONVENTIONS CLAUDE.md > c.new && mv c.new CLAUDE.md"
variant 6666666666666666666666666666666666666666 rm .claude/settings.json
variant 6767676767676767676767676767676767676767 true
variant 6868686868686868686868686868686868686868 true
variant 7676767676767676767676767676767676767676 sh -c "echo @NOTES.md >> CLAUDE.md"
tar -czf tars/2020202020202020202020202020202020202020.tgz --transform 's,^pin,mount,' pin
# the harness #704's layer mounts holds the writers too, so that its merge would pass were they run
cp tars/2020202020202020202020202020202020202020.tgz tars/2121212121212121212121212121212121212121.tgz

# in release/, a layer with a guard of its own and the harness it mounts; in layered/, a checkout that mounts the layer
# at harness/, and so the harness at harness/harness, whose scripts write the settings and the CLAUDE.md of the checkout
# as a bump does, for the heads of #700 to #709
mkdir -p release/layer/.agents release/layer/tools/checks && cp -r pin release/harness || exit 1
echo layer=yes > release/layer/.agents/harness.conf
printf '#!/bin/bash\n#\n# PreToolUse (Bash) hook: a guard of the layer.\n' > release/layer/tools/checks/layer-guard.sh
# <dir>: a repository that commits what <dir> holds
committed() { git init -q "$1" && git -C "$1" add -A && git -C "$1" commit -q -m base; }
# <dir> <url> <mount>: mounts <url> at <mount> in <dir>
submodule() { git -C "$1" -c protocol.file.allow=always submodule add -q "$2" "$3"; }
committed release/harness && git init -q release/layer && submodule release/layer "$PWD/release/harness" harness &&
	committed release/layer && git init -q layered && submodule layered "$PWD/release/layer" harness &&
	git -C layered -c protocol.file.allow=always submodule update -q --init --recursive || exit 1
mkdir layered/.claude && cp base.json layered/.claude/settings.json && cp base.md layered/CLAUDE.md || exit 1
(cd layered && bash harness/harness/tools/settings.sh .claude/settings.json harness &&
	bash harness/harness/tools/claude-md.sh CLAUDE.md harness) > /dev/null || exit 1
mkdir -p bumped/.claude bumped/harness && cp layered/.claude/settings.json bumped/.claude/ && cp layered/CLAUDE.md bumped/ || exit 1
from=bumped variant 7017017017017017017017017017017017017017 true
from=bumped variant 7027027027027027027027027027027027027027 sh -c "jq '.hooks.Stop = [{hooks: [{type: \"command\", command: \"echo stale\"}]}]' .claude/settings.json > s.new && mv s.new .claude/settings.json"
from=bumped variant 7037037037037037037037037037037037037037 sh -c "echo @NOTES.md >> CLAUDE.md"
for n in 704 705 706; do
	from=bumped variant "$(head_of $n)" true
done
from=bumped variant 7077077077077077077077077077077077077077 sh -c "echo '<!-- of the head -->' >> CLAUDE.md"
from=bumped variant 7087087087087087087087087087087087087087 sh -c "echo } >> .claude/settings.json"
from=bumped variant 7097097097097097097097097097097097097097 ln -sf written.md CLAUDE.md
from=bumped variant 7007007007007007007007007007007007007007 ln -sf ../written.json .claude/settings.json
# the tarballs of four releases of the layer, a1 to a4, each with a .gitmodules that gives the path of the harness in it:
# the stub answers the commit at which a1 to a3 mount the harness, and a4 has no harness.conf, so it is no layer
mkdir -p release-tree/layer/harness release-tree/layer/dep &&
	cp -r release/layer/.agents release/layer/tools release-tree/layer/ || exit 1
printf '[submodule "%s"]\n\tpath = %s\n\turl = https://github.com/%s.git\n' \
	dep dep example/dep harness harness luainkernel/harness > release-tree/layer/.gitmodules
for n in 1 2 3 4; do
	[ $n != 4 ] || rm -r release-tree/layer/.agents
	tar -czf "tars/$(printf "a$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20).tgz" -C release-tree layer || exit 1
done
cat > stub/gh <<'STUB'
#!/bin/sh
# the entry of a pull request's files for <name> with the status <status>, moved from <from>
file() {
	printf '{"status": "%s", "filename": "%s", "sha": "%040d", "previous_filename": "%s"}' "$1" "$2" 9 "$3"
}
[ "$GH_TOKEN" = cases ] || exit 1
[ ! -e "@DIR@/../fetched" ] || exit 1
# the comments on stdin through the filter the command hands --jq, as gh prints them
comments() {
	filter="" prev=""
	for arg; do [ "$prev" = --jq ] && filter=$arg; prev=$arg; done
	jq -r "$filter"
}
# GitHub's answer for a file the ref does not hold
absent() {
	echo 'gh: Not Found (HTTP 404)' >&2
	exit 1
}
# the harness.conf a repository declares on a ref, none but for these
declared() {
	case "$*" in
		*repos/example/listed/contents/*/harness.conf\ *) printf '%s\n' 'specs=^gen/[a-z_]*\.lua$' ;;
		*repos/layer/harness/contents/*/harness.conf\ *) echo 'gate=^gates: passed at [0-9a-f]{40}$' ;;
		*repos/example/gated/contents/*/harness.conf\ *|*repos/example/loosened/contents/*/harness.conf\ *)
			echo 'gate=gates: pass:[0-9]+ fail:0' ;;
		*repos/example/loosened/contents/*\?ref=203*) echo 'gate=gates:' ;;
		*repos/example/ungated/contents/*/harness.conf\ *) echo gate=none ;;
		*repos/example/adds/contents/*\?ref=20[45]*) printf 'gate=gates:\njudged=yes\n' ;;
		*repos/example/judges/contents/*/harness.conf\ *) echo judged=yes ;;
		*repos/example/unjudged/contents/*/harness.conf\ *) echo judged=no ;;
		*repos/example/replaced/contents/*) echo replaces=merge ;;
		*repos/example/new/contents/*) echo newfiles=yes ;;
		# gh fills {owner}/{repo} from the directory it runs in, which new/ alone says is of such a repository
		*'repos/{owner}/{repo}/contents/'*) [ -e keyed ] || absent; echo newfiles=yes ;;
		*repos/example/newjudged/contents/*) printf 'judged=yes\nnewfiles=yes\n' ;;
		*repos/example/replacednew/contents/*) printf 'replaces=merge\nnewfiles=yes\n' ;;
		*repos/example/workspace/contents/.agents/projects/plain/harness.conf\ *)
			[ -z "$CASES_DOWN" ] || { echo 'gh: Server Error (HTTP 500)' >&2; exit 1; }
			echo replaces=merge
			[ -z "$CASES_NEW" ] || echo newfiles=yes ;;
		*repos/example/project/contents/.agents/harness.conf\ *)
			[ -n "$CASES_OWN" ] || absent
			echo 'code=^src/' ;;
		*repos/example/workspace/contents/.agents/projects/project/harness.conf\ *)
			[ -n "$CASES_OWN" ] || absent
			echo replaces=merge ;;
		*repos/example/unread/contents/*) echo 'gh: Server Error (HTTP 500)' >&2; exit 1 ;;
		*) absent ;;
	esac
}
case "$*" in
	*/contents/.agents/*harness.conf*) declared "$@" ;;
	*/pulls/60[1-9]\ *|*/pulls/61[0-9]\ *) n=${*#*/pulls/}; n=${n%% *} author=cases
		[ "$n" != 612 ] || author=other
		printf 'open\tmaster\t%s\t%s\n' "$author" "$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 | cut -c 1-40)" ;;
	*/pulls/60[1-9]/commits*|*/pulls/61[0-9]/commits*) echo 'specs: add a constant' ;;
	*/pulls/601/files*) printf 'gen/specs.lua\ntests/unit/check.sh\nREADME.md\ntools/checks/cases.sh\n' ;;
	*/pulls/610/files*) printf 'gen/specs.lua\nlib/check.lua\n' ;;
	*/pulls/615/files*|*/pulls/619/files*) echo gen/more.lua ;;
	*/pulls/60[2-9]/files*|*/pulls/61[1-478]/files*) echo gen/specs.lua ;;
	*/compare/master...6*\ --jq\ .merge_base_commit.sha) echo fork ;;
	# a list's entry in the tree of a ref and its blob, which the ref names
	*/example/listed/git/trees/*) ref=${*#*git/trees/} ref=${ref%%\?*} name=specs mode=100644
		case $ref in fork|master) ;; *) ref=${ref%"${ref#???}"} ;; esac
		case $ref in 611|619) name=gone ;; 615) name=more ;; 617) mode=120000 ;; esac
		[ "$ref" != 619 ] || cut='"truncated": true, '
		printf '{%s"tree": [{"path": "gen/%s.lua", "mode": "%s", "sha": "%s"}]}' "$cut" "$name" "$mode" "$ref" | comments "$@" ;;
	*/example/listed/git/blobs/*) ref=${*#*git/blobs/} ref=${ref%% *}
		printf '{"content": "%s"}' "$(base64 -w 0 "@DIR@/../lists/$ref")" | comments "$@" ;;
	*/commits/613613*/status\ *) ;;
	*/issues/613/comments*) echo 'The defect before and the case after, on 613613613' ;;
	*/actions/runs\?head_sha=614614*) echo failure ;;
	# the repository gh fills the placeholders of an endpoint with, by the origin of the directory it runs in
	'api repos/{owner}/{repo} --jq .full_name'|'api repos/:owner/:repo --jq .full_name')
		git remote get-url origin 2> /dev/null | sed 's#^https://github.com/##; s#\.git$##' | grep . || echo example/session ;;
	*/pulls/40[1-6]\ *) n=${*#*/pulls/}; n=${n%% *}
		printf 'open\tmaster\tcases\t%s\n' "$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 | cut -c 1-40)" ;;
	*/pulls/40[1-6]/files*) echo harness ;;
	*/pulls/40[1-6]/commits*) echo 'harness: bump the mount' ;;
	*/contents/harness\?ref=40[1-6]40[1-6]*) n=${*#*ref=40}; n=${n%"${n#?}"} owner=layer
		[ "$n" != 6 ] || owner=keyless
		printf 'submodule\t%s\thttps://github.com/%s/harness.git\n' "$(printf "ca0$n%.0s" 1 2 3 4 5 6 7 8 9 10)" "$owner" ;;
	*/layer/harness/tags*|*/keyless/harness/tags*) for n in 1 2 3 4 5 6; do printf "ca0$n%.0s" 1 2 3 4 5 6 7 8 9 10; echo; done
		for n in 1 2 3 4; do printf "a$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; echo; done ;;
	*/pulls/70[0-9]\ *) n=${*#*/pulls/}; n=${n%% *}
		printf 'open\tmaster\tcases\t%s\n' "$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 | cut -c 1-40)" ;;
	*/pulls/70[0-9]/files*) printf 'harness\n.claude/settings.json\nCLAUDE.md\n' ;;
	*/pulls/70[0-9]/commits*) echo 'harness: bump the mount' ;;
	*/commits/70[0-9]70[0-9]*/status\ *) ;;
	*/contents/harness\?ref=70[0-9]70[0-9]*) n=${*#*ref=70}; n=${n%"${n#?}"}
		case $n in [0-3789]) n=1 ;; *) n=$((n - 2)) ;; esac
		printf 'submodule\t%s\thttps://github.com/layer/harness.git\n' "$(printf "a$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20)" ;;
	*/layer/harness/contents/harness\?ref=a*) n=${*#*ref=a}; n=${n%"${n#?}"}
		case $n in 2) n=21 ;; 3) n=22 ;; *) n=20 ;; esac
		printf 'submodule\t%s\thttps://github.com/luainkernel/harness.git\n' "$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20)" ;;
	*/actions/runs\?head_sha=ca05*) printf 'success\nfailure\n' ;;
	*/actions/runs\?head_sha=ca0*) ;;
	*/commits/ca0*/comments*) sha=${*#*/commits/}; sha=${sha%%/*} login=cases line=passed
		case $sha in
		ca02*) login=other ;;
		ca03*) sha=ca01ca01ca01ca01ca01ca01ca01ca01ca01ca01 ;;
		ca04*) line=failed ;;
		esac
		printf '[{"user": {"login": "%s"}, "body": "The local gate:\\n\\ngates: %s at %s"}]\n' "$login" "$line" "$sha" | comments "$@" ;;
	*/pulls/30[0-9]\ *|*/pulls/31[01]\ *) n=${*#*/pulls/}; n=${n%% *}
		printf 'open\tmaster\tcases\t%s\n' "$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 | cut -c 1-40)" ;;
	*/pulls/30[12789]/files*|*/pulls/310/files*) printf '[%s]\n' "$(file added tools/checks/new.sh)" | comments "$@" ;;
	*/pulls/303/files*) printf '[%s, %s, %s, %s, %s, %s, %s, %s]\n' "$(file modified tools/checks/new.sh)" \
		"$(file renamed tools/checks/moved.sh tools/checks/old.sh)" "$(file removed tools/checks/gone.sh)" \
		"$(file added tools/checks/cases/new.sh)" "$(file added tools/checks/new.fixture.sh)" \
		"$(file added tools/new.cases)" "$(file added .agents/agents/fixtures/1.md)" \
		"$(file added tools/tests/new.sh)" | comments "$@" ;;
	*/pulls/304/files*) printf '[%s]\n' "$(file renamed tools/new.sh tests/unit/new.sh)" | comments "$@" ;;
	*/pulls/305/files*) printf '[%s]\n' "$(file added .claude/hooks/on-new.sh)" | comments "$@" ;;
	*/pulls/306/files*) printf '[%s]\n' "$(file added .agents/rules/new.md)" | comments "$@" ;;
	*/pulls/311/files*) echo 'gh: Server Error (HTTP 500)' >&2; exit 1 ;;
	*/pulls/30[0-9]/commits*|*/pulls/31[01]/commits*) echo 'checks: name a case' ;;
	*/issues/310/labels*) echo harness ;;
	*/issues/310/comments*) echo 'The defect before and the case after, on 310310310' ;;
	*/commits/301301*/status\ *) printf '{"statuses": [{"context": "agent-review", "state": "success"}, {"context": "new-files", "state": "success"}]}\n' | comments "$@" ;;
	*/commits/309309*/status\ *) printf '{"statuses": [{"context": "new-files", "state": "success"}]}\n' | comments "$@" ;;
	*/commits/30[2-8]30[2-8]*/status\ *|*/commits/31[01]31[01]*/status\ *) printf '{"statuses": [{"context": "agent-review", "state": "success"}]}\n' | comments "$@" ;;
	*/pulls/20[1-9]\ *|*/pulls/21[0-7]\ *) n=${*#*/pulls/}; n=${n%% *}
		printf 'open\tmaster\tcases\t%s\n' "$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 | cut -c 1-40)" ;;
	*/issues/20[1-9]/comments*|*/issues/21[0-7]/comments*) n=${*#*/issues/}; comments "$@" < "@DIR@/../${n%%/*}.json" ;;
	*/pulls/20[124]/files*|*/pulls/21[0156]/files*) echo tools/checks/cases.sh ;;
	*/pulls/203/files*|*/pulls/21[234]/files*) echo .agents/harness.conf ;;
	*/pulls/217/files*) echo .agents/projects/plain/harness.conf ;;
	*/pulls/20[5-8]/files*) printf 'deps/tool/check.sh\ntests/unit/check_test.lua\n' ;;
	*/pulls/20[1-9]/commits*|*/pulls/21[0-7]/commits*) echo 'checks: name a case' ;;
	*/issues/20[5-8]/labels*) echo harness ;;
	*/commits/20[5-8]20[5-8]*/status\ *|*/commits/21[237]21[237]*/status\ *) ;;
	*/actions/runs\?head_sha=20[5-8]20[5-8]*) echo failure ;;
	*/actions/runs\?head_sha=20[1-4]20[1-4]*|*/actions/runs\?head_sha=21[0156]21[0156]*) ;;
	*/pulls/53/commits*|*/issues/54/comments*) echo '{"message": "Server Error"}'; echo 'gh: Server Error (HTTP 500)' >&2; exit 1 ;;
	*/issues/17/comments*) printf '%s\n' '[{"user": {"login": "cases"}, "body": "On 171717171:\n\n    gates: pass:2 fail:0"}]' | comments "$@" ;;
	*/issues/18/comments*) printf '%s\n' '[{"user": {"login": "cases"}, "body": "On 181818181:\n\n    gates: pass:1 fail:1"}]' | comments "$@" ;;
	*/issues/19/comments*) printf '%s\n' '[{"user": {"login": "other"}, "body": "On 191919191:\n\n    gates: pass:2 fail:0"},
		{"user": {"login": "cases"}, "body": "On 012345678:\n\n    gates: pass:2 fail:0"},
		{"user": {"login": "cases"}, "body": "On 191919191, the gate to come"}]' | comments "$@" ;;
	*/issues/20/comments*) printf '%s\n' '[{"user": {"login": "cases"}, "body": "The defect before and the case after, on 303030303:\n\n    gates: pass:2 fail:0"}]' | comments "$@" ;;
	*/issues/21/comments*) printf '%s\n' '[{"user": {"login": "cases"}, "body": "On 313131313:\n\n    gates: pass:2 fail:0"}]' | comments "$@" ;;
	*/issues/2[2-6]/comments*) printf '%s\n' '[{"user": {"login": "cases"}, "body": "Evaluated at 404040404: its gate fails where the base fails"}]' | comments "$@" ;;
	*/issues/2[36]/labels*) ;;
	*/issues/2[2-5]/labels*|*/issues/54/labels*) echo harness ;;
	*/pulls/2[2356]\ *|*/pulls/54\ *) printf 'open\tmaster\tcases\t4040404040404040404040404040404040404040\n' ;;
	*/pulls/24\ *) printf 'open\tmaster\tcases\t4141414141414141414141414141414141414141\n' ;;
	*/pulls/2[2-6]/files*) printf 'deps/tool/check.sh\ntests/unit/check_test.lua\n' ;;
	*/pulls/2[2346]/commits*|*/pulls/54/commits*) echo 'chore: the checks run from deps' ;;
	*/pulls/25/commits*) printf 'chore: the checks run from deps\nfixup! chore: the checks run from deps\n' ;;
	*/commits/4[01]4[01]*/status\ *) ;;
	*/actions/runs\?head_sha=4[01]4[01]*) echo failure ;;
	*/pulls/17\ *) printf 'open\tmaster\tcases\t1717171717171717171717171717171717171717\n' ;;
	*/pulls/18\ *) printf 'open\tmaster\tcases\t1818181818181818181818181818181818181818\n' ;;
	*/pulls/19\ *) printf 'open\tmaster\tcases\t1919191919191919191919191919191919191919\n' ;;
	*/pulls/20\ *) printf 'open\tmaster\tcases\t3030303030303030303030303030303030303030\n' ;;
	*/pulls/21\ *) printf 'open\tmaster\tcases\t3131313131313131313131313131313131313131\n' ;;
	*/pulls/1[789]/files*|*/pulls/2[01]/files*) echo tools/checks/cases.sh ;;
	*/pulls/1[789]/commits*|*/pulls/2[01]/commits*) echo 'checks: name a case' ;;
	*/actions/runs\?head_sha=3131*) echo failure ;;
	*/actions/runs\?head_sha=1[789]1[789]*|*/actions/runs\?head_sha=3030*|*/commits/3030*/status\ *) ;;
	*/pulls/2[78]\ *) printf 'open\tmaster\tcases\t2727272727272727272727272727272727272727\n' ;;
	*/pulls/27/files*) printf '%s\n' '[{"status": "added", "filename": "tools/checks/push-guard.sh"},
		{"status": "added", "filename": "tools/checks/cases/push-guard.cases"}]' | comments "$@" ;;
	*/pulls/28/files*) printf '%s\n' '[{"status": "added", "filename": "tools/checks/push-guard.sh"}]' | comments "$@" ;;
	*/pulls/2[78]/commits*) echo 'push-guard: name a case' ;;
	*/issues/2[78]/comments*) echo 'The defect before and the case after, on 272727272' ;;
	*/commits/2727*/status\ *) ;;
	*/pulls/29\ *|*/pulls/3[0-9]\ *|*/pulls/4[1-9]\ *|*/pulls/5[01567]\ *|*/pulls/11[0-3]\ *|*/pulls/12[0-5]\ *) printf 'open\tmaster\tcases\t2929292929292929292929292929292929292929\n' ;;
	*/pulls/29/files*) echo tools/checks/machine-leak.sh ;;
	*/pulls/30/files*) echo tools/checks/harness-mixed.sh ;;
	*/pulls/31/files*) echo tools/checks/project.sh ;;
	*/pulls/32/files*) echo tools/write.sh ;;
	*/pulls/33/files*) echo tools/write/agent-review.sh ;;
	*/pulls/34/files*) echo .claude/settings.json ;;
	*/pulls/35/files*) echo tools/checks/luals-guard.sh ;;
	*/pulls/36/files*) printf '%s\n' '[{"status": "renamed", "filename": "tools/checks/pushed.sh", "previous_filename": "tools/checks/push-guard.sh"}]' | comments "$@" ;;
	*/pulls/37/files*) echo .github/workflows/checks.yml ;;
	*/pulls/38/files*) echo tools/checks/wired.sh ;;
	*/pulls/39/files*) printf '%s\n' '[{"status": "added", "filename": ".claude/settings.local.json"}]' | comments "$@" ;;
	*/pulls/41/files*) echo tools/write/label.sh ;;
	*/pulls/42/files*) printf 'tools/checks/push-guard.sh\ntools/checks/cases/push-guard.cases\n' ;;
	*/pulls/43/files*) printf 'tools/checks/commands.sh\ntools/checks/cases/push-guard.cases\n' ;;
	*/pulls/44/files*) echo tools/checks/commands.sh ;;
	*/pulls/45/files*) printf 'tools/checks/merge-guard.sh\ntools/checks/cases/merge-guard.cases\n' ;;
	*/pulls/46/files*) printf 'tools/checks/machine-leak.sh\ntools/checks/cases/machine-leak.cases\n' ;;
	*/pulls/47/files*) printf 'tools/checks/push-guard.sh\ntools/checks/cases/rewrite-guard.cases\n' ;;
	*/pulls/48/files*) printf '%s\n' '[{"status": "removed", "filename": "tools/checks/push-guard.sh"},
		{"status": "removed", "filename": "tools/checks/cases/push-guard.cases"}]' | comments "$@" ;;
	*/pulls/49/files*) printf '%s\n' '[{"status": "renamed", "filename": "tools/checks/pushed.sh", "previous_filename": "tools/checks/push-guard.sh"},
		{"status": "renamed", "filename": "tools/checks/cases/pushed.cases", "previous_filename": "tools/checks/cases/push-guard.cases"}]' | comments "$@" ;;
	*/pulls/50/files*) printf '%s\n' '[{"status": "removed", "filename": "tools/write/label.sh"}]' | comments "$@" ;;
	*/pulls/51/files*) printf '.claude/settings.local.json\ntools/checks/cases/settings.local.json.cases\n' ;;
	*/pulls/55/files*) printf 'tools/checks/hooks.sh\ntools/checks/cases/settings.cases\n' ;;
	*/pulls/56/files*) echo tools/checks/hooks.sh ;;
	*/pulls/57/files*) echo .github/actions/checks/action.yml ;;
	*/pulls/110/files*) echo tools/release.sh ;;
	*/pulls/111/files*) printf 'tools/release.sh\ntools/checks/cases/release.cases\n' ;;
	*/pulls/112/files*) echo .github/workflows/release-call.yml ;;
	*/pulls/113/files*) echo .github/workflows/release.yml ;;
	*/pulls/120/files*) echo .agents/skills/review-pr/review.js ;;
	*/pulls/121/files*) printf '.agents/skills/review-pr/review.js\ntools/checks/cases/implement-test.cases\n' ;;
	*/pulls/122/files*) echo tools/new-files.js ;;
	*/pulls/123/files*) printf 'tools/new-files.js\ntools/checks/cases/implement-test.cases\n' ;;
	*/pulls/124/files*) printf '.agents/skills/review-pr/review.js\ntools/checks/cases/merge-guard.cases\n' ;;
	*/pulls/125/files*) echo tools/checks/shapes.sh ;;
	*/pulls/29/commits*|*/pulls/3[0-9]/commits*|*/pulls/4[1-9]/commits*|*/pulls/5[01567]/commits*|*/pulls/11[0-3]/commits*|*/pulls/12[0-5]/commits*) echo 'checks: name a case' ;;
	*/issues/29/comments*|*/issues/3[0-9]/comments*|*/issues/4[1-9]/comments*|*/issues/5[01567]/comments*|*/issues/11[0-3]/comments*|*/issues/12[0-5]/comments*) echo 'The defect before and the case after, on 292929292' ;;
	*/commits/2929*/status\ *) ;;
	*/pulls/14\ *) printf 'open\tmaster\tcases\t1414141414141414141414141414141414141414\n' ;;
	*/pulls/15\ *) printf 'open\tmaster\tcases\t1515151515151515151515151515151515151515\n' ;;
	*/pulls/16\ *) printf 'open\tmaster\tcases\t1616161616161616161616161616161616161616\n' ;;
	*/pulls/1[45]/files*) echo tools/checks/cases.sh ;;
	*/pulls/16/files*) echo tools/checks/push-guard.sh ;;
	*/pulls/1[456]/commits*) echo 'checks: name a case' ;;
	*/issues/14/comments*) echo 'The defect before and the case after, on 141414141' ;;
	*/issues/15/comments*) echo 'The defect before and the case after' ;;
	*/issues/16/comments*) echo 'The defect before and the case after, on 161616161' ;;
	*/commits/1[456]1[456]*/status\ *) ;;
	*/pulls/6[0-9]/commits*|*/pulls/5[89]/commits*|*/pulls/7[0-9]/commits*|*/pulls/8[0-2]/commits*) echo 'harness: bump the mount' ;;
	*/pulls/76/files*) printf 'harness\nCLAUDE.md\n' ;;
	*/pulls/77/files*|*/pulls/80/files*) echo CLAUDE.md ;;
	*/pulls/78/files*) echo .claude/CLAUDE.md ;;
	*/pulls/82/files*) printf 'CLAUDE.md\ntools/checks/cases/CLAUDE.md.cases\n' ;;
	*/pulls/79/files*) echo AGENTS.md ;;
	*/pulls/81/files*) printf '%s\n' '[{"status": "removed", "filename": "CLAUDE.md"}]' | comments "$@" ;;
	*/issues/7[6-9]/comments*|*/issues/8[0-2]/comments*) echo 'The defect before and the case after, on 767676767, 777777777, 787878787, 797979797, 808080808, 818181818 and 828282828' ;;
	*/pulls/68/files*) printf 'lua\n.claude/settings.json\nCLAUDE.md\n' ;;
	*/pulls/5[89]/files*|*/pulls/6[12579]/files*|*/pulls/7[12]/files*) printf 'harness\n.claude/settings.json\nCLAUDE.md\n' ;;
	*/pulls/63/files*) printf 'harness\n.claude/settings.json\nCLAUDE.md\ntools/checks/cases.sh\n' ;;
	*/pulls/60/files*) printf 'harness\n.claude/settings.json\n' ;;
	*/pulls/62/files*) printf 'harness\nCLAUDE.md\n' ;;
	*/pulls/7[034]/files*) printf 'harness\ntools/checks/cases.sh\n' ;;
	*/pulls/75/files*) printf 'harness\nlib/check.c\n' ;;
	*/issues/7[0345]/comments*) echo 'The defect before and the case after, on 707070707, 737373737, 747474747 and 757575757' ;;
	*/pulls/64/files*) printf '.claude/settings.json\nCLAUDE.md\n' ;;
	*/pulls/66/files*|*/pulls/100/files*) printf 'harness\n.claude/settings.json\n' ;;
	*/pulls/5[89]\ *|*/pulls/6[0-9]\ *|*/pulls/7[0-9]\ *|*/pulls/8[0-2]\ *) n=${*#*/pulls/}; n=${n%% *}
		sha=$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20)
		printf 'open\tmaster\tcases\t%s\n' "$sha" ;;
	*/pulls/[78]\ *|*/pulls/53\ *) printf 'open\tmaster\tcases\t0123456789abcdef0123456789abcdef01234567\n' ;;
	*/pulls/52\ *) printf 'open\tmaster\tcases\t5252525252525252525252525252525252525252\n' ;;
	*/actions/runs\?head_sha=5252*) printf 'success\npending\n' ;;
	*/pulls/9\ *) printf 'open\tbump\tcases\t0123456789abcdef0123456789abcdef01234567\n' ;;
	*/pulls/100\ *) printf 'open\tmaster\tcases\t6061606160616061606160616061606160616061\n' ;;
	*/pulls/100/commits*) echo 'harness: bump the mount' ;;
	*/pulls/10\ *) printf 'open\tmaster\tcases\t1010101010101010101010101010101010101010\n' ;;
	*/pulls/11\ *) printf 'open\tmaster\tcases\t1111111111111111111111111111111111111111\n' ;;
	*/pulls/12\ *) printf 'open\tmaster\tcases\t1212121212121212121212121212121212121212\n' ;;
	*/pulls/13\ *) printf 'open\tmaster\tcases\t1313131313131313131313131313131313131313\n' ;;
	*/pulls/40\ *) printf 'open\tmaster\tcases\t4242424242424242424242424242424242424242\n' ;;
	*/pulls/8[3-9]\ *|*/pulls/9[0-9]\ *) n=${*#*/pulls/}; n=${n%% *}
		sha=$(printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20) author=cases
		case $n in 84|93|9[6-9]) author=other ;; 94) author=other sha=5858585858585858585858585858585858585858 ;; esac
		printf 'open\tmaster\t%s\t%s\n' "$author" "$sha" ;;
	*/pulls/83/files*) printf 'tests/unit/check.sh\ntests/unit/check.c\ndoc/guide/check.md\nREADME.md\ntools/checks/cases.sh\n' ;;
	*/pulls/84/files*|*/pulls/9[01235]/files*) echo tests/unit/check.sh ;;
	*/pulls/85/files*) printf '%s\n' '[{"status": "renamed", "filename": "tests/unit/check.lua", "previous_filename": "lib/check.lua"}]' | comments "$@" ;;
	*/pulls/86/files*) printf 'tests/unit/check.sh\nlib/check.lua\n' ;;
	*/pulls/87/files*) echo lib/tests/check.sh ;;
	*/pulls/88/files*) echo lib/README.md ;;
	*/pulls/89/files*) echo Makefile ;;
	*/pulls/96/files*) echo tools/checks/cases.sh ;;
	*/compare/*...master\ --jq\ *files*) ;;
	*/pulls/97/files*) printf 'tests/unit/check.sh\ntools/checks/cases.sh\n' ;;
	*/pulls/98/files*) printf '%s\n' '[{"status": "renamed", "filename": "tests/unit/cases.sh", "previous_filename": "tools/checks/cases.sh"}]' | comments "$@" ;;
	*/pulls/99/files*) echo AGENTS.md ;;
	*/pulls/94/files*) printf 'harness\n.claude/settings.json\nCLAUDE.md\n' ;;
	*/pulls/92/commits*) printf 'tests: cover a case\nfixup! tests: cover a case\n' ;;
	*/pulls/8[3-9]/commits*|*/pulls/9[013-9]/commits*) echo 'tests: cover a case' ;;
	*/issues/95/labels*) ;;
	*/issues/96/labels*) echo harness ;;
	*/issues/9[0346]/comments*) echo 'The defect before and the case after, on 909090909, 939393939, 585858585 and 969696969' ;;
	*/commits/9090*/status\ *|*/commits/9393*/status\ *|*/commits/9696*/status\ *) ;;
	*/actions/runs\?head_sha=9191*) echo failure ;;
	api\ user\ *) echo cases ;;
	api\ repos/example/gone\ *) echo '{"message": "Not Found"}'; exit 1 ;;
	api\ repos/*/*\ --jq\ .default_branch) echo master ;;
	*/pulls/[78]/files*|*/pulls/5[23]/files*) printf 'tools/checks/cases.sh\n.claude/settings.json\n' ;;
	*/pulls/1[012]/files*|*/pulls/40/files*) echo harness ;;
	*/pulls/13/files*) printf 'README.md\nLICENSE-MIT\ntools/checks/cases.sh\n' ;;
	*/pulls/7/commits*|*/pulls/52/commits*|*/pulls/1[0-3]/commits*|*/pulls/40/commits*) echo 'checks: name a case' ;;
	*/pulls/8/commits*) printf 'checks: name a case\nfixup! checks: name a case\n' ;;
	*/contents/harness\?ref=1010101010101010101010101010101010101010\ *) printf 'submodule\t2020202020202020202020202020202020202020\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/harness\?ref=1111111111111111111111111111111111111111\ *) printf 'submodule\t2121212121212121212121212121212121212121\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/harness\?ref=1212121212121212121212121212121212121212\ *) printf 'submodule\t2222222222222222222222222222222222222222\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/harness\?ref=4242424242424242424242424242424242424242\ *|*/contents/harness\?ref=7373*) printf 'submodule\t2323232323232323232323232323232323232323\thttps://github.com/luainkernel/harness.git\n' ;;
	*/git/trees/7272*|*/contents/harness\?ref=7171*) exit 1 ;;
	*/git/trees/*) printf '%s\n' '{"tree": [{"path": "tools", "type": "tree"}, {"path": "harness", "type": "commit"}, {"path": "lua", "type": "commit"}]}' | comments "$@" ;;
	*/contents/harness\?ref=6767*|*/contents/harness\?ref=7[02]7[02]*) printf 'submodule\t2222222222222222222222222222222222222222\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/lua\?ref=6868*) printf 'submodule\t2020202020202020202020202020202020202020\thttps://github.com/luainkernel/lua.git\n' ;;
	*/contents/harness\?ref=[56][0-9]*|*/contents/harness\?ref=7[456]7[456]*) printf 'submodule\t2020202020202020202020202020202020202020\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/.claude/settings.json\?ref=master*) cat @DIR@/../base.json ;;
	*/contents/CLAUDE.md\?ref=master*) [ -z "$CASES_DOWN" ] || exit 1; cat @DIR@/../base.md ;;
	*repos/luainkernel/lua/tarball/*|*/tarball/2222*) touch "@DIR@/../fetched"; exit 1 ;;
	*/tarball/*) cat "@DIR@/${*##*/}.tgz" ;;
	*/commits/7[0345]7[0345]*/status\ *|*/commits/5[89]5[89]*/status\ *|*/commits/6[0-6]6[0-6]*/status\ *|*/commits/6868*/status\ *|*/commits/6969*/status\ *|*/commits/7[6-9]7[6-9]*/status\ *|*/commits/8[0-2]8[0-2]*/status\ *) ;;
	*/luainkernel/harness/tags*) printf '2020202020202020202020202020202020202020\n2121212121212121212121212121212121212121\n2222222222222222222222222222222222222222\n' ;;
	*/luainkernel/harness/compare/master...2222222222222222222222222222222222222222\ *) echo ahead ;;
	*/compare/master...*) echo behind ;;
	*/commits/1010101010101010101010101010101010101010/status\ *|*/commits/1111111111111111111111111111111111111111/status\ *|*/commits/1212121212121212121212121212121212121212/status\ *|*/commits/2121212121212121212121212121212121212121/status\ *) ;;
	*/status\ *|*/actions/runs*) echo success ;;
	*) exit 1 ;;
esac
STUB
sed -i "s#@DIR@#$PWD/tars#" stub/gh && chmod +x stub/gh


# the approval cases: the stub gh and claude of approvals/ answer from answers/, and claude/ holds transcripts
mkdir -p approvals answers/diffs answers/files claude/projects/p twin/.agents nowhere || exit 1
# the checkouts he types in: two of example/approved, of which twin reads example/twin too, and one of another
for checkout in own:approved twin:approved other:other; do
	git init -q "${checkout%:*}" &&
		git -C "${checkout%:*}" remote add origin "https://github.com/example/${checkout#*:}.git" || exit 1
done
echo repos=example/twin > twin/.agents/harness.conf || exit 1

# <number> <file> <JSON>: what GitHub answers about the pull request <number>
answer() {
	printf '%s\n' "$3" > "answers/$2-$1.json"
}
# <number> <head before> <head>: the head its branch had before 2026-12-23, and the one it has from then on
pushed() {
	local moved=
	[ "$2" = "$3" ] || moved="{\"timestamp\": \"2026-12-23T00:00:00Z\", \"after\": \"$3\"},"
	answer "$1" activity "[$moved {\"timestamp\": \"2026-12-20T00:00:00Z\", \"after\": \"$2\"}]"
}
# <number> [<day and hour> <head>]...: the pushes GitHub records of its branch in December 2026, newest first
recorded() {
	local n=$1
	shift
	answer "$n" activity "$(printf '%s %s\n' "$@" |
		jq -Rnc '[inputs / " " | {timestamp: "2026-12-\(.[0]):00:00Z", after: .[1]}]')"
}
# <base> <head> <line of the patch> [<blob> [<line number>]]: the diff GitHub answers for <base>...<head>
diffed() {
	printf 'diff --git a/x b/x\nindex %s..2 100644\n--- a/x\n+++ b/x\n@@ -%s +%s @@ f\n-a\n+%s\n' \
		"${4:-1}" "${5:-1}" "${5:-1}" "$3" > "answers/diffs/$1...$2"
}
# <base> <head> <file>...: the files GitHub lists of <base>...<head>, each <file> a name or, renamed, <old>:<new>;
# a comparison with no answer under answers/files/ lists none
changes() {
	local pair=$1...$2
	shift 2
	printf '%s\n' "$@" | jq -Rnc '{files: [inputs / ":" | {filename: last} +
		if length > 1 then {previous_filename: first} else {} end]}' > "answers/files/$pair.json"
}
# <number> [<head before>] [<head>]: a pull request opened on master on 2026-12-20, its one patch at both its heads
pull() {
	local head=${3:-$(head_of "$1")}
	answer "$1" pull "{\"state\": \"open\", \"created_at\": \"2026-12-20T00:00:00Z\", \"base\": {\"ref\": \"master\"},
		\"user\": {\"login\": \"cases\"}, \"head\": {\"sha\": \"$head\", \"ref\": \"b$1\", \"repo\": {\"full_name\": \"example/approved\"}}}"
	pushed "$1" "${2:-$head}" "$head"
	diffed master "$head" b
	[ -z "$2" ] || diffed master "$2" b 9 7
}
# <number> <text> [<jq over the entry>]: a message of the maintainer's on 2026-12-21, as Claude Code keeps one
said() {
	jq -nc --arg text "$2" --arg cwd "$PWD/own" '{type: "user", entrypoint: "cli", isSidechain: false, cwd: $cwd,
		promptSource: "typed", origin: {kind: "human"}, timestamp: "2026-12-21T12:00:00.000Z", message: {content: $text}}' |
		jq -c "${3:-.}" >> claude/projects/p/s.jsonl
}

for n in 501 502 503 509 510 511 512 513 514 515 516 517 518 519 520 521 522 523 525 526 527 528 529 530 531 532 533 534; do
	pull $n
done
said 501 '501 aprovado'
said 502 '' '{type: "attachment", entrypoint, cwd, timestamp, attachment: {type: "queued_command",
	origin, prompt: "https://github.com/example/approved/pull/502/changes approved"}}'
said 503 '#503 -> Aprovada.' '.message.content = [{type: "text", text: .message.content}]'
# typed while a turn ran, at sentAtMs, and delivered after the push of another patch
pull 504 "a$(head_of 504 | cut -c 2-)"
diffed master "a$(head_of 504 | cut -c 2-)" b
diffed master "$(head_of 504)" c
said 504 'example/approved#504 approved' '.promptSource = "queued" | .sentAtMs = 1797854400000 |
	.timestamp = "2026-12-24T00:00:00.000Z"'
# the head moved by a rebase, and by one whose patch is another, in its text and in a binary file
for n in 505 506 507; do
	pull $n "a$(head_of $n | cut -c 2-)"
	said $n "$n aprovado"
done
diffed master "$(head_of 506)" c
printf 'diff --git a/x b/x\nindex 1..2 100644\nBinary files a/x and b/x differ\n' > "answers/diffs/master...a$(head_of 507 | cut -c 2-)"
printf 'diff --git a/x b/x\nindex 1..3 100644\nBinary files a/x and b/x differ\n' > "answers/diffs/master...$(head_of 507)"
# approved while stacked on parent, which then merged by rebase, and the pull request was retargeted and restacked
pull 508 "a$(head_of 508 | cut -c 2-)"
said 508 '508 aprovado'
answer 508 timeline '{"data": {"repository": {"pullRequest": {"timelineItems": {"nodes": [{"createdAt": "2026-12-22T00:00:00Z", "was": "parent"}]}}}}}'
diffed p1 "a$(head_of 508 | cut -c 2-)" b
diffed master "a$(head_of 508 | cut -c 2-)" 'the parent and b'
# no message he typed: a peer's, #509, a suggested prompt he accepted, #510, the prompt of a claude -p, #511, and
# what a tool printed, #512
said 509 '509 aprovado' '.origin.kind = "peer" | .isMeta = true'
said 510 '510 aprovado' '.promptSource = "suggestion_accepted"'
said 511 '' '{type: "attachment", entrypoint: "sdk-cli", cwd, timestamp, attachment: {type: "queued_command",
	origin, prompt: "511 aprovado"}}'
said 512 '' '.message.content = [{type: "tool_result", content: "{\"kind\":\"human\"} 512 aprovado"}] | del(.origin, .promptSource)'
# approvals with other words beside them, #514 and #515, one he later takes back, #516, and a hold his later
# approval lifts, #517
said 514 'resolvendo essas questoes, 514 ta aprovada sem passar por mim novamente'
said 515 '515 aprovado com a mudanca'
said 516 '516 aprovado'
# a line of NULs, as a crash leaves one, past which his take back is read
printf '\0\0\0\n' >> claude/projects/p/s.jsonl
said 516 'segura a PR516' '.timestamp = "2026-12-22T00:00:00.000Z"'
said 517 '517 aprovado' '.timestamp = "2026-12-22T00:00:00.000Z"'
said 517 'segura a 517'
# a list of approvals, as he pastes one back with its bullets, and one with a condition between two of its lines
said 529 $'◦ approved#529 aprovado\n  ◦ approved#530 aprovado\n\n- https://github.com/example/approved/pull/601 approved'
said 531 $'531 aprovado\n532 aprovado com a mudanca\n534 aprovado'
said 533 $'example/approved#533 aprovado\nexample/twin#533 aprovado'
# lists under a line of the word alone: links, as he pastes them, #560 and #561, then each spelling of a pull request
# under the word with no colon, #562 to #567, and under another of the words, #568
for n in $(seq 560 586); do
	pull $n
done
said 560 $'approved:\nhttps://github.com/example/approved/pull/560\nhttps://github.com/example/approved/pull/561'
said 562 $'Aprovado\n\n562\n#563\napproved#564\nexample/approved#565\n- https://github.com/example/approved/pull/566/changes\n◦ https://github.com/example/approved/pull/567/files'
said 568 $'aprovada:\n568'
# a list with a condition on one of its lines, #569 to #571, and words that open no list, as a condition, #572, or a
# denial, #573
said 569 $'approved:\n569\n570 mas so depois da CI\n571'
said 572 $'aprovado depois da CI:\n572'
said 573 $'nao aprovado:\n573'
# no line of the word above the list: none at all, #574 and #575, one below it, #576 and #577, and one between two
# lines of it, #578 and #579
said 574 $'574\n575'
said 576 $'576\n577\napproved'
said 578 $'578\napproved:\n579'
# a list another session sent, #580, one of another repository, #581, and one whose head moved to another patch, #582
said 580 $'approved:\n580' '.origin.kind = "peer" | .isMeta = true'
said 581 $'approved:\nexample/twin#581'
pull 582 "a$(head_of 582 | cut -c 2-)"
diffed master "$(head_of 582)" c
said 582 $'approved:\n582'
# what he pastes, as Claude Code keeps it between two lines of its tags: the whole list, #583, links under a word he
# typed, #584, and a list below a line of other text, #585
said 583 $'<pasted_content id="cd1e">\napproved:\n583\n</pasted_content id="cd1e">'
said 584 $'approved:\n\n<pasted_content id="9ee4">\nhttps://github.com/example/approved/pull/584\n</pasted_content id="9ee4">'
said 585 $'segura\n\n<pasted_content id="71dc">\n585 aprovado\n</pasted_content id="71dc">'
# a later paste whose tag holds the digits of #586
said 586 '586 aprovado'
said 586 $'veja\n<pasted_content id="586a">\nlog\n</pasted_content id="586a">' '.timestamp = "2026-12-22T12:00:00.000Z"'
# before the pull request was opened
said 518 '518 aprovado' '.timestamp = "2026-11-01T00:00:00.000Z"'
# example/twin had #519 open then and had closed #520, and each of the others names its owner
for n in 519 520 521; do
	answer $n twin "{\"created_at\": \"2026-12-01T00:00:00Z\", \"closed_at\": null}"
done
answer 520 twin '{"created_at": "2026-12-01T00:00:00Z", "closed_at": "2026-12-20T00:00:00Z"}'
for n in '519 519' '520 520' '521 example/approved#521' '522 example/twin#522'; do
	said ${n% *} "${n#* } aprovado" '.cwd |= sub("own$"; "twin")'
done
# typed in a checkout of another repository, and in a directory that is no checkout
said 525 '525 aprovado' '.cwd |= sub("own$"; "other")'
said 526 '526 aprovado' '.cwd |= sub("own$"; "nowhere")'
# a lookup GitHub does not answer, of the retargets and of the number in example/twin
said 527 '527 aprovado'
answer 527 timeline 'no answer'
answer 528 twin 'no answer'
said 528 '528 aprovado' '.cwd |= sub("own$"; "twin")'
# a fixup! on an approved pull request, and one of whose branch GitHub records no push
said 523 '523 aprovado'
pull 524
said 524 '524 aprovado'
answer 524 activity '[]'

# #541, which no message approves, and master both changed lib/x.c since its head forked, and #542 changes the one
# master renamed since
for n in 541 542; do
	pull $n
done
said 542 '542 aprovado'
for n in 541 542; do
	changes master "$(head_of $n)" lib/x.c
done
changes "$(head_of 541)" master lib/x.c
changes "$(head_of 542)" master lib/x.c:lib/z.c
# #551, approved while stacked on parent as #508, changes none of the files of parent, which the trunk has since
old=a$(head_of 551 | cut -c 2-)
pull 551 $old
said 551 '551 aprovado'
answer 551 timeline '{"data": {"repository": {"pullRequest": {"timelineItems": {"nodes": [{"createdAt": "2026-12-22T00:00:00Z", "was": "parent"}]}}}}}'
diffed p1 $old b
diffed master $old 'the parent and b'
changes master "$(head_of 551)" lib/y.c
changes master $old lib/x.c lib/y.c
changes $old master lib/x.c
# #2936 is luainkernel/lunatik#2936 as it merged: approved at its head before a fold, with the files that it and master
# had each changed since it forked, and the CI of the folded head passed
folded=34579a3a83b6a9b4eba70f3a580f4321db4fcb48 unfolded=41c642b7a3176436125cb14f9bafc816ad214a4a
pull 2936 $unfolded $folded
said 2936 '2936 aprovado'
answer 345 runs '{"workflow_runs": [{"conclusion": "success"}]}'
for head in $unfolded $folded; do
	changes master $head Makefile bin/lunatik bin/modules.lua doc/guide/02-running-scripts.md tests/README.md \
		tests/cli/run.sh tests/cli/unload.sh tests/control/status.sh tests/luaebpf/hold.bpf.lua \
		tests/luaebpf/release.sh tests/luaebpf/run.sh
	changes $head master .agents/harness.conf .agents/rules/tree.md .github/workflows/build.yaml \
		.github/workflows/doc.yml .github/workflows/test.yml .gitmodules AGENTS.md Makefile autogen/specs.lua \
		bin/links.lua bin/lunatik crater doc/guide/02-running-scripts.md examples/gesture/README.md lib/luahid.c \
		lib/luanetlink.c luaebpf tests/README.md tests/cli/verbs.sh tests/crypto/irqsoff.c tests/crypto/irqsoff.lua \
		tests/crypto/irqsoff.sh tests/crypto/run.sh tests/device/closing.lua tests/device/closing.sh \
		tests/device/run.sh tests/device/waiting.sh tests/hid/hardirq.lua tests/hid/hardirq.sh tests/hid/run.sh \
		tests/hid/transport.c tests/lib.sh tests/linux/constants.lua tests/linux/run.sh tests/luaebpf/stop.sh \
		tests/luaebpf/undo.sh tests/runtime/close_irqs.sh tools/debian_kernel_postinst_lunatik.sh
done
# #543 and #544 were approved at a head whose file master has since changed, and moved onto it, the CI of #543's passing
# and that of #544's failing
for n in 543 544; do
	old=a$(head_of $n | cut -c 2-)
	pull $n $old
	said $n "$n aprovado"
	changes master "$(head_of $n)" lib/x.c
	changes $old master lib/x.c
done
answer 543 runs '{"workflow_runs": [{"conclusion": "success"}]}'
answer 544 runs '{"workflow_runs": [{"conclusion": "failure"}]}'
# of the files #545 and master each changed, only documents are common to both, and #546, whose head moved since his
# approval, has none in common with master
pull 545
said 545 '545 aprovado'
changes master "$(head_of 545)" README.md tests/README.md lib/x.c
changes "$(head_of 545)" master README.md tests/README.md lib/y.c
pull 546 "a$(head_of 546 | cut -c 2-)"
said 546 '546 aprovado'
for head in "a$(head_of 546 | cut -c 2-)" "$(head_of 546)"; do
	changes master "$head" lib/x.c
	changes "$head" master lib/y.c
done
# what GitHub does not answer: the files master changed, #547, those the head did, #548, more of master's than the
# 300 it lists, #549, and those master changed since a head #550 had forked
for n in 547 548 549; do
	pull $n
	said $n "$n aprovado"
done
echo 'no answer' > "answers/files/$(head_of 547)...master.json"
changes "$(head_of 548)" master lib/x.c
echo 'no answer' > "answers/files/master...$(head_of 548).json"
changes "$(head_of 549)" master $(printf 'lib/f%s.c ' $(seq 300))
pull 550 "a$(head_of 550 | cut -c 2-)"
said 550 '550 aprovado'
echo 'no answer' > "answers/files/a$(head_of 550 | cut -c 2-)...master.json"
# he approved #552 to #556 at the head each moved to. Master changed lib/x.c, which they change, since the head that
# #552, #553 and #554 opened with forked, and the CI of the head they moved to failed, has no run and passed. It did not
# since the head #555 opened with forked, but did since the next one pushed, which forked from an older master. GitHub
# records no push of #556 as old as its opening
for n in 552 553 554 555 556; do
	pull $n
	said $n "$n aprovado"
	changes master "$(head_of $n)" lib/x.c
	recorded $n 21T00 "$(head_of $n)" 20T00 "a$(head_of $n | cut -c 2-)"
done
for n in 552 553 554; do
	changes "a$(head_of $n | cut -c 2-)" master lib/x.c
done
recorded 555 21T00 "$(head_of 555)" 20T06 "b$(head_of 555 | cut -c 2-)" 20T00 "a$(head_of 555 | cut -c 2-)"
changes "b$(head_of 555 | cut -c 2-)" master lib/x.c
recorded 556 21T00 "$(head_of 556)"
answer 552 runs '{"workflow_runs": [{"conclusion": "failure"}]}'
answer 553 runs '{"workflow_runs": []}'
answer 554 runs '{"workflow_runs": [{"conclusion": "success"}]}'
# #557 and master both changed the script that builds the search index of a site, code though it sits under doc/
pull 557
changes master "$(head_of 557)" doc/style/search.lua
changes "$(head_of 557)" master doc/style/search.lua

typed() {
	said "$1" "$2" ".sessionId = \"$3\" | ${4:-.}"
}
# the stub reads no order in any other texts
reads() {
	local n=$1 index=$2 change=$3 ci=$4
	shift 4
	jq -nc --argjson order "$index" --argjson change "$change" --argjson ci "$ci" \
		'{messages: $ARGS.positional, answer: {order: $order, after_change: $change, after_ci: $ci}}' --args "$@" > "answers/order-$n.json"
}

# #590 a yes to a proposed fixup, pushed past a rebase; #591 an order with no number; #592 one beside a remark
text='Declaro o <const> na example/approved#590, num fixup? -> declare, e depois pode integrar'
pull 590 "a$(head_of 590 | cut -c 2-)"
diffed master "$(head_of 590)" c
# the rebases behind #590 and #595 swap the two added lines and bring a line of context
diffed master "a$(head_of 590 | cut -c 2-)" $'b\n+e'
diffed master "b$(head_of 590 | cut -c 2-)" $'e\n+b\n f'
recorded 590 23T00 "$(head_of 590)" 22T00 "b$(head_of 590 | cut -c 2-)" 20T00 "a$(head_of 590 | cut -c 2-)"
typed 590 "$text" s590
reads 590 0 true false "$text"
url='https://github.com/example/approved/pull/591/changes#diff-ab -> o índice do laço começa em um, troque para zero'
pull 591 "a$(head_of 591 | cut -c 2-)"
diffed master "$(head_of 591)" c
typed 591 "$url" s591
typed 591 'com esse fixup feito, libero o merge' s591 '.timestamp = "2026-12-21T12:01:00.000Z"'
reads 591 1 true false "$url" 'com esse fixup feito, libero o merge'
text='example/approved#592 está aprovada, porém o log do build anda muito verboso'
pull 592
typed 592 "$text" s592
reads 592 0 false false "$text"
# ordered once the CI passes
for n in 593 597; do
	pull $n
	typed $n "integre a $n quando os testes ficarem verdes" s$n
	reads $n 0 false true "integre a $n quando os testes ficarem verdes"
done
answer 593 runs '{"workflow_runs": [{"conclusion": "success"}]}'
answer 597 runs '{"workflow_runs": [{"conclusion": "failure"}]}'
# a question, which the reader reads no order in, #594
pull 594
typed 594 'a 594 já pode entrar no master?' s594
# ordered after a change that no push made, only a rebase, #595, and one whose head took a second change, #596
pull 595 "a$(head_of 595 | cut -c 2-)"
diffed master "a$(head_of 595 | cut -c 2-)" $'b\n+e'
diffed master "$(head_of 595)" $'e\n+b\n f' 9 7
typed 595 'integre a 595 depois que o fixup subir' s595
reads 595 0 true false 'integre a 595 depois que o fixup subir'
pull 596 "a$(head_of 596 | cut -c 2-)"
diffed master "b$(head_of 596 | cut -c 2-)" c
diffed master "$(head_of 596)" d
recorded 596 23T00 "$(head_of 596)" 22T00 "b$(head_of 596 | cut -c 2-)" 20T00 "a$(head_of 596 | cut -c 2-)"
typed 596 'integre a 596 depois que o fixup subir' s596
reads 596 0 true false 'integre a 596 depois que o fixup subir'
pull 598
typed 598 'pode integrar a 598' s598
touch answers/down-598
# past the message that names #599, a peer's, a tool's output and his message in another session are not read
pull 599
typed 599 'pode integrar a 599' s599
typed 599 'deixe a outra parada' s599 '.origin.kind = "peer" | .isMeta = true | .timestamp = "2026-12-21T12:01:00.000Z"'
typed 599 '' s599 '.message.content = [{type: "tool_result", content: "não integre"}] | del(.origin, .promptSource) | .timestamp = "2026-12-21T12:02:00.000Z"'
typed 599 'não integre essa' other '.timestamp = "2026-12-21T12:03:00.000Z"'
typed 599 'obrigado' s599 '.timestamp = "2026-12-21T12:04:00.000Z"'
reads 599 0 false false 'pode integrar a 599' 'obrigado'
# an order that names another repository's pull request, #589
pull 589
typed 589 'pode integrar a example/twin#589' s589
reads 589 0 false false 'pode integrar a example/twin#589'
# one that names it by its URL, #587, one beside another repository's, #606, and an answer past the messages, #588
pull 587
typed 587 'pode integrar https://github.com/example/twin/pull/587' s587
reads 587 0 false false 'pode integrar https://github.com/example/twin/pull/587'
text='a example/twin#606 fica parada, integre a example/approved#606'
pull 606
typed 606 "$text" s606
reads 606 0 false false "$text"
pull 588
typed 588 'pode integrar a 588' s588
reads 588 1 false false 'pode integrar a 588'
# ordered after a change while stacked on parent, and pushed with no change, #600
pull 600 "a$(head_of 600 | cut -c 2-)"
diffed p1 "a$(head_of 600 | cut -c 2-)" b
diffed master "$(head_of 600)" $'b\n+the parent'
answer 600 timeline '{"data": {"repository": {"pullRequest": {"timelineItems": {"nodes": [{"createdAt": "2026-12-22T00:00:00Z", "was": "parent"}]}}}}}'
typed 600 'integre a 600 depois que o fixup subir' s600
reads 600 0 true false 'integre a 600 depois que o fixup subir'

cat > approvals/claude <<'STUB'
#!/bin/bash
# the claude order-read.sh runs: the answer of answers/order-<n>.json where it is asked with the messages that file
# holds, and no order otherwise
[[ "$*" == *"--safe-mode --tools  --no-session-persistence"* ]] || exit 1
cd "$(dirname "$0")/../answers" || exit 1
prompt=$(cat)
n=${prompt#Pull request: example/approved#} n=${n%%$'\n'*}
[ ! -e "down-$n" ] || exit 1
[ -e "order-$n.json" ] && jq -e --argjson got "${prompt#*$'\n'Messages: }" '.messages == $got' "order-$n.json" > /dev/null ||
	{ echo '{"structured_output": {"order": -1, "after_change": false, "after_ci": false}}'; exit 0; }
jq '{structured_output: .answer}' "order-$n.json"
STUB
chmod +x approvals/claude

cat > approvals/gh <<'STUB'
#!/bin/bash
filter= prev= ref= number=
for arg; do
	[ "$prev" = --jq ] && filter=$arg
	[[ $arg == ref=refs/heads/b* ]] && ref=${arg#ref=refs/heads/b}
	[[ $arg == ref=refs/heads/[!b]* ]] && ref=${arg#ref=refs/heads/}
	[[ $arg == number=* ]] && number=${arg#number=}
	prev=$arg
done
cd "$(dirname "$0")/../answers" || exit 1
# <file> [<default>]: the answer in <file>, or <default>, through the filter
answered() {
	{ cat "$1" 2> /dev/null || printf '%s\n' "$2"; } | jq -r "$filter"
}
absent() {
	echo 'gh: Not Found (HTTP 404)' >&2
	exit 1
}
case "$*" in
	'api user '*) echo cases ;;
	'api repos/example/approved --jq .default_branch') echo master ;;
	'api repos/example/approved/issues/513/labels '*) echo approved ;;
	'api repos/example/approved/pulls/'*/commits*) n=${2#*/pulls/}
		[ "${n%%/*}" != 523 ] && echo 'code: change' || printf 'code: change\nfixup! code: change\n' ;;
	'api repos/example/approved/pulls/'*/files*) echo lib/x.c ;;
	'api repos/example/approved/pulls/'*) answered "pull-${2##*/}.json" ;;
	'api repos/example/twin/pulls/'*) [ -e "twin-${2##*/}.json" ] || absent; answered "twin-${2##*/}.json" ;;
	'api repos/example/approved/git/trees/'*) ;;
	'api -X GET repos/example/approved/activity '*) case $ref in
		master) answered /dev/null/none '[{"timestamp": "2026-12-20T00:00:00Z", "after": "master"}]' ;;
		parent) answered /dev/null/none '[{"timestamp": "2026-12-23T00:00:00Z", "after": "p2"}, {"timestamp": "2026-12-20T00:00:00Z", "after": "p1"}]' ;;
		*) answered "activity-$ref.json" ;;
		esac ;;
	'api graphql '*) answered "timeline-$number.json" '{"data": {"repository": {"pullRequest": {"timelineItems": {"nodes": []}}}}}' ;;
	'api repos/example/approved/compare/'*' --jq '*) answered "files/${2##*/compare/}.json" '{"files": []}' ;;
	'api repos/example/approved/compare/'*) cat "diffs/${2##*/compare/}" 2> /dev/null || absent ;;
	'api repos/example/approved/actions/runs?head_sha='*) n=${2#*head_sha=} n=${n:0:3}
		[ -e "runs-$n.json" ] || absent; answered "runs-$n.json" ;;
	*) absent ;;
esac
STUB
chmod +x approvals/gh

# a case takes no expected message, so needle.sh, sourced through BASH_ENV before the guard, turns into a pass a
# refusal that does not hold $NEEDLE
cat > needle.sh <<'NEEDLE'
unset BASH_ENV
exec 2> refusal
trap 'code=$?; [ $code != 2 ] || grep -qF -- "$NEEDLE" refusal || code=0; exit $code' EXIT
NEEDLE

