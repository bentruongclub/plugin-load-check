#!/usr/bin/env bash
# Each script's --help must print exactly its header comment block: every
# "#" line after the shebang, up to the first line that is not a comment.
# Hand-counted sed ranges broke this twice (PR #2, PR #3).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

status=0
for script in install.sh scripts/check-plugin.sh; do
  expected="$(awk 'NR == 1 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$script")"
  actual="$(bash "$script" --help)"
  code=$?
  if [[ "$code" -ne 0 ]]; then
    echo "FAIL  $script --help exited $code, want 0"
    status=1
  elif [[ "$actual" != "$expected" ]]; then
    echo "FAIL  $script --help does not match its header comment block:"
    diff <(printf '%s\n' "$expected") <(printf '%s\n' "$actual") | sed 's/^/      /'
    status=1
  else
    echo "PASS  $script --help"
  fi
done
exit "$status"
