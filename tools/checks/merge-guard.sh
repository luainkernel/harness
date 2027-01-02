#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: the session merges a pull request without the maintainer only when it is open
# on the repository's default branch, every file of it, under its old name too, is the harness, a test,
# documentation or a list of specs it only adds to, as the merged skill says which those are, its head
# carries the agent-review status, it passed every workflow run, and none of its commits waits for a
# squash, which the Checks run warns of without failing (CONVENTIONS.md, "Patches and commits"). It merges
# none where the default branch changed, since the head forked from it, a file the head changes too, a
# Markdown file aside (both_changed), which the maintainer's approval does not lift, and no
# command merges two pull requests, since it judges each before any has merged. One
# another account opened changes no file of the harness, and merges as the one command tools/write.sh
# merge runs, which names the head judged, since its author may push before gh merges. With no such
# status, one of the posting account's that changes the harness alone merges on a comment of that account
# that names the head, where it changes no file gh_proved names, but as a port or a fix with its cases.
# What a repository asks beyond this, it declares in the .agents/harness.conf of its default branch, or in the
# one its workspace holds for it, which GitHub answers (gh_declared), never in the pull request's head, and a
# lookup GitHub does not answer refuses. A repository whose CI runs no job, which declares a gate key, passes where its head has no
# workflow run on a comment of the posting account that names the head and holds a line the key matches, the
# one its local gate prints on a pass, as one of the harness's own repository does with no key on the line
# local-gate.sh prints over that head. A repository that declares judged=yes, where the maintainer ordered
# the session's harness pull requests merged on its own evaluation, passes on a comment of the posting
# account that names the head, on a pull request of that account labelled harness or of the harness's own
# repository, in place of the paths, the review and the CI, and any other of it is read as one of any
# repository, but merges with no status on no proof and no pin. Where a repository declares no such key, a
# line "<owner>/<name> <ERE>" of $HARNESS_LOCAL_GATES and a line "<owner>/<name>" of $HARNESS_JUDGED in the
# machine's environment stand for it.
# A gate key of none asks for no such comment, on a head or on a pinned commit. A bump of the mount,
# whatever it changes beside it, pins a commit on the harness's trunk that a release tag names, that carries the
# agent-review status and that passed every workflow run of its own (the merged skill, section 5), or, where it has no
# run, a comment of the posting account with the line, over that commit, that the local gate its repository declares
# prints on a pass (gh_gated). The review of the pinned commit stands for the one of the bump's head where the bump's
# one file is the submodule, or where the settings and the CLAUDE.md beside it
# are what the scripts of the pinned commit write over the project, each over the base's file. Where the pinned commit
# is of a layer, a repository that itself mounts the harness, the scripts are those of the harness that commit mounts,
# whose own commit must pass all that is asked of a pin above. A bump that changes the two files otherwise, or changes
# another file, wants the review of its head too, as any pull request.
# A pull request of the harness's own repository, by the name its checkout's origin gives, is the
# harness whole. A repository whose harness.conf says newfiles=yes merges a pull request that adds a file under
# tools/, .claude/hooks/ or .agents/ (gh_added) only where its head carries the new-files status, which
# tools/write.sh new-files sets, the judged and the replaced merges below among them. This blocks
# (exit 2) a gh write that merges a pull request other than by rebase, or one that GitHub, asked with
# the credential the command carries, does not answer is such a pull request. One the maintainer approved passes
# in place of the paths, the review and the CI, whatever its files (unapproved), as the one command
# tools/write.sh merge runs; it still waits for the CI where the trunk changed, since a head the pull request had
# from its opening on forked from it, a file the head changes too, documents aside as above. It blocks too a branch
# merge, a gh api write of repos/<owner>/<name>/merges, which writes its base with no pull request, where the base is
# the default branch GitHub answers or one the guard cannot read, or where gh fills the repository. Those two spellings,
# gh pr merge and the REST endpoints named with their repository, are the ones it judges, with no query string and
# no --auto, and it blocks every other it knows of a merge: a write to another endpoint or gh command that names
# one (merging, gh_merge), and a GraphQL call of a mutation that merges, or that queues or schedules a merge. Each
# runs under MERGE_OK=1, an assignment before it (marked, commands.sh), set when the maintainer ordered that merge
# in his own words; silent (exit 0) on everything else, and, in a project that replaces the merge convention
# (project.sh), on a write into a repository that declares it replaces it too, but for a GraphQL call, which names
# no repository, and one into a repository that says newfiles=yes, where a pull request merge is judged for its
# new-files status alone and a branch merge and any other spelling as where the convention is kept. Reads the
# command field of the raw hook input through commands.sh, as stacked-guard.sh does.

input=$(cat)

. "$(dirname "$0")/commands.sh"

# a cheap bail on the command's words, in no order, since a variable may name the endpoint before gh runs; the
# command itself decides below
words=$(command_words "$input")
case $words in
	*gh*) ;;
	*) exit 0 ;;
esac
case $words in
	*[Mm]erge*|*graphql*|*"gh pr "*|*"gh alias "*|*"gh -"*) ;;
	*) exit 0 ;;
esac
# a session whose project replaces the merge convention with its own
replacing=
project_keeps merge "$(input_cwd "$input")" || replacing=1

# the endpoints that merge, or let an agent merge, and the two the guard judges, which name their repository:
# a spelling an issue finds goes in the first, or in gh_merge or mutations below
merging='/pulls/[^/]+/(merge[^/]*|agent-merge)$|/merges$|/merge-upstream$|merge[^/]*[$`]'
pulled='repos/[^/ ]+/[^/ ]+/pulls/[0-9]+/merge'
branched='repos/[^/ ]+/[^/ ]+/merges'
# the gh commands that merge, gh pr merge aside, and those that define one, an alias of an expansion that names a
# merge or comes from stdin
gh_merge='^([^ ]*/)?gh ([^ -][^ ]* )?([a-z][a-z-]*)?merge[a-z-]*( |$)|^([^ ]*/)?gh stack (.* )?merge( |$)|^([^ ]*/)?gh (ext|extensions?) exec [^ ]+ [a-z-]*merge|^([^ ]*/)?gh alias (set|import) (.*[Mm]erge|(.* )?-( |$))'
# the GraphQL mutations that merge a branch, a pull request, or queue or schedule its merge
mutations='mergeBranch|mergePullRequest|enablePullRequestAutoMerge|enqueuePullRequest'
# the tests and documentation a pull request may change beside the harness (the merged skill, section 0)
tested='^(tests|doc)/|^[^/]+\.md$'

# the commands the hook input <input> runs with no marker: one it lifts is no merge to judge
unmarked() {
	marked MERGE_OK '' "$1" list
}
# read as words, so a quoted value, as a message that holds -X GET, is one word; the query string of an
# endpoint, which GitHub may read in place of a field, is the word after it
cmds=$(QUERIED=1 gh_commands "$input" unmarked)
merges=$(gh_writes "$cmds" 'pr merge' "^$pulled\$")
branches=$(gh_writes "$cmds" '' "^$branched\$")

# whether the GraphQL call <call> runs one of the mutations: its query read from its fields, and, where it names
# one, from the file a field or --input gives and from the command's own text, which holds what a heredoc feeds
# stdin and what the command writes to that file before gh reads it; a query it reads from stdin is taken as one
# where no heredoc holds it, or where the heredoc or the here-string opens with what the shell expands
runs_merge() {
	local query files file text expanded='<<(<|[^[:space:]]+[[:space:]]*'$'\n'')[[:space:]]*"?[$`]'
	query=$(gh_fields "$1" query)
	files=$(sed -n 's/^@//p' <<< "$query"; gh_body "$1" | sed -n 's/^input //p')
	if [ -n "$files" ]; then
		text=$(command_text "$input")
		grep -qx -- - <<< "$files" && [[ $text != *'<<'* || $text =~ $expanded ]] && return
		query+=$'\n'$text
		while IFS= read -r file; do
			query+=$'\n'$(cat -- "${file//$US/ }" 2> /dev/null < /dev/null)
		done <<< "$files"
	fi
	grep -qwE "$mutations" <<< "$query"
}
# the other spellings of a merge
others=$(
	gh_writes "$cmds" '' "$merging" | grep -Ev "^[^ ]+ api ($pulled|$branched)( |\$)"
	grep -E "$gh_merge" <<< "$cmds" | grep -Ev '^([^ ]*/)?gh pr merge( |$)| --help( |$)'
	while IFS= read -r call; do
		[ -z "$call" ] || ! runs_merge "$call" || printf '%s\n' "$call"
	done <<< "$(gh_writes "$cmds" '' '(^|/)graphql$')"
)
[ -n "$merges$branches$others" ] || exit 0

token=$(gh_token "$input")
# gh prints the body of an error where the answer would be, so an answer is printed only where gh
# succeeded, and the error it prints on stderr says why one failed
github() {
	local answer
	answer=$(GH_TOKEN=$token gh api "$@") && printf '%s' "$answer"
}

# the repository the merge or the branch merge <write> goes into: the one it names, else, where gh fills it, in
# {owner}/{repo} or :owner/:repo, the one GitHub answers gh in the directory the write runs in, which a cd before
# it moves; fails where the command sets a variable that names another, or GitHub answers none
merged_into() {
	local repo
	repo=$(gh_repo "$1")
	repo=${repo:-{owner\}/{repo\}}
	case $repo in
	*[{:]*)
		! command_text "$input" | grep -qE 'GH_REPO|GIT_DIR' &&
			repo=$(cd "$(gh_cwd "$input" "$1")" && github "repos/$repo" --jq .full_name) && [ -n "$repo" ] || return 1 ;;
	esac
	printf '%s\n' "$repo"
}

# of the writes <writes>, a line each, those a session whose project replaces the merge convention is judged on:
# into a repository that keeps it on its default branch, or that GitHub does not answer for, so a head that adds
# the key to a checkout lifts nothing, one into a repository that says newfiles=yes, and each GraphQL call, whose
# IDs may be another repository's
unreplaced() {
	local write repo declared
	while IFS= read -r write; do
		[ -n "$write" ] || continue
		! grep -qE '^([^ ]*/)?gh api (.* )?([^ ]*/)?graphql( |$)' <<< "$write" &&
			repo=$(merged_into "$write") && declared=$(GH_TOKEN=$token gh_declared "$repo") &&
			project_value replaces <<< "$declared" | project_replaced merge &&
			[ "$(project_value newfiles <<< "$declared")" != yes ] ||
			printf '%s\n' "$write"
	done <<< "$1"
}
if [ -n "$replacing" ]; then
	merges=$(unreplaced "$merges") branches=$(unreplaced "$branches") others=$(unreplaced "$others")
	[ -n "$merges$branches$others" ] || exit 0
fi

# why is what keeps the maintainer's approval from merging the pull request being judged
why=
refuse() {
	echo "merge-guard: $1${why:+, and $why}. The session merges only a pull request the maintainer approved (the merged skill, section 0), one of the harness, tests, documentation and added specs that review.js passed, or a harness one on its proof (CONVENTIONS.md, \"Patches and commits\"); one he ordered merged in his own words takes MERGE_OK=1 as a prefix of the merge." >&2
	exit 2
}

[ -z "$others" ] || refuse "a merge, or one queued or scheduled, in a spelling the guard does not judge, or a GraphQL query it cannot read from stdin, $(grep -m 1 . <<< "${others//$US/ }" | cut -c 1-120): merge a pull request with gh pr merge --rebase or gh api -X PUT repos/<owner>/<name>/pulls/<N>/merge -f merge_method=rebase, and hand a query to gh api graphql in a field or a file"
! grep -qE '^[^ ]+ api [^ ]+ \?' <<< "$merges"$'\n'"$branches" || refuse "a merge endpoint with a query string, whose base or method GitHub may read in place of the fields: pass them as fields"
! grep -qE ' --auto(=(1|t|T|true|True|TRUE))?( |$)' <<< "$merges" || refuse "--auto merges later, at whatever head the branch holds then, which no guard judges"
! grep -qE ' --input[= ]' <<< "$merges" || refuse "a merge whose --input names the method, while gh sends the fields beside it in the query string: pass them as fields, with no --input"

# whether a tag of the repository <repo> names the commit <sha>: a mount pins a release, and the trunk
# between two releases reaches no project (the merged skill, section 5)
tagged() {
	github "repos/$1/tags?per_page=100" --paginate --jq '.[].commit.sha' | grep -qx "$2"
}

# the comments of the account <login> on the pull request <number> of the repository <repo> that name
# the head <sha>
naming() {
	github "repos/$1/issues/$2/comments?per_page=100" --paginate \
		--jq ".[] | select(.user.login == \"$3\") | .body | select(contains(\"${4:0:9}\"))"
}

# whether a comment of the account <login> on the pull request <number> of the repository <repo> names
# the head <sha> and holds a line that the gate key of its harness.conf, $declared, matches, or, where it has no
# such key, the one local-gate.sh prints on a pass over <sha> in the harness's own repository, and the ERE after
# <repo> on a line of $HARNESS_LOCAL_GATES in another. A gate key of none asks for no comment
gated() {
	local gate
	gate=$(project_value gate <<< "$declared")
	[ "$gate" != none ] || return 0
	[ -n "$gate" ] || [ "${1,,}" != "$(project_repo "$(harness_root)" | tr '[:upper:]' '[:lower:]')" ] ||
		gate="^local-gate: passed at $4: cases ([0-9]+) of \\1\$"
	[ -n "$gate" ] || gate=$(printf '%s\n' "$HARNESS_LOCAL_GATES" | awk -v repo="$1" '
		NF > 1 && tolower($1) == tolower(repo) { sub(/^[^ \t]+[ \t]+/, ""); print; exit }')
	[ -n "$gate" ] && naming "$@" | grep -qE -- "$gate"
}

# whether the CI of <head> of the pull request <number> of the repository <repo> passed, or, where it has no run,
# a comment holds the line of its local gate
passed() {
	GH_TOKEN=$token gh_passed "$1" "$3" || { [ $? -eq 2 ] && gated "$1" "$2" "$login" "$3"; }
}

# the files of <repo> that <head> changed since it forked from <base>, a renamed one under its old name too; fails
# where GitHub does not answer, or lists 300, the most it lists of a comparison, past which more may have changed
changed() {
	github "repos/$1/compare/$2...$3" --jq 'if (.files | length) >= 300 then error("truncated")
		else .files[] | .filename, .previous_filename // empty end'
}

# the files of <repo>, on one line, that <head> changed since it forked from <trunk> and that <trunk> changed since
# any of the heads <since>, a word each, default <head>, forked from it, Markdown files aside, which it takes no build
# and no suite to read; fails where changed does
both_changed() {
	local theirs ours since
	theirs=$(for since in ${4-$3}; do changed "$1" "$since" "$2" || exit; echo; done) || return 1
	[ -n "$theirs" ] || return 0
	ours=$(changed "$1" "$2" "$3") || return 1
	grep -xF -f <(printf '%s\n' "$theirs") <<< "$ours" | grep -v '\.md$' | paste -sd ' ' -
}

# whether the pull request <number> of the repository <repo> carries the label harness
labelled() {
	github "repos/$1/issues/$2/labels" --jq '.[].name' | grep -qx harness
}

# why a mount may not move to the commit <pin> of <upstream>, which <by> pins; nothing where it may: the commit is on
# the trunk of <upstream>, a release tag names it, it carries the agent-review status, and it passed its workflow runs
# or, where it has none, the local gate its repository declares
unheld() {
	local held
	GH_TOKEN=$token gh_ontrunk "$1" "$2" || { echo "${2:0:9}, which $3 pins, is not on the trunk of $1"; return; }
	tagged "$1" "$2" || { echo "${2:0:9}, which $3 pins, is no release tag of $1"; return; }
	GH_TOKEN=$token gh_reviewed "$1" "$2" || { echo "${2:0:9}, which $3 pins, carries no agent-review status"; return; }
	GH_TOKEN=$token gh_passed "$1" "$2" ||
		{ [ $? -eq 2 ] && held=$(GH_TOKEN=$token gh_declared "$1") && GH_TOKEN=$token gh_gated "$1" "$2" "$held"; } ||
		echo "the CI of ${2:0:9}, which $3 pins, has not passed, nor does a comment on it hold the line of a local gate $1 declares"
}

# unpacks the tree of the commit <sha> of <repo>, which GitHub answers as a tarball, at <path> of the repository
# <parent>, as a submodule of it, since the scripts of a mount find the project through git
mounted() {
	mkdir -p "$1/$2" && GH_TOKEN=$token gh api "repos/$3/tarball/$4" | tar -xz -C "$1/$2" --strip-components=1 &&
		git -C "$1/$2" init -q && git -C "$1" update-index --add --cacheinfo "160000,$4,$2"
}

# unpacks under the layer at <dir> the harness that the commit <pin> of <layer> mounts, once held as a pin is, and
# prints its path there; where it cannot, prints why and fails
layered() {
	local name path under sha why
	name=$(project_repo "$(harness_root)")
	path=$(gitmodules_path "${name##*/}" -f "$1/.gitmodules") &&
		read -r under sha _ <<< "$(pinned "$2" "$3" "$path")" && [ -n "$sha" ] ||
		{ echo "GitHub answers no harness that ${3:0:9} of $2 mounts"; return 1; }
	why=$(unheld "$under" "$sha" "${3:0:9} of $2")
	[ -z "$why" ] || { echo "$why"; return 1; }
	mounted "$1" "$path" "$under" "$sha" || { echo "GitHub answers no tree of ${sha:0:9} of $under"; return 1; }
	echo "$path"
}

# whether the files <paths> that the pull request of <repo> changes at <head> are the submodule <mount> alone, or beside
# it the project's .claude/settings.json, its CLAUDE.md or both, each as the harness's settings.sh or claude-md.sh writes
# it over the file the branch <base> holds, since both writers keep what the project wrote there. The scripts run in the
# project's tree at <head>, with the commit <pin> of <upstream> unpacked at <mount>: they are that commit's own, or,
# where it is a layer, those of the harness the layer mounts. Each tree comes from the tarball GitHub answers, so the
# session needs no checkout of it. Since the scripts are run, the caller calls this only on a pin that passed unheld, and
# layered asks the same of the harness under a layer. Fails where a file differs or is a symbolic link, which would read
# as the file it points at, and where it cannot compare the files prints why too
written() {
	local tree base md status
	[ "$3" != "$5" ] || return 0
	! grep -qvxF -e "$5" -e .claude/settings.json -e CLAUDE.md <<< "$3" || return 1
	tree=$(mktemp -d) || { echo "mktemp fails"; return 1; }
	base=$(github "repos/$1/contents/.claude/settings.json?ref=$4" -H 'Accept: application/vnd.github.raw+json')
	md=$(github "repos/$1/contents/CLAUDE.md?ref=$4" -H 'Accept: application/vnd.github.raw+json')
	(
		GH_TOKEN=$token gh api "repos/$1/tarball/$2" | tar -xz -C "$tree" --strip-components=1 && git -C "$tree" init -q &&
			mounted "$tree" "$5" "$6" "$7" || { echo "GitHub answers no tree of ${2:0:9} or of ${7:0:9} of $6"; exit 1; }
		harness=$5
		if project_layer "$tree/$5"; then
			path=$(layered "$tree/$5" "$6" "$7") || { echo "$path"; exit 1; }
			harness=$5/$path
		fi
		cd "$tree" || exit 1
		if grep -qxF .claude/settings.json <<< "$3"; then
			[ -n "$base" ] || { echo "GitHub answers no .claude/settings.json of $4"; exit 1; }
			printf '%s\n' "$base" > written.json && bash "$harness/tools/settings.sh" written.json "$5" > /dev/null ||
				{ echo "$harness/tools/settings.sh fails over the project"; exit 1; }
			# slurped, a file that is not JSON throughout prints nothing, not the values jq read before the error
			[ ! -L .claude/settings.json ] && [ "$(jq -sS . .claude/settings.json)" = "$(jq -sS . written.json)" ] || exit 1
		fi
		! grep -qxF CLAUDE.md <<< "$3" || {
			[ -n "$md" ] || { echo "GitHub answers no CLAUDE.md of $4"; exit 1; }
			printf '%s\n' "$md" > written.md && bash "$harness/tools/claude-md.sh" written.md "$5" > /dev/null ||
				{ echo "$harness/tools/claude-md.sh fails over the project"; exit 1; }
			[ ! -L CLAUDE.md ] && cmp -s CLAUDE.md written.md
		}
	)
	status=$?
	rm -rf "$tree"
	return $status
}

# the submodule the pull request of the repository <repo> whose head is <head> moves, the one of its files, <paths>,
# that is one there, as "<owner>/<name> <sha> <mount>", its repository, the commit it pins and its path; nothing
# where it moves none, and status 1 where GitHub does not answer for it, as for two at once
pinned() {
	local submodules type pin url mount
	submodules=$(github "repos/$1/git/trees/$2?recursive=1" --jq '.tree[] | select(.type == "commit") | .path') || return 1
	mount=$(grep -xF -- "$3" <<< "$submodules") || return 0
	IFS=$'\t' read -r type pin url <<< "$(github "repos/$1/contents/$mount?ref=$2" --jq '[.type, .sha, .submodule_git_url // ""] | @tsv')"
	[ "$type" = submodule ] || return 1
	url=$(printf '%s' "$url" | sed -E 's#\.git$##; s#/+$##; s#^.*[:/]([^/:]+/[^/:]+)$#\1#')
	case $url in ../*) url=${1%%/*}/${url#../} ;; esac
	printf '%s %s %s\n' "$url" "$pin" "$mount"
}

# the base of each branch the merge <write> names, one a line: that of the JSON of its --input, which gh sends
# as the body, and of every base field, which gh then sends in the query string; nothing where it names none, or
# an --input holds none it can read
bases() {
	local body
	body=$(gh_body "$1" | sed -n 's/^input //p' | tail -n 1 | tr '\037' ' ')
	if [ -n "$body" ]; then
		body=$(jq -r '.base | strings' "$body" 2> /dev/null < /dev/null)
		[ -n "$body" ] || return
		printf '%s\n' "$body"
	fi
	gh_fields "$1" base
}

# the latest message the maintainer typed that names the number <n>, in any transcript Claude Code keeps, and
# each he typed after it in its session, as a JSON array of their time, directory and text; nothing where none
# names it. A message of his is an entry of human origin, of the interactive cli and of no
# sidechain, typed or queued while a turn ran, so no peer's message, no suggestion he accepted and no prompt of a
# claude -p. The lines Claude Code opens and closes a paste with are no text of his, and their ids hold digits
latest() {
	# without -a, grep prints no line past the NULs a crash left in a transcript, and a later message of his
	# there would be missed
	grep -ahF '"kind":"human"' "${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/projects/*/*.jsonl 2> /dev/null |
		jq -Rnc --arg named "(^|[^0-9])$1([^0-9]|\$)" '[inputs | fromjson? |
			select(.entrypoint == "cli" and .isSidechain != true) |
			if .type == "user" and .origin.kind == "human" and (.promptSource | . == "typed" or . == "queued") then
				{at: ((.sentAtMs | if . then . / 1000 | floor | todate else null end) // .timestamp), cwd, text: .message.content, sessionId}
			elif .attachment.type? == "queued_command" and .attachment.origin.kind == "human" then
				{at: .timestamp, cwd, text: .attachment.prompt, sessionId}
			else empty end |
			.text |= (if type == "array" then map(.text? // empty) | join("\n") else . end |
				split("\n") | map(select(test("^</?pasted_content id=\"[0-9a-f]+\">$") | not)) | join("\n")) |
			.at |= .[0:19] + "Z"] | sort_by(.at) | (map(.text | test($named)) | rindex(true)) as $named |
			if $named then .[$named].sessionId as $session | [.[$named:][] | select(.sessionId == $session) | del(.sessionId)]
			else empty end'
}

# the head the branch <branch> of <repo> had at <time> and each one it had since, newest first, by the pushes and
# merges GitHub records of it, failing where it records none that old; not through github, which holds every page
# before it prints the first
heads_since() {
	GH_TOKEN=$token gh api -X GET "repos/$1/activity" -f ref="refs/heads/$2" -f per_page=100 --paginate \
		--jq '.[] | "\(.timestamp) \(.after)"' |
		awk -v since="$3" '{ print $2 } $1 <= since { found = 1; exit } END { exit !found }'
}

# the head <branch> of <repo> had at <time>
head_at() {
	local heads
	heads=$(heads_since "$@") && printf '%s' "${heads##*$'\n'}"
}

# the patch <head> carries over <base> in <repo>, less what a rebase alone moves: the line numbers and, of a text
# file, the names of its blobs
patch_of() {
	local diff
	diff=$(github "repos/$1/compare/$2...$3" -H 'Accept: application/vnd.github.diff') || return 1
	sed -E -e '/^index /{N;/\n(Binary|GIT binary)/!s/^[^\n]*\n//;}' -e 's/^@@ .*/@@/' <<< "$diff"
}

# the bases a pull request was retargeted from, as its timeline records them
retargets='query($owner: String!, $name: String!, $number: Int!) { repository(owner: $owner, name: $name) {
	pullRequest(number: $number) {
		timelineItems(first: 100, itemTypes: [BASE_REF_CHANGED_EVENT, AUTOMATIC_BASE_CHANGE_SUCCEEDED_EVENT]) { nodes {
			... on BaseRefChangedEvent { createdAt was: previousRefName }
			... on AutomaticBaseChangeSucceededEvent { createdAt was: oldBase }
} } } } }'

# whether an approval qualified by <qualifier>, none, <owner>/<name> or the name alone, is of the repository <repo>
of_repo() {
	[[ -z $2 || $1 == "$2" || ( $2 != */* && ${1##*/} == "$2" ) ]]
}

# the patch of the first head <branch> of <source> had after <time> whose patch over <trunk> of <repo> is not
# <patch>, which a rebase alone does not change; fails where no head has one, or GitHub does not answer
first_change() {
	local heads head patch
	heads=$(heads_since "$3" "$4" "$5") || return 1
	# newest first, the last the head it had at <time>
	while read -r head; do
		[ -n "$head" ] || continue
		patch=$(patch_of "$1" "$2" "$head") || return 1
		[ "$patch" = "$6" ] || { printf '%s\n' "$patch"; return; }
	done <<< "$(tac <<< "$heads" | tail -n +2)"
	return 1
}

# reads with order-read.sh, as unapproved calls it, the messages of <said> for an order to merge #<number> of <repo>,
# and sets order, at and cwd from the one that holds it and qualifier from the first, which names the number; prints
# why where none does, and fails
sentence() {
	local ordered line other
	ordered=$(jq -c 'map(.text)' <<< "$said" | bash "$checks/order-read.sh" "$1" "$2") ||
		{ echo "order-read.sh got no answer on his message of $at naming $2"; return 1; }
	[ -n "$ordered" ] ||
		{ echo "his latest message naming $2, of $at, is not \"$2 aprovado\", or \"$2\" under a line \"approved:\", alone or in a list of approvals, one a line, and order-read.sh reads no order to merge #$2 in it or after it"; return 1; }
	read -r line order <<< "$ordered"
	order=" $order"
	# the repository that message names the number of, as a line of a list does, <repo> over another
	qualifier=
	for other in $(grep -oiE "(github\.com/[A-Za-z0-9._-]+/[A-Za-z0-9._-]+/pull/|([A-Za-z0-9._-]+/)?[A-Za-z0-9._-]+#)$2([^0-9]|\$)" <<< "$text" |
		sed -E 's@^github\.com/@@I; s@(/pull/|#).*@@'); do
		qualifier=$other
		! of_repo "$1" "$other" || break
	done
	at=$(jq -r ".[$line].at" <<< "$said") cwd=$(jq -r ".[$line].cwd" <<< "$said")
}

# why no message of the maintainer's approves #<number> of <repo> at <head>, to merge into <trunk>; nothing where
# one does: the latest that names the number, or one he typed after it in that session, <head> carries the patch the
# pull request had when he typed it, and, where <trunk> changed, since a head the pull request had from its opening on
# forked from it, a file <head> changes too, the CI of <head> passed. The latest that names the number is read as a
# list where it holds only approvals: a line of a pull request and aprovado, aprovada or approved, or, below a line of
# one of those words alone, a colon after it or none, a line of a pull request alone. Any other is a sentence, which
# order-read.sh reads with those after it, for an order to merge. Where the order waits for a change, <head> carries
# the patch of the first push after it that changed the patch, whatever that change is, and where it waits for the CI,
# the CI of <head> passed
unapproved() {
	local said at cwd text word re line headed named qualifier order= family other when created closed source branch base approved now heads both
	said=$(latest "$2")
	[ -n "$said" ] || { echo "no message of the maintainer's names #$2"; return; }
	at=$(jq -r '.[0].at' <<< "$said") cwd=$(jq -r '.[0].cwd' <<< "$said") text=$(jq -r '.[0].text' <<< "$said")
	shopt -s nocasematch
	word='(aprovad[oa]|approved)'
	re='^[[:space:]]*((-|\*|•|◦)[[:space:]]+)?(https://github\.com/([A-Za-z0-9._-]+/[A-Za-z0-9._-]+)/pull/'
	re+='|((([A-Za-z0-9._-]+/)?[A-Za-z0-9._-]+)?#)?)([0-9]+)(/changes|/files)?'
	re+="([[:space:]]+(->[[:space:]]*)?${word}[.!]*)?[[:space:]]*\$"
	while read -r line; do
		[ -n "$line" ] || continue
		[[ $line =~ ^${word}:?[[:space:]]*$ ]] && { headed=1; continue; }
		# a line of a pull request with no word on it counts only below a line of the word alone
		[[ $line =~ $re && -n $headed${BASH_REMATCH[10]} ]] || { named=; break; }
		# a list may name #<number> of two repositories, so a line of <repo> stands over one of another
		[ "${BASH_REMATCH[8]}" != "$2" ] || { [ -n "$named" ] && of_repo "$1" "$qualifier"; } ||
			{ named=1 qualifier=${BASH_REMATCH[4]}${BASH_REMATCH[6]}; }
	done <<< "$text"
	[ -n "$named" ] || sentence "$1" "$2" || return
	of_repo "$1" "$qualifier" ||
		{ echo "his approval of $at is of $qualifier#$2"; return; }
	# with no owner named, the number is of the one repository, among those of the checkout he typed it in, that
	# had it open then: the directory the merge runs in is the session's to choose
	if [[ $qualifier != */* ]]; then
		[ -n "$(project_repo "$cwd")" ] ||
			{ echo "$cwd, where he typed it at $at, is no checkout now, so he names it $1#$2 or by its URL"; return; }
		family=$(gh_family "$(jq -nc --arg cwd "$cwd" '{cwd: $cwd}')")
		grep -qixF -- "$1" <<< "$family" ||
			{ echo "the checkout he typed it in at $at, $cwd, reads no $1, so he names it $1#$2 or by its URL"; return; }
		while read -r other; do
			[[ -n $other && $other != "$1" && ( -z $qualifier || ${other##*/} == "$qualifier" ) ]] || continue
			if when=$(github "repos/$other/pulls/$2" --jq '[.created_at, .closed_at // "9999"] | @tsv' 2>&1); then
				read -r created closed <<< "$when"
				[[ $created > $at || $closed < $at ]] ||
					{ echo "$other#$2 was open too at $at, so he names it $1#$2 or by its URL"; return; }
			elif [[ $when != *"HTTP 404"* ]]; then
				echo "the lookup of $other#$2 failed"
				return
			fi
		done <<< "$family"
	fi

	read -r created source branch <<< "$(github "repos/$1/pulls/$2" --jq '[.created_at, .head.repo.full_name, .head.ref] | @tsv')"
	[[ -n $branch && ! $created > $at ]] || { echo "GitHub shows no #$2 open at $at"; return; }
	# its base then is the one the first retarget after names, else the trunk
	base=$(github graphql -F number="$2" -f owner="${1%/*}" -f name="${1#*/}" -f query="$retargets" \
		--jq ".data.repository.pullRequest.timelineItems.nodes | map(select(.createdAt > \"$at\"))[0].was // empty") ||
		{ echo "the lookup of the retargets of #$2 failed"; return; }
	approved=$(patch_of "$1" "$(head_at "$1" "${base:-$4}" "$at")" "$(head_at "$source" "$branch" "$at")") &&
		now=$(patch_of "$1" "$4" "$3") || { echo "GitHub answers no patch of #$2 as it stood at $at"; return; }
	if [[ $order == *" change"* ]]; then
		approved=$(first_change "$1" "$4" "$source" "$branch" "$at" "$approved") ||
			{ echo "he ordered #$2 merged after a change, at $at, and GitHub shows no push since that changes its patch"; return; }
	fi
	[ "$approved" = "$now" ] || { echo "its head, ${3:0:9}, does not carry the patch it had when he approved it, at $at"; return; }
	# he may have approved <head> after it moved onto a <trunk> that changed its files too, which only its CI tests
	passed "$1" "$2" "$3" && return
	[[ $order != *" ci"* ]] || { echo "he ordered #$2 merged once its CI passed, at $at, and that of ${3:0:9} has not"; return; }
	heads=$(heads_since "$source" "$branch" "$created") && both=$(both_changed "$1" "$4" "$3" "$heads") ||
		{ echo "the lookup of the files $4 changed since #$2 opened failed, or one side lists 300, the most GitHub lists, and the CI of ${3:0:9} has not passed"; return; }
	[ -z "$both" ] ||
		echo "$4 changed since #$2 opened files it changes too, $both, and the CI of ${3:0:9} has not passed"
}

# the specs of the list on stdin, a Lua file that returns a list of tables of data: a line of the fields of each,
# the names of its include aside, and one of that line and each name. Fails on any other text, comments aside,
# since the build runs a list it reads
spec_rows() {
	awk '{ text = text $0 "\n" }
	function expect(word) { if (token[i++] != word) exit 1 }
	# past the comma after an element of a table, which the last may leave out
	function separated() { if (token[i] == ",") i++; else if (token[i] != "}") exit 1 }
	END {
		while (text != "") {
			# a long comment ends at its bracket, any other at a \r too, past which Lua reads code
			if (match(text, /^--\[=*\[/)) {
				end = "]" substr(text, 4, RLENGTH - 4) "]"
				at = index(substr(text, RLENGTH + 1), end)
				if (!at) exit 1
				text = substr(text, RLENGTH + at + length(end))
			} else if (match(text, /^(--[^\n\r]*|[ \t\n\r\f\v]+)/))
				text = substr(text, RLENGTH + 1)
			else if (match(text, /^("([^"\\\n\r]|\\[^\n\r])*"|\047([^\047\\\n\r]|\\[^\n\r])*\047|[A-Za-z0-9_]+|[{}=,])/)) {
				token[++n] = substr(text, 1, RLENGTH)
				text = substr(text, RLENGTH + 1)
			} else
				exit 1
		}
		i = 1
		expect("return")
		expect("{")
		while (token[i] == "{") {
			i++
			spec = ""
			names = 0
			while (token[i + 1] == "=") {
				key = token[i]
				value = token[i + 2]
				i += 3
				if (value == "{") {
					while (token[i] ~ /^["\047]/) {
						if (key == "include") name[++names] = token[i]
						else value = value token[i] ","
						i++
						separated()
					}
					expect("}")
				}
				spec = spec key "=" value " "
				separated()
			}
			expect("}")
			separated()
			print spec
			for (j = 1; j <= names; j++) print spec name[j]
		}
		expect("}")
		if (i <= n) exit 1
	}'
}

# the rows of the list <path> the repository <repo> holds at <ref>, nothing where it holds none; fails where GitHub
# truncates the tree or <path> is no regular file. Read through the tree and the blob, and not as the raw file: gh
# rewrites each control character of a raw answer in caret notation, and so the text \u001d a file spells out, and
# GitHub answers a symbolic link with the file it points at
rows_at() {
	local blob
	blob=$(LIST=$2 github "repos/$1/git/trees/$3?recursive=1" --jq 'if .truncated then error("truncated") else .tree[] |
		select(.path == env.LIST) | if .mode[:3] == "100" then .sha else error("no regular file") end end') || return 1
	[ -n "$blob" ] || return 0
	blob=$(github "repos/$1/git/blobs/$blob" --jq .content) || return 1
	base64 -d <<< "$blob" | spec_rows
}

# whether the list <path> of the repository <repo> holds at <head> every spec, and every name of one, it holds at <base>
kept() {
	local old new
	old=$(rows_at "$1" "$2" "$3") && new=$(rows_at "$1" "$2" "$4") &&
		{ [ -z "$old" ] || ! grep -qvxF -f <(printf '%s\n' "$new") <<< "$old"; }
}

# whether the whole command is the one tools/write.sh merge runs over the head judged of the pull request
routed() {
	[ "$(command_text "$input")" = "gh api -X PUT repos/$repo/pulls/$number/merge -f merge_method=rebase -f sha=$head" ]
}

# a branch merge writes its base with no pull request, so one on the trunk is refused as a merge is, and one whose
# base the guard cannot read with it: a $ or a backtick anywhere in the call, whose word the shell may write as
# the base, a base gh fills or reads from a file, or none at all; so is one whose repository gh fills
while IFS= read -r merge; do
	[ -n "$merge" ] || continue
	# --cwd= is the directory a cd named, as gh_commands ends the call, and no word of it
	case ${merge% --cwd=*} in
	*'$'*|*'`'*) refuse "a branch merge with a \$ or a backtick, whose word the shell may write as its base" ;;
	esac
	repo=$(gh_repo "$merge")
	case $repo in
	*[{:]*) refuse "a branch merge whose repository gh fills, from a GH_REPO, a GIT_DIR or a directory the guard does not read" ;;
	esac
	trunk=$(github "repos/$repo" --jq .default_branch)
	[ -n "$trunk" ] || refuse "the lookup of the default branch of $repo failed"
	named=$(bases "$merge")
	[ -n "$named" ] || refuse "a branch merge that names no base the guard reads"
	while IFS= read -r base; do
		case $base in
		@*|*[{:*?[~]*|*"$US"*) refuse "the base $base of a branch merge is not one the guard reads" ;;
		esac
		name=${base#refs/}
		[ "${name#heads/}" != "$trunk" ] || refuse "a branch merge into $trunk writes the trunk with no pull request"
	done <<< "$named"
done <<< "$branches"
[ -n "$merges" ] || exit 0

checks=$(cd "$(dirname "$0")" && pwd)

judged=
while IFS= read -r merge; do
	why=
	repo=$(merged_into "$merge") ||
		refuse "a merge that names no repository, in a command that sets GH_REPO or GIT_DIR or in a directory GitHub answers no repository for: name it with -R or in the endpoint"
	number=$(gh_number "$merge")
	read -r state base author head <<< "$(github "repos/$repo/pulls/$number" --jq '[.state, .base.ref, .user.login, .head.sha] | @tsv')"
	[ -n "$head" ] || refuse "the lookup of #$number failed"
	declared=$(GH_TOKEN=$token gh_declared "$repo") || refuse "the lookup of the harness.conf $repo declares by failed"
	if [ "$(project_value newfiles <<< "$declared")" = yes ]; then
		added=$(GH_TOKEN=$token gh_added "$repo" "$number") || refuse "the lookup of the files #$number adds failed"
		[ -z "$added" ] || GH_TOKEN=$token gh_reviewed "$repo" "$head" new-files ||
			refuse "#$number adds $(echo $(cut -d' ' -f2- <<< "$added")), and its head, ${head:0:9}, carries no new-files status, which tools/write.sh new-files $repo $number <token file> sets once a reader passed each file"
	fi
	# the merge of a project that replaces the convention, into a repository that replaces it too, is its own
	# rule's past the status above
	[ -z "$replacing" ] || ! project_value replaces <<< "$declared" | project_replaced merge || continue
	# each merge of a command is judged before any runs, on a default branch those before it have yet to change
	[ -z "$judged" ] || refuse "#$number merges after #$judged in one command, judged on a default branch #$judged has yet to change: merge one pull request a command"
	judged=$number

	if [ "$(printf '%s' "$merge" | awk '{ print $2 }')" = pr ]; then
		printf '%s\n' "$merge" | grep -Eq -- ' (--rebase|-r)( |$)'
	else
		printf '%s\n' "$merge" | grep -Eq -- ' merge_method=rebase( |$)'
	fi || refuse "a pull request merges by rebase, as the maintainer's do and the merged skill reads them"
	trunk=$(github "repos/$repo" --jq .default_branch)
	[ "$state" = open ] && [ -n "$trunk" ] && [ "$base" = "$trunk" ] || refuse "#$number is not open on the default branch, ${trunk:-whose lookup failed}"
	login=$(github user --jq .login)
	subjects=$(github "repos/$repo/pulls/$number/commits?per_page=100" --paginate --jq '.[].commit.message | split("\n")[0]')
	[ -n "$subjects" ] || refuse "the lookup of the commits of #$number failed"
	! printf '%s\n' "$subjects" | grep -qE '^(fixup|amend|squash)! ' ||
		refuse "#$number carries a fixup!, amend! or squash! commit, which folds before the merge"
	# two changes of one file, each passing on its own, may fail together
	both=$(both_changed "$repo" "$trunk" "$head") || refuse "the lookup of the files #$number and $trunk changed failed, or one side lists 300, the most GitHub lists, which a branch moved onto $trunk clears"
	[ -z "$both" ] ||
		refuse "$trunk changed since #$number forked from it files it changes too, $both: move the branch onto $trunk and wait for its CI"

	# his approval stands for the paths, the review and the CI, on the one command that names the head judged, so a
	# push before gh merges fails it
	why=$(unapproved "$repo" "$number" "$head" "$trunk")
	if [ -z "$why" ]; then
		routed && continue
		why="he approved it, which merges as tools/write.sh merge $repo $number $head <token file> alone"
	fi

	if [ "$author" = "$login" ] && gh_judged "$repo" "$declared" && { gh_harness "$repo" || labelled "$repo" "$number"; }; then
		[ -n "$(naming "$repo" "$number" "$login" "$head")" ] ||
			refuse "no comment of the posting account on #$number names its head, ${head:0:9}, the evaluation it merges on"
		continue
	fi

	paths=$(github "repos/$repo/pulls/$number/files?per_page=100" --paginate --jq '.[] | .filename, .previous_filename // empty')
	[ -n "$paths" ] || refuse "the lookup of the files of #$number failed"
	moved=$(pinned "$repo" "$head" "$paths") || refuse "the lookup of the submodule #$number moves failed, or it moves two"
	read -r upstream pin mount <<< "$moved"
	# a pull request of the harness's own repository is the harness whole, and so is a mount of it that another moves,
	# whose other paths are read from no checkout, since they are its repository's and not the session's
	outside=
	if ! gh_harness "$repo"; then
		outside=$(printf '%s\n' "$paths" | (cd / && bash "$checks/harness-mixed.sh" --outside))
		! gh_harness "$upstream" || outside=$(grep -vxF -- "$mount" <<< "$outside")
		other=$(grep -vE "$tested" <<< "$outside")
		lists=$(project_value specs <<< "$declared")
		if [ -n "$lists" ] && grep -qE -- "$lists" <<< "$other"; then
			fork=$(github "repos/$repo/compare/$base...$head" --jq .merge_base_commit.sha) && [ -n "$fork" ] ||
				refuse "the lookup of the merge base of #$number failed"
			other=$(while IFS= read -r path; do
				[[ $path =~ $lists ]] && kept "$repo" "$path" "$fork" "$head" < /dev/null || printf '%s\n' "$path"
			done <<< "$other")
		fi
		[ -z "$other" ] || refuse "#$number changes what is neither the harness, a test, documentation nor an addition of specs: $(echo $other)"
	fi
	# another account's merges on tests, documentation and added specs alone, by the whole text of the command
	# that names the head judged: its author may push before gh merges, and among the words of another command a
	# sha= may be a header or a subject, or one that a second, or a word xargs appends, writes over
	if [ "$author" != "$login" ]; then
		[ "$outside" = "$paths" ] ||
			refuse "#$number, which another account opened, changes the harness: $(echo $(grep -vxF -- "$outside" <<< "$paths"))"
		routed ||
			refuse "the author of #$number, another account, may push before the merge, so it merges as tools/write.sh merge $repo $number $head <token file> alone"
	fi

	if [ -n "$pin" ]; then
		unpinned=$(unheld "$upstream" "$pin" "#$number")
		[ -z "$unpinned" ] || refuse "$unpinned"
	fi
	# with no review of the head on record, only the harness alone merges, on a proof or as a bump its pin's review
	# covers, the mount and what its scripts write, and in a judged repository only the labelled one above
	if ! GH_TOKEN=$token gh_reviewed "$repo" "$head"; then
		unreviewed="the head of #$number, ${head:0:9}, carries no agent-review status"
		[ -z "$outside" ] || refuse "$unreviewed, which a pull request that changes a test, documentation or a list of specs merges on"
		! gh_judged "$repo" "$declared" || refuse "$unreviewed, and one of $repo, which is judged, merges without it only where it is labelled harness"
		uncompared=
		{ [ -n "$pin" ] && uncompared=$(written "$repo" "$head" "$paths" "$base" "$mount" "$upstream" "$pin"); } ||
			GH_TOKEN=$token gh_proved "$repo" "$number" "$login" "$head" || {
			[ -z "$uncompared" ] ||
				refuse "the guard cannot compare what #$number changes with what ${pin:0:9}, which it pins, writes: $uncompared"
			refuse "$unreviewed, nor a proof that names it"
		}
	fi
	passed "$repo" "$number" "$head" ||
		refuse "the CI of ${head:0:9} has not passed, nor a local gate $repo declares in a comment that names that head"
done <<< "$merges"

exit 0

