#!/bin/bash
# The quality checklist from Lecture 13. Every line must pass before a commit.
set -e
cd "$(dirname "$0")"
flutter pub get
dart format .
flutter analyze
flutter test
./tool/check_layers.sh
echo "All checks passed."
