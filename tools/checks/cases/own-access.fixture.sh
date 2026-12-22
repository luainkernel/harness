#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Writes, in the empty directory <dir>, what the args case of own-access.cases reads: a=b.md, a reply that
# rests an option on a third party.
#
# Usage: bash tools/checks/cases/own-access.fixture.sh <dir>

cd "$1" || exit 1
printf 'A op\303\247\303\243o B depende do administrador das m\303\241quinas.\n' > a=b.md

