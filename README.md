# Hermes Usage Monitor

A tiny macOS menu bar app that shows recent Hermes / ChatGPT usage from `hermes insights --days 7`.

It is designed for people who use [Hermes Agent](https://hermes-agent.nousresearch.com/) with ChatGPT/OpenAI-backed models and want a quick glance at recent usage without opening a terminal.

## Features

- Runs as a menu bar app, not a Dock app
- Shows a compact token count in the menu bar
- Refreshes automatically every 5 minutes
- Provides a “Refresh Now” menu action
- Shows recent 7-day usage from Hermes Insights:
  - Total tokens
  - Sessions
  - Messages
  - Platforms
  - Last refresh time
- Builds with the macOS Swift compiler; no Xcode project required

## Requirements

- macOS 13+
- Apple Command Line Tools / Swift compiler (`swiftc`)
- Hermes Agent installed and configured
- `hermes` available at one of:
  - `~/.local/bin/hermes`
  - `/opt/homebrew/bin/hermes`
  - `/usr/local/bin/hermes`
  - `/usr/bin/hermes`

Check your setup with:

```bash
swiftc --version
hermes insights --days 7
```

## Install and run

```bash
git clone https://github.com/colemccaulley/hermes-usage-monitor.git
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

Or use Make:

```bash
make build
```

To build somewhere else:

```bash
APP_DIR="$PWD/Hermes Usage Monitor.app" ./scripts/build.sh
```

## Run

```bash
./scripts/run.sh
```

Or:

```bash
make run
```

## Start at login

Open:

System Settings → General → Login Items → Open at Login

Then add:

```text
~/Applications/Hermes Usage Monitor.app
```

## What it monitors

This app monitors usage recorded by Hermes Insights. It does not monitor your entire OpenAI/ChatGPT account usage dashboard.

It is useful for tracking Hermes sessions that use ChatGPT/OpenAI-backed models across CLI, Telegram, and other Hermes platforms.

## How it works

The app runs:

```bash
hermes insights --days 7
```

Then parses the output and renders a compact summary in the macOS menu bar.

## Troubleshooting

If the menu bar shows a warning icon:

1. Confirm Hermes is installed:

   ```bash
   which hermes
   ```

2. Confirm Hermes Insights works:

   ```bash
   hermes insights --days 7
   ```

3. Rebuild and relaunch:

   ```bash
   ./scripts/run.sh
   ```

## License

MIT
