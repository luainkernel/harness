#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced, after turn.sh and commands.sh, by a check that reads the merges a turn landed: `merges` prints the
# command of each call of the turn that merged a pull request, one a line. A merge is a command the text of a
# call runs, as the parser the guards use reads it (commands.sh): `gh pr merge` but with --help, --auto or
# --disable-auto, a write of gh api to the merge endpoint of a pull request or to merge-async, a mutation
# mergePullRequest in the fields of a gh api graphql, and the merge route of tools/write.sh.
# It merges unless the call shows it merged nothing: it did not run, as one a hook, the permission mode or the
# person refused, or GitHub, or the route's guard, refused it. A refusal is read only where the call runs that
# one merge, once, beside no command but those of `plain`, since the result does not say which command a line is
# of. So a call that ends with an error after its merge counts, and so do one whose result does not say what
# came of the merge and one in the background.
# Read in no script a call runs, no query a file or a variable holds, no endpoint a variable holds whole, no
# alias, no gh a variable names and no client but gh.

# the calls that may have run and whose text may hold a merge: each but one whose result has the error mark
# and opens as that of a call that did not run, one stopped while it ran apart
unran="$TURN_REFUSED|$TURN_GUARDED|^(The server-side auto mode |This (session is isolated|(Bash )?command) |<tool_use_error>Blocked)"
# what gh prints where GitHub refuses a merge, but for one that another merge holds: gh pr merge and a
# mutation, run by gh or by gh api graphql, then gh api, whose line names no merge, and the route, whose guard
# may refuse it first
refused='\(mergePullRequest\)|type MergePullRequestInput! was provided invalid|^X Pull request .* is not mergeable|"path":\["mergePullRequest"\]'
refused_api='gh: (.*\(HTTP 4[0-9][0-9]\)|HTTP 4[0-9][0-9]$)'
refused_route='^merge-guard: '
# the merge route of tools/write.sh, which commands prints as the script it runs
route='^([^ ]*/)?tools/(write\.sh merge|write/merge\.sh)( |$)'
# a command that merges nothing and prints no text that a file, a commit or a pull request holds: git and gh by
# what they run, jq, head and tail with no file, as they read a pipe. The words that close a loop and a
# function, as done and }, are none, so a merge that may run twice stands beside one, but for xargs
state='(headRefOid|mergeable|mergeCommit|mergedAt|mergeStateStatus|number|state)'
plain='^([^ ]*/)?((cd|echo|printf|sleep|true)( .*)?|git( -C [^ ]+)? (fetch|rev-parse)( .*)?'
plain+='|jq( -[^ ]+)*( [^- ][^ ]*)?|(head|tail)( (-[^ ]*|[0-9]+))*'
plain+="|gh pr( -R [^ ]+)? view .* --json $state(,$state)*( .*)?)\$"

# the merges <cmds>, a command a line, run
merge_writes() {
	{
		gh_writes "$1" 'pr merge' '(^|/)pulls/.+/merge(-async)?$'
		gh_writes "$1" '-' '(^|/)graphql$' | grep mergePullRequest
		grep -E "$route" <<< "$1"
	} | grep -vE ' (--help|--auto|--disable-auto)( |=|$)'
}

# whether the call <call>, whose commands <cmds> hold the merges <found>, shows that it merged nothing
merge_refused() {
	local why=$refused
	# one merge, run once: each merge is a command `plain` does not match
	[ "$(grep . <<< "$1" | grep -cvE "$plain")" = 1 ] && ! jq -r .input.command <<< "$3" | grep -q xargs || return 1
	if grep -qE '^([^ ]*/)?gh api ' <<< "$2"; then why+="|$refused_api"; fi
	if grep -qE "$route" <<< "$2"; then why+="|$refused_api|$refused_route"; fi
	jq -r .result <<< "$3" | grep -v 'already in progress' | grep -qE "$why"
}

# the commands of the turn that merged a pull request, one a line
merges() {
	local call cmds found
	turn calls | jq -c --arg unran "$unran" 'select(.input.command? // "" | test("merge"; "i"))
		| select((.error and (.result | test($unran) and (contains("not refused before it ran") | not))) | not)' |
	while IFS= read -r call; do
		# a $(cat <file>) an assignment takes prints nothing, so it is no command beside the merge
		cmds=$(fields "$(jq -c '{command: (.input.command | gsub("=\\$\\(cat [^()`;|&<>]*\\)"; "=x"))}' <<< "$call")")
		found=$(merge_writes "$cmds")
		[ -z "$found" ] || merge_refused "$cmds" "$found" "$call" || tr "$US" ' ' <<< "$found"
	done
}

