#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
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
# merge-guard.cases. #53 is #7 and #54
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
# #404's, whose line is not one of a pass; the pins have no workflow run, but #405's, one of which failed. #407 to #409,
# their heads so too, each carrying the agent-review status, are asked of example/tooled, whose harness.conf names
# tools/deploy.sh under tools and of which tooled/ is a checkout with that key, of example/untooled, which declares
# none, and of example/badtools, whose tools is no regex: #407 changes tools/deploy.sh beside a check, #408 the check
# alone and #409 a file named harness, which is no submodule. #410 to #419, their heads so too, change a check
# of example/headed, whose gate key matches a line of my-gate that may name a head, their heads with no
# workflow run and a comment naming each above a gate's line: #410's names its head, #411's the one of #410,
# #412's another cut at nine, #413's its own beside its base, #414's the one of #410 in the prose before the
# match and its own in it, #415's none and #416's a count, a date and a UUID, #417 holds the line of #410 and
# one of its own, #418 names another before the match, and #419 its own there and the one of #410 in the match.
# #420 to #437, their heads so too, are asked of example/packed, whose harness.conf sets the packet key and of
# which packed/ is a checkout, and of example/packedreplaced, which replaces the merge convention too. #420, #421
# and #422 change a check, #425 a document and a test, #426 removes a file of code and #427 moves one out,
# #428 moves the submodule lua and #432 changes a file of that name, #433 changes a file whose name the shell would
# run, and the lookup of the files fails for #430, of the comments for #431 and of the tree for #434. #435 adds src/a.c
# and a submodule whose name holds that one after a newline, #436 a file of code whose name holds a newline and a
# submodule of its name but for a ? there, and #437 changes 3000 documents. #420 has the
# packet of its head, #429 the same with the line ends of a browser, #421 a comment that names its head,
# #422 the packet of #420 whose summary names its own, #423 a packet of another account and #424 one quoted.
# example/oddpart, example/uncoded and example/badcode set a packet key and a harness.conf that serves none.
# With CASES_NOUSER, the lookup of the posting account fails. lines.sh compares what the guard prints with the lines
# EXPECT holds.
# new/ is a checkout of example/new. Under replaced/, a checkout of example/replaced whose
# .agents/harness.conf replaces the merge convention, under added/ one of example/adds that does, and under workspace/
# the one of workspace.sh, whose checkout holds that key for its projects plain and project. The gh fails for the
# repository example/gone. master.json, other.json and nobase.json are the bodies
# a branch merge sends with --input, and merge.graphql, read.graphql and merge.json the queries a GraphQL call reads.
#
# Usage: bash tools/checks/cases/merge-guard.fixture.sh <dir>

harness=$(cd "$(dirname "$0")/../../.." && pwd)
. "$harness/tools/checks/cases/workspace.sh" "$1"
cp "$harness/tools/checks/cases/lines.sh" . && printf cases > key || exit 1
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
git init -q tooled && git -C tooled remote add origin https://github.com/example/tooled.git && mkdir tooled/.agents &&
	echo 'tools=^tools/deploy[.]sh$' > tooled/.agents/harness.conf || exit 1
git init -q packed && git -C packed remote add origin https://github.com/example/packed.git && mkdir packed/.agents &&
	printf 'packet=summary lines\ncode=^src/\nwhole=^src/\n' > packed/.agents/harness.conf || exit 1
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
commented 410 "my-gate: passed at $(head_of 410)"
commented 411 "my-gate: passed at $(head_of 410)"
commented 412 'my-gate: passed at 0a1b2c3d4'
commented 413 "my-gate: passed at $(head_of 413) over $(head_of 410)"
commented 414 "after $(head_of 410), my-gate: passed at $(head_of 414)"
commented 415 'my-gate: passed'
commented 416 'my-gate: passed 1234567 cases on 2026-12-25, run 0d1f2a3b-0c1d-4e5f-8a9b-0c1d2e3f4a5b'
commented 417 "my-gate: passed at $(head_of 410)"$'\n'"my-gate: passed at $(head_of 417)"
commented 418 '0a1b2c3d4: my-gate: passed'
commented 419 "$(head_of 419) rewords what my-gate: passed at $(head_of 410) read"
# <number> <login> <body>: the comment <body> of the account <login> on the pull request <number>
comment() {
	jq -n --arg login "$2" --arg body "$3" '[{user: {login: $login}, body: $body}]' > "$1.json"
}
# <number> <summary>: the packet of the head of the pull request <number>
packet() {
	printf '> [!NOTE]\n> This comment was written by an LLM, not a human.\n\nproof-packet: %s\n\n## summary\n\n%s\n' \
		"$(head_of "$1")" "$2"
}
comment 420 cases "$(packet 420 'It names a case.')"
comment 421 cases "The defect before and the case after, on $(head_of 421)"
comment 422 cases "$(packet 420 "proof-packet: $(head_of 422)")"
comment 423 other "$(packet 423 'It names a case.')"
comment 424 cases "The packet to come:"$'\n\n'"$(packet 424 'It names a case.')"
comment 429 cases "$(packet 429 'It names a case.' | sed 's/$/\r/')"
for n in 426 427 432 433 435 436 437; do
	commented $n 'The defect before and the case after'
done
mkdir -p stub tars pin/tools/checks work/tools/checks || exit 1
# the mount at the commit #58 to #66 pin: the scripts that write the settings and the CLAUDE.md, and one hook
cp "$harness"/tools/{settings,claude-md}.sh pin/tools/ && cp "$harness"/tools/checks/{project,hooks}.sh pin/tools/checks/ || exit 1
printf '#!/bin/bash\n#\n# PreToolUse (Bash) hook: a guard of a shell call.\n' > pin/tools/checks/mount-guard.sh
printf '#!/bin/bash\n#\n# PreToolUse (Write and Edit) hook: a guard of a write.\n' > work/tools/checks/own-guard.sh
printf '{"attribution": {"sessionUrl": false}, "hooks": {}}\n' > base.json
cp base.json work/settings.json
mkdir -p work/.claude work/harness && cp -r pin/. work/harness/ && mv work/settings.json work/.claude/settings.json || exit 1
(cd work && bash harness/tools/settings.sh .claude/settings.json harness && bash harness/tools/claude-md.sh CLAUDE.md harness) > /dev/null || exit 1
rm -rf work/harness
# the project at the head <sha>, a tarball under the directory GitHub names it by; the edit the function reads is run in its tree
variant() {
	local sha=$1
	rm -rf "tree/$sha" && mkdir -p "tree/$sha" && cp -r work "tree/$sha/project" || return 1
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
		*repos/example/headed/contents/*) echo 'gate=my-gate: passed' ;;
		*repos/example/packed/contents/*)
			printf '%s\n' 'packet=summary lines' 'code=^(src|tests|tools|lua)(/|$)' 'tests=^tests/' 'whole=^src/core/' ;;
		*repos/example/packedreplaced/contents/*) printf 'replaces=merge\npacket=summary\ncode=^tools/\n' ;;
		*repos/example/oddpart/contents/*) printf 'packet=summary proof\ncode=^src/\n' ;;
		*repos/example/uncoded/contents/*) echo packet=summary ;;
		*repos/example/badcode/contents/*) printf 'packet=summary\ncode=^(src/\n' ;;
		*repos/example/tooled/contents/*) echo 'tools=^tools/deploy[.]sh$' ;;
		*repos/example/badtools/contents/*) echo 'tools=^(tools/' ;;
		*repos/example/unread/contents/*) echo 'gh: Server Error (HTTP 500)' >&2; exit 1 ;;
		*) absent ;;
	esac
}
case "$*" in
	*/contents/.agents/*harness.conf*) declared "$@" ;;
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
	*/layer/harness/tags*|*/keyless/harness/tags*) for n in 1 2 3 4 5 6; do printf "ca0$n%.0s" 1 2 3 4 5 6 7 8 9 10; echo; done ;;
	*/actions/runs\?head_sha=ca05*) printf 'success\nfailure\n' ;;
	*/actions/runs\?head_sha=ca0*) ;;
	*/commits/ca0*/comments*) sha=${*#*/commits/}; sha=${sha%%/*} login=cases line=passed
		case $sha in
		ca02*) login=other ;;
		ca03*) sha=ca01ca01ca01ca01ca01ca01ca01ca01ca01ca01 ;;
		ca04*) line=failed ;;
		esac
		printf '[{"user": {"login": "%s"}, "body": "The local gate:\\n\\ngates: %s at %s"}]\n' "$login" "$line" "$sha" | comments "$@" ;;
	*/pulls/4[23][0-9]\ --jq\ .head.sha) n=${*#*/pulls/}; n=${n%% *}
		printf "$n%.0s" 1 2 3 4 5 6 7 8 9 10 11 12 13 14 | cut -c 1-40 ;;
	*/pulls/30[0-9]\ *|*/pulls/31[01]\ *|*/pulls/40[789]\ *|*/pulls/4[1-3][0-9]\ *) n=${*#*/pulls/}; n=${n%% *}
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
	*/pulls/407/files*) printf 'tools/deploy.sh\ntools/checks/cases.sh\n' ;;
	*/pulls/408/files*) echo tools/checks/cases.sh ;;
	*/pulls/409/files*) echo harness ;;
	*/pulls/41[0-9]/files*) echo tools/checks/cases.sh ;;
	*/issues/41[0-9]/comments*) n=${*#*/issues/}; comments "$@" < "@DIR@/../${n%%/*}.json" ;;
	*/actions/runs\?head_sha=41[0-9]41[0-9]*) ;;
	*/pulls/42[0-4]/files*|*/pulls/429/files*|*/pulls/431/files*) printf '[%s]\n' "$(file modified tools/checks/cases.sh)" | comments "$@" ;;
	*/pulls/425/files*) printf '[%s, %s]\n' "$(file modified src/notes.md)" "$(file added tests/unit/new.sh)" | comments "$@" ;;
	*/pulls/426/files*) printf '%s\n' '[{"status": "removed", "filename": "src/gone.c"}]' | comments "$@" ;;
	*/pulls/427/files*) printf '[%s]\n' "$(file renamed doc/moved.c src/moved.c)" | comments "$@" ;;
	*/pulls/428/files*|*/pulls/432/files*) printf '[%s]\n' "$(file modified lua)" | comments "$@" ;;
	*/pulls/433/files*) printf '[%s]\n' "$(file added 'src/a[$(touch fetched)].c')" | comments "$@" ;;
	*/pulls/435/files*) printf '[%s, %s]\n' "$(file added src/a.c)" "$(file added 'x\nsrc/a.c')" | comments "$@" ;;
	*/pulls/436/files*) printf '[%s, %s]\n' "$(file added 'src/x\ny.c')" "$(file added 'src/x?y.c')" | comments "$@" ;;
	*/pulls/437/files*) jq -n '[range(3000) | {status: "added", filename: "doc/\(.).md"}]' | comments "$@" ;;
	*/pulls/434/files*) printf '[%s]\n' "$(file added src/new.c)" | comments "$@" ;;
	*/pulls/430/files*|*/issues/431/comments*|*/git/trees/434434*) echo 'gh: Server Error (HTTP 500)' >&2; exit 1 ;;
	*/git/trees/428428*) printf '{"tree": [{"type": "commit", "path": "lua"}]}\n' | comments "$@" ;;
	*/git/trees/435435*) printf '%s\n' '{"tree": [{"type": "commit", "path": "x\nsrc/a.c"}]}' | comments "$@" ;;
	*/git/trees/436436*) printf '%s\n' '{"tree": [{"type": "commit", "path": "src/x?y.c"}]}' | comments "$@" ;;
	*/git/trees/4[23][0-9]4[23][0-9]*) ;;
	*/issues/4[23][0-9]/comments*) n=${*#*/issues/}; comments "$@" < "@DIR@/../${n%%/*}.json" ;;
	*/pulls/40[789]/commits*|*/pulls/4[1-3][0-9]/commits*) echo 'checks: name a case' ;;
	*/git/trees/409409*) ;;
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
	*/pulls/29\ *|*/pulls/3[0-9]\ *|*/pulls/4[1-9]\ *|*/pulls/5[01567]\ *|*/pulls/11[0-3]\ *|*/pulls/12[0-4]\ *) printf 'open\tmaster\tcases\t2929292929292929292929292929292929292929\n' ;;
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
	*/pulls/29/commits*|*/pulls/3[0-9]/commits*|*/pulls/4[1-9]/commits*|*/pulls/5[01567]/commits*|*/pulls/11[0-3]/commits*|*/pulls/12[0-4]/commits*) echo 'checks: name a case' ;;
	*/issues/29/comments*|*/issues/3[0-9]/comments*|*/issues/4[1-9]/comments*|*/issues/5[01567]/comments*|*/issues/11[0-3]/comments*|*/issues/12[0-4]/comments*) echo 'The defect before and the case after, on 292929292' ;;
	*/commits/2929*/status\ *) ;;
	*/pulls/118\ *) printf 'open\tmaster\tcases\t1181181181181181181181181181181181181181\n' ;;
	*/pulls/118/files*) echo 'tools/checks/x?y' ;;
	*/pulls/118/commits*) echo 'checks: name a case' ;;
	*/issues/118/comments*) echo 'The defect before and the case after, on 118118118' ;;
	*/commits/118118*/status\ *) ;;
	*/git/trees/118118*) printf '%s\n' '{"tree": [{"type": "commit", "path": "tools/checks/x?y"}]}' | comments "$@" ;;
	*/contents/tools/checks/x\?y*) echo 'gh: Not Found (HTTP 404)' >&2; exit 1 ;;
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
	api\ user\ *) [ -z "$CASES_NOUSER" ] || exit 1; echo cases ;;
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

