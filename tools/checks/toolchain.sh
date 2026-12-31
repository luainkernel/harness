#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The least version of each tool the harness runs on, those of Ubuntu 24.04 LTS, and what a machine below one of
# them is told. Sourced by machine-env.sh, which says it as a session starts, and by ceiling-guard.sh, the one
# hook of every call, which refuses each call of a tool a guard judges, but a Bash call that is one upgrade line
# as it stands. A row of the table in toolchain_check holds a tool, its least version and the line that
# installs it under /usr/local, for an apt distribution whose packages stop below it. This file has to run on the
# versions it refuses: bash 5.1, jq 1.6 or none and git 2.34.

# sets toolchain_text to what a machine below the toolchain is told and toolchain_upgrades to the lines that
# upgrade it; status 1 where it is below
toolchain_check() {
	local tool least line have
	toolchain_text= toolchain_upgrades=()
	while read -r tool least line; do
		if [ "$tool" = bash ]; then have=$BASH_VERSION; else have=$("$tool" --version 2> /dev/null); fi
		[[ $have =~ ([0-9]+)\.([0-9]+)[.0-9]* ]] &&
			((BASH_REMATCH[1] * 1000 + BASH_REMATCH[2] >= ${least%.*} * 1000 + ${least#*.})) && continue
		toolchain_text+=$'\n'"$tool ${BASH_REMATCH[0]:-none}, needs $least: $line"
		toolchain_upgrades+=("$line")
	done <<'LIST'
bash 5.2 sudo apt-get update && sudo apt-get install -y build-essential curl && cd $(mktemp -d) && curl -fsSL https://ftp.gnu.org/gnu/bash/bash-5.2.37.tar.gz | tar -xz && cd bash-5.2.37 && ./configure && make -j$(nproc) && sudo make install
jq 1.7 sudo apt-get update && sudo apt-get install -y curl && sudo curl -fsSLo /usr/local/bin/jq https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-linux-$(dpkg --print-architecture) && sudo chmod +x /usr/local/bin/jq
git 2.43 sudo apt-get update && sudo apt-get install -y build-essential curl libcurl4-openssl-dev libexpat1-dev libssl-dev zlib1g-dev && cd $(mktemp -d) && curl -fsSL https://mirrors.edge.kernel.org/pub/software/scm/git/git-2.43.7.tar.gz | tar -xz && cd git-2.43.7 && make -j$(nproc) prefix=/usr/local NO_GETTEXT=1 NO_TCLTK=1 && sudo make prefix=/usr/local NO_GETTEXT=1 NO_TCLTK=1 install
LIST
	[ -n "$toolchain_text" ] || return 0
	toolchain_text="toolchain: this machine is below the versions the harness runs on (tools/checks/toolchain.sh), and its guards refuse the calls they judge until it has them. Run each line below as a command of its own, exactly as it stands, which they pass, or type it after a ! where sudo asks for a password:$toolchain_text"
	return 1
}

# refuses, on stderr with status 2, the call of the hook input <input> on a machine below the toolchain
toolchain_gate() {
	local judged='"tool_name":"(Bash|Write|Edit|Agent|Task|EnterWorktree|SendMessage|TaskStop|Workflow)"' tool line
	[[ $1 =~ $judged ]] || return 0
	tool=${BASH_REMATCH[1]}
	toolchain_check && return 0
	for line in "${toolchain_upgrades[@]}"; do
		[[ $tool == Bash && $1 == *"\"command\":\"$line\""* ]] && return 0
	done
	echo "$toolchain_text" >&2
	return 2
}

