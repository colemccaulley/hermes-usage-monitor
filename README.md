# Hermes Usage Monitor

A tiny macOS menu bar app that shows recent Hermes / ChatGPT usage from `hermes insights --days 7`.

It displays a compact token count in the menu bar and a menu with:

- Total tokens
- Sessions
- Messages
- Platforms
- Last refresh time
- Refresh Now
- Quit

## Requirements

- macOS 13+
- Apple Command Line Tools / Swift compiler (`swiftc`)
- Hermes Agent installed and configured
- `hermes` available at one of:
  - `~/.local/bin/hermes`
  - `/opt/homebrew/bin/hermes`
  - `/usr/local/bin/hermes`

## Install and run

```bash
git clone https://github.com/YOUR_GITHUB_USERNAME/hermes-usage-monitor.git
cd hermes-usage-monitor
./scripts/run.sh
```

The app is built to:

```text
~/Applications/Hermes Usage Monitor.app
```

Launch it later with:

```bash
open -a "$HOME/Applications/Hermes Usage Monitor.app"
```

## Build only

```bash
./scripts/build.sh
```

To build somewhere else:

```bash
APP_DIR="$PWD/Hermes Usage Monitor.app" ./scripts/build.sh
```

## Start at login

Open:

System Settings → General → Login Items → Open at Login

Then add:

```text
~/Applications/Hermes Usage Monitor.app
```

## What it monitors

This monitors usage recorded by Hermes Insights, not the entire OpenAI/ChatGPT account usage dashboard. It is useful for tracking Hermes sessions that use ChatGPT/OpenAI-backed models across CLI, Telegram, and other Hermes platforms.

## Refresh interval

The app refreshes every 5 minutes. Use “Refresh Now” in the menu for an immediate update.
