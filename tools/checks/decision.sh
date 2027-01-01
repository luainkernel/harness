#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026-2027 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A decision handed to the maintainer is one he takes in one read: what is to be decided, the
# options, and the recommendation with its reason. "Its rewording is the maintainer's" names who decides and
# not what. A recommendation's reason is what the option buys: keeping an API is a cost the other options pay.
# The reason is what the option buys over the one it beats, named by its letter.
# The merit is asked of every decision on every path that runs this, a reply, a decisions file, a body, a
# review or a comment. What an option leaves undone and a path nothing uses hold for every option, so they buy
# none. A tie and a size buy none either (decision-size.sh).
# The incidence and the users are asked of every decision whatever its words, since no line of it shows
# them: a line above its recommendation, which opens with the mark 🔎, says what
# reaching the defect takes and whether a run reproduced it or only a reading found it, and who uses the
# path, in the tree and in the known consumers. The same line opens with the decision's kind and a colon,
# since a word further along mentions it and declares none: a clause documents a limit nobody reaches, and is
# no fix of a defect somebody reaches, which the check could not tell apart, so a recommendation to document a
# defect a script reaches would pass. One whose kind is defect is refused
# where its recommended option only documents it: it opens with the act of documenting and joins no other act
# to it. A defect of a page or of a doc block, which writing it fixes, is of the kind text.
# The line of a defect also says which option refuses, on every path, the input that reaches it, `refused whole:
# <letter>`, or who needs that input, `refused whole: none, <who>`, where a test alone is nobody.
# Takes text files, a review body, a comment, a pull request or issue body or a reply; when one
# hands a decision over without the three, brings one without the ID its answer names, recommends one
# without that ID and its letter, letters an option without that ID, brings two without their table,
# recommends an option for keeping an API, for what it leaves undone, a path nothing uses or only a tie or a
# size, recommends one without naming each other option it beats, or brings one without the line that answers
# its merit, prints the lines that do, names a decision whose 🔎 line opens with no kind or whose
# recommendation only documents a defect, and exits 1; silent in a project that replaces the decision
# convention (project.sh), whose decisions CONVENTIONS.md does not shape.
# Where DECISION_TRANSCRIPT names the transcript of the session, as the hooks that run this and
# tools/decisions-render.sh set it, a decision passes only once a reader with none of the session's history
# failed to refute its item, or the session answered its objection (decision-read.sh), the item of its ID in
# DECISION_ITEMS, default the decisions-items.txt of the session's directory. Where it is not set, as in a
# pr-body.sh run by hand, the text is read for its form alone.
# A phrase in quotes or in code is one talked about, but in a reason, where it is a word that can name what an
# option adds. A decision reported as taken, `foi decisão sua`, or said to be none hands nothing over. The
# reading of the documenting errs to passing: an option worded as keeping what stands does not read as it. The
# kind and the answers of the 🔎 line are the session's word: the check reads that they are given and not that
# they are true.
#
# Usage: bash tools/checks/decision.sh <file>...

checks=$(dirname "$(readlink -f "$0")")
. "$checks/project.sh"
project_keeps decision || exit 0
. "$checks/decision-lines.sh"

handoff='decis(a|ã)o (e |é )?(sua|dele|do maintainer)|fica (para|com) (voc(e|ê)|o maintainer)|a decis(a|ã)o fica (para|com) ele|voc(e|ê) decide|a escolha (e|é) (sua|dele)|cabe a (voc(e|ê)|ele)|levo (isso |isto )?(a|para) (voc(e|ê)|ele)|aguardo (a )?(sua )?decis|maintainer.s (call|decision)|is the maintainer.s|left to the maintainer|up to the maintainer|for the maintainer to (decide|choose|pick)|(your|his) (call|decision)[.,;:]|bring (it|this) (back )?to the maintainer'
row='^\|[[:space:]]*(\*\*)?D[0-9]+'
question="o que decidir|a decidir:|decis(a|ã)o( D[0-9]+)?:|to decide:|decision( D[0-9]+)?:|$row"
# an option whose letter stands without the ID the answer joins to it
bareletter='^[[:space:]>*-]*(\*\*)?\(?[a-eA-E]\)'
rival='([Oo]ver|than|[Ss]obre|que|[Vv]ersus|vs\.?|rela(ç|c)(ã|a)o (a|à)|[Ff]rente (a|à)|[Aa]gainst|[Ee]m vez de|[Ii]nstead of|[Rr]ather than|[Cc]omparad[oa] (a|com)|[Cc]ompared (to|with))'
kept='existing (api|contract)|(api|contract) (that )?already exists|keeps? the (existing |current |documented )?(api|contract)|without (changing|breaking) the (api|contract)|does(n.t| not) (change|break) the (api|contract)|contrato (que )?j(á|a) existe|contrato existente|api (que )?j(á|a) existe|api existente|(n(ã|a)o (muda|quebra|mexe|altera|toca)|sem (mudar|quebrar|mexer|alterar|tocar)) (a|o|n[oa]) (api|contrato)|(mant(é|e)m|preserva|conserva) (a api|o contrato)|(a api|o contrato)([^.;]|\.[[:alnum:]]){0,60} fica(m)? como est(á|a|ão|ao)|(a api|o contrato) fica(m)?([.,;]|$)|keeps? the (settled |existing |current )?names?\b|mant(é|e)m (os|o) nomes?\b'
# what is no merit whatever stands beside it, a row a family: what the option leaves undone and a path
# nothing uses, in English and in Portuguese
absent=(
	'(adds?|changes?|touch(es)?|alters?) nothing|nothing (is )?(added|changed|touched)'
	'n(ã|a)o (adiciona|acrescenta|muda|altera|toca|cria) nada|nada (muda|se (adiciona|acrescenta|altera))'
	'nothing( [a-z'"'"']+){0,6} (runs|uses|reaches|calls|exercises)|(nobody|no one|no caller|no consumer|no test)( [a-z'"'"']+){0,4} (runs|uses|reaches|calls|exercises)'
	'nada( [[:alpha:]]+){0,6} (usa|roda|chama|alcan(ç|c)a|exercita)|ningu(é|e)m( [[:alpha:]]+){0,4} (usa|roda|chama|alcan(ç|c)a)|nenhum[a]? [[:alpha:]]+( [[:alpha:]]+){0,3} (usa|roda|chama|alcan(ç|c)a|exercita)'
	'leaves? [^.;]{0,40} as (it )?(stands|is)\b|(stays|remains) (as it is|as is|unchanged)|(fica(m)?|permanece(m)?|deixa|mant(é|e)m)( [^.;]{0,40})? como est(á|a|ão|ao)'
)
absence=$(IFS='|'; echo "${absent[*]}")
# the decision's kind, the word right after the mark with its colon, in English and in Portuguese
declared="$reach[[:space:]]*(\*\*)?"
kind="$declared(defect|defeito|limit|limite|need|necessidade|process|processo|text|texto)(\*\*)?:"
defect="$declared(defect|defeito)(\*\*)?:"
whole='(refused whole|recusa inteira): *'
needless="$whole(none|nenhuma), *((only|just|apenas|s(ó|o)|the|os|a|o) +)*([0-9]+|one|two|three|um|dois|tr(ê|e)s)? *(tests?|testes?)([^[:alpha:]]|$)"
# a row a question the line of the merit answers, `question=what says it`
answers=(
	"the kind of the decision, a word and a colon right after the mark, defect:, limit:, need:, process: or text: (defeito:, limite:, necessidade:, processo:, texto:)=$kind"
	'whether a run reproduced it or only a reading found it=(^|[^[:alpha:]])(ran|runs?|reproduc[a-z]*|measured|traced|read|reading|rodou|rodei|executou|executei|reproduz[a-z]*|mediu|medimos|leitura|lemos|lid[oa]|rastre[a-z]*)([^[:alpha:]]|$)'
	'who uses the path in the tree=tree|(á|a)rvore'
	'who uses the path in the known consumers=consumers?|consumidor'
)

# a piece of writing, with its article, and the act of documenting a recommended option opens with, a
# row a language
written='((a|an|one|the|uma|um|o) +)(clause|note|sentence|cl(á|a)usula|nota|frase)s?'
documenting=(
	"(only +|just +)?(documents?|((add|write)s? +)?$written)"
	"(apenas +|s(ó|o) +)?(document(a|ar|e)|registrar +(isso|isto|que|o limite|a limita(ç|c)(ã|a)o|n[oa])|((acrescentar?|adicionar?|escrever?) +)?$written)"
)
opening="^($(IFS='|'; echo "${documenting[*]}"))([^[:alpha:]]|$)"
# an act beside it, one that changes what the code does, and the words that say one is not done
act='((refus|rejeit|recus)[[:alpha:]]*|raises?|fix(es)?|guards?|checks?|clamps?|fails?|returns?|enforces?|adds?|changes?|removes?|drops?|makes?|moves?|levantar?|consertar?|corrig(e|ir)|checar?|verificar?|falhar?|devolver?|retornar?|adicionar?|acrescentar?|mudar?|remover?|faz(er)?|mover?|tirar?)'
negated='(nothing|not|never|without|cannot|no code|no other|n(ã|a)o|nada|sem|nem|nunca)'
# where another act is joined: after a stop, or after a coordinator and the few words of its subject
joined="([.;,+] *((and|then|also|e|tamb(é|e)m) +)?|(^|[^[:alpha:]])(and|then|plus|e) +([^ .;:,]+ +){0,3})$act([^[:alpha:]]|$)"

# the letter a recommendation, its paragraph, recommends
chosen_of() {
	sed -E 's/^[0-9]+:[^[:alpha:]]*[Rr]ecomm?end[^ ]*//; s/\bD[0-9]+ ?([A-E]([^A-Za-z]|$))/\1/' <<< "$1" |
		grep -oE '(^|[^A-Za-z])[A-E]([^A-Za-z]|$)' | head -1 | tr -cd 'A-E'
}

# the letters of the options among the lines read
letters_of() {
	grep -iE "$option" | sed -nE 's/^[[:space:]>*-]*(\*\*)?\(?([Dd][0-9]+ ?)?([a-eA-E])\).*/\3/p' | tr 'a-e' 'A-E' | tr -d '\n'
}

# the text of the option of a letter among the lines read, to the next option, the line of a merit or the
# end of its paragraph, an indented one after a blank line its own
option_of() {
	re="$option" at="$reach" want="$1" awk '
		tolower($0) ~ ENVIRON["re"] || $0 ~ ENVIRON["at"] {
			on = blank = 0
			s = $0
			sub(/^[[:space:]>*-]*\(?([Dd][0-9]+ ?)?/, "", s)
			if (tolower($0) ~ ENVIRON["re"] && toupper(substr(s, 1, 1)) == ENVIRON["want"]) {
				on = 1
				text = substr(s, 3)
			}
			next
		}
		/^[[:space:]]*$/ { blank = 1; next }
		blank && /^[^[:space:]]/ { on = 0 }
		{ blank = 0 }
		on { text = text " " $0 }
		END { print text }'
}

only_documents() {
	local text
	text=$(sed -E 's/^[[:space:]*]+//' <<< "$1")
	grep -qiE "$opening" <<< "$text" || return 1
	# an act said not to be done, and one whose object is a piece of writing, join nothing
	! sed -E "s/$opening/ /I; s/\b($negated +([^ .;:,]+ +)?$act|$act +$written)\b/ _ /gI" <<< "$text" | grep -qiE "$joined"
}

status=0
for file in "$@"; do
	[ -f "$file" ] || continue
	said=$(sed -E 's/"[^"]*"//g; s/`[^`]*`//g' "$file") # a phrase quoted is one talked about, not one said
	paragraphs=$(printf '%s\n' "$said" | paragraphs_of)
	reasons=$(printf '%s\n' "$paragraphs" | grep -iE "$kept")
	if [ -n "$reasons" ]; then
		printf '%s\n' "$reasons" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: the recommendation rests on keeping an API, which is a cost the other options pay; give its reason in what the recommended option buys, and the break as the cost of the option that makes it, with the API's users counted"
		status=1
	fi
	# what an option leaves undone and a path nothing uses are no merit: the three questions of one
	undone=$(printf '%s\n' "$paragraphs" | grep -iE "$absence" | grep -viE "$kept")
	if [ -n "$undone" ]; then
		printf '%s\n' "$undone" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: the recommendation rests on what its option leaves undone or a path nothing uses, which holds for every option and buys none; answer the three questions of the merit: what reaching the defect takes, and whether a run reproduced it or only a reading found it; who uses the path, in the tree and in the known consumers; and what the option buys over each other option, beside what each costs"
		status=1
	fi
	# a tie and a size are no merit either
	bash "$checks/decision-size.sh" "$file" || status=1
	# a recommendation says what its option buys over each other option offered above it, named by its letter
	unnamed=$(printf '%s\n' "$paragraphs" | { previous=0; while IFS= read -r paragraph; do
			from=$previous previous=${paragraph%%:*}
			chosen=$(chosen_of "$paragraph")
			[ -n "$chosen" ] || continue
			# the options lettered since the recommendation before, each one it beats; where none, any other
			offered=$(printf '%s\n' "$said" | sed -n "$((from + 1)),$((previous - 1))p" | letters_of | tr -d "$chosen")
			[ -n "$offered" ] && others=$offered || others=$(printf 'ABCDE' | tr -d "$chosen")
			named=$(printf '%s\n' "$paragraph" | grep -oE "$rival[[:space:]]+(((a|o|à|ao|the) )?(op(ç|c)(ã|a)o|option) )?\(?[$others]([^A-Za-z]|$)" |
				grep -oE '[A-E]([^A-Za-z]|$)' | tr -cd 'A-E')
			if [ -n "$offered" ]; then
				[ -z "$(printf '%s' "$offered" | tr -d "$named")" ] || printf '%s\n' "$paragraph" | cut -c1-160
			else
				[ -n "$named" ] || printf '%s\n' "$paragraph" | cut -c1-160
			fi
		done; })
	if [ -n "$unnamed" ]; then
		printf '%s\n' "$unnamed" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: the recommendation does not say what it buys over each other option; name each by its letter: \"B, because over A it ... and over C it ...\""
		status=1
	fi
	options=$(grep -ciE "$option" "$file")
	# a decision carries the ID its answer names, and two or more open with a table of them
	decisions=$(printf '%s\n' "$said" | grep -ciE "$recommendation")
	if [ "$decisions" -ge 1 ] && [ "$options" -ge 2 ]; then
		if ! grep -qE '\bD[0-9]+\b' "$file"; then
			echo "$file: brings a decision without its ID; number it D1, D2, kept until it is answered, so the answer names it"
			status=1
		else
			# the answer is the ID with the letter, `D3 B`, so a recommendation carries both
			bare=$(printf '%s\n' "$said" | grep -niE "$recommendation" | grep -vE '\bD[0-9]+ ?[A-E]([^A-Za-z]|$)')
			if [ -n "$bare" ]; then
				printf '%s\n' "$bare" | cut -c1-160 | at="$file:" awk '{ print ENVIRON["at"] $0 }'
				echo "$file: the recommendation names no decision; open it with the ID and the letter, \"Recommendation: D3 B, because over A it ...\""
				status=1
			fi
			lettered=$(printf '%s\n' "$said" | grep -nE "$bareletter")
			if [ -n "$lettered" ]; then
				printf '%s\n' "$lettered" | cut -c1-160 | at="$file:" awk '{ print ENVIRON["at"] $0 }'
				echo "$file: an option is lettered without the ID of its decision; write it as the answer names it, \"D3A) <what it changes>\""
				status=1
			fi
			if [ "$decisions" -ge 2 ] && ! grep -qE "$row" "$file"; then
				echo "$file: brings $decisions decisions without a table; open with one, ID | Decision | Options | Recommendation, and give below each ID what its options change"
				status=1
			fi
		fi
		# the item of each ID, read and not refuted; a text no session posts is read for its form alone
		if [ -n "$DECISION_TRANSCRIPT" ]; then
			ids=$(printf '%s\n' "$paragraphs" | while IFS= read -r paragraph; do
				grep -oE '\bD[0-9]+' <<< "$paragraph" | head -n 1; done | sort -u)
			[ -z "$ids" ] || unread=$(bash "$checks/decision-read.sh" \
				"$DECISION_ITEMS" "$DECISION_TRANSCRIPT" $ids) || { printf '%s\n' "$unread" | at="$file: " awk '{ print ENVIRON["at"] $0 }'; status=1; }
		fi
		# the line that answers the merit, above each recommendation, its paragraph read as one line
		previous=0
		while IFS=$'\t' read -r place text; do
			from=$previous previous=$place
			if [ -z "$text" ]; then
				echo "$file: the recommendation on line $place has no line above it that answers its merit; add \"🔎 <defect, limit, need, process or text>: <what reaching the defect takes, whether a run reproduced it or only a reading found it>; <who uses the path, in the tree and in the known consumers>\""
				status=1
				continue
			fi
			missing=""
			for answer in "${answers[@]}"; do
				grep -qiE "${answer#*=}" <<< "$text" || missing="$missing, ${answer%%=*}"
			done
			if [ -n "$missing" ]; then
				echo "$file: the line above the recommendation on line $place, which answers its merit, does not say${missing#,}"
				status=1
			fi
			grep -qiE "$defect" <<< "$text" || continue
			offered=$(sed -n "$((from + 1)),$((place - 1))p" <<< "$said" | letters_of)
			if ! grep -qiE "$whole((D[0-9]+ ?)?[${offered:-A}]([^[:alpha:]]|$)|(none|nenhuma), *[[:alnum:]])" <<< "$text" ||
				grep -qiE "$needless" <<< "$text"; then
				echo "$file: the 🔎 line above the recommendation on line $place does not say which option refuses the whole input that reaches the defect; add \"refused whole: <letter>\", offering that option, or \"refused whole: none, <who needs the input>\", where a test alone needs nothing (recusa inteira: <letra>, ou nenhuma, <quem precisa>)"
				status=1
			fi
			chosen=$(chosen_of "$(grep -m 1 "^$place:" <<< "$paragraphs")")
			[ -n "$chosen" ] || continue
			recommended=$(sed -n "$((from + 1)),$((place - 1))p" <<< "$said" | option_of "$chosen")
			only_documents "$recommended" || continue
			echo "$file: the recommendation on line $place only documents a defect somebody reaches; recommend the option that makes it unreachable, or, where nobody reaches it, open its 🔎 line with limit:, and where the page or the doc block is the defect, with text:"
			status=1
		done < <(re="$recommendation" at="$reach" opt="$option" awk '
			function said(s) { gsub(/"[^"]*"/, "", s); gsub(/`[^`]*`/, "", s); return s }
			{ line = said($0); low = tolower(line) }
			low ~ ENVIRON["re"] { print NR "\t" text; text = ""; mode = "rec"; next }
			low ~ ENVIRON["at"] { text = text " " line; mode = "reach"; next }
			line ~ /^[[:space:]]*$/ { mode = ""; next }
			mode == "reach" && low !~ ENVIRON["opt"] { text = text " " line }' < "$file")
	fi
	# a decision reported as taken, or said to be none, hands nothing over
	said=$(printf '%s\n' "$said" | sed -E "s/\b(foi|por|was|n(ã|a)o (pede|precisa de|exige)|nenhuma|needs no|is not)( a| the)? ($handoff)//gI")
	printf '%s\n' "$said" | grep -qiE "$handoff" || continue
	missing=""
	grep -qiE "$question" "$file" || missing="$missing, what is to be decided"
	[ "$options" -ge 2 ] || missing="$missing, two options or more"
	[ "$decisions" -ge 1 ] || missing="$missing, a recommendation"
	[ -z "$missing" ] && continue
	printf '%s\n' "$said" | grep -niE "$handoff" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
	echo "$file: hands a decision over without${missing#,}; write \"Decision: <the question>\", options A) and B) with what each changes, and \"Recommendation: <option>, because <reason>\""
	status=1
done
exit $status

