#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by the checks that read in a reply that a run is in flight, idle.sh and queue-idle.sh:
# the words a reply says it in, a pattern of grep -iE.

flight='\b(rodando|em (andamento|execução|voo|curso)|running|in (flight|progress))\b'

