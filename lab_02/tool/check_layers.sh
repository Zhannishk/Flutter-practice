#!/usr/bin/env bash
# R10 / R6 / R38 checks. Prints nothing and exits 0 when the layers are clean.
set -uo pipefail
cd "$(dirname "$0")/.."

status=0

# Only core/api/* and *_repository.dart may import package:http.
offenders=$(grep -rl "package:http" lib/ | grep -Ev '^lib/core/api/|_repository\.dart$' || true)
if [ -n "$offenders" ]; then echo "$offenders"; status=1; fi

# No silent catch-alls anywhere in lib/ (R6).
silent=$(grep -rnE "catch \(e\) *\{ *\}" lib/ || true)
if [ -n "$silent" ]; then echo "$silent"; status=1; fi

# No print() in lib/ (R38).
prints=$(grep -rnE "(^|[^a-zA-Z_])print\(" lib/ || true)
if [ -n "$prints" ]; then echo "$prints"; status=1; fi

exit $status
