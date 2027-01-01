#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks that read a decision in a text, decision.sh, decision-size.sh, questions-file.sh and
# idle.sh: the lines of one, each a pattern of grep -iE, and the paragraph a recommendation runs over.

# the line of an option, with the ID of its decision or none, the one that opens a recommendation and the
# mark that opens the line of the merit
option='^[[:space:]>*-]*(\*\*)?(\(?(d[0-9]+ ?)?[a-e]\)|op(c|ç)(a|ã)o [a-e1-9]|option [a-e1-9])'
recommendation="^[[:space:]>*-]*(\*\*)?((recommendation|recomenda(ç|c)(ã|a)o)(\*\*)?:|recomendo([^[:alpha:]]|$))"
reach='^[[:space:]>*-]*🔎'

# a recommendation runs from its opening line to the blank line that ends its paragraph, read as one line.
# Outside one, a line that matches $1 opens a paragraph of its own, and one that matches $2 where none is open
paragraphs_of() {
	re="$recommendation" own="$1" loose="$2" awk '
		{ low = tolower($0) }
		low ~ ENVIRON["re"] { if (on) print text; on = rec = 1; text = NR ":" $0; next }
		/^[[:space:]]*$/ { if (on) print text; on = rec = 0; next }
		(!rec && ENVIRON["own"] != "" && low ~ ENVIRON["own"]) ||
		(!on && ENVIRON["loose"] != "" && low ~ ENVIRON["loose"]) { if (on) print text; on = 1; text = NR ":" $0; next }
		on { text = text " " $0 }
		END { if (on) print text }'
}

