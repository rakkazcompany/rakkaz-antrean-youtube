#!/usr/bin/env bash
# Hentikan hanya proses paket ini (pid file + container rakkaz-n8n).
# Tidak memakai pkill lebar, tidak menyentuh layanan lain.
set -u
cd "$(dirname "$0")"
for nama in hermes n8n openclaw; do
  if [ -f ".run/$nama.pid" ]; then
    pid="$(cat ".run/$nama.pid")"
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" && echo "$nama (pid $pid) dihentikan"
    else
      echo "$nama pid $pid sudah mati"
    fi
    rm -f ".run/$nama.pid"
  fi
done
if command -v docker >/dev/null 2>&1 && docker ps -q --filter name=rakkaz-n8n 2>/dev/null | grep -q .; then
  docker stop rakkaz-n8n >/dev/null && echo "container rakkaz-n8n dihentikan"
fi
echo "Selesai. Jangan lupa Stop codespace-nya supaya kuota jam-inti tidak jalan terus."
