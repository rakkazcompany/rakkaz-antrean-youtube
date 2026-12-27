#!/usr/bin/env bash
# Jalankan gateway OpenClaw di port 18789 (bind bawaan loopback).
# OPENCLAW_PORT=... untuk port lain. DRY_RUN=1 hanya cetak perintah.
# Catatan jujur: gateway bisa menolak jalan sebelum `openclaw onboard`
# selesai (pilihan model/token). Bila gagal, skrip ini mencetak ekor log
# dan perintah onboard-nya; jangan masukkan kredensial pribadi di onboard.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.bun/bin:$PATH"
OPENCLAW_PORT="${OPENCLAW_PORT:-18789}"
mkdir -p .run
echo "+ nohup openclaw gateway --port $OPENCLAW_PORT > .run/openclaw.log 2>&1 &"
[ "${DRY_RUN:-0}" = "1" ] && exit 0
command -v openclaw >/dev/null 2>&1 || { echo "GAGAL: openclaw belum terpasang. Jalankan ./pasang-semua.sh dulu."; exit 1; }
echo "openclaw $(openclaw --version 2>/dev/null | head -1)"
kode="$(curl -s -o /dev/null -w '%{http_code}' -m 2 "http://127.0.0.1:$OPENCLAW_PORT/" || echo 000)"
if [ "$kode" != "000" ]; then
  echo "Gateway OpenClaw sudah menjawab di port $OPENCLAW_PORT (HTTP $kode)"
  exit 0
fi
nohup openclaw gateway --port "$OPENCLAW_PORT" > .run/openclaw.log 2>&1 &
echo $! > .run/openclaw.pid
for i in $(seq 1 30); do
  kode="$(curl -s -o /dev/null -w '%{http_code}' -m 2 "http://127.0.0.1:$OPENCLAW_PORT/" || echo 000)"
  if [ "$kode" != "000" ]; then
    echo "Gateway OpenClaw hidup di http://127.0.0.1:$OPENCLAW_PORT (HTTP $kode), pid $(cat .run/openclaw.pid)"
    exit 0
  fi
  kill -0 "$(cat .run/openclaw.pid)" 2>/dev/null || break
  sleep 2
done
echo "GAGAL: gateway OpenClaw belum menjawab di port $OPENCLAW_PORT. Ekor log:"
tail -30 .run/openclaw.log || true
echo "Langkah berikutnya (interaktif di terminal codespace): openclaw onboard"
echo "Pilih setup lokal; bila pilihan model Kilo anonim tidak ada, berhenti dan lapor HQ."
exit 1
