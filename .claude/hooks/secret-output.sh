#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# PostToolUse (Bash and Read) hook: a string shaped like a credential is redacted from what a shell call
# printed before the model reads it. The session is told that what the tool printed is a credential to rotate
# and to say so in its reply, since the call printed it before the hook ran. Read is matched for what a shell
# call leaves in a file, as one that runs in the background does.
# PostToolUseFailure (Bash) hook: a Bash call that exited non-zero reaches the hook there, its
# output as the error, which no hook replaces, so the session is told only.
# The shapes are the tokens of tools/checks/shapes.sh, a private key's PEM block, the password of a URL and a
# URL's user that is a token, a bearer token, an age secret key, and a run of base64 or hex past 32 characters
# that follows the word token, key or secret, on its line, past a colon, an equals sign or a blank, and their
# quotes, as JSON and an environment file write a credential. The commit that --force-with-lease=<ref>: names,
# 40 hexadecimal digits, is no credential. The output keeps its shape, each string of it redacted, so the
# replacement holds for any tool. A run of characters each followed by a NUL, as UTF-16LE text, is also read
# without its NULs. A string member of an object is also read with its name in front, as its JSON text writes
# it. Requires jq 1.6 or later.

. "$(dirname "$(readlink -f "$0")")/../../tools/checks/shapes.sh"

jq -c --arg token "$token_shapes" --arg user "$url_token" '
def redacted:
	gsub("-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----[\\s\\S]*?(-----END [A-Z0-9 ]*PRIVATE KEY-----|\\z)";
		"[redacted private key]")
	| gsub($token + "|AGE-SECRET-KEY-(PQ-)?1[0-9A-Z]{50,}";
		"[redacted]")
	# the password of a URL, unless it opens with $, `, < or {, as a shell expansion or a placeholder does, and a
	# user that is a token
	| gsub("(?<label>://[^/\\s\"\u0027?#@:]*:)[^/\\s\"\u0027?#$<{`][^/\\s\"\u0027?#]*@"; "\(.label)[redacted]@")
	| gsub("://" + $user + "@"; "://[redacted]@")
	| gsub("(?<label>[Bb]earer[ \\t]+)[A-Za-z0-9._~+/-]{20,}=*"; "\(.label)[redacted]")
	# the 40 digits after --force-with-lease=<ref>: name a commit, and the ref may hold the word of a label
	| gsub("(?<lease>--force-with-lease=[A-Za-z0-9._/-]+:[0-9a-fA-F]{40}(?![A-Za-z0-9+/_=-]))|"
		+ "(?<label>(?i:token|key|secret)[A-Za-z0-9_-]*[\"\u0027]?([ \\t]*[:=]|[ \\t])[ \\t]*[\"\u0027]?)"
		+ "[A-Za-z0-9+/_-]{33,}={0,2}(?=[\"\u0027\\s\u0000,;}\\])]|\\z)";
		if (.lease // "") == "" then "\(.label)[redacted]" else .lease end);
# eight or more characters, each followed by a NUL, are read as UTF-16LE text; the NUL-terminated
# records that env -0 prints are longer than one character each, so they do not match
def utf16:
	gsub("(?<run>(?:[^\u0000]\u0000){8,})";
		.run as $run | ($run | explode - [0] | implode) as $text | ($text | redacted) as $clean
		| if $clean == $text then $run else $clean end);
def labeled($name): "\($name | redacted)\": \"" as $label | $label + . | redacted | ltrimstr($label);
def leaked($where):
	"[secret-output] The tool printed what is shaped like a credential, \($where); it was printed before this hook ran, so it is leaked: rotate the credential it is, and say so in the reply. A secret is read by name with a filter that leaves it out, never printed.";
(.tool_response // .error) as $output
| ($output | walk(if type == "string" then redacted | utf16
	elif type == "object" then with_entries(.key as $name
		| if (.value | type) == "string" then .value |= labeled($name) else . end)
	else . end)) as $clean
| if $clean == $output then empty
elif .tool_response then {hookSpecificOutput: {hookEventName: "PostToolUse",
	additionalContext: leaked("redacted here as [redacted]"), updatedToolOutput: $clean}}
else {hookSpecificOutput: {hookEventName: "PostToolUseFailure",
	additionalContext: leaked("unredacted, since the output of a call that failed is not replaced")}} end
' 2> /dev/null
exit 0

