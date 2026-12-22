#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# What the work runs on, a host, a lab or a service, is done with the access the session holds, as far
# as it reaches (.agents/rules/design.md, *What the session's access reaches*): a session recommended
# that the administrator of the test machines revert them through the hypervisor, rejected the other
# option for depending on that third party's "interface and credential that we do not know today", filed
# the ask as an issue of its own repository that names no one, reported it as made, and held root on
# those machines all along; the maintainer: "Erro grosseiro" (luainkernel/harness#618). Takes text
# files, a reply, a decisions-items.txt, a review, a comment, a pull request or issue body, its
# fenced blocks, quoted phrases and code spans left out; names each paragraph that plans on a third
# party, an ask of one or a dependence on one, a rejection "because it depends on a third party"
# included, in a text that names no access that failed, and each paragraph that asks one in a text that
# names no addressee, a bare @login, an address or a `Channel:` line, since an issue of ours that names
# no one is no ask; exits 1 where it names one. A heuristic: it reads the words of the tables below and
# cannot see the tool result of the turn, which the reader of the finding holds; an access the text
# names failing is taken as the result.
#
# Usage: bash tools/checks/own-access.sh <file>...

party="third[ -]part(y|ies)|administrators?|sysadmins?|vendors?|terceiros?|administrador(es)?|fornecedor(es)?"
# a software noun after a party, or a privilege after an administrator, is no person
not_person="(third[ -]part(y|ies)('s)? (librar|code|packag|modul|tool|crate|header|depend|softwar|sourc|app|plugin)|administrators?('s)? (privilege|right|permission|access|role|mode|account|credential)|vendor(s|ed)? (librar|code|packag|dir|tree|branch|header))[a-z]*"
# the verbs that plan on a party: a dependence, a wait, an ask
dependence="depend(s|ed|ing)? (on|upon)|rel(y|ies|ied|ying) on|requires?|needs?|wait(s|ed|ing)? (for|on)|ask(s|ed|ing)?|request(s|ed|ing)?|call(s|ed|ing)? on|depend(e|em|er|eu|endo|(ê|e)ncia)( d[aeo]s?)?|precisa(m)? d[aeo]s?|aguarda(m|r)?|espera(m|r)?|cabe (ao|(à|a))|pe(de|dem|dir|di|dimos|(ç|c)o|(ç|c)a)|solicit(a|am|ar|ei|e)"
# the verbs that ask one
ask="ask(s|ed|ing)?|request(s|ed|ing)?|please|pe(de|dem|dir|di|dimos|(ç|c)o|(ç|c)a)|solicit(a|am|ar|ei|e)"
# what a text that names a failed access carries: the error a call printed, or the access beside its failure
refused="permission denied|operation not permitted|access denied|acesso negado|permiss(ã|a)o negada|connection (refused|timed out)|no route to host|unauthori[sz]ed|forbidden|EACCES|EPERM|\\b40[13]\\b"
access="access|acesso|ssh|sudo|root|login|credential|credencial|token|chave|key|api"
failure="denied|negad|failed|falh|refus|recus|reject|rejeit|timed out|expired|expirou"
failed="$refused|($access)[^.;!?]{0,60}($failure)|($failure)[^.;!?]{0,40}($access)"
addressee='(^|[^[:alnum:]_@])@[[:alnum:]][[:alnum:]-]*|[[:alnum:]._-]+@[[:alnum:]-]+(\.[[:alnum:]-]+)*\.[[:alpha:]]{2,}|(^|[[:space:]*-])(channel|canal|addressee|destinat(á|a)rio):'

status=0
for file in "$@"; do
	[ -f "$file" ] || continue
	# one paragraph a line, its first line's number ahead, a list item or an option opening its own, and what is
	# said without what is quoted: a fenced block, a phrase in quotes and a code span are talked about, not said
	said=$(awk '/^[[:space:]]*```/ { fenced = !fenced; next } !fenced' < "$file" | sed -E 's/"[^"]*"//g; s/`[^`]*`//g' |
		awk '
		function flush() { if (text != "") print first ":" text; text = "" }
		/^[[:space:]]*$/ { flush(); next }
		/^[[:space:]]*([-*]|[A-Za-z0-9]+[.)])[[:space:]]/ { flush() }
		{ if (text == "") first = NR; text = text " " $0 }
		END { flush() }' | sed -E "s/($not_person)//Ig")
	plans=$(printf '%s\n' "$said" | grep -iE "($dependence)[^.;!?]{0,50}\\b($party)\\b|\\b($party)\\b('s)?[^.;!?]{0,20}\\b(depend(e|em|s)\\b)")
	asks=$(printf '%s\n' "$said" | grep -iE "\\b($ask)\\b[^.;!?]{0,50}\\b($party)\\b|\\b($party)\\b[^.;!?]{0,50}\\b(please|por favor)\\b")
	if [ -n "$plans" ] && ! grep -qiE "$failed" "$file"; then
		printf '%s\n' "$plans" | cut -c1-160 | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: plans on a third party, or rejects an option for depending on one, in a text that names no access of the session that failed; do what the session's access reaches, and name a third party only for a step a tool result of the turn shows it cannot take, with the command and what it printed; words a text only reports go in a code span on one line, which is not read"
		status=1
	fi
	if [ -n "$asks" ] && ! printf '%s\n' "$said" | grep -qiE "$addressee"; then
		printf '%s\n' "$asks" | cut -c1-160 | at="$file:" awk '{ print ENVIRON["at"] $0 }'
		echo "$file: asks a third party and names no addressee: an issue of ours that names no one is no ask, the party never reads it; name them with @login, an address or a Channel: line where they read it, or hand the maintainer the step with the channel named; words a text only reports go in a code span on one line, which is not read"
		status=1
	fi
done
exit $status

