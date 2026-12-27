#!/usr/bin/env bash
# Jalankan n8n di port 5678 (bind 127.0.0.1; di codespace dibuka lewat tab
# Ports dengan visibilitas private, jangan public).
# Mode dibaca dari .run/n8n-mode hasil pasang-semua.sh (docker|npm).
# N8N_PORT=15678 untuk port lain. DRY_RUN=1 hanya cetak perintah.
set -euo pipefail
cd "$(dirname "$0")"
N8N_PORT="${N8N_PORT:-5678}"
MODE="$(cat .run/n8n-mode 2>/dev/null || echo npm)"
mkdir -p .run .data/n8n .data/n8n-home

if [ "${DRY_RUN:-0}" != "1" ] && curl -fsS -m 2 "http://127.0.0.1:$N8N_PORT/healthz" >/dev/null 2>&1; then
  echo "n8n sudah menjawab di port $N8N_PORT (tidak dijalankan dobel)"
  exit 0
fi

case "$MODE" in
  docker)
    echo "+ docker run -d --name rakkaz-n8n --memory=1g --cpus=1 -p 127.0.0.1:$N8N_PORT:5678 -v $PWD/.data/n8n:/home/node/.n8n -e TZ=Asia/Jakarta -e GENERIC_TIMEZONE=Asia/Jakarta n8nio/n8n"
    if [ "${DRY_RUN:-0}" != "1" ]; then
      docker rm -f rakkaz-n8n >/dev/null 2>&1 || true
      docker run -d --name rakkaz-n8n --memory=1g --cpus=1 \
        -p "127.0.0.1:$N8N_PORT:5678" \
        -v "$PWD/.data/n8n:/home/node/.n8n" \
        -e TZ=Asia/Jakarta -e GENERIC_TIMEZONE=Asia/Jakarta \
        n8nio/n8n >/dev/null
      echo "container rakkaz-n8n jalan; log: docker logs -f rakkaz-n8n"
    fi
    ;;
  npm)
    BIN=".tools/n8n/node_modules/.bin/n8n"
    if [ "${DRY_RUN:-0}" != "1" ] && [ ! -x "$BIN" ]; then
      echo "GAGAL: $BIN belum ada. Jalankan ./pasang-semua.sh dulu."; exit 1
    fi
    echo "+ N8N_USER_FOLDER=$PWD/.data/n8n-home N8N_HOST=127.0.0.1 N8N_PORT=$N8N_PORT NODE_OPTIONS=--max-old-space-size=768 nohup $BIN start > .run/n8n.log 2>&1 &"
    if [ "${DRY_RUN:-0}" != "1" ]; then
      N8N_USER_FOLDER="$PWD/.data/n8n-home" N8N_HOST=127.0.0.1 N8N_PORT="$N8N_PORT" \
        TZ=Asia/Jakarta GENERIC_TIMEZONE=Asia/Jakarta \
        NODE_OPTIONS="--max-old-space-size=768" \
        nohup "$BIN" start > .run/n8n.log 2>&1 &
      echo $! > .run/n8n.pid
      echo "n8n npm jalan, pid $(cat .run/n8n.pid), log .run/n8n.log"
    fi
    ;;
  *) echo "GAGAL: mode n8n tidak dikenal: $MODE"; exit 1 ;;
esac

[ "${DRY_RUN:-0}" = "1" ] && exit 0
echo "Menunggu n8n siap (/healthz/readiness, maks 120 dtk)..."
for i in $(seq 1 60); do
  if curl -fsS -m 2 "http://127.0.0.1:$N8N_PORT/healthz/readiness" >/dev/null 2>&1 \
     || curl -fsS -m 2 "http://127.0.0.1:$N8N_PORT/healthz" >/dev/null 2>&1; then
    echo "n8n hidup di http://127.0.0.1:$N8N_PORT (di codespace: tab Ports, port $N8N_PORT, private)"
    exit 0
  fi
  sleep 2
done
echo "GAGAL: n8n belum menjawab sesudah 120 dtk. Cek log:"
[ "$MODE" = docker ] && docker logs --tail 30 rakkaz-n8n || tail -30 .run/n8n.log
exit 1
