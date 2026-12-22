#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Builds, in the directory <dir>, the layers settings.cases and wired.cases read a converging key in, each a
# checkout with a mount at mount/ whose two hooks are e-guard.sh, before Write and Edit, and on-z.sh, at Stop:
#   listed    lists the two, the adapter by its directory, and holds a copy of each
#   gone      lists them and holds no copy
#   headless  lists them and holds a copy of each that declares no hook
#   delisted  lists none and holds none
#   unlisted  lists none and holds a copy of each
#   nolayer   lists them and holds a copy of each, and its conf does not say it is a layer
# Each holds <name>.json, the settings that run the hooks it is to run, and <name>-own.json and
# <name>-mount.json, those that run the copies' paths alone and the mount's alone, each under a name of its
# layer's, which the line of a case that fails carries.
#
# Usage: bash tools/checks/cases/converging-hooks.sh <dir>

dir=$1
key='converging=tools/checks/e-guard.sh .claude/hooks'
own=(tools/checks/e-guard.sh .claude/hooks/on-z.sh)
mounted=("${own[@]/#/mount/}")

# the script <path>, whose header is <line>
script() {
	mkdir -p "$(dirname "$1")" &&
		printf '#!/bin/bash\n#\n# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA\n# SPDX-License-Identifier: MIT OR GPL-2.0-only\n#\n%s\n\nexit 0\n' "$2" > "$1"
}

# the two hooks under <prefix>
hooks() {
	script "${1}tools/checks/e-guard.sh" '# PreToolUse (Write and Edit) hook: a guard of a write.' &&
		script "${1}.claude/hooks/on-z.sh" '# Stop adapter: reads the reply a turn ends on.'
}

# the settings that run the scripts <script>...
settings() {
	printf '%s\n' "$@" | jq -Rnc '[inputs] as $all | def group(name): [$all[] | select(endswith(name)) |
		{type: "command", command: ("bash \"$CLAUDE_PROJECT_DIR/" + . + "\"")}];
		{hooks: {PreToolUse: [{matcher: "Write|Edit", hooks: group("e-guard.sh")}], Stop: [{hooks: group("on-z.sh")}]}}'
}

# the layer <name> whose conf is <conf>, with the copies <copies> says, hooks, headless or none, and the
# settings that run <script>...
layer() {
	local name=$1 conf=$2 copies=$3
	shift 3
	git init -q "$dir/$name" && cd "$dir/$name" && mkdir .agents && printf '%s\n' "$conf" > .agents/harness.conf &&
		hooks mount/ || return
	case $copies in
		hooks) hooks '' ;;
		headless) script tools/checks/e-guard.sh '# A check no hook runs.' && script .claude/hooks/on-z.sh '# Read by another script.' ;;
	esac || return
	settings "$@" > "$name.json" && settings "${own[@]}" > "$name-own.json" && settings "${mounted[@]}" > "$name-mount.json"
}

layer listed $'layer=yes\n'"$key" hooks "${own[@]}" &&
	layer gone $'layer=yes\n'"$key" none "${mounted[@]}" &&
	layer headless $'layer=yes\n'"$key" headless "${mounted[@]}" &&
	layer delisted layer=yes none "${mounted[@]}" &&
	layer unlisted layer=yes hooks "${own[@]}" "${mounted[@]}" &&
	layer nolayer "$key" hooks "${own[@]}" "${mounted[@]}"

