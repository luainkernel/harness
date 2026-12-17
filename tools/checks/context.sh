#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names a session's transcript whose last request carried 300k tokens of context or more, or the
# limit the second argument names, what the request read from the cache, wrote to it and took
# uncached: every request past that carries all of it again, and a thread cleared at a boundary
# carries none. A compaction's boundary stands for the
# request it replaced, with the context the compaction left, and a message Claude Code wrote itself,
# `<synthetic>`, made no request. Prints that context in tokens, nothing otherwise. With CROSSING set
# it prints only when the request before the last, a line of another message, stayed under the limit:
# the request that crossed it, which a hook that runs after every tool batch names once, not at each
# batch past it. A request is written as one line per content block, each with the request's usage.
#
# Usage: [CROSSING=1] bash tools/checks/context.sh <transcript> [<limit>]

LIMIT=${2:-300000}

[ -f "$1" ] || exit 0
tail -n 200 "$1" | jq -Rn --argjson limit "$LIMIT" --arg crossing "$CROSSING" '[inputs | fromjson? |
	if .type == "system" and .subtype == "compact_boundary" then {id: "compact_boundary", n: .compactMetadata.postTokens}
	elif .type == "assistant" and .message.model != "<synthetic>" then
		{id: .message.id, n: (.message.usage | .input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens)}
	else empty end] | (last // {n: 0}) as $last
	| ([.[] | select(.id != $last.id)] | last // {n: 0}) as $before
	| $last.n | select(. >= $limit and ($crossing == "" or $before.n < $limit))'
exit 0

