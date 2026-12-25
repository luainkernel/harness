#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# The size of a change and what it does the same as another option are no merit of it: a recommendation says
# what its option buys, as a defect it catches or a cost the other pays. A reason that over B it catches the same
# defect, with no new file or in fewer lines, says none. Their words are more than a list of phrases holds, so
# the reason over each rival is read with its ties and its sizes taken out, and refused where no word that could
# say a gain is left; a gain beside a size passes. No recommendation opens `escolho (b), é a menor mudança` or
# `(b), the smallest change`, so a line with a verb of choosing, or opening with an option's letter, is read the
# same way. A letter's line with no verb is read only for a size that praises its option, and not where it
# states a cost.
# Takes text files; prints each line that recommends an option over another for a tie or a size alone and exits
# 1. decision.sh runs it over each text it reads, and a layer whose project keeps no other rule of a decision
# runs it alone, so it reads no convention of the project. It errs to passing: a tie or a word of no gain in
# words it does not know reads as a gain.
#
# Usage: bash tools/checks/decision-size.sh <file>...

. "$(dirname "$(readlink -f "$0")")/decision-lines.sh"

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
glue+='|here|recommend|recommended|prefer|choose|pick|i|d|would|escolho|prefiro'
glue+='|recomendo|recomenda(ç|c)(ã|a)o|porque|pois|um|uma|o|os|as|de|da|das|dos|em|na|nas|nos|com|sem|por|para|pelo|pela|e|ou|mas|que|onde|ao|ele|ela|isso|esse|essa|este|esta|sobre|contra|vez|é|É|s(ã|a)o|tem|têm|dispensa|usa|leva|fica|cabe|n(ã|a)o|s(ó|o)|apenas|tamb(é|e)m|j(á|a)|nem|nenhuma?|dois|duas|tr(ê|e)s|quatro|cinco|seis|sete|oito|nove|dez|(ú|u)nic[oa]|mais|nov[oa]|outr[oa]s?|à|às|op(ç|c)(ã|a)o|mudan(ç|c)a|altera(ç|c)(ã|a)o|corre(ç|c)(ã|a)o|c(ó|o)digo'
glue+="|$cost|[a-e]|d?[0-9]+[a-e]?"
# the verbs that put an option ahead on a line no recommendation opens
picks='(recomendo|escolho|prefiro|recommend(ed)?|prefer|choose|i(.d| would)? +pick)([^[:alpha:]]|$)'
picked="(^|[^[:alpha:]])$picks"
# what such a line puts ahead, up to where its reason opens: the words that name the option are no gain of it
ahead="^(.*[^[:alpha:]])?$picks[^:,;]*([:,;]|[[:space:]](porque|pois|por +ser|because|since|for +being)[[:space:]])"
# where the reason over one more rival opens
lead='([Oo]ver|[Ss]obre) +((the|a|o) +)?((option|op(ç|c)(ã|a)o) +)?[A-E]([^A-Za-z]|$)'

status=0
for file in "$@"; do
	[ -f "$file" ] || continue
	# each rival's reason apart, the first with what stands before it, its words between spaces; a span
	# quoted is here a word, what the option adds or catches as often as not. An option's line, the line of
	# a merit and a line that opens with a verb of choosing open a paragraph here too
	gainless=$(sed -E 's/"[^"]*"/ quoted /g; s/`[^`]*`/ quoted /g' "$file" |
		paragraphs_of "$option|$reach|^[[:space:]>*-]*(\*\*)?(i(.d| would)? +)?$picks" "$picked" |
		while IFS= read -r paragraph; do
			text=${paragraph#*:} bare="" # an option's own line: no recommendation and no verb
			grep -qiE "$recommendation|$picked" <<< "$text" || bare=1
			[ -z "$bare" ] || ! grep -qiwE "$cost" <<< "$text" || continue
			sed -E "s/\b$lead/\n&/2g" <<< "$paragraph" | sed -E "s/$ahead/ /I" | sed -E 's/[[:space:][:punct:]]+/  /g; s/.*/ & /' |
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
done
exit $status

