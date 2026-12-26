#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what proof-packet.cases reads: the parts files, each named for what it holds,
# and a gh on stub/ that answers the harness.conf of a repository of example/ and, only of #6 to #9, the head
# and, but for #9, the files. #7 moves a file out of a directory whose whole diff is read and changes two of another,
# one of none and one whose name holds what a table and the shell read, #8 changes one of none and #6 as
# many documents as GitHub lists. lines.sh compares what
# the script prints with the lines EXPECT holds.
#
# Usage: bash tools/checks/cases/proof-packet.fixture.sh <dir>

cp "$(dirname "$0")/lines.sh" "$1" && cd "$1" && mkdir stub || exit 1
head=0a1b2c3d4e5f60718293a4b5c6d7e8f901234567
summary=$'## summary\n\nThe guard asks for it.\n'
requirements=$'\n## requirements\n\n- met: 1\n- different: 2, by a table\n'
defects=$'\n## defects\n\n- the marker lifts it\n  - a marked merge is refused\n'
gates=$'\n## gates\n\nlocal-gate: passed at '$head$': cases 2 of 2\n'
write() {
	printf '%s' "$2$3$4$5" > "$1"
}
write whole "$summary" "$requirements" "$defects" "$gates"
sed 's/$/\r/' whole > crlf
write swapped "$gates" "$defects" "$requirements" "$summary"
write nosummary "$requirements" "$defects" "$gates"
write norequirements "$summary" "$defects" "$gates"
write nodefects "$summary" "$requirements" "$gates"
write nogates "$summary" "$requirements" "$defects"
write blankgates "$summary" "$requirements" "$defects" $'\n## gates\n\n \t\n'
write five $'## summary\n1\n2\n\n3\n4\n5\n'
write six $'## summary\n1\n2\n3\n4\n5\n6\n'
write done $'## requirements\n- done: 1\n'
write prose $'## requirements\nEach one is met.\n'
write uncased $'## defects\n- one\n  - block a\n- two\n'
write untold $'## defects\nThree defects.\n'
write staged $'## gates\nlocal-gate: passed at 1b2c3d4e5: cases 2 of 2\n'
write short $'## gates\nmy-gate: passed at '"${head:0:9}"$', on 1b2c3d4e5\n'
write bare $'## gates\nmy-gate: passed\n'
# the heading of one part in the text of another, in a fence and out of one
write quoted "$summary" "$requirements" $'\n## gates\n\n```\n## defects\n\n- one\n  - block a\n```\n'
write headed $'## summary\nThe text.\n## gates\nmy-gate: passed\n\n' $'## gates\nmy-gate: failed\n'
write open $'## summary\n```\nThe text.\n## gates\nmy-gate: passed\n'
write stray $'## summary\nThe text.\n## Results\nNone.\n'
write counted $'## summary\nThe text.\n## lines\nNone.\n'
write above $'Written on Friday.\n## summary\nThe text.\n'
write other $'## summary\nproof-packet: 1b2c3d4e5f60718293a4b5c6d7e8f901234567a0\n'

cat > stub/gh <<'STUB'
#!/bin/sh
[ "$GH_TOKEN" = cases ] && [ ! -e fetched ] || exit 1
filter="" prev=""
for arg; do [ "$prev" = --jq ] && filter=$arg; prev=$arg; done
code='code=^src/'
case "$*" in
	*repos/example/all/contents/*) printf '%s\n' 'packet=gates summary lines requirements defects' "$code" 'whole=^src/(core|api)/|^boot.*' ;;
	*repos/example/four/contents/*) printf '%s\n' 'packet=summary requirements defects gates' "$code" ;;
	*repos/example/summary/contents/*) printf '%s\n' 'packet=summary' "$code" ;;
	*repos/example/requirements/contents/*) printf '%s\n' 'packet=requirements' "$code" ;;
	*repos/example/defects/contents/*) printf '%s\n' 'packet=defects' "$code" ;;
	*repos/example/gates/contents/*) printf '%s\n' 'packet=gates' "$code" ;;
	*repos/example/two/contents/*) printf '%s\n' 'packet=summary gates' "$code" ;;
	*repos/example/lines/contents/*) printf '%s\n' 'packet=lines' "$code" 'whole=^src/(core|api)/' ;;
	*repos/example/unknown/contents/*) printf '%s\n' 'packet=summary proof' "$code" ;;
	*repos/example/starred/contents/*) printf '%s\n' 'packet=*' "$code" ;;
	*repos/example/nocode/contents/*) echo packet=summary ;;
	*repos/example/nowhole/contents/*) printf '%s\n' packet=lines "$code" ;;
	*repos/example/broken/contents/*) printf '%s\n' packet=summary "$code" 'tests=^(tests/' ;;
	*repos/example/none/contents/*) echo "$code" ;;
	*repos/example/unread/contents/*) echo 'gh: Server Error (HTTP 500)' >&2; exit 1 ;;
	*/pulls/[6789]\ *) echo '{"head": {"sha": "0a1b2c3d4e5f60718293a4b5c6d7e8f901234567"}}' | jq -r "$filter" ;;
	*/pulls/7/files*) printf '%s\n' '[{"filename": "src/core/a.c", "additions": 10, "deletions": 2},
		{"filename": "src/core/b.c", "additions": 1, "deletions": 0},
		{"filename": "lib/x.c", "previous_filename": "src/api/x.c", "additions": 3, "deletions": 3},
		{"filename": "src/other.c", "additions": 90, "deletions": 0},
		{"filename": "boot|`$(touch fetched)`\t.c", "additions": 4, "deletions": 0}]' | jq -r "$filter" ;;
	*/pulls/6/files*) jq -n '[range(3000) | {filename: "doc/\(.).md", additions: 1, deletions: 0}]' | jq -r "$filter" ;;
	*/pulls/8/files*) echo '[{"filename": "src/other.c", "additions": 90, "deletions": 0}]' | jq -r "$filter" ;;
	*) exit 1 ;;
esac
STUB
chmod +x stub/gh

