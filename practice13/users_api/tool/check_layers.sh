#!/usr/bin/env bash
# Layer rules. Prints offending lines; prints nothing and exits 0 when clean.
cd "$(dirname "$0")/.." || exit 1

bad=0
check() { if [ -n "$1" ]; then echo "$1"; bad=1; fi; }

# 1. package:http only in core/api and *_repository.dart
check "$(grep -rl 'package:http' lib/ | grep -v -e core/api -e _repository.dart)"

# 2. no Flutter UI (material) in models, repositories or core/api
check "$(grep -rl 'package:flutter/material' lib/ | grep -e _model.dart -e _repository.dart -e core/api)"

# 3. HttpUserRepository( only in main.dart (its own class declaration is allowed)
check "$(grep -rn 'HttpUserRepository(' lib/ | grep -v -e '^lib/main.dart' -e '^lib/features/users/user_repository.dart')"

# 4. no print() in lib/
check "$(grep -rnE '(^|[^a-zA-Z_.])print\(' lib/)"

exit $bad
