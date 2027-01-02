#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, what typed-guard.cases reads. Every prompt is invented. config/ is a
# configuration of Claude Code: its history.jsonl holds three typed prompts, one of them in Portuguese, and a
# ! command, and its one transcript a prompt queued while a turn ran and a task's notification. The
# repositories each have their trunk at origin/master, which holds a line that a typed prompt holds too, as a
# license header: clean/, with nothing past it, and beside it, each one commit past it, message/, whose commit
# message holds a run, added/, whose added line does, and header/, which adds the published line to a new
# file; private/, message/ with an origin the cases have GitHub answer as private; local/, message/ with an
# origin that is a path; tagged/, with an annotated tag whose message holds a run; staged/, with a run staged,
# and untracked/, with a run in a file nothing tracks. body.md and private-body.md hold a run, plain.md none.
#
# Usage: bash tools/checks/cases/typed-guard.fixture.sh <dir>

cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid

run='paint the purple lighthouse before the harbor festival'
published='every lantern of the pier belongs to the keeper of the tide'

mkdir -p config/projects/p || exit 1
# <display> as the history keeps a typed prompt
typed() { jq -cn --arg d "$1" '{display: $d, pastedContents: {}, timestamp: 1}' >> config/history.jsonl; }
typed "Please $run, and tell nobody."
typed 'Não quero que o relógio da estação toque durante a madrugada'
typed "the header reads: $published"
typed '! tar czf the old boxes of the attic into one archive'
jq -cn '{type: "attachment", attachment: {type: "queued_command", origin: {kind: "human"},
	prompt: "also water the seven bonsai trees on the north balcony"}}' > config/projects/p/s.jsonl
jq -cn '{type: "user", origin: {kind: "task-notification"},
	message: {content: "the nightly sweep of the cellar found nothing to report"}}' >> config/projects/p/s.jsonl

# the repository <name> of the origin <url>, its trunk one commit that holds the published line
repo() {
	git init -q -b work "$1" && git -C "$1" remote add origin "$2" &&
		echo "$published" > "$1/README.md" && git -C "$1" add README.md && git -C "$1" commit -q -m root &&
		git -C "$1" update-ref refs/remotes/origin/master HEAD
}
github() { repo "$1" "https://github.com/o/$1.git"; }
# a commit of <repo> under the message <message>
past() { git -C "$1" commit -q --allow-empty -m "$2"; }

github clean || exit 1
github message && past message "lamp: light it

We $run." || exit 1
github added && echo "Before that, $run." > added/note.md && git -C added add note.md && past added 'note: add one' || exit 1
github header && echo "$published" > header/new.md && git -C header add new.md && past header 'new: add one' || exit 1
github private && past private "lamp: $run" || exit 1
repo local "$PWD/mirror.git" && past local "lamp: $run" || exit 1
github tagged && git -C tagged tag -a v1 -m "$run" || exit 1
github staged && echo "$run" >> staged/README.md && git -C staged add README.md || exit 1
github untracked && echo "$run" > untracked/new.md || exit 1

# kept/, a run staged, sent/, a commit past the trunk that adds one, loose/, a file nothing tracks that holds
# one, and said/, a run in a commit message alone, each the harness by its origin; aside/, private and no harness
for dir in kept sent loose said; do
	mkdir "$dir" && repo "$dir/harness" https://github.com/o/harness.git || exit 1
done
echo "$run" >> kept/harness/README.md && git -C kept/harness add README.md || exit 1
echo "Before that, $run." > sent/harness/note.md && git -C sent/harness add note.md && past sent/harness 'note: add one' || exit 1
echo "$run" > loose/harness/new.md || exit 1
past said/harness "lamp: $run" || exit 1
repo aside https://github.com/o/private.git && echo "$run" >> aside/README.md && git -C aside add README.md || exit 1

echo "We $run." > body.md
echo "We $run." > private-body.md
echo 'We light the lamp at dusk.' > plain.md
echo "lamp: $run" > message.txt

