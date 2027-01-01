#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the empty directory <dir>, the repository pr-body-guard.cases reads, whose origin is
# luainkernel/lunatik and whose .agents/harness.conf names lib/ and common/ as what a script calls and
# luainkernel/luaebpf and example/titled as other repositories that mount the harness: a binding and the
# example that requires it on master, with the example's README starting it with spawn, a runner, and a
# spec of autogen and an example that requires its table; a commit that changes the binding, which
# origin/fifo and the local branch local-base hold while the local branch fifo stays on master,
# fifo-test, which changes only a test on top of it, spec, which changes the spec, and run and spawn,
# which change the runner's function of that name; master is checked out, with the example's require
# and the README's verb taken out of its working tree, which a change is not read from. Beside them the
# bodies the cases post, one that names the example as examples/<name>, one that names it in backticks,
# one that names it beside a command run under GH_REPO, one that carries its name only as a bare word
# and one that does not carry it, the last again under repos/drafts/, a path that reads as an
# endpoint's, and the JSON gh api sends for each base, each saying why no script is shown; beside
# them, naming the example, one that shows no code and says nothing of it, one that shows it in a fenced
# block, one whose first sentence runs past a plain one, one that carries a cell, and one no reader
# passed, where a reader of the session in session.jsonl passed every other, its transcript where Claude
# Code keeps it; under read/, one such a reader failed, one another agent drafted, one a reader wrote
# before the one it left, which it passed, one a reader of the session in foreign/session.jsonl passed,
# the directory of another checkout, one a reader of sibling.jsonl passed, a session of this checkout, and
# one it changed by a word, one a reader of old.jsonl passed three days ago and one of copied.jsonl, in a file
# written today, one a reader passed with a passage listed, and one a reader of ended.jsonl and one of cycle2.jsonl passed three days ago;
# cleared.jsonl, the transcript of the session a /clear started after the one in ended.jsonl;
# resumed.jsonl, that of a resumed session, which names its own, reopened.jsonl, that of a session a
# /clear started after the one in ended.jsonl and later resumed, which names that one first and its
# own after, and cycle1.jsonl and cycle2.jsonl, each naming the other; under project/, whose
# .agents/harness.conf names body-checker as the reader, one a body-checker passed, in typed.jsonl, and
# one a harness-body-reader passed;
# under review5/, the body a reader of #5 passed and a copy edited after it; under project/, a checkout
# of the repository whose tools/checks carries an examples-named.sh of its own and a stimulus key; under
# sub/, read only after a cd into it, the body that names the example and a GraphQL mutation that
# carries no text. For an edit of #13 of luainkernel/lunatik, the gh on
# stub/ answers local-base as its head, whose change is the binding's. For an issue edit, a gh on
# stub/ that answers the body GitHub has for luainkernel/lunatik#5 and for luainkernel/lua#5, each
# carrying a line untraced.sh fails, and for {owner}/{repo}#29 the first of the two where gh runs in a clone of
# luainkernel/lunatik and the second in other/, the bodies that repeat each, one that holds the line of the first
# twice and one that adds a line, that #25 of
# luainkernel/lunatik is a pull request and every other number of luainkernel an issue, #5 and #26
# of {owner}/{repo} issues where gh runs in a clone of luainkernel/lunatik and pull requests in other/, a
# clone of luainkernel/luaebpf, and that
# forker/harness forks luainkernel/harness and luainkernel/lunatik forks upstream/lunatik, and that
# acme/ledger and other/ledger are private, acme/brochure public and acme/intranet internal; a gh on
# keyed/ answers as stub/'s only with the token in key. For a title, one title.sh passes and one it names, each in
# a file and in the JSON gh api sends, and one that carries a path of a home directory beside one that does not,
# the same; the JSON that opens a pull request with no body, an empty file, that JSON followed by a stray brace and
# that JSON twice; a file of one newline, one of blanks, tabs and line ends, the JSON whose body is a newline,
# null and a line of text; for gh api's other endpoints, a JSON array of labels, a workflow dispatch whose inputs
# name a title and a gist. The gh on stub/ answers the .agents/harness.conf of example/titled, which replaces the decision,
# title, merge and solution conventions, and titled/ is a clone of it carrying that file, and those of example/footed, which
# replaces footer, and example/formed, body, footed/ and formed/ their clones; the gh on once/ answers that of
# example/once, a repository the conf lists too, at its first call alone. Beside them bodies with a footer, with
# five paragraphs, an em dash, a Test plan section and a session link. For a merge, the JSON gh api sends
# with a merge method and a head alone, one with a commit_title and one with a commit_message. For a title of an issue, the gh on
# stub/ answers the open issues of luainkernel/lunatik, and those of {owner}/{repo} where gh runs in a clone of
# it, through the --jq filter of the call: two pages, the second only to --paginate, a pull request among
# them; and the title of each of those and of the closed issues, but of #404, which it does not answer. The
# JSON gh api sends to open an issue under one of those titles, and a file that holds it.
# For a title of a repository whose types key lists its types, the gh on stub/ answers the .agents/harness.conf of
# example/typed, which replaces title too, and typed/ is a clone of it carrying that file, checked out on a branch
# one; the gh answers the head and the base of its pull requests 5 to 8, two, one, marked and gone, and, through
# the --jq filter of the call, the comparison of master with each head but gone, which it fails as GitHub fails a
# branch it does not have, the error's body where the answer would be: two commits, one beside its fixup!, amend!
# and squash! commits, two of which one is marked with a !. Beside them two titles that open with the fixup
# marker, one of them the one commit's subject.
# Under vault/, a clone of a private repository,
# acme/vault, and beside it a body that names it; under crate/, a clone of another owner's, other/crate, and
# beside it a body that names it. Bodies that name acme/ledger#4 at a line's start, a URL of
# acme/intranet, acme/brochure and acme/unknown, the body of luainkernel/lua#5 with a line added that names
# acme/ledger, and the JSON of a release whose name names it. The gh on stub/ answers luainkernel/lunatik as
# public, and examples/spyglass and tools/shade.sh, paths the bodies and titles carry, as no repository GitHub has.
# Under ws/, the workspace of workspace.sh, whose project-wt carries project/'s stimulus key and the finding
# it names.
# Under mounted/, a project whose harness/ mounts the harness, and under layered/, one whose harness/ mounts
# the layer example/layer, which carries the harness at base/ and whose conf lists the layer among the
# repositories that mount it; beside each, the findings the cases post: one about harness/tools/mutate.sh,
# one about harness/tools/layered.sh, one about harness/base/tools/mutate.sh, one about the project's own
# lib/own.lua and tools/mutate.sh, and the JSON gh api sends for the first. mounted/harness/ holds a branch
# guarded, which adds a CONVENTIONS.md, and a copy of the scripts of tools/checks; a bash started with
# mounted.env as its BASH_ENV runs the pr-body-guard.sh of that copy in place of its own script.
#
# Under ruled/, a checkout of the repository whose .agents/harness.conf names doc/issues.md as the file of its
# rules for an issue, bodies a reader of session.jsonl passed as an issue's against that file, one of them the body
# the gh on stub/ answers for #5 with an Update: appended; under its read/, one no reader passed, with the JSON gh
# api sends for it, one passed as a pull request's, one passed as an issue's against another file and a second
# append no reader passed.
#
# In <dir> itself, the scripts the cases run, among them post.sh, which patches an issue, read.sh, which only reads,
# quoted.sh, which only quotes a write, and those that may run the write they quote, or whose write the guard
# cannot tell from one that runs.
#
# Beside them decided.md, the body of an issue that posts a decision, its item in asked.items, which a reader
# of session.jsonl passed, and edited after the read in unread.items.
#
# Usage: bash tools/checks/cases/pr-body-guard.fixture.sh <dir>

cases=$(cd "$(dirname "$0")" && pwd)
cd "$1" || exit 1
export GIT_AUTHOR_NAME=cases GIT_AUTHOR_EMAIL=cases@example.invalid
export GIT_COMMITTER_NAME=cases GIT_COMMITTER_EMAIL=cases@example.invalid
git init -q -b master . || exit 1
git remote add origin https://github.com/luainkernel/lunatik.git
mkdir -p .agents lib/lunatik examples/spyglass tests/fifo autogen
printf 'api=^(lib|common)/\nrepos=luainkernel/luaebpf example/titled example/once example/typed\n' > .agents/harness.conf
printf 'LUNATIK_NEWLIB(fifo, luafifo, &luafifo_class, NULL);\n' > lib/luafifo.c
printf 'local fifo = require("fifo")\n' > examples/spyglass/device.lua
printf 'sudo lunatik spawn examples/spyglass/device\n' > examples/spyglass/README.md
printf 'function runner.run() end\n\nfunction runner.spawn() end\n' > lib/lunatik/runner.lua
printf 'return {\n\t{ header = "uapi/linux/foo.h", prefix = "FOO_", module = "foo" },\n}\n' > autogen/specs.lua
printf 'local foo = require("linux.foo")\n' > examples/gauge.lua
printf 'run_test fifo/bounds\n' > tests/fifo/run.sh
git add lib examples tests autogen && git commit -q -m binding || exit 1
git update-ref refs/remotes/origin/master master
git branch fifo

printf '/* the buffer */\n' >> lib/luafifo.c
git commit -q -am buffer || exit 1
git update-ref refs/remotes/origin/fifo HEAD
git branch local-base
printf 'run_test fifo/fallback\n' >> tests/fifo/run.sh
git commit -q -am fallback || exit 1
git branch fifo-test
git checkout -q -b spec origin/master
sed -i 's|linux/foo.h|linux/foo_defs.h|' autogen/specs.lua
git commit -q -am spec || exit 1
for verb in run spawn; do
	git checkout -q -b $verb origin/master
	sed -i "s|runner.$verb() end|runner.$verb(script) end|" lib/lunatik/runner.lua
	git commit -q -am $verb || exit 1
done
# moved, which moves the binding out of lib/, accented, which adds a file of lib/ whose name git quotes,
# and spaced, one whose name holds a space
git checkout -q -b moved origin/master && git mv lib/luafifo.c tests/luafifo.c && git commit -q -m moved || exit 1
for branch in accented:lib/é.lua 'spaced:lib/a b.lua'; do
	git checkout -q -b "${branch%%:*}" origin/master && printf 'return true\n' > "${branch#*:}" &&
		git add "${branch#*:}" && git commit -q -m "${branch%%:*}" || exit 1
done
git checkout -q master
printf 'local fifo = {}\n' > examples/spyglass/device.lua
printf 'A device.\n' > examples/spyglass/README.md

printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nThe case now forces the fallback. Nothing a script calls changes.\n' > silent.md
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nexamples/spyglass ran. Nothing a script calls changes.\n' > named.md
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nThe spyglass of the host ran. Nothing a script calls changes.\n' > bare.md
printf "A fifo of a megabyte fails to load on a fragmented host.\n\n\`spyglass\` ran. Nothing a script calls changes.\n" > ticked.md
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nexamples/spyglass ran, GH_REPO=luainkernel/lunatik lunatik spawn. Nothing a script calls changes.\n' > repo.md
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nexamples/spyglass ran.\n' > nocode.md
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\n```lua\nlocal fifo = require("fifo")\n```\n\nexamples/spyglass ran.\n' > fenced.md
printf 'A fifo of %sfails to load.\n\nexamples/spyglass ran. Nothing a script calls changes.\n' "$(printf 'a page %.0s' $(seq 40))" > long.md
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nexamples/spyglass ran. Nothing a script calls changes, and the fallback keeps its cell.\n' > backstage.md
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nexamples/spyglass ran. Nothing a script calls changes, and no reader passed this text.\n' > unread.md
# bodies the footer and the form refuse, and one of a session link
footer=$(printf '\360\237\244\226 Generated with [Claude Code](https://claude.com/claude-code)')
link=https://claude.ai/code/session_01AbCdEfGh
printf 'A fifo fails to load.\n\n%s\n' "$footer" > footer.md
printf 'One.\n\nTwo.\n\nThree.\n\nFour.\n\n%s\n' "$footer" > footed.md
printf 'One.\n\nTwo.\n\nThree.\n\nFour.\n\nFive.\n' > five.md
printf 'A fifo fails to load \342\200\224 on a fragmented host.\n' > dashed.md
printf 'A fifo fails to load.\n\n## Test plan\n\nRun it.\n' > plan.md
printf 'A fifo fails to load.\n\n%s\n' "$link" > link.md
printf 'A fifo fails to load.\n\n\360\237\244\226 Generated with [Claude Code](%s)\n' "$link" > footlink.md
mkdir -p repos/drafts
cp silent.md repos/drafts/silent.md
for base in master fifo; do
	jq -n --arg base "$base" --rawfile body silent.md '{head: "fifo-test", base: $base, draft: true, body: $body}' > "$base.json"
done
printf 'A fifo.\n\nThe fifo test is a flake.\n' > fifo.md
printf 'A table.\n\nThe table test is a flake.\n' > table.md
{ cat fifo.md; printf '\nThe fifo test is a flake.\n'; } > twice.md
printf 'A fifo.\n\nThe buffer holds a page.\n' > new.md
printf '## Design\n\nThe buffer holds a page.\n' > design.md
# the body of #7, one fenced block, the edit that adds a comment inside it and the one that adds a heading after a
# block of its own
printf 'A fifo.\n\n```sh\nmake\n```\n' > fenced.md
printf 'A fifo.\n\n```sh\nmake\n# change the size\n```\n' > fenced-code.md
printf 'A fifo.\n\n```lua\nfifo.new()\n```\n\n## Design\n\n```sh\nmake\n```\n' > fenced-design.md
printf 'The test machines revert slowly.\n\nThe maintainer asked the administrator to revert them. Nothing a script calls changes.\n' > third.md
printf 'The test machines revert slowly.\n\nsudo -n true failed: Permission denied. Ask the administrator, @alice, to revert them. Nothing a script calls changes.\n' > third-named.md
# the open issues the gh on stub/ answers, a page a file, and the closed ones
jq -n '[{number: 5, title: "ring: a wake is dropped"}, {number: 25, title: "ring: a buffer is pinned", pull_request: {}}]' > open.json
jq -n '[{number: 130, title: "ring: an entry is leaked"}]' > open-next.json
jq -n '[{number: 6, title: "ring: a lock is held"}, {number: 9, title: "ring: a wake is dropped"}]' > others.json
# the comparisons the gh on stub/ answers for example/typed, a file a head, each a subject and, for one, its body
compared() {
	local head=$1
	shift
	jq -n '{commits: [$ARGS.positional[] | {commit: {message: (. + "\n\nIts body.")}}]}' --args "$@" > "$head.compare"
}
compared two 'feat: a ring wakes' 'fix: a buffer is held'
compared one 'feat: a ring wakes' 'fixup! feat: a ring wakes' 'amend! feat: a ring wakes' 'squash! feat: a ring wakes'
compared marked 'feat: a ring wakes' 'fix(fifo)!: a buffer is held'
printf '[do-not-merge: fixup pending] feat: a ring wakes\n' > pending.title
printf '[do-not-merge: fixup pending] feat: a buffer wakes\n' > pending-other.title
mkdir -p stub
cat > stub/gh <<STUB
#!/bin/sh
case "\$*" in
	*"repos/luainkernel/lunatik/issues?state=open&per_page=100"*|*"repos/{owner}/{repo}/issues?state=open&per_page=100"*)
		[ "\$(git remote get-url origin)" = https://github.com/luainkernel/lunatik.git ] || exit 1
		for filter; do :; done
		jq -r "\$filter" "$PWD/open.json"
		case " \$* " in *" --paginate "*) jq -r "\$filter" "$PWD/open-next.json" ;; esac ;;
	*"/issues/404 --jq select"*) exit 1 ;;
	*"repos/luainkernel/lunatik/pulls/13 --jq .head.sha"*|*"repos/{owner}/{repo}/pulls/13 --jq .head.sha"*)
		echo 'local-base master' ;;
	*"/lunatik/issues/"*" --jq select"*|*"{repo}/issues/"*" --jq select"*)
		number=\${2##*/}
		jq -s -r "add[] | select(.number == \$number) | \$4" "$PWD/open.json" "$PWD/open-next.json" "$PWD/others.json" ;;
	*"/lunatik/issues/5 --jq .body"|*"{repo}/issues/5 --jq .body") cat "$PWD/fifo.md" ;;
	*"/lua/issues/5 --jq .body") cat "$PWD/table.md" ;;
	*"{repo}/issues/7 --jq .body") cat "$PWD/fenced.md" ;;
	*"{repo}/issues/7 --jq .pull_request != null") echo false ;;
	*"{repo}/issues/29 --jq .body")
		[ "\$(git remote get-url origin)" = https://github.com/luainkernel/lunatik.git ] && cat "$PWD/fifo.md" || cat "$PWD/table.md" ;;
	*"{repo}/issues/29 --jq .pull_request != null") echo false ;;
	*"repos/forker/harness --jq .parent"*) echo luainkernel/harness ;;
	*"repos/luainkernel/lunatik --jq .parent"*) echo upstream/lunatik ;;
	*"repos/example/titled/contents/.agents/harness.conf"*) echo 'replaces=decision title merge solution' ;;
	*"repos/example/footed/contents/.agents/harness.conf"*) echo 'replaces=footer' ;;
	*"repos/example/formed/contents/.agents/harness.conf"*) echo 'replaces=body' ;;
	*"repos/example/typed/contents/.agents/harness.conf"*) printf 'replaces=title\\ntypes=feat fix docs\\n' ;;
	*"repos/example/typed/pulls/5 --jq .head.sha"*) echo 'two master' ;;
	*"repos/example/typed/pulls/6 --jq .head.sha"*) echo 'one master' ;;
	*"repos/{owner}/{repo}/pulls/6 --jq .head.sha"*) [ "\${PWD##*/}" = typed ] && echo 'one master' ;;
	*"repos/example/typed/pulls/7 --jq .head.sha"*) echo 'marked master' ;;
	*"repos/example/typed/pulls/8 --jq .head.sha"*) echo 'gone master' ;;
	*"repos/example/typed/compare/master...gone "*) echo '{"message":"Not Found"}'; exit 1 ;;
	*"repos/example/typed/compare/master..."*|*"repos/{owner}/{repo}/compare/master..."*)
		head=\${2##*...}
		for filter; do :; done
		jq -r "\$filter" "$PWD/\$head.compare" ;;
	*"repos/acme/ledger --jq .visibility"|*"repos/other/ledger --jq .visibility") echo private ;;
	*"repos/acme/brochure --jq .visibility") echo public ;;
	*"repos/acme/intranet --jq .visibility") echo internal ;;
	*"repos/luainkernel/lunatik --jq .visibility") echo public ;;
	*"repos/examples/spyglass --jq .visibility"|*"repos/tools/shade.sh --jq .visibility") echo "gh: Not Found (HTTP 404)" >&2; exit 1 ;;
	"api repos/luainkernel/lunatik/issues/25 --jq .pull_request != null"|"api repos/{owner}/{repo}/issues/25 --jq .pull_request != null") echo true ;;
	"api repos/luainkernel/"*"/issues/"[0-9]*" --jq .pull_request != null") echo false ;;
	"api repos/{owner}/{repo}/issues/5 --jq .pull_request != null"|"api repos/{owner}/{repo}/issues/26 --jq .pull_request != null")
		[ "\$(git remote get-url origin)" = https://github.com/luainkernel/lunatik.git ] && echo false || echo true ;;
	*) exit 1 ;;
esac
STUB
chmod +x stub/gh
mkdir -p sub
cp named.md sub/body.md
git init -q other && git -C other remote add origin https://github.com/luainkernel/luaebpf.git || exit 1
git init -q -b one typed && git -C typed remote add origin https://github.com/example/typed.git && mkdir typed/.agents &&
	printf 'replaces=title\ntypes=feat fix docs\n' > typed/.agents/harness.conf || exit 1
git init -q titled && git -C titled remote add origin https://github.com/example/titled.git || exit 1
mkdir titled/.agents && printf 'replaces=decision title merge solution\n' > titled/.agents/harness.conf
for words in footed:footer formed:body; do
	dir=${words%:*}
	git init -q $dir && git -C $dir remote add origin https://github.com/example/$dir.git || exit 1
	mkdir $dir/.agents && printf 'replaces=%s\n' ${words#*:} > $dir/.agents/harness.conf
done
# a gh that answers the .agents/harness.conf of example/once, which replaces body and title, at the first call alone
mkdir once
cat > once/gh <<STUB
#!/bin/sh
case "\$*" in
	*"repos/example/once/contents/.agents/harness.conf"*) mkdir "$PWD/asked" 2> /dev/null || exit 1; echo 'replaces=body title' ;;
	*) exec "$PWD/stub/gh" "\$@" ;;
esac
STUB
chmod +x once/gh
# a checkout of the same repository whose tools/checks carries an examples-named.sh of its own, which
# names spyglass where a body does not, and a stimulus key, which names a finding that reaches the registry
git worktree add -q --detach project master || exit 1
cp -r .agents silent.md named.md project/
mkdir -p project/tools/checks
printf 'body=$1\nshift\n! printf "%%s\\n" "$@" | grep -qxF "lib/a b.lua" || { echo "$body: lib/a b.lua"; exit 1; }\ngrep -q examples/spyglass "$body" && exit 0\necho "$body: examples/spyglass is not named"\nexit 1\n' > project/tools/checks/examples-named.sh
printf 'The finding calls debug.getregistry() from a script.\n' > project/registry.md
# the project of this checkout names the agent type whose pass its post guard reads
printf 'reader=body-checker\nstimulus=getregistry\n' >> project/.agents/harness.conf
# project/ and titled/ under names that hold a double quote and a backslash
git worktree add -q --detach 'a"b\tc' master && cp -r project/.agents project/tools project/silent.md project/named.md 'a"b\tc/' &&
	cp -r titled 't"u\tv' || exit 1
mkdir project/read
for body in keyed default; do
	printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nexamples/spyglass ran. Nothing a script calls changes, in the %s body.\n' "$body" > "project/read/$body.md"
done
printf 'mutation { markPullRequestReadyForReview(input: {pullRequestId: "PR_1"}) { clientMutationId } }\n' > sub/ready.graphql

# the home directory spelt with an escape, so this file carries none of its own
home=$'/\x68ome/u/notes'
printf 'The probe reads %s\n' "$home" > leak.title
printf 'The probe reads a path\n' > plain.title
jq -n --arg home "$home" '{title: "The probe reads \($home)"}' > leak-title.json
jq -n --arg home "$home" '{title: "5.3", description: "The probe reads \($home)"}' > leak-milestone.json
jq -n '{title: "The probe reads a path"}' > plain-title.json
jq -n --rawfile body new.md '{title: "ring: a wake is dropped", body: $body, labels: ["severity: low"]}' > taken.json
printf 'ring: a wake is dropped\n' > taken.title
jq -n '{head: "fifo-test", base: "master"}' > nobody.json
: > empty.json
{ cat nobody.json; echo "}"; } > trailing.json
cat nobody.json nobody.json > twice.json
printf '\n' > newline.txt
printf '  \n\t\n\r\n' > blank.txt
jq -n '{body: "\n"}' > newline-body.json
jq -n '{body: null}' > null-body.json
jq -n '{body: "A fifo.\n"}' > text-body.json
jq -n '["bug"]' > labels.json
jq -n '{merge_method: "rebase", sha: "abc"}' > merge.json
jq -n '{commit_title: "fifo"}' > subject.json
jq -n '{commit_message: "A fifo."}' > message.json
jq -n '{ref: "master", inputs: {title: "fifo"}}' > dispatch.json
jq -n '{description: "fifo", files: {"fifo.txt": {content: "fifo"}}}' > gist.json
printf 'luaebpf: a program file must name its default verdict\n' > good.title
printf 'luaebpf: a program file names the verdict it returns where it stops\n' > bad.title
for title in good bad; do
	jq -n --rawfile title $title.title '{title: ($title | rtrimstr("\n"))}' > $title-title.json
done

git init -q vault && git -C vault remote add origin https://github.com/acme/vault.git || exit 1
printf 'A fifo.\n\nThe vault loader requires the fifo.\n' > vault.md
git init -q crate && git -C crate remote add origin https://github.com/other/crate.git || exit 1
printf 'A fifo.\n\nThe crate loader requires the fifo.\n' > crate.md
printf 'A fifo.\n\nacme/ledger#4 requires the fifo.\n' > ledger.md
printf 'A fifo.\n\nThe loader of https://github.com/Acme/Intranet/pull/2 requires the fifo.\n' > intranet.md
printf 'A fifo.\n\nThe acme/brochure loader requires the fifo.\n' > brochure.md
printf 'A fifo.\n\nThe acme/unknown loader requires the fifo.\n' > unknown.md
{ cat table.md; printf 'acme/ledger requires the table.\n'; } > table-ledger.md
jq -n '{tag_name: "v1.0", name: "The acme/ledger loader", body: "The fifo loads.\n"}' > release-ledger.json

printf cases > key
mkdir -p keyed
cat > keyed/gh <<STUB
#!/bin/sh
[ "\$GH_TOKEN" = cases ] && exec "$PWD/stub/gh" "\$@"
exit 1
STUB
chmod +x keyed/gh

# the transcripts Claude Code keeps of the workflow agents of the session in <session>.jsonl, beside it:
# agent <id>, of type <type>, wrote each <body> with its Write tool and answered <verdict>, listing the
# problems $PROBLEMS holds, none where it is unset, its answer stamped $STAMP, now where it is unset; its prompt
# is $PROMPT, a pull request's where it is unset
agent() {
	local run=${1%.jsonl}/subagents/workflows/wf_cases body
	mkdir -p "$run"
	printf '{"agentType":"%s","description":"read:5"}\n' "$3" > "$run/agent-$2.meta.json"
	{
		jq -nc --arg prompt "${PROMPT:-The body is the file you write first with your Write tool.}" '{type: "user", message: {role: "user", content: $prompt}}'
		for body in "${@:5}"; do
			jq -nc --arg path "$PWD/$body" --rawfile content "$body" '
				{type: "assistant", message: {role: "assistant", content: [{type: "tool_use", id: "toolu_w",
					name: "Write", input: {file_path: $path, content: $content}}]}},
				{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: "toolu_w",
					content: "File created successfully at: \($path)"}]}}'
		done
		jq -nc --arg verdict "$4" --arg problems "${PROBLEMS:-[]}" --arg at "${STAMP:-$(date -u +%FT%T.000Z)}" '{type: "assistant", timestamp: $at, message: {role: "assistant", content: [{type: "tool_use",
			id: "toolu_s", name: "StructuredOutput", input: {restated: "A fifo.", problems: ($problems | fromjson), verdict: $verdict}}]}}'
	} > "$run/agent-$2.jsonl"
}

# a reader of the session in session.jsonl passed every body but unread.md and those under read/ and review5/
i=0
for body in *.md sub/body.md; do
	[ "$body" = unread.md ] || agent session.jsonl "r$((i += 1))" harness-body-reader pass "$body"
done
mkdir -p read review5 foreign
for body in failed drafted draft redraft elsewhere cycled sibling old listed ended copied; do
	printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nexamples/spyglass ran. Nothing a script calls changes, in the %s body.\n' "$body" > "read/$body.md"
done
agent session.jsonl failed harness-body-reader fail read/failed.md
agent session.jsonl drafted workflow-subagent pass read/drafted.md
agent session.jsonl redraft harness-body-reader pass read/draft.md read/redraft.md
sed 's/^A fifo of a megabyte/A fifo of a few megabytes/' read/sibling.md > read/changed.md
agent foreign/session.jsonl elsewhere harness-body-reader pass read/elsewhere.md
agent sibling.jsonl sibling harness-body-reader pass read/sibling.md
old=$(date -u -d '3 days ago' +%FT%T.000Z)
STAMP=$old agent old.jsonl old harness-body-reader pass read/old.md
PROBLEMS='[{"quote": "a fifo", "rule": "a plain clause", "why": "it cannot be restated"}]' agent session.jsonl listed harness-body-reader pass read/listed.md
STAMP=$old agent ended.jsonl ended harness-body-reader pass read/ended.md
STAMP=$old agent cycle2.jsonl cycled harness-body-reader pass read/cycled.md
# a copy of a run three days old, which a session that adopts the run writes today
STAMP=$old agent copied.jsonl copied harness-body-reader pass read/copied.md
# the runs of a session the chain reaches stay read however long ago they ran, and those of a session it does
# not reach are read only within the last day
touch -d '3 days ago' {old,ended,cycle2}/subagents/workflows/wf_cases/agent-*
jq -nc '{type: "derived-from", v: 1, sessionId: "cleared", sessions: [{type: "claude_code_session", id: "ended", via: "clear"}]}' > cleared.jsonl
jq -nc '{type: "derived-from", v: 1, sessionId: "resumed", sessions: [{type: "claude_code_session", id: "resumed", via: "resume"}]}' > resumed.jsonl
jq -nc '{type: "derived-from", v: 1, sessionId: "reopened", sessions: [{type: "claude_code_session", id: "ended", via: "clear"}]}' > reopened.jsonl
jq -nc '{type: "derived-from", v: 1, sessionId: "reopened", sessions: [{type: "claude_code_session", id: "reopened", via: "resume"}]}' >> reopened.jsonl
jq -nc '{type: "derived-from", v: 1, sessionId: "cycle1", sessions: [{type: "claude_code_session", id: "cycle2", via: "clear"}]}' > cycle1.jsonl
jq -nc '{type: "derived-from", v: 1, sessionId: "cycle2", sessions: [{type: "claude_code_session", id: "cycle1", via: "clear"}]}' > cycle2.jsonl
# the body review.js hands a reader of #5, which passed it, and a copy edited after the read
printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nNothing a script calls changes.\n' > review5/body.md
sed 's/fragmented/busy/' review5/body.md > review5/edited.md
agent session.jsonl review5 harness-body-reader pass review5/body.md
agent project/typed.jsonl keyed body-checker pass project/read/keyed.md
agent project/typed.jsonl default harness-body-reader pass project/read/default.md
# the checkout of a project that names its file of rules for an issue, and the prompt review.js hands the reader of
# an issue body, its lines indented as the Workflow tool indents them
git worktree add -q --detach ruled master && cp -r .agents ruled/ && printf 'issues=doc/issues.md\n' >> ruled/.agents/harness.conf &&
	mkdir ruled/read || exit 1
# <file> is the file of rules the prompt names
issue_prompt() {
	printf '[Workflow harness] The computed task text follows:\n  \n  The body of an issue of luainkernel/lunatik is\n  the file.\n  The rules an issue is held to are `%s` and `%s`.\n' "$PWD/.agents/skills/pr-prep/issues.md" "$PWD/ruled/$1"
}
for body in asked unasked as-pr other-rules; do
	printf 'A fifo of a megabyte fails to load on a fragmented host.\n\nNothing a script calls changes, in the %s body.\n' "$body" > "ruled/read/$body.md"
done
for body in appended unappended; do
	{ cat fifo.md; printf '\nUpdate: the %s case forces the fallback.\n' "$body"; } > "ruled/read/$body.md"
done
jq -n --rawfile body ruled/read/unasked.md '{title: "ring: a fifo fails", body: $body, labels: ["severity: low"]}' > ruled/read/unasked.json
for body in asked appended; do
	PROMPT=$(issue_prompt doc/issues.md) agent session.jsonl "i-$body" harness-body-reader pass "ruled/read/$body.md"
done
PROMPT=$(issue_prompt doc/other.md) agent session.jsonl i-other harness-body-reader pass ruled/read/other-rules.md
agent session.jsonl i-as-pr harness-body-reader pass ruled/read/as-pr.md
mkdir ws && (. "$cases/workspace.sh" "$PWD/ws") || exit 1
mkdir -p ws/project-wt/.agents && printf 'stimulus=getregistry\n' >> ws/project-wt/.agents/harness.conf &&
	cp project/registry.md ws/project-wt/ || exit 1

# a repository <dir> whose origin is <url>, with the file <path> tracked where one is given
repository() {
	git init -q -b master "$1" && git -C "$1" remote add origin "$2" || return
	[ -z "$3" ] || { mkdir -p "$1/$(dirname "$3")" && printf 'text\n' > "$1/$3" && git -C "$1" add "$3"; } || return
	git -C "$1" commit -q --allow-empty -m files
}
# the repository at <path> of the checkout <top>, which origin <url> names, recorded as its submodule
submodule() {
	printf '[submodule "%s"]\n\tpath = %s\n\turl = %s\n' "$2" "$2" "$3" >> "$1/.gitmodules" &&
		git -C "$1" add .gitmodules &&
		git -C "$1" update-index --add --cacheinfo "160000,$(git -C "$1/$2" rev-parse HEAD),$2" &&
		git -C "$1" config "submodule.$2.url" "$3"
}
# the harness at harness/ of the project mounted/, whose origin is the harness's; and layered/, whose
# harness/ is a layer of example/layer, with the harness inside it at base/, and whose conf lists the layer
# among the repositories that mount the harness
hurl=$(git -C "$(cd "$cases/../../.." && pwd)" remote get-url origin) || exit 1
repository mounted/harness "$hurl" tools/mutate.sh &&
	repository mounted https://github.com/example/mounted.git lib/own.lua &&
	submodule mounted harness "$hurl" &&
	git -C mounted commit -q -m harness || exit 1
git -C mounted/harness update-ref refs/remotes/origin/master master &&
	git -C mounted/harness checkout -q -b guarded && printf 'text\n' > mounted/harness/CONVENTIONS.md &&
	git -C mounted/harness add CONVENTIONS.md && git -C mounted/harness commit -q -m guarded &&
	git -C mounted/harness checkout -q master && mkdir -p mounted/harness/tools/checks &&
	cp "$cases"/../*.sh mounted/harness/tools/checks/ || exit 1
printf 'unset BASH_ENV\nexec bash %s/mounted/harness/tools/checks/pr-body-guard.sh\n' "$PWD" > mounted.env
repository layered/harness/base "$hurl" tools/mutate.sh &&
	repository layered/harness https://github.com/example/layer.git tools/layered.sh &&
	submodule layered/harness base "$hurl" &&
	git -C layered/harness commit -q -m base &&
	repository layered https://github.com/example/layered.git lib/own.lua &&
	submodule layered harness https://github.com/example/layer.git &&
	mkdir layered/.agents && printf 'repos=example/layer\n' > layered/.agents/harness.conf &&
	git -C layered add .agents && git -C layered commit -q -m layer || exit 1
# the findings the cases post from each project
for dir in mounted layered; do
	printf 'The check in `harness/tools/mutate.sh` skips a mutant it cannot build.\n' > "$dir/mount.md"
	printf 'The check in `harness/tools/layered.sh` skips a mutant it cannot build.\n' > "$dir/layer.md"
	printf 'The check in `harness/base/tools/mutate.sh` skips a mutant it cannot build.\n' > "$dir/base.md"
	printf 'The loader in `lib/own.lua` and the check in tools/mutate.sh skip a mutant.\n' > "$dir/own.md"
	jq -n --rawfile body "$dir/mount.md" '{title: "The check skips a mutant", body: $body, labels: ["severity: low"]}' > "$dir/mount.json"
done
printf 'body=$(gh api repos/o/r/issues/1 --jq .body)\ngh api -X PATCH repos/o/r/issues/1 -F body=@named.md\n' > post.sh
printf '# gh pr create opens one\ngh api --paginate repos/o/r/issues --jq ".[].title" | grep -F x\ngh pr view 1\n' > read.sh
printf 'git push -q "$1:work/tree.git" HEAD:refs/runs/one\n' > ship.sh
printf 'git push -q /srv/mirror.git HEAD:refs/runs/one\n' > local.sh
printf 'git push origin HEAD\n' > push.sh
printf '# see the next line \\\ngit push origin HEAD\n' > hidden.sh
printf '# gh api \\\n# git push origin HEAD\n' > commented.sh
# quoted.sh, and the scripts that may run the write they quote, or whose write the guard cannot tell from one that
# runs, as heredoc's: one a line, its name and its text, whose escapes printf %b reads
cp "$cases/quoted.sh" . || exit 1
while read -r name text; do
	printf '%b\n' "$text" > "$name.sh"
done <<'SCRIPTS'
dash-c bash -c "git push origin HEAD"
evaled eval echo "x; git push origin HEAD"
aliased alias echo=eval\necho "x; git push origin HEAD"
trapped f() {\n\techo "git push origin HEAD"\n}\ntrap 'f | sh' EXIT
lastword echo "git push origin HEAD"\n$_
remote ssh host echo "x; git push origin HEAD"
piped echo "git push origin HEAD" | sh
runs run() { sh -c "$1"; }\nrun "git push origin HEAD"
twice run() { jq -n "$1"; }\nrun() { $1; }\nrun "git push origin HEAD"
shadowed echo() { $1; }\necho "git push origin HEAD"
captured f() {\n\techo "git push origin HEAD"\n}\nx=$(f); $x
substituted echo "$(git push origin HEAD)"
sourced f() {\n\techo "git push origin HEAD"\n}\n. <(f)
filed echo "git push origin HEAD" > run.sh\nbash run.sh
kept coproc echo "git push origin HEAD"\nread -r x <&"${COPROC[0]}"\n$x
formatted printf -v cmd "git push origin HEAD"\n$cmd
stored run() { printf -v cmd "%s" "$1"; }\nrun "git push origin HEAD"\n$cmd
spanned x="\necho " ; git push origin HEAD; echo ""
heredoc cat <<'E'\nrun git push origin HEAD\nE
SCRIPTS

# the decision an issue body posts, the reader's run that passed its item, and the item edited after it
printf '%s\n\n' 'Decision D733: whether a stop holds.' >decided.md || exit 1
printf '%s\n' 'D733A) a clause in the guide.' 'D733B) a record in the root.' '' \
	'🔎 defect: refused whole: A; A reading found it, no run reproduced it; the tree has one caller and no known consumer uses it.' '' \
	'Recommendation: D733 B, because over A the stop takes down the runtime the run started.' >> decided.md || exit 1
printf '%s\n' 'D733. Whether a stop holds?' '📌 the script changed' '❗ the runtime stays' 'A) the stop' 'B) a clause' \
	'over B: the stop takes down the runtime.' > asked.items || exit 1
sed 's/takes down/stops/' asked.items > unread.items || exit 1
bash "$cases/reader-run.sh" session.jsonl asked.items D733 \
	'{"reasons":[{"line":"B","claim":"the runtime","searched":"the tree","found":"a:1","word":"holds"}],"settled":[]}' || exit 1

