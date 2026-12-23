#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# A decision handed to the maintainer is one he takes in one read: what is to be decided, the
# options, and the recommendation with its reason. "Its rewording is the maintainer's" named who
# decides and not what, on #1205, and the maintainer had to ask what his decision was. A
# recommendation's reason is what the option buys: keeping an API is a cost the other options pay,
# and #1965 recommended a positional read of a struct value because the array was "the existing
# contract", where a read by name holds when a field moves and one test used the array.
# The reason is what the option buys over the one it beats, named by its letter: D19 on #2202
# recommended one function under two names for keeping the names an Update had settled, and the
# maintainer had to ask what that bought over the other option.
# The merit is asked of every decision on every path that runs this, a reply, a decisions file, a body, a
# review or a comment: the maintainer asked "o merito eh soh nao mudar o cli?" of a recommendation that
# documented a limit because over B it "adds nothing to the root for two sequences nothing in the tree
# runs", and then "deveria ter um hook para questionar o merito sempre" (luainkernel/harness#626). What an
# option leaves undone and a path nothing uses hold for every option, so they buy none.
# A tie and a size buy none either: a recommendation whose reason was that over B it "pega o mesmo defeito"
# with no new file, in 26 lines, passed, and the maintainer asked whether a new file was all the merit
# (luainkernel/harness#719). Their words are more than a list of phrases holds, so the reason over each
# rival is read with its ties and its sizes taken out, and refused where no word that could say a gain is
# left; a gain beside a size passes. No recommendation opens "escolho (b), é a menor mudança" or "(b), the
# smallest change", so a line with a verb of choosing, or opening with an option's letter, is read the same
# way (luainkernel/harness#801). A letter's line with no verb is read only for a size that praises its option,
# and not where it states a cost.
# The incidence and the users are asked of every decision whatever its words, since no line of it shows
# them: a line above its recommendation, which opens with the mark 🔎, says what
# reaching the defect takes and whether a run reproduced it or only a reading found it, and who uses the
# path, in the tree and in the known consumers (luainkernel/harness#626).
# The same line opens with the decision's kind and a colon, since a word further along mentions it and
# declares none: a clause documents a limit nobody reaches, and is no fix of a defect somebody reaches,
# which the check could not tell apart, so a recommendation to document a defect a script run twice
# reaches passed (luainkernel/harness#748). One whose kind is defect is refused where its recommended
# option only documents it: it opens with the act of documenting and joins no other act to it. A defect
# of a page or of a doc block, which writing it fixes, is of the kind text.
# Takes text files, a review body, a comment, a pull request or issue body or a reply; when one
# hands a decision over without the three, brings one without the ID its answer names, recommends one
# without that ID and its letter, brings two without their table, recommends an option for keeping
# an API, for what it leaves undone, a path nothing uses or only a tie or a size, recommends one without
# naming each other option it beats, or brings one without the line that answers its merit, prints the lines
# that do, names a decision whose 🔎 line opens with no kind or whose recommendation only documents a
# defect, and exits 1; silent in a project that replaces the decision
# convention (project.sh), whose decisions CONVENTIONS.md does not shape.
# Where DECISION_TRANSCRIPT names the transcript of the session, as the hooks that run this and
# tools/decisions-render.sh set it, a decision passes only once a reader with none of the session's history
# failed to refute its item as it stands, the item of its ID in DECISION_ITEMS, default the
# decisions-items.txt of the session's directory (decision-read.sh, luainkernel/harness#730).
#
# Usage: bash tools/checks/decision.sh <file>...

. "$(dirname "$(readlink -f "$0")")/project.sh"
project_keeps decision || exit 0

handoff='decis(a|ã)o (e |é )?(sua|dele|do maintainer)|fica (para|com) (voc(e|ê)|o maintainer)|a decis(a|ã)o fica (para|com) ele|voc(e|ê) decide|a escolha (e|é) (sua|dele)|cabe a (voc(e|ê)|ele)|levo (isso |isto )?(a|para) (voc(e|ê)|ele)|aguardo (a )?(sua )?decis|maintainer.s (call|decision)|is the maintainer.s|left to the maintainer|up to the maintainer|for the maintainer to (decide|choose|pick)|(your|his) (call|decision)[.,;:]|bring (it|this) (back )?to the maintainer'
row='^\|[[:space:]]*(\*\*)?D[0-9]+'
question="o que decidir|a decidir:|decis(a|ã)o( D[0-9]+)?:|to decide:|decision( D[0-9]+)?:|$row"
option='^[[:space:]>*-]*(\*\*)?(\(?[a-e]\)|op(c|ç)(a|ã)o [a-e1-9]|option [a-e1-9])'
recommendation="^[[:space:]>*-]*(\*\*)?((recommendation|recomenda(ç|c)(ã|a)o)(\*\*)?:|recomendo([^[:alpha:]]|$))"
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
# a tie and a size, and the words left around them that say no gain
tie='(buys?|catch(es)?|covers?|finds?|fix(es)?|does|is|are) +(exactly +)?the +same( +([0-9]+|one|two|three|four|five))?( +(defect|bug|case|failure|error|problem|thing)s?)?( +(that +)?the +issue +(describes|reports|names))?|(compram?|pegam?|cobrem?|acham?|consertam?|corrigem?|resolvem?|faz(em)?|é|são) +(o|a|os|as) +mesm[oa]s?( +([0-9]+|dois|duas|três|quatro|cinco))?( +(defeito|bug|caso|falha|erro|problema|coisa)s?)?( +que +a +issue +(descreve|relata|nomeia))?'
# the need every option meets, and the contract and the tests every option can keep, tie them too
tie+='|(meets?|answers?) +the +need|(atende|resolve|cobre) +(à|a) +necessidade'
tie+='|(mant(é|e)m|preserva|conserva) +(o|a|os|as)( +(dois|duas))? +(contratos?|apis?)|keeps? +(the|both)( +(the|two))? +(contracts?|apis?)'
tie+='|((the +tests|os +testes) +(stay|ficam|continuam)|(leaves?|keeps?|deixa|mant(é|e)m) +(the +tests|os +testes))( +(unchanged|as +they +are|iguais|como +est(ã|a)o))?'
# the sizes that praise an option, one line with the file it lands in, and the counts that only state one
praise='smallest|smaller|shortest|shorter|minimal|least|fewest|fewer|less|half|menor(es)?|m(í|i)nim[oa]s?|menos|curt[oa]s?|metade'
praise+='|(one|uma) +(single +)?(lines?|linhas?)( +(s(ó|o)|only))?( +(in|no|na|em) +((the|o|a) +)?(makefile|kbuild|quoted))?'
size="$praise|size|((second|segundo) +)?(lines?|loc|files?|scripts?|functions?|commits?|calls?|linhas?|arquivos?|fun(ç|c)(ã|a)o|fun(ç|c)(õ|o)es|chamadas?)|tamanho|dobro"
# a size beside one of these on an option's own line is its cost, which puts it ahead of nothing
cost='costs?|needs?|requires?|takes?|adds?|custa|precisa|exige|pede'
glue='recommendation|because|since|the|an|it|its|s|this|that|which|what|where|of|in|on|at|to|for|with|without|by|from|than|as|against|versus|vs|over|and|or|but|is|are|be|has|have|does|do|comes?|fits?|uses?|no|not|only|just|also|too|single|one|two|three|four|five|six|seven|eight|nine|ten|twice|more|others?|another|extra|new|both|options?|change|diff|patch|fix|shape|code'
glue+='|recommend|prefer|choose|pick|i|d|would|escolho|prefiro'
glue+='|recomendo|recomenda(ç|c)(ã|a)o|porque|pois|um|uma|o|os|as|de|da|das|dos|em|na|nas|nos|com|sem|por|para|pelo|pela|e|ou|mas|que|onde|ao|ele|ela|isso|esse|essa|este|esta|sobre|contra|vez|é|É|s(ã|a)o|tem|têm|dispensa|usa|leva|fica|cabe|n(ã|a)o|s(ó|o)|apenas|tamb(é|e)m|j(á|a)|nem|nenhuma?|dois|duas|tr(ê|e)s|quatro|cinco|seis|sete|oito|nove|dez|(ú|u)nic[oa]|mais|nov[oa]|outr[oa]s?|à|às|op(ç|c)(ã|a)o|mudan(ç|c)a|altera(ç|c)(ã|a)o|corre(ç|c)(ã|a)o|c(ó|o)digo'
glue+="|$cost|[a-e]|d?[0-9]+[a-e]?"
# the verbs that put an option ahead on a line no recommendation opens
picks='(recomendo|escolho|prefiro|recommend|prefer|choose|i(.d| would)? +pick)([^[:alpha:]]|$)'
picked="(^|[^[:alpha:]])$picks"
# where the reason over one more rival opens
lead='([Oo]ver|[Ss]obre) +((the|a|o) +)?((option|op(ç|c)(ã|a)o) +)?[A-E]([^A-Za-z]|$)'
# the mark that opens the line of the merit, and a row a question it answers, `question=what says it`
reach='^[[:space:]>*-]*🔎'
# the decision's kind, the word right after the mark with its colon, in English and in Portuguese
declared="$reach[[:space:]]*(\*\*)?"
kind="$declared(defect|defeito|limit|limite|need|necessidade|process|processo|text|texto)(\*\*)?:"
defect="$declared(defect|defeito)(\*\*)?:"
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

# the letter a recommendation, its paragraph, recommends
chosen_of() {
	sed -E 's/^[0-9]+:[^[:alpha:]]*[Rr]ecomm?end[^ ]*//; s/\bD[0-9]+ ?([A-E]([^A-Za-z]|$))/\1/' <<< "$1" |
		grep -oE '(^|[^A-Za-z])[A-E]([^A-Za-z]|$)' | head -1 | tr -cd 'A-E'
}

# the text of the option of a letter among the lines read, to the next option, the line of a merit or the
# end of its paragraph, an indented one after a blank line its own
option_of() {
	re="$option" at="$reach" want="$1" awk '
		tolower($0) ~ ENVIRON["re"] || $0 ~ ENVIRON["at"] {
			on = blank = 0
			s = $0
			sub(/^[[:space:]>*-]*\(?/, "", s)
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
	# each rival's reason apart, the first with what stands before it, its words between spaces; a span
	# quoted is here a word, what the option adds or catches as often as not. An option's line, the line of
	# a merit and a line that opens with a verb of choosing open a paragraph here too
	gainless=$(sed -E 's/"[^"]*"/ quoted /g; s/`[^`]*`/ quoted /g' "$file" |
		paragraphs_of "$option|$reach|^[[:space:]>*-]*(\*\*)?(i(.d| would)? +)?$picks" "$picked" |
		while IFS= read -r paragraph; do
			text=${paragraph#*:} bare="" # an option's own line: no recommendation and no verb
			grep -qiE "$recommendation|$picked" <<< "$text" || bare=1
			[ -z "$bare" ] || ! grep -qiwE "$cost" <<< "$text" || continue
			sed -E "s/\b$lead/\n&/2g" <<< "$paragraph" | sed -E 's/[[:space:][:punct:]]+/  /g; s/.*/ & /' |
				while IFS= read -r words; do
					left=$(sed -E "s/ ($tie|$size) / /gI" <<< "$words")
					[ "$left" != "$words" ] && ! tr -s ' ' '\n' <<< "$left" | grep -qvixE "($glue)?" || continue
					# a tie or a count on an option's own line describes it, and puts it ahead of nothing
					[ -z "$bare" ] || grep -qiE " ($praise) " <<< "$words" || continue
					cut -c1-160 <<< "$paragraph"
					break
				done
		done)
	if [ -n "$gainless" ]; then
		printf '%s\n' "$gainless" | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: the recommendation says of its option over another only a tie or a size; say what its option buys over the other beside its size, a defect it catches or a cost the other pays"
		status=1
	fi
	# a recommendation says what its option buys over each other option offered above it, named by its letter
	unnamed=$(printf '%s\n' "$paragraphs" | { previous=0; while IFS= read -r paragraph; do
			from=$previous previous=${paragraph%%:*}
			chosen=$(chosen_of "$paragraph")
			[ -n "$chosen" ] || continue
			# the options lettered since the recommendation before, each one it beats; where none, any other
			offered=$(printf '%s\n' "$said" | sed -n "$((from + 1)),$((previous - 1))p" | grep -iE "$option" |
				sed -nE 's/^[[:space:]>*-]*(\*\*)?\(?([a-eA-E])\).*/\2/p' | tr 'a-e' 'A-E' | tr -d "$chosen\n")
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
			# the answer is the ID with the letter, D3 B, so a recommendation carries both
			bare=$(printf '%s\n' "$said" | grep -niE "$recommendation" | grep -vE '\bD[0-9]+ ?[A-E]([^A-Za-z]|$)')
			if [ -n "$bare" ]; then
				printf '%s\n' "$bare" | cut -c1-160 | at="$file:" awk '{ print ENVIRON["at"] $0 }'
				echo "$file: the recommendation names no decision; open it with the ID and the letter, \"Recommendation: D3 B, because over A it ...\""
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
			[ -z "$ids" ] || unread=$(bash "$(dirname "$(readlink -f "$0")")/decision-read.sh" \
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

