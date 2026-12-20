#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by guard-removed.sh and crash-guard.sh: the lines that carry a crash guard, and
# the ones a tree drops against HEAD. A guard that only moved, into a helper, onto another
# index or into a checker a macro writes, is paired with the added line that took it in and
# not reported: luainkernel/lunatik#850's review moved an argcheck two methods shared into one
# helper and both guards read as dropped, and #1199's checker took a class check and an argcheck
# in as #1233. The Lua API's own checks are the harness's; the names of a project's own guards, and how
# its checkers spell one, are the keys of its .agents/harness.conf (project.sh): guards, guardshape
# and guardwild.

. "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/project.sh"

# the names of the guards a tree carries, the Lua API's and the project's own, as an extended regex
guard_names() {
	local own
	own=$(project_conf guards "$1")
	printf '%s\n' "luaL_argcheck|luaL_argexpected|luaL_checktype|luaL_checkudata${own:+|$own}"
}

# the guard as a shape: the index it reads and the spacing around it are not the guard, and what the
# tree's guardshape key normalises, a class check as the class it checks however a checker spells it,
# is the same shape
guard_shape() {
	local own
	own=$(project_conf guardshape "$1")
	sed -E 's/^[-+][[:space:]]*//; s/[[:space:]]+/ /g; s/, (ix|idx|[0-9]+)([,)])/, N\2/g' |
	sed -E "$own"
}

# whether <shape> is one of the added <shapes> that read the object as <wild>, the name the body of a
# checker a macro writes has for it, where the removed line named it otherwise
private_shape() {
	[ -n "$3" ] || return 1
	printf '%s\n' "$2" | awk -v shape="$1" -v wild="$3" '
	function esc(s,   out, i, c) {
		for (i = 1; i <= length(s); i++) {
			c = substr(s, i, 1)
			out = out (index("\\^$.[]|()*+?{}", c) ? "\\" c : c)
		}
		return out
	}
	{
		rest = $0; re = ""
		while (match(rest, "(^|[^A-Za-z0-9_])" wild "([^A-Za-z0-9_]|$)")) {
			m = substr(rest, RSTART, RLENGTH)
			lead = substr(m, 1, length(wild)) == wild ? "" : substr(m, 1, 1)
			trail = substr(m, length(m) - length(wild) + 1) == wild ? "" : substr(m, length(m), 1)
			re = re esc(substr(rest, 1, RSTART - 1) lead) "[A-Za-z_][A-Za-z0-9_]*"
			rest = trail substr(rest, RSTART + RLENGTH)
		}
		if (re != "" && shape ~ ("^" re esc(rest) "$"))
			found = 1
	}
	END { exit !found }'
}

# the guard lines <tree> drops against HEAD under <paths>, minus those an added line took in
dropped_guards() {
	local tree=$1
	shift
	local names wild diff added line shape
	names=$(guard_names "$tree")
	wild=$(project_conf guardwild "$tree")
	diff=$(git -C "$tree" diff HEAD -U0 -- "$@" 2>/dev/null | grep -E '^[-+][^-+]' | grep -E "$names")
	added=$(printf '%s\n' "$diff" | grep -E '^\+' | guard_shape "$tree")
	printf '%s\n' "$diff" | grep -E '^-' | while IFS= read -r line; do
		shape=$(printf '%s\n' "$line" | guard_shape "$tree")
		printf '%s\n' "$added" | grep -qxF -- "$shape" || private_shape "$shape" "$added" "$wild" || printf '%s\n' "$line"
	done
}

