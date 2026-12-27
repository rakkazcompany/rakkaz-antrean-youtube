#!/usr/bin/env bash
# Jalankan Hermes ringan (bot python) di latar, port 8080.
# PORT=18080 ./jalankan-hermes.sh untuk port lain. DRY_RUN=1 hanya cetak.
set -euo pipefail
cd "$(dirname "$0")"
PORT="${PORT:-8080}"
mkdir -p .run hermes-ringan/outbox-hq
if [ "${DRY_RUN:-0}" = "1" ]; then
  echo "+ PORT=$PORT BIND=127.0.0.1 nohup python3 hermes-ringan/bot-hermes.py > .run/hermes.log 2>&1 &"
  exit 0
fi
if curl -fsS -m 2 "http://127.0.0.1:$PORT/sehat" >/dev/null 2>&1; then
  echo "Hermes ringan sudah hidup di port $PORT"
  exit 0
fi
PORT="$PORT" BIND=127.0.0.1 nohup python3 hermes-ringan/bot-hermes.py > .run/hermes.log 2>&1 &
echo $! > .run/hermes.pid
for i in $(seq 1 20); do
  if curl -fsS -m 2 "http://127.0.0.1:$PORT/sehat"; then echo; echo "Hermes ringan hidup, pid $(cat .run/hermes.pid), log .run/hermes.log"; exit 0; fi
  sleep 0.5
done
echo "GAGAL: Hermes ringan tidak menjawab di port $PORT; isi log:"; tail -20 .run/hermes.log; exit 1
