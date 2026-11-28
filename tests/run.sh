#!/bin/zsh
# Runs memwatch's tests. They read memory but never show an alert or quit an app.
set -eu
cd "${0:A:h}/.."
MEMWATCH_DIR="$(mktemp -d)"
typeset -x MEMWATCH_DIR
trap 'rm -rf "$MEMWATCH_DIR"' EXIT
fail=0
pass() { print "ok   $1" }
bad()  { print "FAIL $1"; fail=1 }

for f in bin/memwatch install.sh uninstall.sh tests/run.sh; do
  zsh -n "$f" && pass "syntax: $f" || bad "syntax: $f"
done

out=$(zsh bin/memwatch status)
[[ "$out" == *"compressor:"* && "$out" == *"alert at"* ]] && pass "status prints a reading" || bad "status prints a reading"

# 650000 pages is the lowest system-wide crash in the fixtures. The per-process-limit file doesn't count.
page=$(sysctl -n hw.pagesize)
lowest=$(( 650000 * page / 1048576 ))
out=$(zsh bin/memwatch calibrate --apply tests/fixtures)
[[ "$out" == *"Found 2 crashes"* ]] && pass "calibrate counts only system-wide crashes" || bad "calibrate counts only system-wide crashes: $out"
grep -q "^ALERT_COMPRESSOR_MB=$(( lowest - 1024 ))$" "$MEMWATCH_DIR/config" \
  && pass "calibrate saves 1 GB below the lowest crash" || bad "calibrate saves 1 GB below the lowest crash"

# With a very high line, check records a reading and shows no alert.
print "ALERT_COMPRESSOR_MB=99999999" > "$MEMWATCH_DIR/config"
zsh bin/memwatch check
[[ $(wc -l < "$MEMWATCH_DIR/readings.csv") -eq 1 ]] && pass "check records one reading" || bad "check records one reading"
[[ ! -f "$MEMWATCH_DIR/last_alert" ]] && pass "check stays quiet below the line" || bad "check stays quiet below the line"

zsh bin/memwatch nope 2>/dev/null && bad "unknown command fails" || pass "unknown command fails"
exit $fail
