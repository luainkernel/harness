#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Sourced by leak-guard.sh and secret-output.sh: what each of them reads as a credential, by patterns that both
# grep -E and jq take.

# a token of GitHub, AWS, Anthropic or Slack
token_shapes='gh[pousr]_[A-Za-z0-9]{16,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[A-Z0-9]{12,}|sk-ant-[A-Za-z0-9_-]{16,}|(xox[abepr]|xapp|xwfp)-[A-Za-z0-9-]{10,}'
# the whole user part of a URL that is a credential with no password: a token, or a run longer than a user name
url_token="($token_shapes|[A-Za-z0-9_-]{33,})"

