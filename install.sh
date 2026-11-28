#!/bin/zsh
# Installs memwatch and starts it as a launchd agent that runs every 60 seconds.
set -eu

LABEL="local.memwatch"
DATA_DIR="$HOME/Library/Application Support/memwatch"
BIN="$DATA_DIR/memwatch"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
SRC="${0:A:h}/bin/memwatch"

# launchd agents can't read files in ~/Documents or ~/Desktop, so the script is copied out of the repo.
mkdir -p "$DATA_DIR" "$HOME/Library/Logs" "$HOME/Library/LaunchAgents"
install -m 755 "$SRC" "$BIN"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/zsh</string>
    <string>$BIN</string>
    <string>check</string>
  </array>
  <key>StartInterval</key><integer>60</integer>
  <key>RunAtLoad</key><true/>
  <key>ProcessType</key><string>Background</string>
  <key>LowPriorityIO</key><true/>
  <key>Nice</key><integer>10</integer>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/memwatch.err</string>
</dict>
</plist>
EOF

launchctl bootout "gui/$UID/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$UID" "$PLIST"

print "memwatch is installed and running.\n"
"$BIN" status
print "\nTip: add an alias so you can run it by name:"
print -r -- "  echo \"alias memwatch=\\\"'$BIN'\\\"\" >> ~/.zshrc"
