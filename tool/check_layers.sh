#!/usr/bin/env bash
# Prints the files that break a rule. Prints nothing (exit 0) when all hold.

cd "$(dirname "$0")/.." || exit 2
status=0
report() { [ -n "$1" ] && { echo "$1"; status=1; }; }

# 1. Only core/api and *_repository.dart talk HTTP.
report "$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart)"

# 2. Models, repositories and core/api never import Material.
report "$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api)"

# 3. Build-time configuration is read in one place only.
report "$(grep -rl "fromEnvironment" lib/ | grep -v core/env.dart)"

# 4. Only main.dart names the Http repositories.
report "$(grep -rln "Http[A-Za-z]*Repository(" lib/ | grep -v -e main.dart -e 'http_[a-z_]*_repository.dart')"

# 5. No swallowed errors.
report "$(grep -rn "catch (e) {}" lib/)"

[ $status -eq 0 ] && echo "OK: all 5 layer rules hold."
exit $status
