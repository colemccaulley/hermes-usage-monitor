#!/usr/bin/env bash
set -euo pipefail

"$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/scripts/build.sh"
open -a "$HOME/Applications/Hermes Usage Monitor.app"
echo "Launched Hermes Usage Monitor from the menu bar."
