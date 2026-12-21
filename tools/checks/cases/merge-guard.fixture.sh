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
# action the Checks workflow calls. #53 is #7 and #54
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
# group holds waits. A filter handed to --jq runs over their comments. Under replaced/, a checkout whose .agents/harness.conf
# replaces the merge convention.
#
# Usage: bash tools/checks/cases/merge-guard.fixture.sh <dir>

cd "$1" || exit 1
printf cases > key
git init -q replaced && mkdir replaced/.agents && printf 'replaces=merge\n' > replaced/.agents/harness.conf || exit 1
mkdir -p stub
cat > stub/gh <<'STUB'
#!/bin/sh
[ "$GH_TOKEN" = cases ] || exit 1
# the comments on stdin through the filter the command hands --jq, as gh prints them
comments() {
	filter="" prev=""
	for arg; do [ "$prev" = --jq ] && filter=$arg; prev=$arg; done
	jq -r "$filter"
}
case "$*" in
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
	*/pulls/29\ *|*/pulls/3[0-9]\ *|*/pulls/4[1-9]\ *|*/pulls/5[01567]\ *) printf 'open\tmaster\tcases\t2929292929292929292929292929292929292929\n' ;;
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
	*/pulls/29/commits*|*/pulls/3[0-9]/commits*|*/pulls/4[1-9]/commits*|*/pulls/5[01567]/commits*) echo 'checks: name a case' ;;
	*/issues/29/comments*|*/issues/3[0-9]/comments*|*/issues/4[1-9]/comments*|*/issues/5[01567]/comments*) echo 'The defect before and the case after, on 292929292' ;;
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
	*/pulls/[78]\ *|*/pulls/53\ *) printf 'open\tmaster\tcases\t0123456789abcdef0123456789abcdef01234567\n' ;;
	*/pulls/52\ *) printf 'open\tmaster\tcases\t5252525252525252525252525252525252525252\n' ;;
	*/actions/runs\?head_sha=5252*) printf 'success\npending\n' ;;
	*/pulls/9\ *) printf 'open\tbump\tcases\t0123456789abcdef0123456789abcdef01234567\n' ;;
	*/pulls/10\ *) printf 'open\tmaster\tcases\t1010101010101010101010101010101010101010\n' ;;
	*/pulls/11\ *) printf 'open\tmaster\tcases\t1111111111111111111111111111111111111111\n' ;;
	*/pulls/12\ *) printf 'open\tmaster\tcases\t1212121212121212121212121212121212121212\n' ;;
	*/pulls/13\ *) printf 'open\tmaster\tcases\t1313131313131313131313131313131313131313\n' ;;
	*/pulls/40\ *) printf 'open\tmaster\tcases\t4242424242424242424242424242424242424242\n' ;;
	api\ user\ *) echo cases ;;
	api\ repos/*/*\ --jq\ .default_branch) echo master ;;
	*/pulls/[78]/files*|*/pulls/5[23]/files*) printf 'tools/checks/cases.sh\n.claude/settings.json\n' ;;
	*/pulls/1[012]/files*|*/pulls/40/files*) echo harness ;;
	*/pulls/13/files*) printf 'README.md\nLICENSE-MIT\ntools/checks/cases.sh\n' ;;
	*/pulls/7/commits*|*/pulls/52/commits*|*/pulls/1[0-3]/commits*|*/pulls/40/commits*) echo 'checks: name a case' ;;
	*/pulls/8/commits*) printf 'checks: name a case\nfixup! checks: name a case\n' ;;
	*/contents/harness\?ref=1010101010101010101010101010101010101010\ *) printf 'submodule\t2020202020202020202020202020202020202020\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/harness\?ref=1111111111111111111111111111111111111111\ *) printf 'submodule\t2121212121212121212121212121212121212121\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/harness\?ref=1212121212121212121212121212121212121212\ *) printf 'submodule\t2222222222222222222222222222222222222222\thttps://github.com/luainkernel/harness.git\n' ;;
	*/contents/harness\?ref=4242424242424242424242424242424242424242\ *) printf 'submodule\t2323232323232323232323232323232323232323\thttps://github.com/luainkernel/harness.git\n' ;;
	*/luainkernel/harness/tags*) printf '2020202020202020202020202020202020202020\n2121212121212121212121212121212121212121\n2222222222222222222222222222222222222222\n' ;;
	*/luainkernel/harness/compare/master...2222222222222222222222222222222222222222\ *) echo ahead ;;
	*/luainkernel/harness/compare/master...*) echo behind ;;
	*/commits/1010101010101010101010101010101010101010/status\ *|*/commits/1111111111111111111111111111111111111111/status\ *|*/commits/1212121212121212121212121212121212121212/status\ *|*/commits/2121212121212121212121212121212121212121/status\ *) ;;
	*/status\ *|*/actions/runs*) echo success ;;
	*) exit 1 ;;
esac
STUB
chmod +x stub/gh

