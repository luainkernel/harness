#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A tracked file carries the tree, not the machine it was written on: an absolute
# path in a home directory, a password handed to sudo, a credential read out of a
# file or carried inside a URL, a literal shaped like a token of GitHub, AWS,
# Anthropic or Slack, or like a PEM private key, the name of a private repository
# this tree cannot see, or a generated artifact forced past .gitignore. Whatever
# is committed is read by everyone who clones, and a credential committed once is
# a credential rotated.
#
# A gate, not a heuristic: any finding exits 1 and the commit fails. It prints the
# file, the line and the rule, never the text that matched, which would otherwise
# reach a terminal, a CI log and a pull request annotation. Binaries and files it
# cannot read are skipped, so callers can pass any path.
#
# The private repositories come from LUNATIK_CONSUMERS, a colon separated list
# of the machine's clones of them, and that rule is silent where the variable is
# unset: the names live on the machine holding the clones, the only one that can
# leak them.
#
# A file the project's vendored key names, code another project wrote (project.sh), carries that
# author's home and is not read for it; a credential committed in one is still committed, so every
# other rule reads it. A run that read no file says so on stderr, so a gate that read nothing does
# not read as one that found nothing.
#
# The working tree is read by default; CHECK_STAGED=1 reads the index instead, so
# the commit gate sees what is committed and not a file edited after staging. The
# ignored-artifact rule is a fact about the path rather than a line, and reads the
# index only: .gitignore keeps a build output out of the tree, and only git add -f
# puts one back. --no-index is what lets it fire, since git stops reporting a path
# as ignored once the index carries it.
#
# Usage: bash tools/checks/machine-leak.sh <file>...
#        CHECK_STAGED=1 bash tools/checks/machine-leak.sh <file>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
vendored=$(project_conf vendored)

status=0
scanned=0

if [ -n "$CHECK_STAGED" ]; then
	staged=$(mktemp)
	trap 'rm -f "$staged"' EXIT
fi

quote() { sed 's/[][\.*+?(){}|^$]/\\&/g'; }

consumers=""
if [ -n "$LUNATIK_CONSUMERS" ]; then
	# a clone named after something this tree already carries would flag the tree itself
	tracked=$(git ls-files -z | tr '/\0' '\n\n' | sed -n 'p; s|\.[^.]*$||p' | sort -u)
	for dir in $(echo "$LUNATIK_CONSUMERS" | tr ':' ' '); do
		consumers="$consumers|$(printf '%s' "$dir" | quote)"
		base=$(basename "$dir")
		printf '%s\n' "$tracked" | grep -qxF "$base" && continue
		git grep -qIwF -e "$base" HEAD >/dev/null 2>&1 && continue
		consumers="$consumers|(^|[^[:alnum:]_])$(printf '%s' "$base" | quote)([^[:alnum:]_]|$)"
	done
	consumers=${consumers#|}
fi

# a password's key in any case before its separator, past the quote, escaped by any run of
# backslashes, and the index's bracket that close a key code quotes; a key negated before a word, a
# path or the end of the line, or closed by a quote and joined to a name by a +, holds no password,
# and what follows it is still read
key='[Pp][Aa][Ss][Ss]([Ww][Oo][Rr][Dd]|[Ww][Dd])(\\*["'\''])?]?[[:space:]]*(is|=|:)'
unkeyed="s/(\\<no|\\<NO|No)[[:space:]]*${key}[[:space:]]*([[:alnum:]_.\/~]|\$)/\\5/g; s/${key}[\"'][[:space:]]*\\+[[:space:]]*([[:alpha:]_])/\\4/g"

scan() {	# rule, pattern, what the rule says, the lines it reads where they are not the file's
	local n
	for n in $(grep -nIE "$2" "${4:-$src}" | cut -d: -f1); do
		echo "$file:$n: $1: $3"
		status=1
	done
}

for file in "$@"; do
	if [ -n "$CHECK_STAGED" ]; then
		git show ":0:$file" > "$staged" 2>/dev/null || continue
		src=$staged
		if git check-ignore -q --no-index -- "$file" 2>/dev/null; then
			echo "$file: ignored-artifact: .gitignore keeps this path out of the tree; a generated artifact is rebuilt, never committed"
			status=1
		fi
	else
		[ -f "$file" ] || continue
		src=$file
		# ./ keeps a name that opens with a hyphen from being read as an option
		[[ $src != -* ]] || src=./$src
	fi
	scanned=$((scanned + 1))

	# a web page's address names a path on its host's server, as https://www.example.com/en/home/
	# does, and not a home directory: the address, a host and the characters a path may hold, leaves
	# the line before the home is looked for; its query and its fragment stay, since a local path is
	# handed there as a value, as ?folder=/home/<user>/<project> hands one, and a file:// address,
	# which names no host, stays
	[ -n "$vendored" ] && [[ $file =~ $vendored ]] ||
		scan home-path '/(home|Users)/[A-Za-z0-9._-]+|/root/[A-Za-z0-9._-]+' \
			'an absolute path in a home directory names one machine; take it from an argument or $HOME' \
			<(sed -E 's|https?://[A-Za-z0-9.:@_-]+[A-Za-z0-9._~:/@!$&*+,;=%-]*||g' "$src")
	scan sudo-password "sudo([[:space:]]+-[[:alnum:]]+)*[[:space:]]+-[A-Za-z]*S|$key" \
		'a password handed to sudo; a machine that needs one says so in its own untracked notes' \
		<(sed -E "$unkeyed" "$src")
	scan credential-file '\$\([[:space:]]*(cat|head|tr)[^)]*(token|secret|credential|passwd)' \
		'a credential read out of a file; take it from the environment, as GH_TOKEN is taken'
	scan url-credential '://[^/[:space:]]+:[^/[:space:]@]+@' \
		'a credential carried inside a URL'
	scan secret-literal 'gh[pousr]_[A-Za-z0-9]{16,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[A-Z0-9]{12,}|sk-ant-[A-Za-z0-9_-]{16,}|(xox[abepr]|xapp|xwfp)-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----' \
		'a literal shaped like a credential'
	[ -n "$consumers" ] && scan consumer-clone "$consumers" \
		'names a repository from $LUNATIK_CONSUMERS; a clone this tree cannot see is named nowhere in it'
done

[ $scanned -gt 0 ] || echo "machine-leak: no file given was in scope, so nothing was read" >&2

exit $status

