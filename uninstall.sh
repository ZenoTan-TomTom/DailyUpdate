#!/bin/zsh
PLIST="$HOME/Library/LaunchAgents/com.dailyupdate.plist"
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null
rm -f "$PLIST" "$HOME/.local/bin/daily-update" "$HOME/.local/bin/daily-update-popup.sh"
echo "Removed."
