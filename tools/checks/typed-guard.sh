#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PreToolUse (Bash) hook: refuses a commit, a push or a write to GitHub that takes to a repository that is
# not private a run of words of a prompt typed to a session; what a person types to a session is not for
# publication, and a session that quotes it into a message, a body or a file publishes it. This blocks
# (exit 2) such a call where its text repeats, in a row, RUN words of one prompt, and names where the run
# stands and never its words; silent (exit 0) on everything else. No marker lifts it: a word changed ends a
# run.
#
# The prompts are those of the Claude Code configuration of the host, CLAUDE_CONFIG_DIR else ~/.claude, of
# every project and session, so an agent of a workflow is held by what was typed to the session that
# launched it: history.jsonl, which keeps what was typed and holds a long paste apart, and the entries the
# transcripts mark as a person's, which hold also what was queued while a turn ran, pastes included. A
# line that opens with ! is a command and not read. A word is what blanks, = and " delimit, in lower case,
# the accents of Latin letters and the punctuation at its ends dropped. A run the repository already publishes,
# in a file or a message of the trunk of its remote as the checkout last fetched it, as a license header,
# passes.
#
# The text of a commit, or of a tag given a message, is the command and the file -F names, and for a commit
# the lines staged, those not staged that -a, a path of its words or a git add of the call takes, and the
# untracked files that add stages. That of a push is, of each commit the target's remote-tracking refs do not
# hold, or origin's where it has none, the message and the lines it adds, the message of an annotated tag
# and the names of the refs, and under --tags, --mirror or --follow-tags the message of every annotated tag.
# That of a write by gh is the command and each file a word of it names; a body file it cannot read, as one
# the same call writes, is refused. Only a target on github.com is held, and GitHub is asked for its
# visibility only where a run is found or a file cannot be read; no answer reads as public, so
# GH_TOKEN=$(cat <file>) before the command lets a private one be told.
#
# Not seen: a run shorter than RUN, a paraphrase or a translation; words typed as the answer to a question
# tool or as the reason of a refused call, or typed on another host; a write by a tool that is not Bash; a
# text the shell or a program writes into a gh command, which pr-body-guard.sh refuses; the writes a script
# of the harness makes; what a command of the call writes or checks out ahead of its own commit or push,
# since the tree is read before the call runs; and a private repository made public later.

input=$(cat)

. "$(dirname "$0")/commands.sh"

case "$(command_words "$input")" in
	*git*|*gh*) ;;
	*) exit 0 ;;
esac
command -v jq > /dev/null || exit 0

# the words in a row that make a run
RUN=6

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
command=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
cwd=$(input_cwd "$input")
cmds=$(words "$input")

# the awk functions that read the words of a text, each run of n of them handed to run() with the place of
# its first word; a run does not cross a call of reset()
WORDS='
	function reset() { count = 0 }
	function feed(s, place,   part, m, i, w) {
		# the UTF-8 bytes of the accented Latin letters, both cases
		if (index(s, "\303")) {
			gsub(/\303[\200-\204\240-\244]/, "a", s)
			gsub(/\303[\207\247]/, "c", s)
			gsub(/\303[\210-\213\250-\253]/, "e", s)
			gsub(/\303[\214-\217\254-\257]/, "i", s)
			gsub(/\303[\222-\226\262-\266]/, "o", s)
			gsub(/\303[\231-\234\271-\274]/, "u", s)
		}
		# a newline written as its escape, and the = and the quote that join a word to an option or a field
		if (index(s, "\\"))
			gsub(/\\[nrt]/, " ", s)
		m = split(tolower(s), part, /[ \t\r="]+/)
		for (i = 1; i <= m; i++) {
			w = part[i]
			sub(/^[^a-z0-9]+/, "", w)
			sub(/[^a-z0-9]+$/, "", w)
			if (w == "")
				continue
			count++
			at[count % n] = place
			if (count <= n)
				run_of = count == 1 ? w : run_of " " w
			else
				run_of = substr(run_of, index(run_of, " ") + 1) " " w
			if (count >= n)
				run(run_of, at[(count + 1) % n])
		}
	}'

# the prompts typed on this host, one a line
prompts() {
	local config=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
	[ ! -f "$config/history.jsonl" ] || jq -rR 'fromjson? | .display // empty | select(startswith("!") | not) |
		gsub("[\\n\\r\\t]+"; " ") | gsub("\\[(Pasted text|Image) #[0-9]+[^]]*\\]"; "\n")' "$config/history.jsonl"
	grep -shF '"kind":"human"' "$config"/projects/*/*.jsonl | jq -rR 'fromjson? |
		if .type == "user" and .origin.kind == "human" and (.isSidechain | not) then .message.content
		elif .type == "attachment" and .attachment.type == "queued_command" and .attachment.origin.kind == "human"
		then .attachment.prompt else empty end |
		if type == "string" then . else [.[]? | select(.type == "text") | .text] | join(" ") end |
		select(startswith("!") | not) | gsub("[\\n\\r\\t]+"; " ")'
}

# the text of the write being read, a line "<label> <line> <text>", tabs between: a run does not cross a
# change of label or a gap in the lines. The lines of the file <path> under the label <label>
text() {
	[ -f "$2" ] && grep -Iq . "$2" && label=$1 awk '{ print ENVIRON["label"] "\t" NR "\t" $0 }' "$2" >> "$tmp/text"
}

# the messages and the added lines of the git log or git diff on stdin, each commit opened by a line \001<hash>
# and its message closed by a line \002
added() {
	awk '
	/^\001/ { commit = "commit " substr($0, 2) " "; message = 1; line = 0; next }
	/^\002/ { message = 0; next }
	message { print commit "message\t" ++line "\t" $0; next }
	/^diff --git / { hunk = 0; next }
	!hunk && /^\+\+\+ / { file = substr($0, 7); sub(/\t$/, "", file); next }
	/^@@ / { hunk = 1; split($0, h, " "); line = substr(h[3], 2) + 0; next }
	hunk && /^\+/ { print commit file "\t" line++ "\t" substr($0, 2) }' >> "$tmp/text"
}

DIFF='--no-color --no-ext-diff --no-textconv --src-prefix=a/ --dst-prefix=b/ -U0'

# where a run of the text of the write stands, a line "<label>:<line>" each, but a run the file <published>
# holds
found() {
	[ -f "$tmp/prompts" ] || prompts > "$tmp/prompts"
	awk -F '\t' -v n="$RUN" "$WORDS"'
	function run(key, place) {
		if (stage == 1) {
			if (!(key in held))
				held[key] = place
		} else if (stage == 2)
			delete held[key]
		else if (key in held)
			print held[key]
	}
	stage == 1 {
		if ($1 != label || $2 > line + 1)
			reset()
		label = $1
		line = $2
		feed(substr($0, length($1) + length($2) + 3), $1 ":" $2)
		next
	}
	{
		if (stage == 3 || FNR == 1)
			reset()
		feed($0)
	}' stage=1 "$tmp/text" stage=2 "${1:-/dev/null}" stage=3 "$tmp/prompts" | sort -u
}

# the files and the messages of the trunk of the remote of the checkout <dir> that is the repository <slug>,
# nothing where <dir> has none
published() {
	local remote url ref
	for remote in $(git -C "$1" remote 2> /dev/null); do
		url=$(git -C "$1" remote get-url "$remote") && url=$(slug "$url") && [ "${url,,}" = "${2,,}" ] || continue
		for ref in HEAD master main; do
			ref=refs/remotes/$remote/$ref
			git -C "$1" rev-parse -q --verify "$ref" > /dev/null || continue
			git -C "$1" grep -h -I -e '' "$ref" -- ':/'
			git -C "$1" log --format=%B "$ref" --
			return
		done
	done
}

# whether the repository <owner>/<name> may be read by anyone: one GitHub does not answer for as private or
# internal, or none named
public() {
	local seen
	[ -n "$1" ] || return 0
	seen=$(GH_TOKEN=$(gh_token "$input") timeout 20 gh api "repos/$1" --jq .visibility 2> /dev/null)
	[ "$seen" != private ] && [ "$seen" != internal ]
}

# refuses the call where the text of the write to the repository <slug>, which the checkout <dir> may hold,
# holds a run and <slug> is public, then empties the text. GitHub and the trunk are read only where a run is
# found
judge() {
	local places
	[ -s "$tmp/text" ] || return 0
	places=$(found)
	if [ -n "$places" ] && public "$1"; then
		published "$2" "$1" > "$tmp/published"
		places=$(found "$tmp/published")
	else
		places=
	fi
	rm -f "$tmp/text"
	[ -n "$places" ] || return 0
	{
		echo "typed-guard: the text bound for ${1:-a repository the guard cannot name}, which GitHub does not answer as private, repeats $RUN words in a row of a prompt typed to a session, at:"
		head -n 10 <<< "$places" | sed 's/^/  /'
		echo "typed-guard: a public text carries no person's words: say what changes and why in your own, a line of a file or a message among them, and run the command again. The words are not printed here."
	} >&2
	exit 2
}

# owner/name of a URL of github.com, nothing for a URL the shell writes; status 1 for one of elsewhere
slug() {
	case $1 in
		*'$'*) ;;
		*github.com[:/]*) sed -E 's#^.*github\.com(:[0-9]+)?[:/]+##; s#/+$##; s#\.git$##' <<< "$1" ;;
		*) return 1 ;;
	esac
}

printf '%s' "$command" > "$tmp/command"

# a commit and a tag: what they record, read before a push of the same call sends it
staged=$(git_words "$cmds" "$cwd" add)
while IFS=$'\t' read -r verb dir line; do
	# a tag is read only where an option gives it a message
	[[ $verb == commit || " $line" =~ \ (-[a-zA-Z]*[mF]|--(message|file)) ]] || continue
	url=$(git -C "$dir" remote get-url --push origin 2> /dev/null) && repo=$(slug "$url") || continue
	text "the command" "$tmp/command"
	read -ra W <<< "$line"
	for ((i = 0; i < ${#W[@]}; i++)); do
		case ${W[i]} in
			--file=*) file=${W[i]#*=} ;;
			--file) file=${W[++i]} ;;
			-[a-zA-Z]*F*|-F*) file=${W[i]#*F}; [ -n "$file" ] || file=${W[++i]} ;;
			*) continue ;;
		esac
		file=${file//$US/ }
		[[ $file == /* ]] || file=$dir/$file
		text "the message file" "$file"
	done
	[ "$verb" = commit ] || { judge "$repo" "$dir"; continue; }
	git -C "$dir" diff $DIFF --cached 2> /dev/null | added
	adds=$(printf '%s\n' "$staged" | dir=$dir awk -F '\t' '$1 == ENVIRON["dir"] { print $2 }')
	# past the index: every tracked file with -a, else those its words and the call's git add name; one diff
	# a word, since a word outside the tree fails its diff
	read -ra A <<< "$line ${adds//$'\n'/ }"
	[[ $adds != *'$'* ]] || A+=(-a)
	for word in "${A[@]}"; do
		[[ ! $word =~ ^-[a-zA-Z]*[aAu] && $word != --all && $word != --update ]] || word=:/
		[[ $word == -* ]] || git -C "$dir" diff $DIFF -- "${word//$US/ }" 2> /dev/null
	done | added
	top=$(git -C "$dir" rev-parse --show-toplevel 2> /dev/null)
	while IFS= read -r path; do
		git -C "$top" ls-files --error-unmatch -- "$path" > /dev/null 2>&1 || text "$path" "$top/$path"
	done < <(printf '%s' "${adds:+$adds$'\n'}" | while read -ra A; do
		git -C "$dir" add -n --ignore-missing "${A[@]//$US/ }" 2> /dev/null
	done | sed -n "s/^add '\(.*\)'\$/\1/p")
	judge "$repo" "$dir"
done < <(for verb in commit tag; do git_words "$cmds" "$cwd" "$verb" | sed "s/^/$verb\t/"; done)

# a push: what the commits and the names it sends hold
while IFS=$'\t' read -r dir line; do
	git -C "$dir" rev-parse --git-dir > /dev/null 2>&1 || continue
	push_read "$line"
	[[ " ${PUSH_OPTS[*]} " != *" --delete "* ]] || continue
	remote=${PUSH_ARGS[0]:-}
	if [ -z "$remote" ]; then
		branch=$(git -C "$dir" symbolic-ref --short -q HEAD)
		remote=$(git -C "$dir" config "branch.$branch.pushRemote" || git -C "$dir" config remote.pushDefault ||
			git -C "$dir" config "branch.$branch.remote" || echo origin)
	fi
	if url=$(git -C "$dir" remote get-url --push "$remote" 2> /dev/null); then
		name=$remote
	else
		url=$remote name=origin
	fi
	repo=$(slug "$url") || continue
	[ -n "$(git -C "$dir" for-each-ref --count=1 "refs/remotes/$name")" ] || name=origin
	revs=()
	for spec in "${PUSH_ARGS[@]:1}"; do
		src=${spec%%:*}
		src=${src#+}
		[ -n "$src" ] || continue
		printf '%s\n' "${spec#*:}" | tr '_/-' ' ' > "$tmp/ref"
		text "the name of a ref" "$tmp/ref"
		git -C "$dir" rev-parse -q --verify "$src^{commit}" > /dev/null 2>&1 || src=HEAD
		if [ "$(git -C "$dir" cat-file -t "$src" 2> /dev/null)" = tag ]; then
			git -C "$dir" cat-file tag "$src" > "$tmp/tag"
			text "the tag $src" "$tmp/tag"
		fi
		revs+=("$src")
	done
	case " ${PUSH_OPTS[*]} " in *" --all "*|*" --mirror "*|*" --branches "*) revs+=(--branches) ;; esac
	case " ${PUSH_OPTS[*]} " in *" --tags "*|*" --mirror "*) revs+=(--tags) ;; esac
	[ ${#revs[@]} -gt 0 ] || [ ${#PUSH_ARGS[@]} -gt 1 ] || revs=(HEAD)
	# which of the annotated tags these send is the remote's to say, so all are read
	case " ${PUSH_OPTS[*]} " in *" --tags "*|*" --mirror "*|*" --follow-tags "*)
		git -C "$dir" for-each-ref --format='%(if:equals=tag)%(objecttype)%(then)%(contents)%(end)' refs/tags > "$tmp/tag"
		text "the message of a tag" "$tmp/tag" ;;
	esac
	[ ${#revs[@]} -eq 0 ] ||
		git -C "$dir" log $DIFF -p --remerge-diff --format=$'\001%h%n%B%n\002' "${revs[@]}" --not \
			--remotes="$name" -- 2> /dev/null | added
	judge "$repo" "$dir"
done < <(git_pushes "$cmds" "$cwd")

# a write by gh: what the command and the files it names hold
writes='(issue|pr|release|gist|repo|label) (create|new|edit|comment|review|close|reopen|merge|revert|upload)'
while IFS= read -r post; do
	[ -n "$post" ] || continue
	read -ra W <<< "$post"
	repo=$(gh_target "$post" "$input")
	case "${W[1]} ${W[2]}" in
		"api repos/"*) ;;
		api\ *|gist\ *|"repo create"|"repo new") repo= ;;
	esac
	text "the command" "$tmp/command"
	dir=$(gh_cwd "$input" "$post")
	unread=
	for word in "${W[@]:3}"; do
		file=${word//$US/ }
		[[ $file != --*=* ]] || file=${file#*=}
		field=
		[[ $file != [A-Za-z_]*=@* ]] || { file=${file#*=@}; field=1; }
		[[ $file == /* ]] || file=$dir/$file
		if [ -f "$file" ]; then
			text "${file##*/}" "$file"
		elif [ -n "$field" ]; then
			unread=$file
		fi
	done
	while read -r _ file; do
		file=${file//$US/ }
		[[ $file == - && $command == *'<<'* ]] && continue
		[[ $file == /* ]] || file=$dir/$file
		[ -f "$file" ] || unread=$file
	done < <(gh_body "$post" | grep -E '^(file|input) ')
	# a query of graphql writes only where it holds a mutation
	[ "${W[1]} ${W[2]}" != "api graphql" ] || [ -n "$unread" ] || grep -qw mutation "$tmp/text" || { rm -f "$tmp/text"; continue; }
	if [ -n "$unread" ] && public "$repo"; then
		echo "typed-guard: the write to ${repo:-a repository the guard cannot name} takes its text from ${unread#"$SELF_WRITTEN"}, which the guard cannot read: write the file in a command of its own first, and name it by its path." >&2
		exit 2
	fi
	judge "$repo" "$dir"
done < <(gh_writes "$(gh_commands "$input" words)" "$writes" .)
exit 0

