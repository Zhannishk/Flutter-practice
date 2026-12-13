#!/usr/bin/env bash
# Layer rule. Prints NOTHING when the architecture holds.
#   package:http              -> only in core/api and *_repository.dart
#   package:flutter/material  -> never in a model, a repository or core/api
cd "$(dirname "$0")/.." || exit 1

grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api

exit 0
