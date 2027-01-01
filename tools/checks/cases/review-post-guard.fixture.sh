#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, a checkout whose origin is luainkernel/lunatik and the texts
# review-post-guard.cases posts: a comment and a review
# that open with the note, one that asks a third party with no access named as failed and one that names it and the addressee, one with the note at its end, as an issue filed elsewhere carries it, one with
# a decision whose recommendation rests on what its option adds, the line the note replaced, a review whose inline comment lacks the note, a dismissal as JSON with the note and
# one without it, and under sub/, read only
# after a cd into it, the comment that opens with the note; under vault/, a clone of
# a private repository, acme/vault, and a comment that opens with the note and names it, there and
# beside it, and under ledger/, a checkout of acme/ledger; comments that open with the note and name
# acme/ledger#4 at a line's start, a URL of acme/intranet, acme/brochure beside the path tools/checks, acme/unknown and a
# raw file's URL of acme/ledger, and a review whose
# inline comment names acme/ledger; u-*.md and u-*.json, reviews whose body links a commit the cases' gh answers
# for, each named for it, the JSON with the inline comments that link one too; approve.json and changes.json,
# the JSON of a review with that event, and pending.json, of one with none.
#
# Beside them post.sh, a script that patches an issue, read.sh, one that only reads, and quoted.sh, one that only
# quotes a write.
#
# Usage: bash tools/checks/cases/review-post-guard.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
cd "$1" || exit 1
git init -q . && git remote add origin https://github.com/luainkernel/lunatik.git || exit 1
note='> [!NOTE]
> This comment was written by an LLM, not a human.'
printf '%s\n\nThe callback returns the queue and the slice.\n' "$note" > note.md
printf 'The callback returns the queue and the slice.\n\n%s\n' "$note" > late.md
printf '(posted by an agent, not by @lneto)\n\nThe callback returns the queue and the slice.\n' > line.md
printf '%s\n\nThe maintainer asked the administrator of the test machines to revert them.\n' "$note" > third.md
printf '%s\n\nsudo -n true failed: Permission denied. Ask the administrator, @alice, to revert the test machines.\n' "$note" > third-named.md
printf '%s\n\nDecision D733: whether a stop holds for a script whose files changed.\n\nD733A) a clause in the guide.\nD733B) a record in the root.\n\n🔎 defect: refused whole: A; A reading found it, no run reproduced it; the tree has one caller and no known consumer uses it.\n\nRecommendation: D733 A, because over B it adds nothing to the root.\n' "$note" > merit.md
printf '%s\n\nDecision D733: whether a stop holds for a script whose files changed.\n\nD733A) a clause in the guide.\nD733B) a record in the root.\n\nRecommendation: D733 B, because over A the stop takes down the runtime the run started.\n' "$note" > merit-bare.md
printf '%s\n\nDecision D733: whether a stop holds for a script whose files changed.\n\nD733A) a clause in the guide.\nD733B) a record in the root.\n\n🔎 defect: refused whole: A; A reading found it, no run reproduced it; the tree has one caller and no known consumer uses it.\n\nRecommendation: D733 B, because over A the stop takes down the runtime the run started.\n' "$note" > merit-line.md
mkdir -p sub
cp note.md sub/post.md
# the item of the decision merit-line.md posts, the reader's run that passed it, and the item edited after it
printf '%s\n' 'D733. Whether a stop holds?' '📌 the script changed' '❗ the runtime stays' 'A) the stop' 'B) a clause' \
	'over B: the stop takes down the runtime.' > asked.md || exit 1
sed 's/takes down/stops/' asked.md > unread.md || exit 1
bash "$cases/reader-run.sh" reader.jsonl asked.md D733 \
	'{"reasons":[{"line":"B","claim":"the runtime","searched":"the tree","found":"a:1","word":"holds"}],"settled":[]}' || exit 1
git init -q vault && git -C vault remote add origin https://github.com/acme/vault.git || exit 1
printf '%s\n\nThe vault loader calls the callback.\n' "$note" > vault.md
cp vault.md vault/vault.md
git init -q ledger && git -C ledger remote add origin https://github.com/acme/ledger.git || exit 1
cp vault.md ledger/vault.md

review=$(printf '%s\n\n@author, requesting changes.' "${note/comment/review}")
comment=$(cat note.md)
jq -n --arg body "$review" --arg comment "$comment" \
	'{event: "COMMENT", body: $body, comments: [{path: "a.c", line: 1, side: "RIGHT", body: $comment}]}' > review.json
jq -n --arg body "$review" \
	'{event: "COMMENT", body: $body, comments: [{path: "a.c", line: 1, side: "RIGHT", body: "The callback returns."}]}' \
	> bare.json
jq '.event = "APPROVE"' review.json > approve.json
jq '.event = "REQUEST_CHANGES"' review.json > changes.json
jq 'del(.event)' review.json > pending.json
jq -n --arg message "$comment" '{event: "DISMISS", message: $message}' > dismiss.json
jq -n '{event: "DISMISS", message: "It reads clean."}' > bare-dismiss.json
printf '%s\n\nacme/ledger#4 calls the callback.\n' "$note" > ledger.md
printf '%s\n\nThe loader of https://github.com/Acme/Intranet/pull/2 calls the callback.\n' "$note" > intranet.md
printf '%s\n\nThe loader of acme/brochure, under tools/checks, calls the callback.\n' "$note" > brochure.md
printf '%s\n\nThe loader of acme/unknown calls the callback.\n' "$note" > unknown.md
printf '%s\n\nhttps://raw.githubusercontent.com/acme/ledger/HEAD/loader.c calls the callback.\n' "$note" > raw.md
jq -n --arg body "$review" --arg comment "$(cat ledger.md)" \
	'{event: "COMMENT", body: $body, comments: [{path: "a.c", line: 1, side: "RIGHT", body: $comment}]}' > ledger.json
# a review's body in u-<name>.md, and the JSON of a review with that body in u-<name>.json, linking
# the commit <sha> of the pull request's repository in its body and each <inline> sha in a comment of its own
linking() {
	local name=$1 sha=$2 url=https://github.com/luainkernel/lunatik/commit
	shift 2
	printf '%s\n\nThe callback returns, %s/%s\n' "${note/comment/review}" "$url" "$sha" > "u-$name.md"
	for inline; do
		printf '%s\n\n%s/%s\n' "$note" "$url" "$inline"
	done | jq -Rs --arg body "$(cat "u-$name.md")" --arg note "$note" \
		'{event: "COMMENT", body: $body,
			comments: (split($note) | map(select(length > 0) | {path: "lib.lua", line: 11, side: "RIGHT", body: ($note + .)}))}' \
		> "u-$name.json"
}
linking line f100000 f100000000000000000000000000000000000000
linking body f100000
linking outside f200000
linking nofiles f300000
linking half 'f500000 https://github.com/luainkernel/lunatik/commit/f100000' f100000
linking stacked f400000 f900000
linking added f450000
linking shifted f800000
linking insert f500000
linking edge f600000
linking diverged c0de000
linking own 0f10000
linking squash 0f30000
linking amend 0f40000
linking head 2ead000
linking later 0f20000
linking author 0a10000
linking unread 0e40000
linking named f700000
jq '.commit_id = "3ead000"' u-named.json > u-commit.json
sed 's,/commit/f100000,/pull/900/commits/F100000,' u-body.md > u-pulls.md
sed 's,luainkernel/lunatik/commit,acme/brochure/commit,' u-body.md > u-elsewhere.md

printf 'body=$(gh api repos/o/r/issues/1 --jq .body)\ngh api -X PATCH repos/o/r/issues/1 -F body=@note.md\n' > post.sh
printf '# gh pr create opens one\ngh api --paginate repos/o/r/issues --jq ".[].title" | grep -F x\ngh pr view 1\n' > read.sh
cp "$cases/quoted.sh" . || exit 1
printf 'git push -q "$1:work/tree.git" HEAD:refs/runs/one\n' > ship.sh
printf 'git push -q /srv/mirror.git HEAD:refs/runs/one\n' > local.sh
printf 'git push origin HEAD\n' > push.sh
printf '# see the next line \\\ngit push origin HEAD\n' > hidden.sh
printf '# gh api \\\n# git push origin HEAD\n' > commented.sh
# ho\tme/, a home directory whose name holds a backslash, with post.sh and read.sh under d/
mkdir -p 'ho\tme/d' && cp post.sh read.sh 'ho\tme/d/' || exit 1

