#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: a pull request body is posted only when pr-body.sh passes on
# it, an issue body only when untraced.sh does, since the paragraphs and the Closes
# line are a pull request's, and a release's notes only when release-body.sh does, since
# they run as long as the release. This blocks (exit 2) a gh write to pulls, issues or
# releases whose body, a file named by -F body=@, --body-file, --notes-file, -F or
# --input, the check fails on,
# printing the findings; silent (exit 0) on everything else. It also blocks a body of white
# space alone, from the file or the JSON, which GitHub takes in place of the body an edit
# finds there; a write to GitHub whose text no guard reads, curl's, a GraphQL mutation's,
# the issue import API's, the title or the body gh project gives a draft issue of a board,
# gh pr revert the pull request it opens,
# a subject or a body a merge gives, in a repository that keeps the merge convention, since a rebase merge
# writes neither,
# and a body or a title gh api sends, as a field or in the JSON of --input, to an endpoint
# where no guard reads it; and a gh write whose repository no guard reads, one its command
# runs under GH_REPO or that names it by its id.
# Reads the command field of the raw hook input through commands.sh: the description
# beside it and the commands chained with the write are not the write. The body file goes
# through machine-leak.sh first: a body is text posted to GitHub like any other, so a
# body the guard cannot read, passed inline, is refused rather than skipped. An issue
# edit is read for the lines it adds to the body GitHub has in the repository the write
# targets, asked with the credential the command carries: what the reporter posted, a
# build log and its paths, is not the edit's to rewrite. The whole body is read when the
# current one cannot be. An issue edit that gives a title or a body is read as a pull
# request's too, unless GitHub answers that the one number it names is an issue's. A pull request body is read against the
# files its change carries, under the replaces key of the repository it is written to (gh_replaces), and one
# the session or its agents post to the checkout's repository, the
# harness's or another the project names (gh_family) only once a reader
# with none of the change's history passed its text, in a run of the session, of one a /clear ended or of
# another session of the checkout within the last day (body-read.sh), or BODY_OK=1 before the write says the
# session fixed or answered each point a reader failed it on, which takes no OK of the maintainer's. A write
# that opens a pull request with no body is refused as one no reader passed, unless it runs under that marker.
# Where the issues key of the project's .agents/harness.conf names the file of its rules for an issue, an issue
# body posted to one of those repositories waits for a reader too, one that read it as an issue against that
# file; with no such key no issue body waits for one. An edit that gives a body needs a pass of that whole body,
# an append's too, where the other checks of an issue edit read only the lines it adds. An edit of an issue that
# GitHub answers is a pull request's takes the pull request's pass alone, and one GitHub cannot tell takes both.
# A title a pull request of those
# repositories is given, opened or edited, is posted only when title.sh passes on it, unless that repository
# replaces the title convention and lists no types, the rules of one that lists them read against the commits
# GitHub compares for the pull request, so an edit of such a title writes the pull request's number after edit,
# and a new issue there
# carries its severity label and, where its body names a file under the mount the project carries the harness
# through, is filed in the repository of the layer that holds the file (project_holders), or under LAYER_OK=1
# where the issue is about the project and names such a file only as context. An issue a write opens or renames
# takes no title an open issue of its repository has, asked of GitHub (taken): where GitHub does not answer,
# that comparison refuses nothing, and the additionalContext this prints as it passes says that no title was
# compared. The examples a pull request of the checkout's repository names are read by the project's own
# examples-named.sh, where the tools/checks of its checkout carries one, and the stimulus of a new issue there
# by contract.sh over the stimulus key of its .agents/harness.conf, a workspace's project's own where the call
# runs in a checkout of that project. EXAMPLES_OK=1 before the write opens a pull request whose body says of
# each example what it did, and CONTRACT_OK=1 an issue contract.sh refused, where a script that uses the API as
# documented reaches the same defect. No marker lifts the refusal of a merge's subject or body, and in a
# repository that replaces the merge convention no guard reads either. A
# text names no private repository LUNATIK_CONSUMERS lists but where it is published to that one or to
# another private one of its owner, and no repository GitHub, asked with that credential, does not answer as
# public but where it is published to a private one. A script file the command runs that holds a write to
# GitHub, which no guard would read there, is refused too (script_guard of commands.sh).
# A text a write publishes that is no body and no title, of a gist, a board, a repository or a label, by gh
# gist, gh project, gh repo and gh label or by gh api on gists, on user/repos and orgs/<org>/repos, and on a
# repository, its generate, its merges, its topics, its labels and its milestones, goes through
# machine-leak.sh and the check of private repositories too, from an option, a positional, a field, a file or
# an --input, and through nothing else. One the guard cannot read, from stdin, from a file that is not there
# or from a word the shell expands where it may become an option or is such a text, is refused. A gist, a
# board and a new repository belong to no repository, so none of those texts may name a private one.

input=$(cat)

. "$(dirname "$0")/commands.sh"

script_guard "$input" pr-body-guard

# a cheap bail on the command's words; the command itself decides below
case "$(command_words "$input")" in
	*"gh api"*|*"gh pr "*|*"gh issue "*|*"gh release "*|*"gh project "*|*"gh gist "*|*"gh repo "*|*"gh label "*|*"gh -"*|*"gh "[\$\`{*?[~@+!]*|*curl*api.github.com*|*api.github.com*curl*) ;;
	*) exit 0 ;;
esac
export DECISION_TRANSCRIPT=$(printf '%s' "$input" | jq -r '.transcript_path // empty' 2> /dev/null)

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# the checkout of the project the call writes as, a project of the workspace where the call runs in a checkout
# of one (project_tree), else the session's
project=$(project_tree "$(input_cwd "$input")")
project=${project:-${CLAUDE_PROJECT_DIR:-$(input_cwd "$input" "")}}
self=$(gh_self "$input")
family=$(gh_family "$input")
# the check of the project's own, examples-named.sh, which a write to its repository answers to
own=$(cd "$project" 2> /dev/null && pwd)/tools/checks

# the GraphQL mutations the skills run, none of which carries text a guard would read
textless='markPullRequestReadyForReview|addProjectV2ItemById|linkProjectV2ToRepository'

# the gh writes of a text that is no body and no title of a pull request, an issue or a release, a row for each:
# the noun and the verb, the options whose value gh publishes, those that name a file it publishes, and what a
# positional is, <n>=text, file or repo, <n> counting past the verb and * for every one
texts=$'gist (create|new)\t-d|--desc|-f|--filename\t\t*=file
gist edit\t-d|--desc\t-a|--add\t2=file
gist rename\t\t\t3=text
project (create|copy)\t--title
project edit\t--title|-d|--description|--readme
project field-create\t--name|--single-select-options
project item-create\t--title|--body
project item-edit\t--title|--body|--text
repo (create|new)\t-d|--description|-h|--homepage
repo edit\t-d|--description|-h|--homepage|--add-topic\t\t1=repo
label create\t-d|--description\t\t1=text
label edit\t-d|--description|-n|--name'
# the endpoints of gh api that publish such a text in a field or in the JSON of --input, as route reads them
apis='gists(/[^/ ]+)?|user/repos|orgs/[^/ ]+/repos|repos/[^/ ]+/[^/ ]+(/(generate|merges|topics|labels(/[^ ]+)?|milestones(/[0-9]+)?))?'

# the endpoints a gh api write may give a body, a title or an --input of any content to, spelled as route reads
# them: where this guard reads the text, where review-post-guard does, unread's graphql, a milestone, whose fields
# published() reads, and the upload of a release's asset, whose --input is the file
at='repos/[^/ ]+/[^/ ]+'
guarded="graphql|$at/(pulls|issues|releases)(/[0-9]+)?|$at/(pulls|issues)(/[0-9]+)?/(reviews|comments)(/[^ ]*)?"
guarded="$guarded|$at/milestones(/[0-9]+)?|https://uploads[.]github[.]com/$at/releases/[0-9]+/assets"

# gh api repos/<the repository of the write <post>>/<path> <option>..., asked where gh runs the write, with the
# credential the command carries, for 30 seconds at most: a hook past its own time lets the call run unread
asked() {
	local post=$1 path=$2 gh token named
	shift 2
	gh=$(readlink -f "$(command -v gh)") token=$(gh_token "$input") named=$(gh_repo "$post")
	cd "$(gh_cwd "$input" "$post")" &&
		GH_TOKEN=$token timeout 30 "$gh" api "repos/${named:-{owner\}/{repo\}}/$path" "$@" 2> /dev/null
}

# the body file <file> of the issue write <post> with the lines the issue already carries blank, so a
# finding keeps its line number; the whole file for a new issue or a body GitHub does not answer with
added() {
	local post=$1 file=$2 target repo number current
	target=$(printf '%s' "$post" | grep -oE 'repos/[^/[:space:]"]+/[^/[:space:]"]+/issues/[0-9]+' | head -n 1)
	if [ -n "$target" ]; then
		number=${target##*/}
	else
		number=$(printf '%s' "$post" | awk '$2 == "issue" && $3 == "edit" && $4 ~ /^[0-9]+$/ { print $4 }')
	fi
	repo=$(gh_repo "$post")
	[ -n "$repo" ] || repo='{owner}/{repo}'
	if [ -z "$number" ] || ! current=$(GH_TOKEN=$(gh_token "$input") gh api "repos/$repo/issues/$number" --jq .body 2>/dev/null); then
		cat "$file"
		return
	fi
	awk 'NR == FNR { sub(/\r$/, ""); seen[$0]; next } { sub(/\r$/, ""); print ($0 in seen) ? "" : $0 }' \
		<(printf '%s\n' "$current") "$file"
}

# the files of the change of the pull request the write <post> to the checkout's repository opens or edits,
# which pr-body.sh reads the body against, left in files; none where the checkout cannot read the change
changed() {
	local target head change
	files=()
	gh_ours "$1" "$self" "$input" || return 0
	read -r target head <<< "$(gh_refs "$input" "$1")"
	[ -n "$head" ] || return 0
	change=$(gh_change "$input" "$1" "$target" "$head" "$project") || return 0
	eval "files=($change)"
	files=("${files[@]:1}")
}

# the text <file> of the write <post>, named <what>, and each <file> after those, are refused where they name a
# repository GitHub does not answer as public, but in a write to one GitHub answers as private (gh_hidden)
hidden() {
	local named
	named=$(gh_hidden "$1" "$input" "$2" "${@:4}")
	[ -n "$named" ] || return 0
	echo "pr-body-guard: $3 names a repository GitHub does not answer as public, in a write to one it does not answer as private:" >&2
	echo "$named" >&2
	echo "pr-body-guard: rewrite the text without it and re-run." >&2
	exit 2
}

# <file> and each <file> after it, the text of the write <post> named <what>, are refused where they carry what
# belongs to the machine they were written on (machine-leak.sh) or name a repository the write may not (hidden)
clean() {
	local post=$1 what=$2 private leaked
	shift 2
	private=$(gh_private "$post" "$input")
	leaked=$(LUNATIK_CONSUMERS=$private bash "$(dirname "$0")/machine-leak.sh" "$@")
	if [ -n "$leaked" ]; then
		echo "pr-body-guard: $what carries what belongs to the machine it was written on:" >&2
		echo "${leaked//"$1"/$what}" >&2
		echo "pr-body-guard: rewrite $what and re-run." >&2
		exit 2
	fi
	hidden "$post" "$1" "$what" "${@:2}"
}

# each body among the writes <writes> goes through machine-leak.sh, then through the check at the path
# <check>; with <added>, only what an edit adds to the body GitHub has
check() {
	local post body file shown scan leaked findings private files
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		body=$(gh_body "$post")
		case $body in
		"")
			continue ;;
		inline)
			case $(printf '%s' "$post" | awk '{ print $2 }') in
			api) body='-F body=@<file>' ;;
			release) body='--notes-file <file>' ;;
			*) body='--body-file <file>' ;;
			esac
			echo "pr-body-guard: a body is read from a file: pass it as $body." >&2
			exit 2 ;;
		esac
		file=${body#* }
		# a private repository's name is a leak wherever the text is published but to that repository or
		# to another private one of its owner
		private=$(gh_private "$post" "$input")
		if [ ! -f "$file" ]; then
			echo "pr-body-guard: a body is read from a file, and $file is not one. The guard reads the command before it runs, so a body the same command writes, by cp, a redirect or a heredoc, is not read: write it in a command of its own first. A path written as a shell variable arrives here unexpanded: spell it out." >&2
			exit 2
		fi

		shown=$file
		if [ "${body%% *}" = input ]; then # the JSON gh api sends: its other fields here, its body below
			if ! jq -se 'map(type) == ["object"]' "$file" > /dev/null 2>&1; then
				echo "pr-body-guard: $file, the JSON the write sends, does not read as an object." >&2
				exit 2
			fi
			jq 'del(.body)' "$file" > "$tmp/fields"
			leaked=$(LUNATIK_CONSUMERS=$private bash "$(dirname "$0")/machine-leak.sh" "$tmp/fields")
			if [ -n "$leaked" ]; then
				echo "pr-body-guard: the fields of $file carry what belongs to the machine they were written on:" >&2
				echo "${leaked//"$tmp/fields"/$file}" >&2
				exit 2
			fi
			hidden "$post" "$tmp/fields" "$file, the JSON the write sends,"
			jq -e 'has("body")' "$file" > /dev/null || continue
			jq -r '.body // empty' "$file" > "$tmp/body"
			shown="$file .body"
			file=$tmp/body
		fi
		if ! grep -q '[^[:space:]]' "$file"; then
			echo "pr-body-guard: $shown holds no text, and GitHub takes it as the body, in place of the one an edit finds there: write the text, or leave the body out of a write that changes something else." >&2
			exit 2
		fi

		scan=$file
		[ -z "$3" ] || { scan=$tmp/added; added "$post" "$file" > "$scan"; }
		leaked=$(LUNATIK_CONSUMERS=$private bash "$(dirname "$0")/machine-leak.sh" "$scan")
		# pr-body.sh reads the replaces key of the repository the body is written to
		[ "${2##*/}" != pr-body.sh ] || gh_replaces "$input" "$post"
		files=()
		[ "${2##*/}" != pr-body.sh ] || changed "$post"
		findings=$(TARGET_REPLACES=$REPLACED bash "$2" "$scan" "${files[@]}")
		leaked=${leaked//$scan/$shown}
		findings=${findings//$scan/$shown}
		if [ -n "$leaked" ]; then
			echo "pr-body-guard: the body carries what belongs to the machine it was written on:" >&2
			echo "$leaked" >&2
			echo "pr-body-guard: rewrite the line and re-run." >&2
			exit 2
		fi
		hidden "$post" "$scan" "the body"

		[ -z "$findings" ] && continue

		echo "pr-body-guard: $findings" >&2
		exit 2
	done <<< "$1"
}

# a write whose text no guard reads: curl to GitHub's API with a method other than GET or with data, which
# curl sends as a POST, and a GraphQL mutation other than the textless ones
unread() {
	local line query file names
	while IFS= read -r line; do
		[ -n "$line" ] || continue
		if [ "$line" = curl ]; then
			echo "pr-body-guard: a write to GitHub goes through gh, where the guards read its text; curl is for reads." >&2
			exit 2
		fi
		query=$line
		# the quotes gh is written with are not part of the path: skipped before it, excluded from it
		file=$(printf '%s' "$line" | grep -oE "(query=@|--input[ =])[\"'\\\\]*[^[:space:]\"'\\\\]+" | head -n 1 |
			sed -E "s/^(query=@|--input[ =])[\"'\\\\]*//")
		if [ -n "$file" ] && ! query=$(cat "$file" 2>/dev/null); then
			echo "pr-body-guard: the GraphQL query is read from a file, and $file is not one; one the same command writes is not read, so write it in a command of its own first." >&2
			exit 2
		fi
		printf '%s' "$query" | grep -qw mutation || continue
		names=$(printf '%s' "$query" | grep -oE '[A-Za-z][A-Za-z0-9]*[[:space:]]*\(' | tr -d '( \t' |
			grep -vxE "mutation|$textless" | sort -u | tr '\n' ' ')
		[ -z "$names" ] && continue
		echo "pr-body-guard: a GraphQL mutation that can carry text ($names) goes through gh's REST form, or its own command where REST has none (gh pr ready --undo for a draft), where the guards read it." >&2
		exit 2
	done <<< "$(printf '%s\n' "$1" | awk '
	$1 ~ /^([^ ]*\/)?curl$/ && /api\.github\.com/ {
		for (i = 2; i <= NF; i++)
			if ($i ~ /^(-X|--request)$/ && toupper($(i + 1)) != "GET" || $i ~ /^-X./ && toupper(substr($i, 3)) != "GET" ||
			    $i ~ /^--request=/ && toupper(substr($i, 11)) != "GET" ||
			    $i ~ /^(-d|--data|--data-[a-z]+|--json|-F|--form|--form-string|-T|--upload-file)(=|$)/ || $i ~ /^-[dFT]./) {
				print "curl"
				next
			}
	}
	$1 ~ /^([^ ]*\/)?gh$/ && $2 == "api" && $3 == "graphql" {
		print
	}')"
}

# each gh api write of <writes>, to an endpoint where no guard reads a text, gives no body and no title, as a field
# or at the top of the JSON of --input, which is refused too where it does not read as one JSON value
unguarded() {
	local post file
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		file=$(gh_body "$post" | sed -n 's/^input //p' | tail -n 1 | tr '\037' ' ')
		printf '%s\n' "$post" | grep -qE ' (-[fF]|--field|--raw-field)[ =](body|title)=' ||
			{ [ -n "$file" ] && ! jq -se 'length == 1 and ([.[0] | objects | has("body", "title")] | any | not)' \
				"$file" < /dev/null > /dev/null 2>&1; } || continue
		echo "pr-body-guard: this gh api write gives a body or a title, or an --input that does not read as JSON without them, as one the same command writes does not, to an endpoint where no guard reads them, which GitHub may route to an issue or a pull request: write the text to repos/<owner>/<name>/pulls, issues or releases, or to their reviews and comments, in lower case and with no % escape." >&2
		exit 2
	done <<< "$1"
}

# a gh command among <words>, the commands words prints, whose noun or verb the shell may expand, or a word past the
# api of a gh api call or the verb of a write of gh's own commands the guards read (verbs): a $, a backtick, a brace,
# glob or tilde expansion or an extended glob, which the shell turns into an endpoint, a verb, a field, an option or a
# query no guard read; the filter --jq or --template gives is jq's, whose brackets and braces are its own, and is held
# to the $, the backtick and, in a word of its own, what may expand into an option: a word that opens with -, * or ?,
# or a brace expansion that spells a -; and the value of a -F or --field of gh api that holds a placeholder gh fills
# before it sends ({owner}, {repo}, {branch}, :owner, :repo, :branch), as it fills no -f value and no --input file
expanded() {
	printf '%s\n' "$1" | awk -v cli="^($verbs)\$" '
	function filter(i) {
		return $2 == "api" && ($(i - 1) ~ /^(-q|--jq|-t|--template)$/ || $i ~ /^--(jq|template)=/)
	}
	function option(i) {
		return $i ~ /[$`]/ || $i !~ /^--(jq|template)=/ && ($i ~ /^[-*?]/ || $i ~ /\{[^}]*(,|\.\.)/ && $i ~ /[{,}]-/)
	}
	function filled(i) {
		return $2 == "api" && ($i ~ /^--field=/ || $(i - 1) ~ /^(-F|--field)$/) &&
			$i ~ /\{(owner|repo|branch)\}|:(owner|repo|branch)([^A-Za-z0-9_]|$)/
	}
	$1 ~ /^([^ ]*\/)?gh$/ {
		last = NF - ($NF ~ /^--cwd=/)
		for (i = 2; i <= last; i++)
			if (filled(i) || (filter(i) ? option(i) : $i ~ /[$`*?]|\{[^}]*(,|\.\.)|\[[^]]+\]|^~|[=:]~/ || i == last && $i ~ /[@+!]$/))
				found = found || i < 4 || $2 == "api" || ($2 " " $3) ~ cli
	}
	END {
		exit !found
	}' || return 0
	echo "pr-body-guard: a word of this gh command holds what the shell may expand, a \$, a backtick, a brace, glob or tilde expansion or an extended glob, or the value of a -F field holds a placeholder gh fills, {owner}, {repo}, {branch}, :owner, :repo or :branch, and the guard reads the command before the shell or gh writes it, so it cannot tell the verb, the endpoint, the field, the option or the GraphQL query that word becomes from one that carries text no guard read: spell the endpoint and the fields out, send a value with -f, which gh sends as written, and pass a text from a file, -F <field>=@<file> to gh api." >&2
	exit 2
}

# what each word of the gh commands on stdin is, those a row of texts names and each gh api, a line for each:
# its role, the word's mark, split or written where shell_commands marks it and - elsewhere, and the word. text,
# file and repo are what a command publishes or names as the repository, input the file of gh api's --input,
# stdin a text gh reads from there, value the value of another option, flag an option and word another positional
roles() {
	texts=$texts awk -v rw="$RW" -v sp="$SPLIT" "$GH_VALUED"'
	function unmarked(w) {
		mark = index(w, rw sp) == 1 ? "split" : index(w, rw) == 1 ? "written" : "-"
		gsub("[" rw sp "]", "", w)
		return w
	}
	function named(o) {
		return C[2] != "" && o ~ ("^(" C[2] ")$") ? "text" : C[3] != "" && o ~ ("^(" C[3] ")$") ? "file" : \
			o ~ /^(-R|--repo)$/ ? "repo" : "value"
	}
	function role(r, w) {
		printf "%s\t%s\t%s\n", r, mark, w
	}
	# the gh api field v, whose value names a file where v is <name>=@<file> and the option is -F or --field
	function field(v, typed,   j) {
		j = typed ? index(v, "=@") : 0
		role("text", j ? substr(v, 1, j - 1) : v)
		if (j)
			role("file", substr(v, j + 2))
	}
	BEGIN {
		rows = split(ENVIRON["texts"], row, "\n")
	}
	{
		split($0, W, "[ ]")
		if (W[1] !~ /^([^ ]*\/)?gh$/)
			next
		n = split($0, A, "[ ]")
		if (W[2] == "api") {
			mark = "-"
			for (i = 4; i <= n; i++)
				if (A[i] ~ /^(-f|--raw-field|-F|--field)$/) {
					o = A[i]
					field(A[++i], o ~ /^(-F|--field)$/)
				} else if (A[i] ~ /^--(raw-)?field=/) {
					v = A[i]
					sub(/^[^=]*=/, "", v)
					field(v, A[i] ~ /^--field=/)
				} else if (A[i] == "--input")
					role("input", A[++i])
				else if (A[i] ~ /^--input=/)
					role("input", substr(A[i], 9))
			next
		}
		for (i = 4; i <= n; i++)
			if (A[i] == "--help")
				next
		for (r = 1; r <= rows; r++) {
			split(row[r], C, "\t")
			if ((W[2] " " W[3]) ~ ("^(" C[1] ")$"))
				break
		}
		if (r > rows)
			next
		split(C[4], at, "=")
		pos = done = 0
		for (i = 4; i <= n; i++) {
			w = unmarked(A[i])
			if (!done && mark == "-" && w == "--")
				done = 1
			else if (done || w !~ /^-./) {
				pos++
				role(at[1] == "*" || at[1] == pos ? at[2] : "word", w)
			} else if (match(w, /^--[A-Za-z0-9-]+=/))
				role(named(substr(w, 1, RLENGTH - 1)), substr(w, RLENGTH + 1))
			else if (mark != "-") {
				# a cluster the shell writes keeps its option where its first letter takes a value
				if (w ~ /^-[A-Za-z]/ && valued(1, substr(w, 1, 2))) {
					v = substr(w, 3)
					sub(/^=/, "", v)
					role(named(substr(w, 1, 2)), v)
				} else
					role("flag", w)
			} else if (valued(1, w) && i < n) {
				o = w
				v = unmarked(A[++i])
				role(named(o), v)
			} else
				role("flag", w)
		}
		# gh gist create with no file reads one from stdin
		if (at[1] == "*" && !pos)
			role("stdin", "-")
	}'
}

# a write a row of texts names gives no word the shell writes where the word may become an option or a text gh
# publishes: the shell may split an unquoted word into options, a quoted one that opens an argument may be one,
# and a quoted value of an option that publishes nothing, as --id "$ID", is neither
typed() {
	shell_commands "$1" "" "" "" "" 1 1 1 | awk -v sp=$'\001' -v us="$US" -v words=1 "$GH_CANON" |
		awk '$2 != "api"' | roles | awk -F '\t' '
		$2 == "split" || $2 == "written" && ($1 ~ /^(text|file|repo|flag)$/ || $1 == "word" && $3 ~ /^[$`]/) {
			found = 1
		}
		END { exit !found }' || return 0
	echo "pr-body-guard: a word of this gh write holds what the shell expands, where the word may become an option or is a text gh publishes, and the guard reads the command before the shell runs: spell it out. A value that is not published passes in quotes after its option, as --id \"\$ID\"." >&2
	exit 2
}

# refuses a write whose text, named <what>, the guard cannot read
unreadable() {
	echo "pr-body-guard: gh publishes $1, which the guard cannot read before the command runs, as it reads neither stdin, a ~ path, a file that is not there or that the same command writes, nor an --input that is no JSON: write the file in a command of its own first and name it by its path." >&2
	exit 2
}

# the text each write of <writes>, as words prints them, publishes by a row of texts or by gh api goes through
# clean(), each file it names beside its name
published() {
	local post role mark word files
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		: > "$tmp/text"
		files=()
		while IFS=$'\t' read -r role mark word; do
			word=${word//$US/ }
			case $role in
			text) printf '%s\n' "$word" >> "$tmp/text" ;;
			repo)
				# gh_target reads a name with no owner as the checkout's, which it need not be
				[[ $word == */* ]] || word="?/$word"
				post="$post -R $word" ;;
			stdin) unreadable "a file it reads from stdin" ;;
			file)
				[ "$word" != - ] && [ -f "$word" ] || unreadable "the file $word"
				files+=("$word")
				printf '%s\n' "${word##*/}" >> "$tmp/text" ;;
			input)
				[ "$word" != - ] && [ -f "$word" ] && jq -se 'length == 1' "$word" > /dev/null 2>&1 ||
					unreadable "the --input $word"
				jq -r '.. | strings, (objects | keys_unsorted[])' "$word" >> "$tmp/text" ;;
			esac
		done < <(printf '%s\n' "$post" | roles)
		[ -s "$tmp/text" ] || continue
		clean "$post" "the text" "$tmp/text" "${files[@]}"
	done <<< "$1"
}

# the writes the guards read among <cmds>, as assignments prints them, that run under GH_REPO, set
# before the command, among env's words or by an export before it: gh takes the repository from it,
# and the guards from -R and from an endpoint matching the extended regex <path>
environment() {
	local writes
	writes=$(gh_writes "$(printf '%s\n' "$1" | awk '
	{
		set = exported || /^([A-Za-z_][A-Za-z_0-9]*= )*GH_REPO= /
		sub(/^([A-Za-z_][A-Za-z_0-9]*= )+/, "")
		if ($1 == "export")
			exported = exported || / GH_REPO(=| |$)/
		else if (set)
			print
	}')" "$verbs|repo edit|label (create|edit)" "$2")
	[ -z "$writes" ] && return
	echo "pr-body-guard: gh takes the repository of this write from GH_REPO, which no guard reads: drop it and name the repository with -R, which gh obeys over GH_REPO, or, to gh api, in the endpoint." >&2
	exit 2
}

# a pull request opened on a branch names every example its change touches (the project's
# examples-named.sh, where it has one), the change from the base to the head the write names
examples() {
	local post body file head target change files findings
	[ -f "$own/examples-named.sh" ] || return 0
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		body=$(gh_body "$post")
		case $body in ""|inline) continue ;; esac
		file=${body#* }
		[ -f "$file" ] || continue
		if [ "${body%% *}" = input ]; then
			jq -r '.body // empty' "$file" > "$tmp/examples-body" 2> /dev/null
			file=$tmp/examples-body
		fi
		read -r target head <<< "$(gh_refs "$input" "$post")"
		[ -n "$head" ] || continue
		if ! change=$(gh_change "$input" "$post" "$target" "$head" "$project"); then
			echo "pr-body-guard: the head $head or the base $target is not a ref this checkout can read, so the examples its change touches cannot be listed; fetch it, or prefix the write with EXAMPLES_OK=1 once the body says of each what it did." >&2
			exit 2
		fi
		eval "files=($change)"
		findings=$(cd "$project" && CHECK_BASE=${files[0]} CHECK_HEAD=$head bash "$own/examples-named.sh" "$file" "${files[@]:1}") && continue
		echo "pr-body-guard: ${findings//$tmp\/examples-body/the body}" >&2
		echo "pr-body-guard: say of each what it did, ran, only loaded or not run and why, or prefix the write with EXAMPLES_OK=1 once the body does." >&2
		exit 2
	done <<< "$1"
}

# a new issue carries its severity as the repository's label (.agents/skills/review-pr/process.md, "Findings"): passed as a field of gh
# api, labels[]=, as gh issue's --label or -l, or in the JSON gh api sends
severity() {
	local post body
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		body=$(gh_body "$post")
		if [ "${body%% *}" = input ]; then
			jq -e '[.labels[]? | strings | select(test("^severity: (low|medium|high)$"))] | length > 0' "${body#* }" \
				> /dev/null 2>&1 && continue
		elif printf '%s' "$post" | grep -qE '(labels\[\]=|--label[ =]|(^| )-l )([^ ,]*,)*severity: (low|medium|high)( |,|$)'; then
			continue
		fi
		echo "pr-body-guard: a new issue carries its severity as a label, severity: low, medium or high (.agents/skills/review-pr/process.md, \"Findings\"): pass -f 'labels[]=severity: <level>' to gh api, or --label to gh issue." >&2
		exit 2
	done <<< "$1"
}

# a new issue whose body names a path under the mount the project carries the harness through is filed in the
# repository of the submodule that holds the path, the layer's or the harness's, which the project reaches
# through its mount: a fix made there is the one every project takes, and one filed here stays in this queue
layer() {
	local post body file top target held path repo
	top=$(git -C "$project" rev-parse --show-toplevel 2> /dev/null) || return 0
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		body=$(gh_body "$post")
		case $body in ""|inline) continue ;; esac
		file=${body#* }
		if [ "${body%% *}" = input ]; then
			jq -r '.body // empty' "$file" > "$tmp/layer" 2> /dev/null
			file=$tmp/layer
		fi
		[ -f "$file" ] || continue
		target=$(gh_target "$post" "$input")
		held=$(project_holders "$top" $(grep -oE '(^|[^[:alnum:]_./-])[[:alnum:]_.-]+(/[[:alnum:]_.-]+)+' "$file" |
			sed -E 's/^[^[:alnum:]_.-]//' | sort -u) | awk -F'\t' -v target="$target" 'tolower($2) != target')
		[ -n "$held" ] || continue
		while IFS=$'\t' read -r path repo; do
			echo "pr-body-guard: the issue names $path, a file of $repo, which the project mounts, and is posted to ${target:-no repository}: a finding about a file of a mount is filed in the repository of the layer that holds it, which each project reaches through its mount (.agents/skills/review-pr/process.md, \"Findings\"): post it to $repo, or prefix the write with LAYER_OK=1 where the issue is about the project, its files or its use of the mount, and names $path only as context, a rule it cites or a check it ran." >&2
		done <<< "$held"
		exit 2
	done <<< "$1"
}

# a body the session or its agents post to a pull request, or with <rules>, the project's file of rules for an
# issue, to an issue, was passed first by a reader with none of the change's history in a workflow run of the
# session or of another of the checkout (body-read.sh)
reader() {
	local post body file transcript opens checkout rules=$2
	checkout=$(input_cwd "$input")
	# the issues key was read in the project's checkout, where body-read.sh reads it again
	[ -z "$rules" ] || checkout=$project
	transcript=$(printf '%s' "$input" | jq -r '.transcript_path // empty' 2> /dev/null)
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		body=$(gh_body "$post")
		# a write that opens a pull request opens it on a text no reader passed when it gives no body: gh pr
		# create on the commits' own text, as --fill asks, and gh api's POST to the collection on none
		case $(printf '%s' "$post" | awk '{ print $2, $3 }') in
		"pr create"|"pr new"|"api repos/"*"/pulls") opens=1 ;;
		*) opens= ;;
		esac
		[ "${body%% *}" != input ] || jq -e 'has("body")' "${body#* }" > /dev/null 2>&1 || body=
		case $body in
		inline)
			continue ;;
		"")
			[ -n "$opens" ] || continue
			echo "pr-body-guard: a write that opens a pull request with no body opens it on a text no reader passed: write the body to a file, run the reader over it as the pr-prep skill says, and pass it as --body-file <file>, or -F body=@<file> to gh api." >&2
			exit 2 ;;
		esac
		file=${body#* }
		if [ "${body%% *}" = input ]; then
			jq -r .body "$file" > "$tmp/read"
			file=$tmp/read
		fi
		bash "$(dirname "$0")/body-read.sh" "$file" "$transcript" "$checkout" ${rules:+issue} 2> /dev/null && continue
		echo "pr-body-guard: no reader of this checkout's recent workflow runs passed this ${rules:+issue }body. Run the reader over it as the pr-prep skill says, review.js with reviewer and build false${rules:+ and issues \"$rules\"}, which reads it with none of the change's history, and post the file it leaves; a text changed after the read is read again. BODY_OK=1, as a prefix of the write, posts a text a reader failed once each point it failed on is fixed or answered." >&2
		exit 2
	done <<< "$1"
}

# what each lookup of taken that GitHub did not answer says to the session, a line each
unasked=
unanswered() {
	unasked+="pr-body-guard: GitHub did not answer for $1, so no open issue's title was compared with '$2'."$'\n'
}

# the write <post>, where it opens an issue or renames one under the title <title>, is refused where an open issue
# of its repository has that title, naming it; an edit that leaves an issue its own title passes, and one that
# names two issues is held as a new issue is
taken() {
	local post=$1 title=$2 edit= open number own
	case $(printf '%s' "$post" | awk '{ print $2, $3 }') in
	"issue create"|"issue new"|"api repos/"*"/issues") ;;
	"issue edit"|"api repos/"*"/issues/"[0-9]*) edit=1 ;;
	*) return ;;
	esac
	# the list holds the pull requests too, and --paginate reads it past its first hundred
	open=$(asked "$post" 'issues?state=open&per_page=100' --paginate \
		--jq '.[] | select(.pull_request == null) | "\(.number)\t\(.title)"') ||
		{ unanswered "the open issues" "$title"; return; }
	open=$(printf '%s\n' "$open" | title=$title awk '
		substr($0, index($0, "\t") + 1) == ENVIRON["title"] { print substr($0, 1, index($0, "\t") - 1); exit }')
	[ -n "$open" ] || return 0
	# what the edit names, gh api's endpoint or each argument of gh issue edit, by its number where it has one
	[ -z "$edit" ] || number=$(printf '%s\n' "$post" | awk "$GH_VALUED"'
		$2 == "api" { sub(/.*\//, "", $3); print $3; next }
		{
			split($0, W, " ")
			for (i = 4; i <= NF; i++)
				if (valued(1, $i))
					i++
				else if ($i !~ /^-/) {
					sub(/.*[\/#]/, "", $i)
					print $i
				}
		}')
	if [[ $number =~ ^[0-9]+$ ]]; then
		own=$(asked "$post" "issues/$number" --jq 'select(.pull_request == null) | .title') ||
			{ unanswered "issue #$number" "$title"; return; }
		# no title of its own is a pull request's edit
		[ -n "$own" ] && [ "$own" != "$title" ] || return 0
	fi
	echo "pr-body-guard: the open issue #$open has this title: add what is new to #$open, or give a different problem a title of its own." >&2
	exit 2
}

# the title each write of <writes>, as words prints them, gives a pull request, an issue or a release goes through machine-leak.sh,
# and one a pull request of <bound>, the writes of the family, is given passes title.sh too where the repository it
# is written to keeps the title convention (gh_keeps) or lists its types (gh_conf), then with the subjects of its
# commits (subjects): given to gh pr or gh issue or as gh api's field, read from the file -F title=@ names, or in the
# JSON gh api sends; gh pr create is given one, and one the guard cannot read, which the shell expands, the same
# command writes or gh reads from its stdin, is refused
titles() {
	local post body title findings bound types commits
	while IFS= read -r post; do
		[ -n "$post" ] || continue
		bound=
		! grep -qxF -- "$post" <<< "$2" || bound=1
		body=$(gh_body "$post")
		if [ "${body%% *}" = input ]; then
			title=$(jq -r '.title // empty' "${body#* }" 2> /dev/null)
		else
			title=$(gh_title "$post")
			case $title in
			*'$('*|*'${'*|*'$'[A-Za-z_]*)
				echo "pr-body-guard: the title carries what the shell expands, which arrives here unexpanded: spell it out, or pass gh api the file that holds it, -F title=@<file>." >&2
				exit 2 ;;
			esac
		fi
		case $title in
		@-|@/*)
			if [ ! -f "${title#@}" ]; then
				echo "pr-body-guard: a title is read from the file -F title=@ names, and ${title#@} is not one. The guard reads the command before it runs, so a title the same command writes, or gh reads from its stdin, is not read: write it in a command of its own first." >&2
				exit 2
			fi
			title=$(cat "${title#@}") ;;
		"")
			# gh pr create makes the title of a commit's subject, or of the branch's name, when it is given none, as --fill asks
			case $bound$(printf '%s' "$post" | awk '{ print $2, $3 }') in
			"1pr create"|"1pr new")
				echo "pr-body-guard: gh pr create with no --title opens the pull request under a commit's subject or the branch's name, which title.sh did not read here: pass --title." >&2
				exit 2 ;;
			esac
			continue ;;
		esac
		printf '%s\n' "$title" > "$tmp/title"
		clean "$post" "the title" "$tmp/title"
		taken "$post" "$title"
		[ -n "$bound" ] || continue
		gh_conf "$input" "$post" types
		types=$GH_CONF
		[ -n "$types" ] || gh_keeps "$input" "$post" title || continue
		commits=
		if [ -n "$types" ]; then
			# gh takes an edit's pull request by a branch or a URL too, and subjects reads no commit of those
			if [ "$(printf '%s' "$post" | awk '{ print $2, $3 }')" = "pr edit" ] && [ -z "$(gh_number "$post")" ]; then
				echo "pr-body-guard: the edit writes no number of its pull request after edit, so title.sh cannot read the title against its commits: write the number there, as gh pr edit <number> --title <title>." >&2
				exit 2
			fi
			commits=$(subjects "$post")
		fi
		findings=$(TITLE_KEPT=1 TITLE_TYPES=$types TITLE_COMMITS=$commits bash "$(dirname "$0")/title.sh" "$title") && continue
		echo "pr-body-guard: the title $findings" >&2
		exit 2
	done <<< "$1"
}

# the subjects of the commits of the pull request the write <post> opens or edits, a line each, as GitHub compares
# its base and its head, a create that names no head taking the branch checked out where it runs, as gh does; none
# where the write leaves no head to compare or GitHub does not answer
subjects() {
	local base head answer
	read -r base head <<< "$(gh_refs "$input" "$1")"
	case $(printf '%s' "$1" | awk '{ print $2, $3 }') in
	"pr create"|"pr new") head=${head:-$(git -C "$(gh_cwd "$input" "$1")" branch --show-current 2> /dev/null)} ;;
	esac
	[ -n "$head" ] || return 0
	answer=$(asked "$1" "compare/$base...$head" --paginate --jq '.commits[].commit.message | split("\n")[0]') &&
		printf '%s\n' "$answer"
}

# a gh api write to an endpoint that matches the extended regex <path>, where no guard reads it, is refused with
# <why>: read as commands prints it and as words does, which gives a variable the command assigns its value
refuse() {
	[ -z "$(gh_writes "$cmds"$'\n'"$parts" '' "$1")" ] && return
	echo "pr-body-guard: $2" >&2
	exit 2
}

# the writes of <writes> to one of the repositories <repos> or a fork of it: the checkout's, whose tree the
# examples and the contract are read in, or the family a title, a reader and a severity label bind
# (gh_family); a write to another repository answers to its own guards
ours() {
	local post
	while IFS= read -r post; do
		[ -n "$post" ] && gh_ours "$post" "$2" "$input" && printf '%s\n' "$post"
	done <<< "$1"
}

# the issue edits of <edits>, as words prints them, that give a title or a body, each written as the edit of a
# pull request, which GitHub's REST API reads as an issue and gh issue edit takes the number of: an edit stays an
# issue's where GitHub, asked where gh runs it with the credential the command carries, answers that the one
# number it names is no pull request's, and is a pull request's where the answer cannot be had, a host other
# than github.com, named by GH_HOST or --hostname, not asked. The edits GitHub answers are a pull request's are
# left in $tmp/prs, since they give no issue body
pulls() {
	local post number answer
	: > "$tmp/prs"
	while IFS= read -r post; do
		[ -n "$post" ] && [ -n "$(gh_body "$post")$(gh_title "$post")" ] || continue
		number=$(printf '%s\n' "$post" | awk '
		$2 == "api" {
			n = $3
			sub(/.*\//, "", n)
		}
		$2 != "api" {
			n = $4
			for (i = 5; i <= NF; i++)
				if ($i ~ /^#?[0-9]+$|:\/\//)
					n = ""
		}
		!/ --hostname([= ]|$)/ && n ~ /^[0-9]+$/ {
			print n
		}')
		case $(command_text "$input") in *GH_HOST*) number= ;; esac
		answer=
		[ -z "$number" ] || answer=$(asked "$post" "issues/$number" --jq '.pull_request != null')
		[ "$answer" != false ] || continue
		[ "$answer" != true ] || printf '%s\n' "$post" >> "$tmp/prs"
		printf '%s\n' "$post" | awk '$2 == "api" { sub(/\/issues\//, "/pulls/", $3) } $2 == "issue" { $2 = "pr" } 1'
	done <<< "$1"
}

cmds=$(gh_commands "$input")
parts=$(gh_commands "$input" words)
repo='^repos/[^/]+/[^/]+'
# the writes of gh's own commands the guards read
verbs='pr (create|new|edit|merge|review|comment|close|reopen|revert)|issue (create|new|edit|comment|close|reopen)|release (create|new|edit)'
environment "$(assignments "$input")" "$repo"
refuse '^repositories/' "gh api names the repository of this write by its id, which no guard reads: name it as repos/<owner>/<name>, where the guards read it."
refuse "$repo/import/issues" "no guard reads the text of a write to the issue import API: open the issue with gh api repos/<owner>/<name>/issues or gh issue create, where the guards read its title and body."
expanded "$parts"
if gh_writes "$parts" 'project item-(create|edit)' '^$' | grep -qE ' --(title|body)[ =]'; then
	echo "pr-body-guard: no guard reads the title or the body of a project's draft issue: open the issue with gh issue create, where the guards read both, and add it to the board with gh project item-add." >&2
	exit 2
fi
typed "$input"
published "$(gh_writes "$parts" "$(printf '%s\n' "$texts" | cut -f 1 | paste -s -d '|' -)" "^($apis)\$")"
# GitHub writes a bare revert's title and body itself
reverts=$(gh_writes "$parts" 'pr revert' '^$')
if [ -n "$(gh_title "$reverts")$(gh_body "$reverts")" ]; then
	echo "pr-body-guard: no guard reads the title or the body gh pr revert is given: run it with no --title, --body or --body-file, then give the pull request it opens its own by editing it, where the guards read both." >&2
	exit 2
fi
# a rebase merge writes no merge commit, so GitHub keeps neither the subject nor the body a merge gives
while IFS= read -r post; do
	[ -n "$post" ] || continue
	body=$(gh_body "$post")
	file=$(sed -n 's/^input //p' <<< "$body" | tail -n 1 | tr '\037' ' ')
	given=$(grep -v '^input ' <<< "$body")$(gh_title "$post")$(gh_field "$post" commit_title)$(gh_field "$post" commit_message)
	[ -z "$file" ] || given=$given$(jq -r '(.commit_title, .commit_message) // empty' "$file" < /dev/null 2> /dev/null)
	[ -n "$given" ] && gh_keeps "$input" "$post" merge || continue
	echo "pr-body-guard: this repository merges by rebase, which writes no merge commit, so GitHub keeps no subject and no body given to the merge: merge with no --subject, -t, --body, -b, --body-file or -F, or to gh api with no commit_title and no commit_message." >&2
	exit 2
done <<< "$(gh_writes "$parts" 'pr merge' "$repo/pulls/[0-9]+/merge(-async)?\$")"
unguarded "$(gh_writes "$parts" '' '' | grep -E '^([^ ]*/)?gh api ' | grep -vE "^[^ ]* api ($guarded)( |\$)")"
pulled=$(pulls "$(gh_writes "$parts" 'issue edit' "$repo/issues/[0-9]+\$")")
cmds=$cmds$'\n'$pulled
parts=$parts$'\n'$pulled
# a review or a comment is review-post-guard's, on an endpoint below the pull request's or the issue's
check "$(gh_writes "$cmds" 'pr (create|new|edit)' "$repo/pulls(/[0-9]+)?\$")" "$(dirname "$0")/pr-body.sh"
titles "$(gh_writes "$parts" 'pr (create|new|edit)|issue (create|new|edit)|release (create|new|edit)' "$repo/(pulls|issues|releases)(/[0-9]+)?\$")" \
	"$(ours "$(gh_writes "$parts" 'pr (create|new|edit)' "$repo/pulls(/[0-9]+)?\$")" "$family")"
marked EXAMPLES_OK '^([^ ]*/)?gh (pr (create|new)|api repos/[^/ ]+/[^/ ]+/pulls)( |$)' "$input" ||
	examples "$(ours "$(gh_writes "$cmds" 'pr (create|new)' "$repo/pulls\$")" "$self")"
# an issue edit, which pulls reads as a pull request's, is read by the reader too
marked BODY_OK '^([^ ]*/)?gh ((pr|issue) edit|pr (create|new)|api repos/[^/ ]+/[^/ ]+/(pulls|(pulls|issues)/[0-9]+))( |$)' "$input" ||
	reader "$(ours "$(gh_writes "$cmds" 'pr (create|new|edit)' "$repo/pulls(/[0-9]+)?\$")" "$family")"
# and an issue body, where the project names its file of rules for an issue
issues=$(project_conf issues "$project")
[ -z "$issues" ] || marked BODY_OK '^([^ ]*/)?gh (issue (create|new|edit)|api repos/[^/ ]+/[^/ ]+/issues(/[0-9]+)?)( |$)' "$input" ||
	reader "$(ours "$(gh_writes "$parts" 'issue (create|new|edit)' "$repo/issues(/[0-9]+)?\$" | grep -vxF -f "$tmp/prs")" "$family")" "$issues"
check "$(gh_writes "$cmds" 'issue (create|new|edit)' "$repo/issues(/[0-9]+)?\$")" "$(dirname "$0")/untraced.sh" added
check "$(gh_writes "$cmds" 'issue (create|new|edit)' "$repo/issues(/[0-9]+)?\$")" "$(dirname "$0")/decision.sh" added
check "$(gh_writes "$cmds" 'issue (create|new|edit)' "$repo/issues(/[0-9]+)?\$")" "$(dirname "$0")/own-access.sh" added
# a new issue is a finding, read for a stimulus out of contract where the project names one, its stimulus key;
# an edit or a comment may argue about one
stimulus=$(project_conf stimulus "$project")
[ -z "$stimulus" ] || marked CONTRACT_OK '^([^ ]*/)?gh (issue (create|new)|api repos/[^/ ]+/[^/ ]+/issues)( |$)' "$input" ||
	CONTRACT_STIMULUS=$stimulus check "$(ours "$(gh_writes "$cmds" 'issue (create|new)' "$repo/issues\$")" "$self")" "$(dirname "$0")/contract.sh"
severity "$(ours "$(gh_writes "$cmds" 'issue (create|new)' "$repo/issues\$")" "$family")"
marked LAYER_OK '^([^ ]*/)?gh (issue (create|new)|api repos/[^/ ]+/[^/ ]+/issues)( |$)' "$input" ||
	layer "$(ours "$(gh_writes "$cmds" 'issue (create|new)' "$repo/issues\$")" "$family")"
check "$(gh_writes "$cmds" 'release (create|new|edit)' "$repo/releases(/[0-9]+)?\$")" "$(dirname "$0")/release-body.sh"
# the words read a variable the command assigns as its value: EP=graphql; gh api "$EP" calls GraphQL
unread "$cmds"$'\n'"$parts"
# what a hook that passes prints to stderr reaches no one: the session reads this beside the call's result
[ -z "$unasked" ] ||
	jq -n --arg context "$unasked" '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext: $context}}'
exit 0

