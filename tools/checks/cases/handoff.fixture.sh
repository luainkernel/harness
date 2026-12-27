#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes the scripts under /tmp that handoff.cases has a reply hand over, since handoff.sh opens a script
# by the absolute path the reply names: handoff-cases-route.sh, which runs a route of tools/write.sh as
# the incident of luainkernel/harness#367 did, through the mount, handoff-cases-reboot.sh, which runs what
# only the maintainer can, and handoff-cases-sudo-route.sh, which runs both.
# Beside them named.sh, which a case names as its BASH_ENV; scripts that write what a refused call named or
# did not, handoff-cases-settings.sh, -rule.sh, -env.sh, -comment.sh and -log.sh; and refused.jsonl, the
# transcript of a session whose calls were refused, each in one of the words Claude Code or sudo writes, or
# were not. repair.jsonl, blocks.jsonl, repaired.jsonl, echoed.jsonl and printed.jsonl are those of a session
# that read a guard's command for the person: with other refusals after it, in blocks, with a call that ran after
# it, repeated from the refused call, and printed by a command that failed. long.jsonl and terminal.jsonl hold a
# command longer than handoff-copy.sh passes, the second one he runs in a terminal.
#
# Usage: bash tools/checks/cases/handoff.fixture.sh <dir>

cp "$(dirname "$0")/named.sh" "$1" || exit 1
cd "$1" || exit 1
printf '#!/bin/bash\nbash /work/checkout/harness/tools/write.sh merge luainkernel/harness 366 0123abc /work/gh-token\n' > /tmp/handoff-cases-route.sh
printf '#!/bin/bash\nsudo systemctl reboot\n' > /tmp/handoff-cases-reboot.sh
printf '#!/bin/bash\nsudo systemctl restart lunatik\nbash tools/write.sh delete-branch luainkernel/harness claude_x\n' > /tmp/handoff-cases-sudo-route.sh
printf '! echo %s\n' "$(printf 'a%.0s' {1..70})" > a=b.md
printf '#!/bin/bash\njq .env /etc/handoff-cases/settings.json\n' > /tmp/handoff-cases-settings.sh
printf '#!/bin/bash\nsudo tee /etc/handoff-cases/rule.conf\n' > /tmp/handoff-cases-rule.sh
printf '#!/bin/bash\nsed -i s/a/b/ "$HOME/handoff-cases/settings.json"\n' > /tmp/handoff-cases-env.sh
printf '#!/bin/bash\n# as /etc/handoff-cases/rule.conf says\nsudo systemctl restart handoff-cases\n' > /tmp/handoff-cases-comment.sh
printf '#!/bin/bash\nsudo systemctl restart handoff-cases > /tmp/handoff-cases.log 2> /dev/null\n' > /tmp/handoff-cases-log.sh

# a call of <tool> given <input> and its result <text>, an error one unless <error> is false, its content
# the blocks of a list where <form> is blocks
call() {
	jq -nc --arg id "c$((++ids))" --arg tool "$1" --argjson input "$2" --arg text "$3" --argjson error "${4:-true}" \
		--arg form "$5" '
		{type: "assistant", message: {role: "assistant", content: [{type: "tool_use", id: $id, name: $tool, input: $input}]}},
		{type: "user", message: {role: "user", content: [{type: "tool_result", tool_use_id: $id, is_error: $error, content: (if $form == "blocks" then [{type: "text", text: $text}] else $text end)}]}}'
}
shell() { jq -nc --arg command "$1" '{command: $command}'; }
file() { jq -nc --arg path "$1" '{file_path: $path}'; }

classifier='Permission for this action was denied by the Claude Code auto mode classifier. Reason: a case.'
user="The user doesn't want to proceed with this tool use. The tool use was rejected."
{
	call Bash "$(shell 'sudo sysctl -w kernel.hung_task_panic=1')" "$classifier"
	call Edit "$(file /etc/handoff-cases/rule.conf)" "Permission to use Edit has been denied."
	call Bash "$(shell $'cd /\nrm -r ~/handoff-cases/old')" $'Permission to use Bash with command cd /\nrm -r ~/handoff-cases/old has been denied.'
	call Bash "$(shell 'mv /srv/handoff-cases/a /srv/handoff-cases/b')" "$user"
	call Write "$(file /var/handoff-cases/x)" "Claude requested permissions to write to /var/handoff-cases/x, but you haven't granted it yet."
	call Bash "$(shell 'bash /tmp/handoff-cases-settings.sh')" "Permission for this command was denied by a built-in Claude Code safety check, not by the user."
	call Bash "$(shell 'sudo rm /tmp/handoff-cases.log 2> /dev/null')" "$classifier"
	call Bash "$(shell 'mkfs /srv/handoff-cases/disk')" "Permission for this tool use was denied. The tool use was rejected. The user said: no" true blocks
	jq -nc '{type: "user", message: {role: "user", content: "and now?"}}'
	call Bash "$(shell 'git stash')" "PreToolUse:Bash hook error: [bash tools/checks/stash-guard.sh]: stash-guard: refused"
	call Bash "$(shell 'grep -r denied /srv/handoff-cases/printed')" "$classifier" false
	call Bash "$(shell 'cat /srv/handoff-cases/failed')" $'Exit code 1\n'"$classifier"
	call Bash "$(shell 'cp /srv/handoff-cases/stopped /srv/handoff-cases/b2')" "$user Correction to the text above: this call was stopped while running, not refused before it ran."
	call Bash "$(shell 'sudo systemctl restart handoff-cases')" ok false
	call Bash "$(shell 'make && sudo make install-handoff-cases')" $'Exit code 1\nbuilt\nsudo: a pa\x73sword is required'
	call Bash "$(shell 'sudo modprobe handoff-cases')" $'Exit code 1\nsudo: interactive authentication is required'
	call Bash "$(shell 'git worktree prune')" "PreToolUse:Bash hook error: [bash tools/checks/prune-guard.sh]: prune-guard: refused"
	call Bash "$(shell 'git worktree prune')" "$classifier"
} > refused.jsonl

mount='sub lost its files. Every tool call is refused until the person runs ! git -C . submodule update --init --force sub && git submodule update --init --recursive in Claude Code, or the command without the ! in a terminal.'
named="PreToolUse:Bash hook error: [command hook 1]: $mount"
{
	call Bash "$(shell ls)" "PreToolUse:Bash hook error: [how=\"runs ! \$2 in Claude Code\"]: $mount"
	call Bash "$(shell 'git stash')" "PreToolUse:Bash hook error: [command hook 2]: stash-guard: refused"
	call Bash "$(shell 'cat x')" "$classifier"
} > repair.jsonl
call Bash "$(shell ls)" "$named" true blocks > blocks.jsonl
{ call Bash "$(shell ls)" "$named"; call Bash "$(shell ls)" ok false; } > repaired.jsonl
call Bash "$(shell "echo '$mount'")" "$named" > echoed.jsonl
call Bash "$(shell 'cat log')" $'Exit code 1\n'"$named" > printed.jsonl
hook='PreToolUse:Bash hook error: [command hook 1]: '
call Bash "$(shell ls)" "${hook}nested lost its files. Every tool call is refused until the person runs ! git -C vendor/harness submodule update --init --force nested && git submodule update --init --recursive -- vendor in Claude Code, or the command without the ! in a terminal." > long.jsonl
call Bash "$(shell ls)" "${hook}vendor/harness has a damaged git directory. Every tool call is refused until the person runs mv '/srv/handoff-cases/checkout/.git/modules/vendor/harness' '/srv/handoff-cases/checkout/.git/modules/vendor/harness.damaged' in a terminal, with no !, and then the command that the next refusal names." > terminal.jsonl

