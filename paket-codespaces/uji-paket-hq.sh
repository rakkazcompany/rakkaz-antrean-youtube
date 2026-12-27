#!/usr/bin/env bash
# Uji paket HQ: ./uji-paket-hq.sh [--wajib-semua]
# Port lain: HERMES_URL=http://127.0.0.1:18080 N8N_URL=... OPENCLAW_URL=...
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.bun/bin:$PATH"
exec python3 uji-paket-hq.py "$@"
