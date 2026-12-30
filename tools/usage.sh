#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Measures where the tokens go, from the transcripts and the run records Claude Code keeps for the
# sessions started in the directory it runs in: by kind of run, by role, model and effort, the first
# request of each agent type, the requests that wrote the cache again with what each waited on, and the
# pull requests the runs opened. It prints sums and counts, never a transcript's text. Claude Code writes
# a request's usage on every line of its answer, so a request counts once, by its id, and its output is
# the most a line of it carries: a line written before the answer ended can carry less. A request past a
# transcript's first that writes more than half of a context over 20k tokens is a rewrite, read by the time
# between its send and the one before it: under five minutes, past them a notification or a prompt that
# woke it, a send repeated after no answer, or the turn before it or the tool call after that running past
# five minutes. Claude Code keeps a transcript 30 days by default, its cleanupPeriodDays.
#
# --ceiling prints in their place, by role, the session's thread and each workflow role, the context a
# ceiling of 100k to 250k tokens saves net, and the one that saves most. A request's context is its
# input, cache read and cache write; past the ceiling the worker restarts at R, R% of the ceiling or the
# role's mean first context if more, and pays K requests of reorientation rising from that first context
# to R; a drop of 20k or more is a compaction, which restarts it too. K and R are the mean, over the
# workflow agents a ceiling relaunched, those whose prompt carries the CONTEXT CEILING line under an
# earlier agent's label and ":<n>", of the requests up to their first commit and the context there, and
# the values the call gives while none in the window committed.
#
# --session prints in their place the header of a session's spend: the tokens of the session <id> from the
# start of the project's week to <date> or now, its own thread apart from the agents it launched, over its
# chain of /clears, the parent each transcript's derived-from record names by "clear", back to the first
# transcript started before the week. Beside the sum it draws the share of the project's ceiling spent and
# the share of the week gone, 20 cells each, and the week's total at the pace so far. The week and the
# ceiling are the keys week and cap of the project's .agents/harness.conf (checks/project.sh), cap in
# millions of tokens, and the session's transcript is found by its id whatever directory it started in. A
# project that sets limit, the weighed dollars the weekly limit equals, read once from the percentage /usage
# shows against what this weighs for the same window in every directory the account worked in, and limit_date,
# the day it was read, has cap read as the percent of the weekly limit its harness may spend and the shares in
# that unit; one that sets none keeps cap in millions of tokens and gets the weighed figure with no share of a
# limit. The header is in Portuguese, or in English where the machine's environment sets HARNESS_LANG=en.
#
# --context prints in their place what the context of a request holds, for the sessions and for the agents
# apart: the share of the context the requests read that is tool output, a rule `.claude/rules` loaded by a
# path match (a `nested_memory` attachment), the files loaded at the start (the `instructions` attachment),
# the conversation, the prompts and what the model wrote, and the rest, the system prompt, the tool
# definitions and the other attachments. A transcript keeps a request's total, not its parts. What the
# model wrote is its output tokens, which the thinking it keeps in the context holds where the transcript
# keeps no text of it, and goes to the conversation; the rest is read from the lines of the conversation
# in order, by the bytes of their text, and split over the kinds in the proportion of the bytes the
# transcript holds of each before the request, a bytes per token that ran from 2.4 to 3.1, the tenth to
# the ninetieth percentile, over the requests of three sessions. A compaction empties what the lines
# before it carried, the summary being a line of the conversation, an image counts nothing, and thinking
# the client drops from the context still counts.
# With --session it reads that session's transcripts, over its chain of /clears, in the window of
# --since and --until where given.
#
# --agents prints, under the line of each run given, a row for each of its agents: its label, type, models and
# effort, its requests, its tokens by kind and what they weigh. An agent counts once, by its id, whatever the
# sessions that hold its transcript. Each row says which attempt of the run paid for it: ran, an agent the last
# attempt ran; replayed, one of an earlier attempt whose result the journal of the run keeps, which the last
# attempt took from it; and lost, one of an earlier attempt that left no result. The last attempt starts at the
# start the newest record of the run gives, or, where an agent started after that record was written, so an
# attempt still runs, at the end it gives; a run with no record ran once. An agent started at its first answer,
# or, with none yet, at its last message. Where a run holds more than one of the three, a total of each follows
# its rows.
#
# --reviews prints in their place the outcome of each review run of the window, a run whose record holds a
# review or a review-pr run launched with a reviewer: whether it returned ready, and the count of its findings
# and of its fixups, a dash where the record holds none. A second table sums them by repository and role, a run
# counting once for each role that took part in it, its ready out of the runs that hold an outcome.
#
# --issues prints in their place, for the runs of the window or those given, what each issue cost, one tab separated
# line an issue: owner/repo#N, the count of its runs, their tokens of all four kinds, and what they weigh in US dollars.
# A run belongs to the issue its args name in github and issue, and one that names no such pair is left out. The cost
# is that of the agents of the run, and not of the session that launched it. A model with no price weighs nothing and
# its tokens count; stderr names it.
#
# Usage: bash tools/usage.sh [--since <date>] [--until <date>]   (a window, default all it keeps)
#        bash tools/usage.sh <run id>...                          (these runs, a line each first)
#        bash tools/usage.sh --agents <run id>... [--since <date>] [--until <date>]
#        bash tools/usage.sh --reviews [<run id>...] [--since <date>] [--until <date>]
#        bash tools/usage.sh --issues [<run id>...] [--since <date>] [--until <date>]
#        bash tools/usage.sh --ceiling <K> <R%> [--since <date>] [--until <date>]
#        bash tools/usage.sh --session <id> [--until <date>]
#        bash tools/usage.sh --context [--session <id>] [--since <date>] [--until <date>]

# USD per million tokens, by the model id of a transcript: input, cache write for 5 minutes and for 1 hour,
# cache read and output, as https://platform.claude.com/docs/en/about-claude/pricing listed them on the day
# prices_read names. A model it leaves out is unpriced, Haiku 5.5 among them, whose price turns on the length
# of the prompt.
prices_read=2026-12-25
prices='claude-opus-5-6 4 5 8 0.20 20
claude-opus-5-5 4 5 8 0.20 20
claude-sonnet-5-6 2 2.50 4 0.10 10
claude-sonnet-5-5 2 2.50 4 0.10 10
claude-fable-5-2 8 10 16 0.20 40'

since=1970-01-01T00:00:00
until=9999-12-31T23:59:59
runs=()
while [ $# -gt 0 ]; do
	case $1 in
		--since|--until)
			at=$([ -n "${2-}" ] && date -u -d "$2" +%FT%T 2> /dev/null) || { echo "usage.sh: $1 takes a date" >&2; exit 2; }
			if [ "$1" = --since ]; then since=$at; else until=$at; fi
			shift 2 ;;
		--ceiling)
			[[ ${2-} =~ ^[0-9]+$ && ${3-} =~ ^[0-9]+$ ]] || { echo "usage.sh: --ceiling takes K requests and R%" >&2; exit 2; }
			reorient=$2 restart=$3; shift 3 ;;
		--session)
			[[ ${2-} =~ ^[A-Za-z0-9_-]+$ ]] || { echo "usage.sh: --session takes a session id" >&2; exit 2; }
			session=$2; shift 2 ;;
		--context) context=1; shift ;;
		--agents|--reviews|--issues) report=${1#--}; shift ;;
		wf_*) runs+=("$1"); shift ;;
		*) echo "usage: $0 [--ceiling <K> <R%> | --agents | --reviews | --issues] [--since <date>] [--until <date>] [<run id>...]" \
			"| --session <id> [--until <date>] | --context [--session <id>] [--since <date>] [--until <date>]" >&2
			exit 2 ;;
	esac
done

# the week sets the window of --session, and its sum is the session's alone
[ -n "$session" ] && [ -z "$context" ] && { [ "$since" != 1970-01-01T00:00:00 ] || [ -n "$reorient" ] || [ ${#runs[@]} -gt 0 ]; } &&
	{ echo "usage.sh: --session takes no --since, --ceiling or run" >&2; exit 2; }
[ -n "$context" ] && { [ -n "$reorient" ] || [ ${#runs[@]} -gt 0 ]; } &&
	{ echo "usage.sh: --context takes no --ceiling or run" >&2; exit 2; }
[ -n "$report" ] && [ -n "$reorient$session$context" ] &&
	{ echo "usage.sh: --$report takes no --ceiling, --session or --context" >&2; exit 2; }
[ "$report" = agents ] && [ ${#runs[@]} -eq 0 ] && { echo "usage.sh: --agents takes a run" >&2; exit 2; }

shopt -s nullglob
if [ -n "$session" ]; then
	found=("${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/projects/*/"$session".jsonl)
	[ ${#found[@]} -gt 0 ] || { echo "usage.sh: Claude Code keeps no transcript of the session $session" >&2; exit 2; }
	projects=${found[0]%/*}
else
	projects=${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/$(pwd -P | sed 's/[^A-Za-z0-9]/-/g')
	[ -d "$projects" ] || { echo "usage.sh: Claude Code keeps no session started in $(pwd -P)" >&2; exit 2; }
fi

files=("$projects"/*/subagents/agent-*.meta.json "$projects"/*/subagents/workflows/*/agent-*.meta.json
	"$projects"/*/workflows/wf_*.json)
if [ -n "$session" ]; then
	if [ -z "$context" ]; then
		. "$(dirname "$0")/checks/project.sh"
		week=$(project_conf week) cap=$(project_conf cap) limit=$(project_conf limit) limit_date=$(project_conf limit_date)
		anchor=$([ -n "$week" ] && date -u -d "$week" +%s 2> /dev/null) && [[ $cap =~ ^[0-9]+$ ]] || {
			echo "usage.sh: --session reads week, a time a week starts at, and cap, its ceiling in millions of tokens" \
				"or, with limit, in percent of the weekly limit, from .agents/harness.conf" >&2
			exit 2
		}
		[ -z "$limit" ] || { [[ $limit =~ ^[0-9]+(\.[0-9]+)?$ ]] && [ "${limit//[0.]/}" ]; } || {
			echo "usage.sh: limit, the weighed dollars of the weekly limit, is a number above 0" >&2
			exit 2
		}
		[ "$until" != 9999-12-31T23:59:59 ] || until=$(date -u +%FT%T)
		now=$(date -u -d "$until" +%s)
		since=$(date -u -d "@$((now - ((now - anchor) % 604800 + 604800) % 604800))" +%FT%T)
	fi
	id=$session
	while [ -f "$projects/$id.jsonl" ]; do
		files+=("$projects/$id.jsonl" "$projects/$id"/subagents/agent-*.jsonl "$projects/$id"/subagents/workflows/*/agent-*.jsonl)
		# jq 1.6's first() over inputs repeats what it found
		[[ $(jq -rR 'fromjson? | .timestamp? // empty' "$projects/$id.jsonl" | head -n 1) > $since ]] || break
		id=$(jq -rR --arg id "$id" 'fromjson? | select(.type? == "derived-from") | .sessions[]? |
			select(.via == "clear" and .id != $id) | .id' "$projects/$id.jsonl" | head -n 1)
	done
elif [ ${#runs[@]} -eq 0 ]; then
	files+=("$projects"/*.jsonl "$projects"/*/subagents/agent-*.jsonl "$projects"/*/subagents/workflows/*/agent-*.jsonl)
fi
for run in "${runs[@]}"; do
	agents=("$projects"/*/subagents/workflows/"$run"/agent-*.jsonl)
	[ ${#agents[@]} -gt 0 ] || { echo "usage.sh: no transcript of $run" >&2; exit 2; }
	# the journal keeps the results a later attempt of the run takes
	files+=("${agents[@]}" "$projects"/*/subagents/workflows/"$run"/journal.jsonl)
done

# exits 0 where a tool call of those on stdin, each a hook input in base64, one word whatever it holds, runs
# a git commit as the guards read one: in any command it runs, past its quotes and git's global options
commit='. "$0"; for c in $(cat); do git_words "$(words "$(base64 -d <<< "$c")")" . commit | grep -q . && exit; done; exit 1'
check=$(printf 'bash -c %q %q' "$commit" "$(dirname "$0")/checks/commands.sh")
# jq -R joins a last line with no newline, every .json's and a live .jsonl's, to the next file's first: awk ends it
printf '%s\0' "${files[@]}" | xargs -0 awk 'FNR == 1 { print "\036" FILENAME } 1' | jq -rR '
	def text: if type == "string" then utf8bytelength else map(select(.type? == "text") | .text | utf8bytelength) | add // 0 end;
	if startswith("\u001e") then ["F", .[1:]]
	else fromjson? |
		if .type == null and .agentType then ["M", .agentType, (.description // "-")]
		elif .type == null and .runId then
			# the outcome of its review, which an implement-issue run nests
			((.result | objects | (.review | objects) // . | .reviewer | objects) // {}) as $o |
			# a run launched with no reviewer is no review run
			(if [.args.reviewer?] == [false] then "" else "-" end) as $none |
			["R", .runId, (.workflowName // "-"), (.status // "-"),
			 (.startTime // 0), (.args.github? // "-"), ((.result | objects | .pr | numbers) // 0), (.timestamp // ""),
			 ($o.ready | if . == null then $none else . end), ($o.findings | arrays | length) // "-",
			 ($o.fixups | arrays | length) // "-", (.args.issue? // "-")]
		elif .type == "result" and .agentId then ["J", .agentId]
		elif .timestamp == null then empty
		elif .type == "assistant" then
			.message.usage as $u | select($u) |
			["A", .timestamp, (.requestId // .message.id), .message.model, (.effort // "-"), ($u.input_tokens // 0),
			 ($u.cache_creation_input_tokens // 0), ($u.cache_read_input_tokens // 0), ($u.output_tokens // 0),
			 ($u.cache_creation.ephemeral_1h_input_tokens? // -1),
			 ([.message.content[]? | select(.type? == "tool_use") | .input.command? | strings | {command: .} | tojson |
			   @base64] | join(" "))]
		elif .type == "api-request" then ["S", .timestamp]
		elif .type == "user" then ["U", .timestamp,
			if .origin.kind == "human" then "prompt" elif .origin.kind == "task-notification" then "notification"
			elif (.message.content | type) == "array" and any(.message.content[]; .type? == "tool_result") then "result"
			else "other" end, (.message.content | strings | capture("CONTEXT CEILING: (?<c>[0-9]+) tokens").c // "")],
			# the bytes it adds to the context of the requests after it, the tool output apart from the turn
			(.message.content | arrays | ["B", 1, ([.[] | select(.type? == "tool_result") | .content | text] | add // 0)]),
			["B", (if .isMeta then 5 else 4 end), (.message.content | arrays |= map(select(.type? != "tool_result")) | text)]
		elif .type == "attachment" then .attachment |
			if .type == "prompt_snapshot" then
				["P", ([.systemPrompt[]? | utf8bytelength] | add // 0), ([.tools[]? | tojson | utf8bytelength] | add // 0)]
			elif .type == "nested_memory" then ["B", 2, (.content.content | utf8bytelength)]
			elif .type == "instructions" then ["B", 3, ([.files[].content | utf8bytelength] | add // 0)]
			else ["B", 5, (del(.type) | [.. | strings | utf8bytelength] | add // 0)] end
		elif .type == "system" and .subtype == "compact_boundary" then ["C"]
		else empty end
	end | @tsv' | check=$check prices=$prices gawk -v since="$since" -v until="$until" -v only="${runs[*]}" -v K="$reorient" -v P="$restart" -v cap="$cap" \
	-v limit="$limit" -v calibrated="$limit_date" -v parts="$context" -v report="$report" -v lang="$HARNESS_LANG" '
BEGIN {
	FS = OFS = "\t"; PROCINFO["sorted_in"] = "@val_num_desc"
	n = split(ENVIRON["prices"], list, "\n")
	for (i = 1; i <= n; i++) {
		split(list[i], z, " ")
		PIN[z[1]] = z[2]; PW5[z[1]] = z[3]; PW1[z[1]] = z[4]; PCR[z[1]] = z[5]; POUT[z[1]] = z[6]
	}
}

function epoch(t,  a) {
	split(t, a, /[-T:.Z]/)
	return mktime(a[1] " " a[2] " " a[3] " " a[4] " " a[5] " " a[6], 1) + ("0." a[7])
}

function kindof(run) {
	if (!(run in workflow)) return "runs with no record"
	return workflow[run] ~ /^(implement-issue|review-pr)$/ ? workflow[run] : "other workflows"
}

function open(path,  p, n, id) {
	file = path; n = split(path, p, "/")
	run = p[n - 2] == "workflows" ? p[n - 1] : "-"
	kind = run != "-" ? kindof(run) : p[n - 1] == "subagents" ? "Agent tool" : "sessions"
	who = kind == "sessions" ? "session" : path in type ? type[path] : "-"
	what = kind == "Agent tool" ? who : path in role ? role[path] : "-"
	split("", B); SP = ST = said = 0
	split("", row); split("", written); psend = last = lastu = ukind = lasts = ceiling = ""; tries = requests = 0
	relaunch = K != "" && run != "-" && match(label[path], /:[0-9]+$/) && ((run, substr(label[path], 1, RSTART - 1)) in labels)
	files++
	agent = ""
	if (run == "-") return
	id = p[n]; sub(/^agent-/, "", id); sub(/\.jsonl$/, "", id); agent = run SUBSEP id
	# a session that continued an agent keeps its transcript and no meta file
	if (path in label) { ALABEL[agent] = label[path]; ATYPE[agent] = type[path] }
}

function wait(  d, gen, tool, entry, gap) {
	if (lasts == "" || psend == "") return "-\tno send recorded"
	d = epoch(lasts) - epoch(psend); gen = epoch(last) - epoch(psend)
	tool = lastu == "" ? 0 : epoch(lastu) - epoch(last); entry = lastu == "" ? 0 : epoch(lasts) - epoch(lastu)
	gap = (d < 300 ? "<5m" : d < 3600 ? "5m-1h" : ">1h") "\t"
	if (d < 300) return gap "under 5 minutes between sends"
	if (ukind == "notification") return gap "woken by a task notification"
	if (ukind == "prompt") return gap "a prompt after the session sat idle"
	if (entry >= gen && entry >= tool)
		return gap (tries > 1 ? "sent again after no answer" : "the send waited after its entry")
	return gap (gen >= tool ? "the turn before ran past 5 minutes" : "the tool call ran past 5 minutes")
}

# what the model wrote goes to the conversation by its tokens, the rest of ctx by the bytes of each kind
function part(ctx,  g, s, i, rest) {
	g = kind == "sessions" ? kind : "agents"; s = SP + ST; CN[g]++; CC[g] += ctx; rest = ctx > said ? ctx - said : 0
	for (i = 1; i <= 5; i++) s += B[i]
	for (i = 1; i <= 5; i++) CT[g, i] += s ? rest * (B[i] + (i == 5) * (SP + ST)) / s : (i == 5) * rest
	CT[g, 4] += ctx - rest
}

# h1 is the 1-hour part of cw, or -1 where the request carries the sum only, which the 5-minute price takes
function weigh(model, in_, cw, cr, h1, ctx) {
	if (!(model in PIN)) { UN[model]++; UT[model] += ctx; return 0 }
	if (h1 < 0) { if (cw) { SN5++; ST5 += cw }; h1 = 0 }
	return (in_ * PIN[model] + (cw - h1) * PW5[model] + h1 * PW1[model] + cr * PCR[model]) / 1e6
}

function request(t, model, effort, in_, cw, cr, h1,  ctx, r, w, usd, m) {
	ctx = in_ + cw + cr
	if (t >= since && t < until) {
		usd = weigh(model, in_, cw, cr, h1, ctx)
		N[kind]++; IN[kind] += in_; CW[kind] += cw; CR[kind] += cr; ALL[kind] += ctx
		r = kind "\t" what "\t" model "\t" effort
		RN[r]++; RCW[r] += cw; RCR[r] += cr; RCTX[r] += ctx; RALL[r] += ctx
		price(r, usd)
		if (!((r, file) in RA)) { RA[r, file]; RAG[r]++ }
		if (run != "-") {
			QN[run]++; QIN[run] += in_; QCW[run] += cw; QCR[run] += cr
			if (!((run, file) in QA)) { QA[run, file]; QAG[run]++ }
			AN[agent]++; AIN[agent] += in_; ACW[agent] += cw; ACR[agent] += cr; AEFF[agent] = effort
			m = model; sub(/^claude-/, "", m)
			if (!((agent, m) in AM)) { AM[agent, m]; AMODEL[agent] = AMODEL[agent] (AMODEL[agent] == "" ? "" : ",") m }
		}
		if (!requests) { FN[who]++; FCTX[who] += ctx; FCW[who] += cw; FCR[who] += cr; FZ[who] += !cr }
		else if (ctx > 20000 && cw > ctx / 2) { w = who "\t" wait(); WN[w]++; WT[w] += cw }
		if (parts) part(ctx)
	}
	if (K != "" && (kind == "sessions" || run != "-")) {
		SN++; SF[SN] = files; SR[SN] = kind == "sessions" ? "session" : what; SC[SN] = ctx; SW[SN] = t >= since && t < until
	}
	requests++; psend = lasts; context = ctx
	return r
}

function commits(calls) {
	print calls | ENVIRON["check"]
	return close(ENVIRON["check"]) == 0
}

function price(r, usd) {
	USD[kind] += usd; RUSD[r] += usd
	if (run != "-") { QUSD[run] += usd; AUSD[agent] += usd }
}

function output(r, more, model) {
	if (r == "") return
	OUT[kind] += more; ALL[kind] += more; ROUT[r] += more; RALL[r] += more
	if (run != "-") { QOUT[run] += more; AOUT[agent] += more }
	if (model in POUT) price(r, more * POUT[model] / 1e6); else UT[model] += more
}

function ceilings(  i, j, n, r, c, e, prev, off, CEIL, B, N, R, S, V, X, net, top, best, line) {
	if (MN) { K = MK / MN; P = MR / MN }
	for (i = 1; i <= SN; i++)
		if (SF[i] != SF[i - 1]) { B[SR[i]] += SC[i]; N[SR[i]]++ }
	n = split("100000 120000 150000 200000 250000", CEIL, " ")
	for (r in B) {
		B[r] /= N[r]
		for (j = 1; j <= n; j++) R[r, j] = P * CEIL[j] / 100 > B[r] ? P * CEIL[j] / 100 : B[r]
	}
	for (i = 1; i <= SN; i++) {
		r = SR[i]; c = SC[i]
		if (SF[i] != SF[i - 1] || c < prev - 20000) split("", off)
		prev = c; S[r] += SW[i] * c
		for (j = 1; j <= n; j++) {
			e = c - off[j]
			# a restart at the ceiling or past it restarts nothing
			if (e > CEIL[j] && R[r, j] < CEIL[j]) { off[j] = c - R[r, j]; e = R[r, j]; X[r, j] += SW[i] }
			V[r, j] += SW[i] * (c - e)
		}
	}
	printf "\nfrom %s to %s UTC, net saving of each ceiling in millions of tokens of context, reorienting in %.0f requests\n", since, until, K
	printf "to %.0f%% of the ceiling, %s\n%-12s", P, MN ? "measured over " MN " relaunches" : "as the call gives, no relaunch measured", "role"
	for (j = 1; j <= n; j++) printf " %7dk", CEIL[j] / 1000
	printf " %8s\n", "best"
	for (r in S) {
		if (!S[r]) continue
		line = sprintf("%-12s", r); best = "none"; top = 0
		for (j = 1; j <= n; j++) {
			net = V[r, j] - X[r, j] * K * (B[r] + R[r, j]) / 2
			line = line sprintf(" %8.1f", net / 1e6)
			if (net > top) { top = net; best = CEIL[j] / 1000 "k" }
		}
		printf "%s %8s\n", line, best
	}
}

function contexts(  j, k, i, name, order) {
	split("tool output|rule by path|start files|conversation|other", name, "|"); split("sessions agents", order, " ")
	printf "from %s to %s UTC, what the model wrote counted by its tokens and the rest in the proportion of the bytes of each kind\n", since, until
	for (j = 1; j <= 2; j++) if (CN[k = order[j]]) {
		printf "\n%s: %d requests, mean context %.0f tokens\n%-14s %11s %14s %6s\n", k, CN[k], CC[k] / CN[k],
			"kind", "per request", "tokens read", "share"
		for (i = 1; i <= 5; i++)
			printf "%-14s %11.0f %14.0f %5.1f%%\n", name[i], CT[k, i] / CN[k], CT[k, i], 100 * CT[k, i] / CC[k]
	}
}

# the models the table leaves out, with their requests and tokens
function unpriced(  m, list) {
	for (m in UN) list = list (list == "" ? "" : ", ") sprintf("%s (%d requests, %.1f M tokens)", m, UN[m], UT[m] / 1e6)
	return list
}

# what the weighed figures leave out or assume
function unweighed() {
	if (length(UN)) printf "unpriced, weighed as nothing: %s\n", unpriced()
	if (SN5) printf "cache writes with no 5 minute and 1 hour split, weighed at the 5 minute price: %d requests, %d tokens\n", SN5, ST5
}

function millis(t) {
	return int(1000 * epoch(t) + 0.5)
}

function attemptrow(attempt, label, type, model, effort, n, in_, cw, cr, out, usd) {
	printf "%-8s %-30s %-20s %-10s %-7s %8d %9d %12d %14d %11d %11.2f\n", attempt, label, type, model, effort, n, in_, cw,
		cr, out, usd
}

function agents(q,  a, at, latest, end, start, c, class, held, sum, i, order) {
	for (a in SEEN) if (index(a, q SUBSEP) == 1) {
		at[a] = millis(a in AFIRST ? AFIRST[a] : SEEN[a])
		if (at[a] > latest) latest = at[a]
	}
	end = ended[q] == "" ? 0 : millis(ended[q])
	# an agent that started after the record was written is of an attempt it does not hold
	start = latest > end ? end : started[q]
	printf "%-8s %-30s %-20s %-10s %-7s %8s %9s %12s %14s %11s %11s\n", "attempt", "agent", "agent type", "model", "effort",
		"requests", "input", "cache write", "cache read", "output", "weighed US$"
	PROCINFO["sorted_in"] = "@val_num_asc"
	for (a in at) {
		c = at[a] >= start ? "ran" : a in KEPT ? "replayed" : "lost"
		held[c]
		sum[c, 1] += AN[a]; sum[c, 2] += AIN[a]; sum[c, 3] += ACW[a]; sum[c, 4] += ACR[a]; sum[c, 5] += AOUT[a]; sum[c, 6] += AUSD[a]
		attemptrow(c, ALABEL[a], ATYPE[a], AMODEL[a], AEFF[a], AN[a], AIN[a], ACW[a], ACR[a], AOUT[a], AUSD[a])
	}
	split("ran replayed lost", order, " ")
	for (i = 1; length(held) > 1 && i <= 3; i++) if ((c = order[i]) in held)
		attemptrow(c, "total", "", "", "", sum[c, 1], sum[c, 2], sum[c, 3], sum[c, 4], sum[c, 5], sum[c, 6])
}

# what the runs of each issue of ISSUE cost, one tab separated line an issue
function issues(  i) {
	PROCINFO["sorted_in"] = "@ind_str_asc"
	for (i in ISSUE) printf "%s\t%d\t%d\t%.2f\n", i, ISSUE[i], ITOK[i], IUSD[i]
	fflush()
	if (length(UN)) printf "unpriced, weighed as nothing: %s\n", unpriced() > "/dev/stderr"
}

# the review runs of REV, then by repository and role, a run counting once for each role that took part in it
function reviews(  q, f, p, n, k, z, took, runs, judged, yes, findings, fixups) {
	PROCINFO["sorted_in"] = "@val_num_asc"
	printf "from %s to %s UTC\n%-20s %-16s %-30s %-5s %8s %6s\n", since, until, "run", "kind", "repository", "ready",
		"findings", "fixups"
	for (q in REV) printf "%-20s %-16s %-30s %-5s %8s %6s\n", q, workflow[q], repo[q], ready[q], found[q], fixed[q]
	for (f in role) {
		n = split(f, p, "/"); q = p[n - 1]
		if (p[n - 2] != "workflows" || !(q in REV)) continue
		k = repo[q] "\t" role[f]
		if ((k, q) in took) continue
		took[k, q]; runs[k]++
		if (ready[q] == "-") continue
		judged[k]++; yes[k] += ready[q] == "true"; findings[k] += found[q]; fixups[k] += fixed[q]
	}
	PROCINFO["sorted_in"] = "@ind_str_asc"
	printf "\n%-30s %-10s %6s %10s %8s %6s\n", "repository", "role", "runs", "ready", "findings", "fixups"
	for (k in runs) {
		split(k, z, "\t")
		printf "%-30s %-10s %6d %10s %8s %6s\n", z[1], z[2], runs[k], k in judged ? yes[k] " of " judged[k] : "-",
			k in judged ? findings[k] : "-", k in judged ? fixups[k] : "-"
	}
}

# a spend figure in the unit cap is read in: millions of tokens, or percent of the weekly limit where the project
# calibrated it
function amount(x) {
	return sprintf("%.*f%s", limit != "", x, limit != "" ? "%" : " M")
}

# the header of what the session spent
function spend(  k, all, usd, mine, gone, pace, spent, title, weekly, read, unit, share, weighed, left, unsplit, time, rate) {
	if (lang == "en") {
		title = "Spend of the session in the sprint, harness ceiling ~%s%s\n"
		weekly = "% of the weekly limit"; read = ", read on "; unit = "limit "
		share = "  %s %s %3.0f%%  %s (session %s, runs %s)\n"
		weighed = "  weighed US$ %.2f (session US$ %.2f, runs US$ %.2f) at API prices%s\n"
		left = "  left out of the weighed figure, no price: %s\n"
		unsplit = "  cache write with no 5 min and 1 h split, at the 5 min price: %d requests, %.1f M tokens\n"
		time = "  time   %s %3.0f%%  day %d of 7\n"
		rate = "  %sat the pace so far: ~%s in the week (%.0f%% of the ceiling)\n"
	} else {
		title = "Gasto da sessão na sprint, teto do harness ~%s%s\n"
		weekly = "% do limite semanal"; read = ", lido em "; unit = "limite"
		share = "  %s %s %3.0f%%  %s (sessão %s, runs %s)\n"
		weighed = "  pesado US$ %.2f (sessão US$ %.2f, runs US$ %.2f) a preços da API%s\n"
		left = "  fora do pesado, sem preço: %s\n"
		unsplit = "  cache write sem divisão de 5 min e 1 h, a preço de 5 min: %d requests, %.1f M tokens\n"
		time = "  tempo  %s %3.0f%%  dia %d de 7\n"
		rate = "  %sno ritmo atual: ~%s na semana (%.0f%% do teto)\n"
	}
	for (k in ALL) { all += ALL[k] / 1e6; usd += USD[k] }
	spent = limit != "" ? 100 * usd / limit : all
	mine = limit != "" ? 100 * USD["sessions"] / limit : ALL["sessions"] / 1e6
	gone = (epoch(until) - epoch(since)) / 604800
	printf title, cap, limit == "" ? " M" : weekly (calibrated != "" ? read calibrated : "")
	printf share, limit == "" ? "tokens" : unit, bar(spent / cap), 100 * spent / cap, amount(spent), amount(mine), amount(spent - mine)
	printf weighed, usd, USD["sessions"], usd - USD["sessions"], limit == "" ? "" : sprintf(", %.0f M tokens", all)
	if (length(UN)) printf left, unpriced()
	if (SN5) printf unsplit, SN5, ST5 / 1e6
	printf time, bar(gone), 100 * gone, int(7 * gone) + 1
	if (!gone) return
	pace = spent / gone
	printf rate, (pace > cap ? "⚠ " : ""), amount(pace), 100 * pace / cap
}

function bar(share,  i, cells) {
	for (i = 0; i < 20; i++) cells = cells (i < int(20 * share + 0.5) ? "█" : "░")
	return cells
}

$1 == "F" { path = $2; if (path ~ /\.jsonl$/) open(path); next }
$1 == "M" {
	sub(/\.meta\.json$/, ".jsonl", path); type[path] = $2; label[path] = $3; role[path] = $3; sub(/:.*/, "", role[path])
	n = split(path, p, "/"); labels[p[n - 1], $3]; next
}
# --agents and --reviews read the newest record, where two sessions hold one of a run
$1 == "R" && report != "" && $8 < ended[$2] { next }
$1 == "R" {
	workflow[$2] = $3; status[$2] = $4; started[$2] = $5; repo[$2] = $6; pr[$2] = $7
	ended[$2] = $8; ready[$2] = $9; found[$2] = $10; fixed[$2] = $11; issue[$2] = $12; next
}
$1 == "J" { KEPT[run, $2]; next }
$1 == "U" { if (agent != "") SEEN[agent] = $2; lastu = $2; ukind = $3; tries = 0; if (!requests && $4 != "") ceiling = $4; next }
$1 == "S" { if (lasts == "" || epoch($2) - epoch(lasts) > 1) tries++; lasts = $2; next }
$1 == "B" { B[$2] += $3; next }
$1 == "P" { if ($2) SP = $2; if ($3) ST = $3; next }
$1 == "C" { split("", B); said = 0; next }
$1 == "A" && $4 != "<synthetic>" {
	# the messages a transcript opens with can be older than its agent, its first answer is not
	if (agent != "" && (!(agent in AFIRST) || $2 < AFIRST[agent])) { AFIRST[agent] = $2; SEEN[agent] }
	if (!($3 in row)) row[$3] = request($2, $4, $5, $6, $7, $8, $10)
	if ($9 > written[$3]) { output(row[$3], $9 - written[$3], $4); said += $9 - written[$3]; written[$3] = $9 }
	last = $2
	if ($11 != "" && relaunch && ceiling && $2 >= since && $2 < until && commits($11)) { MK += requests; MR += 100 * context / ceiling; MN++; relaunch = 0 }
}

END {
	if (K != "") { ceilings(); exit }
	if (cap != "") { spend(); exit }
	if (parts) { contexts(); exit }
	from = epoch(since) * 1000; to = epoch(until) * 1000
	for (q in workflow) {
		if (only != "" ? !index(" " only " ", " " q " ") : started[q] < from || started[q] >= to)
			continue
		k = kindof(q); RUNS[k]++; DONE[k] += status[q] == "completed"
		if (pr[q] > 0) { OPENED[k]++; PRS[repo[q]] = PRS[repo[q]] " #" pr[q] }
		if (ready[q] ~ /^(true|false)$/ || workflow[q] == "review-pr" && ready[q] == "-") REV[q] = started[q]
		if (repo[q] != "-" && issue[q] ~ /^[0-9]+$/) {
			i = repo[q] "#" issue[q]; ISSUE[i]++; ITOK[i] += QIN[q] + QCW[q] + QCR[q] + QOUT[q]; IUSD[i] += QUSD[q]
		}
	}
	if (report == "issues") { issues(); exit }
	if (report == "reviews") { reviews(); exit }
	n = split(only, list, " ")
	for (i = 1; i <= n; i++) {
		q = list[i]
		printf "%s %s %s: %d agents, %d requests, input %d, cache write %d, cache read %d, output %d, weighed US$ %.2f, %s\n", q,
			q in workflow ? workflow[q] : "-", q in status ? status[q] : "running", QAG[q], QN[q], QIN[q], QCW[q],
			QCR[q], QOUT[q], QUSD[q], (pr[q] > 0 ? "pull request " (repo[q] == "-" ? "" : repo[q]) "#" pr[q] : "no pull request")
		if (report == "agents") agents(q)
	}
	if (report == "agents") { unweighed(); exit }
	for (k in ALL) total += ALL[k]
	printf "\nfrom %s to %s UTC\n%-20s %9s %10s %12s %14s %11s %14s %6s %11s\n", since, until, "kind", "requests",
		"input", "cache write", "cache read", "output", "all tokens", "share", "weighed US$"
	for (k in ALL)
		printf "%-20s %9d %10d %12d %14d %11d %14d %5.1f%% %11.2f\n", k, N[k], IN[k], CW[k], CR[k], OUT[k], ALL[k],
			100 * ALL[k] / total, USD[k]
	unweighed()
	printf "\n%-20s %-10s %-10s %-7s %6s %9s %12s %14s %11s %11s %9s\n", "kind", "role", "model", "effort", "agents",
		"requests", "cache write", "cache read", "output", "weighed US$", "mean ctx"
	for (r in RALL) {
		split(r, z, "\t"); sub(/^claude-/, "", z[3])
		printf "%-20s %-10s %-10s %-7s %6d %9d %12d %14d %11d %11.2f %9.0f\n", z[1], z[2], z[3], z[4], RAG[r], RN[r], RCW[r],
			RCR[r], ROUT[r], RUSD[r], RCTX[r] / RN[r]
	}
	printf "\nfirst request\n%-20s %6s %10s %12s %11s %13s\n", "agent type", "agents", "mean ctx", "cache write",
		"cache read", "read nothing"
	for (w in FN)
		printf "%-20s %6d %10.0f %12.0f %11.0f %13d\n", w, FN[w], FCTX[w] / FN[w], FCW[w] / FN[w], FCR[w] / FN[w], FZ[w]
	printf "\nrewrites\n%-20s %-6s %-35s %8s %14s\n", "agent type", "gap", "waited on", "requests", "tokens written"
	for (w in WT) {
		split(w, z, "\t")
		printf "%-20s %-6s %-35s %8d %14d\n", z[1], z[2], z[3], WN[w], WT[w]
	}
	printf "\nruns started\n%-20s %6s %10s %15s\n", "kind", "runs", "completed", "a pull request"
	for (k in RUNS)
		printf "%-20s %6d %10d %15d\n", k, RUNS[k], DONE[k], OPENED[k]
	PROCINFO["sorted_in"] = "@ind_str_asc"
	for (k in PRS)
		print "pull requests in " (k == "-" ? "a repository the run did not name" : k) ":" PRS[k]
}'

