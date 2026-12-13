#!/usr/bin/env bash
# R10 layer rule. Prints NOTHING when the architecture holds.
#   package:http              -> only in core/api and *_repository.dart
#   package:flutter/material  -> never in a model, a repository, a notifier or core/api
#   fromEnvironment           -> only in core/env.dart (R41)
#   catch (e) {} / print(     -> nowhere in lib/ (R6, R38)
cd "$(dirname "$0")/.." || exit 1

grep -rl "package:http" lib/ | grep -v -e core/api/ -e _repository.dart
grep -rl "package:flutter/material" lib/ | grep -e /models/ -e _repository.dart -e /state/ -e core/api/
grep -rl "fromEnvironment" lib/ | grep -v core/env.dart
grep -rn -E "catch \(e\) *\{ *\}|catch \(_\) *\{ *\}" lib/
grep -rn -E "(^|[^a-zA-Z_.])print\(" lib/

exit 0
