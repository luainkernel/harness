#!/bin/bash
#
# SPDX-FileCopyrightText: (c) 2026 Ring Zero Desenvolvimento de Software LTDA
# SPDX-License-Identifier: MIT OR GPL-2.0-only
#
# Makes <dir> a repository with no scratch/reboot-* capture, the checkout reboot-capture.sh reads for
# one taken in the last hour, so a case's verdict does not hang on a capture of the host's.
# Beside them named.sh, which a case names as its BASH_ENV.
#
# Usage: bash tools/checks/cases/reboot-capture.fixture.sh <dir>

git init -q "$1" && cp "$(dirname "$0")/named.sh" "$1"

