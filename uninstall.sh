#!/bin/zsh
# Stops memwatch and removes it. Run with --purge to also delete its readings, config, and log.
set -eu

LABEL="local.memwatch"
DATA_DIR="$HOME/Library/Application Support/memwatch"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

launchctl bootout "gui/$UID/$LABEL" 2>/dev/null || true
rm -f "$PLIST" "$DATA_DIR/memwatch"

if [[ "${1:-}" == "--purge" ]]; then
  rm -rf "$DATA_DIR"
  rm -f "$HOME/Library/Logs/memwatch.log" "$HOME/Library/Logs/memwatch.err"
  print "memwatch is removed, with its data."
else
  print "memwatch is removed. Your readings and config are still in $DATA_DIR."
fi
