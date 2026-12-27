#!/usr/bin/env bash
# Status tiga beban + sumber daya. Hanya membaca.
set -u
cd "$(dirname "$0")"
./cek-mesin.sh
echo "== Layanan =="
printf 'hermes-ringan : '; curl -fsS -m 2 http://127.0.0.1:8080/sehat 2>/dev/null || echo "tidak menjawab (8080)"
printf 'n8n           : '; curl -fsS -m 2 http://127.0.0.1:5678/healthz 2>/dev/null || echo "tidak menjawab (5678)"
printf 'openclaw      : HTTP '; curl -s -o /dev/null -w '%{http_code}\n' -m 2 http://127.0.0.1:18789/ || echo 000
echo "== Proses paket ini =="
for nama in hermes n8n openclaw; do
  if [ -f ".run/$nama.pid" ]; then
    pid="$(cat ".run/$nama.pid")"
    if kill -0 "$pid" 2>/dev/null; then
      ps -o pid,rss,etime,cmd -p "$pid" | tail -1
    else
      echo "$nama pid $pid sudah mati"
    fi
  fi
done
command -v docker >/dev/null 2>&1 && docker ps --filter name=rakkaz-n8n --format 'docker {{.Names}} {{.Status}} {{.Ports}}' 2>/dev/null
du -sh .data .tools 2>/dev/null || true
