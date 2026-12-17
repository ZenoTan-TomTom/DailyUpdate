# DailyUpdate

Builds your daily meeting update from your own Jira and GitHub activity. No AI, no Slack access:
it prints the update, copies it to the clipboard, and you paste it into the reminder thread.

Optionally, a macOS job shows a pop-up every workday at 10:00 that stays on screen until you press a button.

## What it does

- Window: from 10:00 on the previous workday (Friday on Mondays) until now.
- Finds your PRs with activity in that window (`gh`, in the GitHub org you configure) and your Jira tickets
  (assigned to you and updated, or transitioned by you).
- Drops tickets whose only activity in the window was by someone else.
- Groups by **Features / Bugs / Tests / Other**, orders by status
  (In progress, In review, Merged, Closed, Handed back), and compresses three or more tickets you
  moved but do not own into one "Triage duty" line.
- Writes each line as `    • **Status** · [KEY](url) — summary ([#PR](url))`, using real non-breaking
  spaces and a `•` so Slack keeps the indent.

![The 10:00 pop-up](docs/popup.png)

## Requirements

- macOS, `python3` (the system one is fine), the GitHub CLI `gh` logged in (`gh auth status`).
- Jira credentials in your environment, for example in `~/.zshrc`:

  ```sh
  export JIRA_USER_EMAIL=you@example.com
  export JIRA_API_TOKEN=...          # create one at https://id.atlassian.com/manage-profile/security/api-tokens
  export JIRA_BASE_URL=https://<your-site>.atlassian.net
  export DAILY_UPDATE_GH_ORG=<your-github-org>   # PRs are searched in this org
  ```

  Never commit these. The pop-up job sources `~/.zshrc` to read them.

## Use

```sh
./daily-update                      # print + copy
./daily-update --no-copy            # print only
./daily-update --since "2026-12-16 10:20"
./daily-update --debug              # why each ticket/PR was kept or dropped
```

## Weekday 10:00 pop-up (optional)

```sh
./install.sh        # installs to ~/.local/bin and loads a LaunchAgent (com.dailyupdate)
./uninstall.sh
```

At 10:00 on weekdays a dialog shows the update with **Copy and open Slack**, **Copy only** and
**Later**. It has no timeout, so it stays until you answer. The latest text is also kept in
`~/.local/state/daily-update/latest.txt`, and logs are in `~/Library/Logs/daily-update/`.
Test it any time with `launchctl kickstart gui/$(id -u)/com.dailyupdate`.

## Limits

- Descriptions are the Jira summary with noise prefixes (`Flaky test:`, `[...]`) removed and long
  identifiers put in backticks. They are not rewritten, so skim them.
- Blocked, absence, meetings and duty context are not visible to a script: add them by hand.
- A Closed ticket with a non-trivial resolution gets a `[Resolution]` tag; turn it into a short reason.
- The fixed window re-lists anything you did between 10:00 yesterday and your last post. Delete those lines.
- launchd does not catch up on missed runs: if the Mac is asleep at 10:00 there is no pop-up that day.
- The job sets `LANG=en_US.UTF-8`; without it `pbcopy` mangles the special characters.
- Posting is manual on purpose: it needs a Slack token this script does not have.
