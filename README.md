# ConfigSentinel

ConfigSentinel is a lightweight Bash tool that **tracks changes in critical system configuration files** and logs any drift. It helps Linux admins and cloud engineers maintain configuration integrity across servers.

## Features
- Monitors key config paths (SSH, sudoers, systemd units, cron, apt sources, etc.)
- Detects **modified**, **new**, and **missing** files vs a known-good baseline
- Simple **baseline init/update** workflow
- Clean, timestamped logs (+ automatic log pruning)
- Cron-friendly (run as root for full coverage)

## Quick Start

```bash
# 1) Get the code
mkdir -p ~/configsentinel/{logs,state}
cd ~/configsentinel

# 2) Add paths you want to track
nano watchlist.txt   # paste your target paths (see example below)

# 3) Create and make the script executable
nano configsentinel.sh
chmod +x configsentinel.sh

# 4) Initialize baseline & run a scan
sudo ./configsentinel.sh --init
sudo ./configsentinel.sh

