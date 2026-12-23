#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what ste.cases runs the check in: hand, documents read whole or as
# files a caller holds; a checkout for each change the check reads in an index; a checkout for each key of
# .agents/harness.conf; and out.sh, which a case names as its BASH_ENV to compare what the check prints with
# the lines EXPECT holds.
#
# Usage: bash tools/checks/cases/ste.fixture.sh <dir>

dir=$1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
# 26 words, one past the bound
long='a b c d e f g h i j k l m n o p q r s t u v w x y z.'
six='One. Two. Three. Four. Five. Six.'
# a line past each bound that a line holds
bad=$(printf '%s\n\nThis one; that one.\n\nIt is not what we don'\''t do.' "$long")

mkdir "$dir/hand" && cd "$dir/hand" || exit 1
printf '%s\n\nThis; that; those.\n\nIt isn'\''t.\n\n%s Seven.\n' "$long" "$six" > every.md
printf '%s\nA short line.\n' "$long" > held.md
printf '%s\nSeven.\n' "$six" > seventh.md

# <repo> <before> <after>: what <before> writes to <repo>.md, $f, committed, and what <after> makes of it
# staged
changed() {
	f=$1.md
	git init -q "$dir/$1" && cd "$dir/$1" && eval "$2" && git add -A . && git commit -q --allow-empty -m base &&
		eval "$3" && git add -A . || exit 1
}
old='printf "%s\n\n%s Seven.\n" "$bad" "$six" > "$f"'
changed clean "$old" 'printf "\nA short line.\n" >> "$f"'
changed added "$old" 'printf "\n%s\n\nHere; there.\n\nWe can'\''t.\n" "$long" >> "$f"'
changed paragraph 'printf "%s\n" "$six" > "$f"' 'printf "Seven.\n" >> "$f"'
changed inside 'printf "a b c d e f g h i j k l m\nn o p q r s t u v w x y z.\n" > "$f"' \
	'printf "a b c d e f g h i j k l m\nN o p q r s t u v w x y z.\n" > "$f"'
changed renamed "$old" 'git mv "$f" moved.md'
changed unstaged ':' 'echo "A short line." > "$f"'
printf '%s\n' "$long" > "$dir/unstaged/unstaged.md"
changed cleaned ':' 'printf "%s\n" "$long" > "$f"'
echo 'A short line.' > "$dir/cleaned/cleaned.md"
changed based "$old" 'printf "\n%s\n" "$long" >> "$f" && git add "$f" && git commit -q -m long'

# the directory of the staged document is gone from the working tree
changed gone 'mkdir sub && echo "$long" > sub/gone.md' 'printf "\nThis one; that one.\n" >> sub/gone.md'
rm -r "$dir/gone/sub"

# <repo> <conf>: a checkout whose .agents/harness.conf holds <conf>, with the same prose past every bound in
# <repo>.md, <repo>.txt, notes/<repo>.md and vendor/<repo>.md
conf() {
	git init -q "$dir/$1" && cd "$dir/$1" && mkdir -p .agents notes vendor && printf "$2" > .agents/harness.conf || exit 1
	for path in "$1.md" "$1.txt" "notes/$1.md" "vendor/$1.md"; do
		cp "$dir/hand/every.md" "$path" || exit 1
	done
}
conf default ''
conf off 'ste_words=off\nste_sentences=off\nste_semicolons=off\nste_contractions=off\n'
conf wide 'ste_words=26\nste_sentences=7\nste_semicolons=2\nste_contractions=1\n'
conf tight 'ste_words=2\nste_sentences=off\nste_semicolons=off\nste_contractions=off\n'
conf named 'ste_documents=\\.txt$\n'
conf left 'ste_unread=^notes/\n'
conf vendor 'vendored=^vendor/\n'
conf soon 'ste_words=soon\n'

cat > "$dir/out.sh" <<'OUT'
printed=$(mktemp)
exec 3>&1 > "$printed"
trap 'exec >&3; diff <([ -z "$EXPECT" ] || printf "%s\n" "$EXPECT") "$printed"; rm -f "$printed"' EXIT
unset BASH_ENV
OUT

