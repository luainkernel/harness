#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Names each directory under doc/design or docs/design that the index adds under the name of a version, as v1,
# v0.4.4 or 1.2, as `design-version: <directory>`, and exits 1 when it names one. Git holds the versions of a
# design, and a clause in a directory of an old one reads as in force. A directory HEAD holds already takes
# changes and new files, so a project laid out by version works on it until it moves. pre-commit runs it, so it
# fails the commit that adds one and the `Checks` run of its pull request, whose diff that run stages.
#
# Usage: bash tools/checks/design-version.sh

cd "$(git rev-parse --show-toplevel)" || exit 1

declare -A seen
while IFS= read -r -d '' path; do
	dir=${path%%/design/*}/design
	rest=${path#"$dir"/}
	while [[ $rest == */* ]]; do
		name=${rest%%/*}
		dir+=/$name
		rest=${rest#*/}
		[[ $name =~ ^([vV][0-9]+|[vV]?[0-9]+(\.[0-9]+)+([.-].*)?)$ ]] || continue
		[ -z "${seen[$dir]:-}" ] || continue
		seen[$dir]=1
		! git cat-file -e "HEAD:$dir" 2> /dev/null || continue
		printf 'design-version: %s\n' "$dir"
		found=1
	done
done < <(git diff --cached --name-only -z --no-renames --diff-filter=A -- doc/design docs/design)

[ -n "${found:-}" ] || exit 0
echo "Git and the tags hold the versions of a design: write what is in force in its subject's document and what is not built in doc/design/proposals/ (.agents/rules/docs.md, \"Where a design lives\")."
exit 1

