#!/bin/zsh
# Installs daily-update and a weekday 10:00 pop-up job (macOS, launchd).
set -e
cd "${0:A:h}"

BIN="$HOME/.local/bin"
PLIST="$HOME/Library/LaunchAgents/com.dailyupdate.plist"
mkdir -p "$BIN" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs/daily-update"

install -m 755 daily-update "$BIN/daily-update"
install -m 755 daily-update-popup.sh "$BIN/daily-update-popup.sh"

{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">'
  echo '<plist version="1.0"><dict>'
  echo '  <key>Label</key><string>com.dailyupdate</string>'
  echo "  <key>ProgramArguments</key><array><string>$BIN/daily-update-popup.sh</string></array>"
  echo '  <key>StartCalendarInterval</key><array>'
  for d in 1 2 3 4 5; do
    echo "    <dict><key>Weekday</key><integer>$d</integer><key>Hour</key><integer>10</integer><key>Minute</key><integer>0</integer></dict>"
  done
  echo '  </array>'
  echo "  <key>StandardOutPath</key><string>$HOME/Library/Logs/daily-update/launchd.out.log</string>"
  echo "  <key>StandardErrorPath</key><string>$HOME/Library/Logs/daily-update/launchd.err.log</string>"
  echo '</dict></plist>'
} > "$PLIST"

launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "Installed. Test now with: launchctl kickstart gui/$(id -u)/com.dailyupdate"
