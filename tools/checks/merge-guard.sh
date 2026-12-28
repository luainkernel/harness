#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: the session merges a pull request without the maintainer only when it is open
# on the repository's default branch, every file of it, under its old name too, is the harness, a test
# or documentation, as the merged skill says which those are, its head carries the agent-review status,
# it passed every workflow run, and none of its commits waits for a squash, which the Checks run warns
# of without failing (CONVENTIONS.md, "Patches and commits"). One another account opened changes no file
# of the harness, and merges as the one command tools/write.sh merge runs, which names the head judged,
# since its author may push before gh merges. With no such status, one of the posting account's that
# changes the harness alone merges on a comment of that account that names the head, where it changes no
# file gh_proved names, but as a port or a fix with its cases. What a repository asks beyond this, it
# declares in the .agents/harness.conf of its default branch, or in the one its workspace holds for it,
# which GitHub answers (gh_declared), never in the pull request's head, and a lookup GitHub does not answer
# refuses. What the tools key there names is the repository's own code and not the harness.
# A repository whose CI runs no job, which declares a gate key, passes where its head has no
# workflow run on a comment of the posting account that names the head and holds a line the key matches, the
# one its local gate prints on a pass, which counts for the head it names alone where it names one,
# as one of the harness's own repository does with no key on the line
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
# are what the scripts of the pinned commit write over the project, the settings over those of the
# base; a bump that changes them otherwise, or another file, wants its head's too, as any pull request.
# A pull request of the harness's own repository, by the name its checkout's origin gives, is the
# harness whole. A repository whose harness.conf says newfiles=yes merges a pull request that adds a file under
# tools/, .claude/hooks/ or .agents/ (gh_added) only where its head carries the new-files status, which
# tools/write.sh new-files sets, the judged and the replaced merges below among them. One whose harness.conf sets the
# packet key merges a pull request of code, one that changes or removes a file its code key names, only where a comment
# of the posting account opens as the proof packet of its head (tools/proof-packet.sh): the guard reads that opening
# and not the parts below it. A merge into it names the head the guard read, since a push may come before GitHub
# merges, and --auto is refused. The repository the merge names decides it, and never the one the session runs in, so a
# session of a project that asks for the packet merges into another without one. MERGE_OK=1 does not lift it, nor
# does a replaced convention. It holds a merge that names its repository, by the GH_REPO or GIT_DIR it runs under too,
# and its pull request, by gh pr merge or by the endpoint: a marked one passes where GitHub answers no harness.conf for
# the repository, or the guard cannot read which it is, as does a marked merge in another spelling. This blocks
# (exit 2) a gh write that merges a pull request other than by rebase, or one that GitHub, asked with
# the credential the command carries, does not answer is such a pull request. It blocks too a branch merge, a gh
# api write of repos/<owner>/<name>/merges, which writes its base with no pull request, where the base is the
# default branch GitHub answers or one the guard cannot read, or where gh fills the repository. Those two spellings,
# gh pr merge and the REST endpoints named with their repository, are the ones it judges, with no query string and
# no --auto, and it blocks every other it knows of a merge: a write to another endpoint or gh command that names
# one (merging, gh_merge), and a GraphQL call of a mutation that merges, or that queues or schedules a merge. Each
# runs under MERGE_OK=1, an assignment before it (marked, commands.sh), set when the maintainer ordered that merge
# in his own words; silent (exit 0) on everything else, and, in a project that replaces the merge convention
# (project.sh), on a write into a repository that declares it replaces it too, but for a GraphQL call, which names
# no repository, and one into a repository that says newfiles=yes or sets the packet key, where a pull request merge is
# judged for its new-files status and its packet alone and a branch merge and any other spelling as where the convention
# is kept. Reads the command field of the raw hook input through commands.sh, as stacked-guard.sh does.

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
# the option of gh pr merge that merges later
later=' --auto(=(1|t|T|true|True|TRUE))?( |$)'
# the tests and documentation a pull request may change beside the harness (the merged skill, section 0)
tested='^(tests|doc)/|^[^/]+\.md$'

# the commands the hook input <input> runs with no marker: one it lifts is no merge to judge
unmarked() {
	marked MERGE_OK '' "$1" list
}
# the commands the hook input <input> runs under the GH_REPO $variable, none where it is empty, marked or not, read as
# unmarked reads them; with no $variable set, the values of GH_REPO they run under instead, a line each
unlifted() {
	assigned "$1" | LC_ALL=C named=${variable+yes} variable=${variable-} awk '{
		match($0, /^([A-Za-z_][A-Za-z_0-9]*=[^ ]* )*/)
		value = " " substr($0, 1, RLENGTH)
		if (!sub(/.* GH_REPO=/, "", value))
			value = ""
		sub(/ .*/, "", value)
		if (ENVIRON["named"] == "")
			print value
		else if (value == ENVIRON["variable"])
			print substr($0, RLENGTH + 1)
	}'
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
# the values the hook input <input> gives GH_REPO for the commands after it, by an export or an assignment alone, a
# line each
exported() {
	assigned "$1" | LC_ALL=C awk '{
		line = $0
		sub(/^([A-Za-z_][A-Za-z_0-9]*=[^ ]*( |$))*/, "", line)
		if (line == "" || line ~ /^(export|declare|typeset|readonly|local)( |$)/)
			for (i = 1; i <= NF; i++)
				if (sub(/^GH_REPO=/, "", $i))
					print $i
	}'
}
# the merges of a pull request, marked or not, whose number a variable may hold, each after the GH_REPO it runs under
# and a tab; one that leads with none is a line for none and one for each value exported, which may reach it or not
every=$(
	unlifted "$input" | sort -u | while IFS= read -r variable; do
		gh_writes "$(QUERIED=1 gh_commands "$input" unlifted)" 'pr merge' '^repos/[^/ ]+/[^/ ]+/pulls/[^/ ]+/merge$' |
			while IFS= read -r merge; do
				[ -n "$merge" ] || continue
				printf '%s\t%s\n' "$variable" "$merge"
				[ -n "$variable" ] || exported "$input" | while IFS= read -r value; do printf '%s\t%s\n' "$value" "$merge"; done
			done
	done
)
[ -n "$every$merges$branches$others" ] || exit 0

token=$(gh_token "$input")
# gh prints the body of an error where the answer would be, so an answer is printed only where gh
# succeeded, and the error it prints on stderr says why one failed
github() {
	local answer
	answer=$(GH_TOKEN=$token gh api "$@") && printf '%s' "$answer"
}

# the repository GitHub answers gh in the directory the write <write> runs in, which a cd before it moves
checkout_repo() {
	(cd "$(gh_cwd "$input" "$1")" && github 'repos/{owner}/{repo}' --jq .full_name)
}

# the repositories of the directories the command gives GIT_DIR, which gh takes the repository of the write <write> from
# where one reaches it, a line each; nothing for one GitHub answers no repository for
git_dir_repos() {
	assigned "$input" | LC_ALL=C grep -oE '(^| )GIT_DIR=[^ ]+' | sort -u | while IFS= read -r dir; do
		dir=$(tr '\037' ' ' <<< "${dir#*GIT_DIR=}")
		(cd "$(gh_cwd "$input" "$1")" && GIT_DIR=$dir github 'repos/{owner}/{repo}' --jq .full_name && echo)
	done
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

# the pull request the merge <merge> names, as it spells it, a number, a URL or a branch: the one of the endpoint, or
# the first word of gh pr merge that no option takes
merged_pull() {
	awk "$GH_VALUED"'
	{
		n = split($0, W, " ")
		if (W[2] == "api") {
			split(W[3], endpoint, "/")
			print endpoint[5]
			exit
		}
		for (i = 4; i <= n && W[i] !~ /^--cwd=/; i++)
			if (W[i] !~ /^-/) {
				print W[i]
				exit
			} else if (valued(1, W[i]))
				i++
	}' <<< "$1"
}

# the repository the merge <merge>, which runs under the GH_REPO <variable>, goes into, as gh takes it: the one the merge
# names, else that of the variable, else the checkout's, which also fill a placeholder beside a name the merge spells out
merged_under() {
	local repo filled owner name
	repo=$(gh_repo "$1")
	case $repo in
	''|*[{:]*)
		if [ -n "$2" ]; then filled=$(gh_repo "gh pr merge -R $2"); else filled=$(checkout_repo "$1"); fi
		owner=${repo%%/*} name=${repo#*/}
		case $owner in ''|'{owner}'|:owner) owner=${filled%%/*} ;; esac
		case $name in ''|'{repo}'|:repo) name=${filled#*/} ;; esac
		repo=${filled:+$owner/$name} ;;
	esac
	printf '%s\n' "$repo"
}

# whether the merge <merge> names the commit <sha>, whole, so that GitHub refuses it at any other head
names_head() {
	local named=
	if [[ $1 =~ ^[^\ ]+\ pr\  ]]; then
		named=$(gh_option "$1" --match-head-commit)
	elif ! grep -qE ' --input[= ]' <<< "$1"; then # beside an --input, gh sends the fields in the query string
		named=$(gh_fields "$1" sha | sort -u)
	fi
	[ "$named" = "$2" ]
}

# the submodules the commit <sha> of the repository <repo> holds, a path a line, those the jq filter <filter> keeps
submodules() {
	github "repos/$1/git/trees/$2?recursive=1" --jq ".tree[] | select(.type == \"commit\") | .path${3:+ | $3}"
}

# the paths of the pull request <number> of the repository <repo>, whose head is <head>, that are code by the keys of
# its harness.conf, $declared, a removed file and the old name of a moved one among them, a line each; status 1 where
# GitHub does not answer or may list a part of the files
coded() {
	# a name is bytes, and in a UTF-8 locale the . of a key matches none that is not UTF-8
	local LC_ALL=C code generated vendored tests paths path modules
	code=$(project_value code <<< "$declared") generated=$(project_value generated <<< "$declared")
	vendored=$(project_value vendored <<< "$declared") tests=$(project_value tests <<< "$declared")
	paths=$(github "repos/$1/pulls/$2/files?per_page=100" --paginate \
		--jq '.[] | [.filename, .previous_filename // empty | gsub("[\n\t]"; "?")] | join("\t")') &&
		[ -n "$paths" ] && [ "$(wc -l <<< "$paths")" -lt "$LISTED_FILES" ] || return 1
	paths=$(tr '\t' '\n' <<< "$paths" |
		while IFS= read -r path; do ! project_counts "$path" || printf '%s\n' "$path"; done)
	[ -n "$paths" ] || return 0
	# a path that holds a newline would read as two, and one that holds a ? as a file whose newline is printed so
	modules=$(submodules "$1" "$3" 'select(test("[\n?]") | not)') || return 1
	grep -vxF -- "$modules" <<< "$paths" || [ $? -eq 1 ]
}

# whether a comment of the account <login> on the pull request <number> of the repository <repo> opens as the packet
# of <head>; status 2 where GitHub does not answer
packed() {
	local opening held
	opening=$(packet_opening "$4" | jq -Rs .)
	held=$(github "repos/$1/issues/$2/comments?per_page=100" --paginate --jq ".[] | select(.user.login == \"$3\") |
		.body | gsub(\"\\r\"; \"\") | select(startswith($opening)) | \"held\"") || return 2
	[ -n "$held" ]
}

unproved() {
	echo "merge-guard: $1. The packet key of the .agents/harness.conf of $repo asks for it, and MERGE_OK=1 does not lift it." >&2
	exit 2
}

# a merge that leads with no GH_REPO is judged in the repository of each GIT_DIR of the command too
every+=$(
	while IFS= read -r merge; do
		[ "${merge%%$'\t'*}" = "" ] && [ -n "$merge" ] || continue
		git_dir_repos "${merge#*$'\t'}" 2> /dev/null | while IFS= read -r repo; do printf '\n%s\t%s' "$repo" "${merge#*$'\t'}"; done
	done <<< "$every"
)

# before the replaced convention and the marker are read, since the repository merged into decides over both
while IFS= read -r merge; do
	[ -n "$merge" ] || continue
	variable=${merge%%$'\t'*} merge=${merge#*$'\t'}
	number=$(merged_pull "$merge")
	if [[ $number =~ ^https?://[^/]+/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)/pull/([^/?#]*) ]]; then
		repo=${BASH_REMATCH[1]} number=${BASH_REMATCH[2]}
	else
		repo=$(merged_under "$merge" "$variable" 2> /dev/null)
		[ -n "$repo" ] || continue
	fi
	declared=$(GH_TOKEN=$token gh_declared "$repo" 2> /dev/null) || continue
	[ -n "$(project_value packet <<< "$declared")" ] || continue
	fault=$(packet_fault "$declared")
	[ -z "$fault" ] || unproved "no proof packet can be read, since that file $fault"
	[[ $number =~ ^[0-9]+$ ]] ||
		unproved "a merge into $repo names no pull request by its number, ${number:-none}, so the guard cannot read its proof packet: name it by its number"
	! grep -qE "$later" <<< "$merge" ||
		unproved "--auto merges #$number of $repo later, at whatever head the branch holds then, and a proof packet proves one head"
	head=$(github "repos/$repo/pulls/$number" --jq .head.sha)
	[[ $head =~ ^[0-9a-f]{40}$ ]] || unproved "the lookup of the head of #$number of $repo, for its proof packet, failed"
	names_head "$merge" "$head" ||
		unproved "the merge of #$number of $repo does not name the head the guard read, so it merges what a push puts there first, with no proof packet: name it, --match-head-commit $head, or -f sha=$head at the endpoint"
	paths=$(coded "$repo" "$number" "$head") ||
		unproved "the lookup of the files of #$number of $repo, for its proof packet, failed, or lists $LISTED_FILES, past which GitHub lists none"
	[ -n "$paths" ] || continue
	login=$(github user --jq .login) || unproved "the lookup of the posting account, for the proof packet of #$number of $repo, failed"
	packed "$repo" "$number" "$login" "$head"
	case $? in
	0) ;;
	1) unproved "#$number of $repo changes code, ${paths%%$'\n'*}, and no comment of the posting account opens as the proof packet of its head, ${head:0:9}: bash tools/proof-packet.sh $repo $number <parts file> prints it, and the session posts it as a comment" ;;
	*) unproved "the lookup of the comments of #$number of $repo, for its proof packet, failed" ;;
	esac
done <<< "$every"
[ -n "$merges$branches$others" ] || exit 0

# of the writes <writes>, a line each, those a session whose project replaces the merge convention is judged on:
# into a repository that keeps it on its default branch, or that GitHub does not answer for, so a head that adds
# the key to a checkout lifts nothing, one into a repository that says newfiles=yes or sets the packet key, and each
# GraphQL call, whose IDs may be another repository's
unreplaced() {
	local write repo declared
	while IFS= read -r write; do
		[ -n "$write" ] || continue
		! grep -qE '^([^ ]*/)?gh api (.* )?([^ ]*/)?graphql( |$)' <<< "$write" &&
			repo=$(merged_into "$write") && declared=$(GH_TOKEN=$token gh_declared "$repo") &&
			project_value replaces <<< "$declared" | project_replaced merge &&
			[ "$(project_value newfiles <<< "$declared")" != yes ] && [ -z "$(project_value packet <<< "$declared")" ] ||
			printf '%s\n' "$write"
	done <<< "$1"
}
if [ -n "$replacing" ]; then
	merges=$(unreplaced "$merges") branches=$(unreplaced "$branches") others=$(unreplaced "$others")
	[ -n "$merges$branches$others" ] || exit 0
fi

refuse() {
	echo "merge-guard: $1. The session merges only a pull request of the harness, tests and documentation that review.js passed, or a harness one on its proof (CONVENTIONS.md, \"Patches and commits\"); one the maintainer ordered merged in his own words takes MERGE_OK=1 as a prefix of the merge." >&2
	exit 2
}

[ -z "$others" ] || refuse "a merge, or one queued or scheduled, in a spelling the guard does not judge, or a GraphQL query it cannot read from stdin, $(grep -m 1 . <<< "${others//$US/ }" | cut -c 1-120): merge a pull request with gh pr merge --rebase or gh api -X PUT repos/<owner>/<name>/pulls/<N>/merge -f merge_method=rebase, and hand a query to gh api graphql in a field or a file"
! grep -qE '^[^ ]+ api [^ ]+ \?' <<< "$merges"$'\n'"$branches" || refuse "a merge endpoint with a query string, whose base or method GitHub may read in place of the fields: pass them as fields"
! grep -qE "$later" <<< "$merges" || refuse "--auto merges later, at whatever head the branch holds then, which no guard judges"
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
# <repo> on a line of $HARNESS_LOCAL_GATES in another. A line that names a head, from the match on or, where that
# names none, before it, counts for that head alone. A gate key of none asks for no comment
gated() {
	local gate line passed of
	gate=$(project_value gate <<< "$declared")
	[ "$gate" != none ] || return 0
	[ -n "$gate" ] || [ "${1,,}" != "$(project_repo "$(harness_root)" | tr '[:upper:]' '[:lower:]')" ] ||
		gate="^local-gate: passed at $4: cases ([0-9]+) of \\1\$"
	[ -n "$gate" ] || gate=$(printf '%s\n' "$HARNESS_LOCAL_GATES" | awk -v repo="$1" '
		NF > 1 && tolower($1) == tolower(repo) { sub(/^[^ \t]+[ \t]+/, ""); print; exit }')
	[ -n "$gate" ] || return
	while IFS= read -r line; do
		[[ $line =~ $gate ]] || continue
		passed=${BASH_REMATCH[0]}${line#*"${BASH_REMATCH[0]}"}
		project_names "$4" "$passed"
		of=$?
		[ $of -ne 2 ] || { project_names "$4" "$line"; of=$?; }
		[ $of -eq 1 ] || return 0
	done <<< "$(naming "$@")"
	return 1
}

# whether the pull request <number> of the repository <repo> carries the label harness
labelled() {
	github "repos/$1/issues/$2/labels" --jq '.[].name' | grep -qx harness
}

# whether the files <paths> of the pull request <repo> opens at <head> are the submodule <mount> alone, or beside it
# those the scripts of a mount write over a project, its .claude/settings.json and its CLAUDE.md, each what settings.sh
# and claude-md.sh of the commit <pin> of <upstream>, which sits at <mount>, write in the project's tree at <head>,
# the settings over those the branch <base> holds; read from the tarballs of both commits, which GitHub answers with
# no checkout of the session's. It runs those scripts, so the pin is held first
written() {
	local tree base status
	[ "$3" != "$5" ] || return 0
	! grep -qvxF -e "$5" -e .claude/settings.json -e CLAUDE.md <<< "$3" || return 1
	tree=$(mktemp -d) || return 1
	base=$(github "repos/$1/contents/.claude/settings.json?ref=$4" -H 'Accept: application/vnd.github.raw+json')
	GH_TOKEN=$token gh api "repos/$1/tarball/$2" | tar -xz -C "$tree" --strip-components=1 &&
	mkdir -p "$tree/$5" && GH_TOKEN=$token gh api "repos/$6/tarball/$7" | tar -xz -C "$tree/$5" --strip-components=1 &&
	(
		cd "$tree" && git init -q || exit 1
		if grep -qxF .claude/settings.json <<< "$3"; then
			[ -n "$base" ] && printf '%s\n' "$base" > written.json &&
				bash "$5/tools/settings.sh" written.json "$5" > /dev/null &&
				[ "$(jq -S . .claude/settings.json)" = "$(jq -S . written.json)" ] || exit 1
		fi
		! grep -qxF CLAUDE.md <<< "$3" ||
			{ bash "$5/tools/claude-md.sh" written.md "$5" > /dev/null && cmp -s CLAUDE.md written.md; } || exit 1
	)
	status=$?
	rm -rf "$tree"
	return $status
}

# the submodule the pull request of the repository <repo> whose head is <head> moves, the one of its files, <paths>,
# that is one there, as "<owner>/<name> <sha> <mount>", its repository, the commit it pins and its path; nothing
# where it moves none, and status 1 where GitHub does not answer for it, as for two at once
pinned() {
	local modules type pin url mount
	modules=$(submodules "$1" "$2") || return 1
	mount=$(grep -xF -- "$3" <<< "$modules") || return 0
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

while IFS= read -r merge; do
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
	# whose other paths are read by the tools key it declares, and by where the session's project mounts the harness
	# where it is that project
	outside=
	if ! gh_harness "$repo"; then
		tools=$(project_value tools <<< "$declared") sits=
		project_regex "$tools" || refuse "the tools key of the harness.conf $repo declares by is no extended regex: $tools"
		[ "${repo,,}" != "$(project_repo "$(project_root)" | tr '[:upper:]' '[:lower:]')" ] || sits=$(project_mount)
		outside=$(printf '%s\n' "$paths" | bash "$checks/harness-mixed.sh" --outside "$tools" "$sits")
		! gh_harness "$upstream" || outside=$(grep -vxF -- "$mount" <<< "$outside")
		other=$(grep -vE "$tested" <<< "$outside")
		[ -z "$other" ] || refuse "#$number changes what is neither the harness, a test nor documentation: $(echo $other)"
	fi
	# another account's merges on tests and documentation alone, by the whole text of the command that names the head
	# judged: its author may push before gh merges, and among the words of another command a sha= may be a header or
	# a subject, or one that a second, or a word xargs appends, writes over
	if [ "$author" != "$login" ]; then
		[ "$outside" = "$paths" ] ||
			refuse "#$number, which another account opened, changes the harness: $(echo $(grep -vxF -- "$outside" <<< "$paths"))"
		[ "$(command_text "$input")" = "gh api -X PUT repos/$repo/pulls/$number/merge -f merge_method=rebase -f sha=$head" ] ||
			refuse "the author of #$number, another account, may push before the merge, so it merges as tools/write.sh merge $repo $number $head <token file> alone"
	fi

	if [ -n "$pin" ]; then
		GH_TOKEN=$token gh_ontrunk "$upstream" "$pin" || refuse "${pin:0:9}, which #$number pins, is not on the trunk of $upstream"
		tagged "$upstream" "$pin" || refuse "${pin:0:9}, which #$number pins, is no release tag of $upstream"
		GH_TOKEN=$token gh_reviewed "$upstream" "$pin" || refuse "${pin:0:9}, which #$number pins, carries no agent-review status"
		GH_TOKEN=$token gh_passed "$upstream" "$pin" ||
			{ [ $? -eq 2 ] && held=$(GH_TOKEN=$token gh_declared "$upstream") && GH_TOKEN=$token gh_gated "$upstream" "$pin" "$held"; } ||
			refuse "the CI of ${pin:0:9}, which #$number pins, has not passed, nor does a comment on it hold the line of a local gate $upstream declares"
	fi
	# with no review of the head on record, only the harness alone merges, on a proof or as a bump its pin's review
	# covers, the mount and what its scripts write, and in a judged repository only the labelled one above
	if ! GH_TOKEN=$token gh_reviewed "$repo" "$head"; then
		unreviewed="the head of #$number, ${head:0:9}, carries no agent-review status"
		[ -z "$outside" ] || refuse "$unreviewed, which a pull request that changes a test or documentation merges on"
		! gh_judged "$repo" "$declared" || refuse "$unreviewed, and one of $repo, which is judged, merges without it only where it is labelled harness"
		{ [ -n "$pin" ] && written "$repo" "$head" "$paths" "$base" "$mount" "$upstream" "$pin"; } ||
			GH_TOKEN=$token gh_proved "$repo" "$number" "$login" "$head" || refuse "$unreviewed, nor a proof that names it"
	fi
	GH_TOKEN=$token gh_passed "$repo" "$head" || { [ $? -eq 2 ] && gated "$repo" "$number" "$login" "$head"; } ||
		refuse "the CI of ${head:0:9} has not passed, nor a local gate $repo declares in a comment that names that head"
done <<< "$merges"

exit 0

