#!/usr/bin/env bash
# Cek mesin codespace: inti, RAM, disk, alat dasar. Tidak memasang apa pun.
set -u
echo "== Mesin =="
uname -a
echo "inti CPU : $(nproc 2>/dev/null || echo '?')"
free -h 2>/dev/null | head -2 || true
df -h . | tail -1
echo "== Alat =="
for a in node npm bun python3 curl git docker ffmpeg; do
  if command -v "$a" >/dev/null 2>&1; then
    printf '%-8s %s  (%s)\n' "$a" "$("$a" --version 2>/dev/null | head -1)" "$(command -v "$a")"
  else
    printf '%-8s BELUM ADA\n' "$a"
  fi
done
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  echo "docker   : daemon hidup (n8n bisa jalan lewat container)"
else
  echo "docker   : daemon tidak hidup (n8n akan dipasang lewat npm lokal)"
fi
