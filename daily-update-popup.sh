#!/bin/zsh
# Weekday 10:00 launcher for ~/.local/bin/daily-update: builds the update, then shows a
# dialog that stays until you press a button (no timeout). Run by
# ~/Library/LaunchAgents/com.dailyupdate.plist.

export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"
[[ -f "$HOME/.zshrc" ]] && source "$HOME/.zshrc" >/dev/null 2>&1

STATE="$HOME/.local/state/daily-update"
LOG="$HOME/Library/Logs/daily-update/$(date +%Y-%m-%d).log"
mkdir -p "$STATE" "$(dirname "$LOG")"

(( $(date +%u) > 5 )) && exit 0

OUT="$STATE/latest.txt"
if ! daily-update --no-copy > "$OUT" 2>> "$LOG"; then
  osascript -e 'display notification "daily-update failed, see ~/Library/Logs/daily-update" with title "Daily update" sound name "Basso"'
  exit 1
fi
if [[ ! -s "$OUT" ]]; then
  osascript -e 'display notification "Nothing to report in this window." with title "Daily update"'
  exit 0
fi

# Readable dialog text: drop the link URLs. The clipboard gets the full markdown.
PREVIEW="$(sed -E 's/\[([^]]+)\]\([^)]+\)/\1/g' "$OUT")"

BUTTON="$(osascript - "Paste this into today's reminder thread (wait for the reminder bot to post).

$PREVIEW" <<'APPLESCRIPT'
on run argv
  with timeout of 86400 seconds
    tell application "System Events"
      activate
      set r to display dialog (item 1 of argv) with title "Daily update ready" buttons {"Later", "Copy only", "Copy and open Slack"} default button "Copy and open Slack"
      return button returned of r
    end tell
  end timeout
end run
APPLESCRIPT
)"

case "$BUTTON" in
  "Copy only"|"Copy and open Slack")
    pbcopy < "$OUT"
    [[ "$BUTTON" == "Copy and open Slack" ]] && open -a Slack
    ;;
esac
echo "$(date -Iseconds) button: ${BUTTON:-none}" >> "$LOG"
