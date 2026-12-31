#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the list of the pull requests that wait on the maintainer, prs.txt in the directory of the session,
# from what GitHub answers at each run, so a merge or a push asks for a run and no edit. It reads the open
# pull requests of the checkout's repository, the harness's, those of a workspace's projects and those the
# repos key of .agents/harness.conf names (tools/checks/project.sh), an owner alone there aside. The posting
# account's are listed in full, their state read by tools/pr-status.sh, whose --ready rule says which can be
# read; one of another account takes a line.
# <directory>/prs-items.txt holds what GitHub does not say: for each pull request, in the order the
# maintainer reads them, a line `<owner>/<repo>#<N> <title>` and, indented under it, what he should know
# before reading; a line opening with # is a comment. A run makes the file where there is none.
# The list says when it was read and holds, in this order: what can be read now, one stacked on a pull request
# that can among them, after it; what cannot yet, with why; what carries the label approved or
# maintainer-approved, with what it waits for; and those of others. It is in Portuguese, or in English where
# the machine's environment sets HARNESS_LANG=en. Writes prs.state beside it, the time of the read and a line
# for each pull request, which tools/checks/prs-reply.sh reads, and prs.sum, which
# tools/checks/session-files.sh reads to name a list written by hand. Exits 1 and writes nothing where GitHub
# does not answer or a line of the items is no item's; exits 2 without <directory>.
#
# Usage: GH_TOKEN=... bash tools/prs-render.sh <directory>

dir=${1%/}
[ -n "$dir" ] && [ -d "$dir" ] || { echo "usage: $0 <directory of the session>" >&2; exit 2; }
tools=$(dirname "$(readlink -f "$0")")
. "$tools/checks/project.sh"
items=$dir/prs-items.txt
[ -f "$items" ] || echo '# <owner>/<repo>#<N> <title, in the maintainer'\''s language>, and indented under it what he should know' > "$items"

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
read_at=$(date +%s)
die() { echo "prs-render: $*; nothing written" >&2; exit 1; }

root=$(project_root)
repos=$({
	project_repo "$root"
	project_repo "$(harness_root)"
	project_family
	project_conf repos "$root" | tr ' ' '\n'
} | awk '/\// && !seen[tolower($0)]++')
login=$(gh api user -q .login) && [ -n "$login" ] || die "GitHub does not say whose the session's credential is"
: > "$tmp/mine"
: > "$tmp/others"
for repo in $repos; do
	open=$(gh api "repos/$repo/pulls?state=open&per_page=100" --paginate) || die "GitHub does not list the pull requests of $repo"
	jq -c --arg me "$login" --arg repo "$repo" '.[] | select(.user.login != $me)
		| {ref: "\($repo)#\(.number)", user: .user.login, draft, title, url: .html_url}' <<< "$open" >> "$tmp/others"
	mine=$(jq -r --arg me "$login" '.[] | select(.user.login == $me) | .number' <<< "$open" | sort -n)
	[ -z "$mine" ] || LUNATIK_REPO=$repo bash "$tools/pr-status.sh" --json $mine >> "$tmp/mine" ||
		die "GitHub does not answer for a pull request of $repo"
done

if [ "$HARNESS_LANG" = en ]; then
	words='{"title": "Pull requests for your review, read from GitHub on", "repos": "Repositories:",
		"counts": ["to read now", "not yet", "approved and waiting", "of other people"],
		"approve": "To approve:", "approved": "approved", "nothing": "Nothing for you now.", "none": "none",
		"now": "READ NOW, IN THIS ORDER (one stacked on another merges after it)",
		"held": "NOT YET: each says why", "done": "APPROVED BY YOU: nothing to read again",
		"others": "OF OTHER PEOPLE", "closes": "closes", "on": "on", "notyet": "not yet: ",
		"waits": "waits for", "merges": "nothing, ready to merge", "draft": "draft", "hold": "on hold",
		"conflict": "conflicts with its base", "unmerged": "GitHub has not computed whether it merges; run again",
		"fixups": "fixups to squash", "noci": "no CI", "failed": "CI failed", "running": "CI running",
		"ci": "CI not green:", "superseded": "replaced by", "merged": "its base merged and it still sits on it",
		"base": "based on the branch", "unreviewed": "no agent review (lacks the label workflow-reviewed)"}'
	when=$(date '+%Y-%m-%d %H:%M %Z')
else
	words='{"title": "PRs para a sua revisão, lidas do GitHub em", "repos": "Repositórios:",
		"counts": ["para ler agora", "que ainda não", "aprovadas à espera", "de outras pessoas"],
		"approve": "Para aprovar:", "approved": "aprovado", "nothing": "Nada para você agora.", "none": "nenhuma",
		"now": "LER AGORA, NESTA ORDEM (a que está sobre outra mergeia depois dela)",
		"held": "AINDA NÃO: o motivo está em cada uma", "done": "JÁ APROVADAS POR VOCÊ: não precisa reler",
		"others": "DE OUTRAS PESSOAS", "closes": "fecha", "on": "sobre", "notyet": "ainda não: ",
		"waits": "espera", "merges": "nada, pronta para o merge", "draft": "rascunho", "hold": "em espera",
		"conflict": "conflita com a base", "unmerged": "o GitHub ainda não calculou se mergeia; rode de novo",
		"fixups": "fixups a dobrar", "noci": "sem CI", "failed": "CI falhou", "running": "CI rodando",
		"ci": "CI sem verde:", "superseded": "substituída por", "merged": "a base já entrou e ela continua sobre ela",
		"base": "sobre a branch", "unreviewed": "sem revisão de agente (falta o rótulo workflow-reviewed)"}'
	when=$(date '+%d/%m/%Y %H:%M %Z')
fi

jq -n --argjson w "$words" --arg when "$when" --arg read "$read_at" --arg repos "$repos" --rawfile items "$items" \
	--slurpfile mine "$tmp/mine" --slurpfile others "$tmp/others" '
	def wrap($lead):
		reduce (splits("\\s+") | select(. != "")) as $word ([];
			if length > 0 and ((.[-1] + " " + $word) | length) <= 100 then .[-1] += " " + $word
			else . + [(if length == 0 then $lead else "    " end) + $word] end) | join("\n");
	(reduce ($items | split("\n")[] | select(test("^\\s*(#|$)") | not)) as $line ([];
		if $line | test("^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+#[0-9]+(\\s|$)") then
			. + [{ref: ($line | split(" ")[0]), title: ($line | sub("^\\S+\\s*"; "")), notes: []}]
		elif length > 0 and ($line | test("^\\s")) then .[-1].notes += [$line]
		else error("prs-items.txt: neither an item, <owner>/<repo>#<N>, nor indented under one: \($line)") end)) as $items
	| ($repos | split("\n")) as $names
	| ($items | to_entries | map({key: (.value.ref | ascii_downcase), value: (.value + {at: .key})}) | from_entries)
		as $said
	| ($mine | map(. + {ref: "\(.repo)#\(.number)", approved: any(.labels[]; test("^(maintainer-)?approved$")),
		parent: (.repo as $repo | if .stack | startswith("after:") then "\($repo)#\(.stack | ltrimstr("after:#"))"
			else null end)})) as $mine
	| INDEX($mine[]; .ref) as $by
	# one stacked on an open pull request is judged without `base` and `draft`, and can be read only where
	# the one it is stacked on can be too
	| def own: .why - (if .parent then ["base", "draft"] else [] end);
	def readable($ref): $by[$ref] as $p | $p != null and ($p | own) == []
		and ($p.parent == null or readable($p.parent));
	def chain($ref): $by[$ref] as $p | if $p == null then [] else (if $p.parent then chain($p.parent) else [] end)
		+ [$ref] end;
	def reason:
		. as $p | [(own[] as $why
			| if $why == "ci" then ($p.ci | split(",")) as $ran
				| if $p.ci == "none" then $w.noci
				elif any($ran[]; test("fail|timed_out|cancelled|action_required")) then $w.failed
				elif $ran == [] or any($ran[]; . == "") then $w.running else "\($w.ci) \($p.ci)" end
			elif $why == "superseded" then "\($w.superseded) \($p.superseded)"
			elif $why == "base" then
				if $p.stack | startswith("base-merged:") then $w.merged else "\($w.base) \($p.base)" end
			else $w[$why] end),
			(if .parent and (readable(.parent) | not) then "\($w.waits) \(.parent)" else empty end)] | join("; ");
	(reduce ($mine | sort_by(($said[.ref | ascii_downcase].at // 1e9), (.repo as $r | $names | index($r)), .number)[])
		as $p ([]; . + (chain($p.ref) - .)) | map($by[.])) as $order
	| [$order[] | select((.approved | not) and readable(.ref))] as $now
	| [$order[] | select((.approved | not) and (readable(.ref) | not))] as $held
	| [$order[] | select(.approved)] as $done
	| def title: ($said[.ref | ascii_downcase].title // "") as $said_title
		| if $said_title == "" then .title else $said_title end;
	def entry($n; $held):
		("\($n)) \(.ref)  \(title)" | wrap(" ")),
		([("+\(.additions) -\(.deletions)"), "head \(.head[0:9])",
			(if .closes == [] then empty else "\($w.closes) \(.closes | map("#" + .) | join(", "))" end),
			(if .parent then "\($w.on) \(.parent)" else empty end)] | join(" · ") | wrap("    ")),
		(if $held then $w.notyet + reason | wrap("    ") else empty end),
		($said[.ref | ascii_downcase].notes // [] | .[] | wrap("    ")),
		"    \(.url)", "";
	def section($name): "=" * 100, $name, "=" * 100, "";
	def numbered($list; $first; $held):
		if $list == [] then $w.none, "" else $list | to_entries[] | .key as $i | .value | entry($first + $i; $held) end;
	{
		txt: ([
			"\($w.title) \($when)",
			("\($w.repos) \($names | join(", "))" | wrap("")),
			"\($now | length) \($w.counts[0]), \($held | length) \($w.counts[1]), \($done | length) " +
				"\($w.counts[2]), \($others | length) \($w.counts[3])",
			(if $now == [] then $w.nothing else "\($w.approve) \"\($now[0].ref) \($w.approved)\"" end),
			"",
			section($w.now), numbered($now; 1; false),
			section($w.held), numbered($held; ($now | length) + 1; true),
			section($w.done),
			(if $done == [] then $w.none, "" else $done[]
				| (if .parent then "\($w.waits) \(.parent)" elif .why == [] then $w.merges else reason end) as $waits
				| ("- \(.ref)  \(title): \($waits)" | wrap("")), "  \(.url)", "" end),
			section($w.others),
			(if $others == [] then $w.none else $others[]
				| ("- \(.ref)  \(.user)\(if .draft then ", " + $w.draft else "" end): \(.title)" | wrap("")),
					"  \(.url)", "" end)
		] | join("\n")),
		state: ([$read,
			($now[] | "now\t\(.ref)\t"), ($held[] | "held\t\(.ref)\t\(reason)"),
			($done[] | "approved\t\(.ref)\t"), ($others[] | "other\t\(.ref)\t")] | join("\n"))
	}' > "$tmp/list" || die "the list could not be laid out"

jq -r .txt "$tmp/list" > "$dir/prs.txt"
jq -r .state "$tmp/list" > "$dir/prs.state"
(cd "$dir" && sha256sum prs.txt prs-items.txt prs.state > prs.sum)
exit 0

