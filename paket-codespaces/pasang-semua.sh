#!/usr/bin/env bash
# Pasang beban berat RAKKAZ di codespace: OpenClaw (bun) + n8n (docker bila
# daemon hidup, selain itu npm lokal di .tools/) + Hermes ringan (python stdlib,
# tidak perlu pasang). Tanpa kredensial, tanpa data pribadi/pelanggan.
#
# Pilihan lewat variabel lingkungan:
#   DRY_RUN=1            hanya cetak perintah, tidak memasang
#   PILIH_N8N=docker|npm|lewati     (bawaan: docker bila daemon hidup, selain itu npm)
#   PILIH_OPENCLAW=pasang|lewati    (bawaan: pasang)
#   PASANG_FFMPEG=1      pasang ffmpeg lewat apt bila belum ada (butuh sudo)
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.bun/bin:$PATH"
DRY_RUN="${DRY_RUN:-0}"
jalan() {
  echo "+ $*"
  if [ "$DRY_RUN" != "1" ]; then "$@"; fi
}

mkdir -p .data/n8n .data/n8n-home .run bukti hermes-ringan/inbox-hq hermes-ringan/outbox-hq
./cek-mesin.sh || true

command -v python3 >/dev/null || { echo "GAGAL: python3 tidak ada"; exit 1; }
command -v curl >/dev/null || { echo "GAGAL: curl tidak ada"; exit 1; }
if command -v node >/dev/null; then
  echo "node $(node --version) — OpenClaw butuh Node 24.x, n8n butuh Node 20.19-24.x"
else
  echo "PERINGATAN: node tidak ada; OpenClaw/n8n npm akan gagal. Pakai devcontainer paket ini (Node 24)."
fi

# --- Bun (pintu OpenClaw yang terbukti di HQ: 341 paket) ---
if ! command -v bun >/dev/null 2>&1; then
  echo "== Pasang bun (resmi bun.sh) =="
  if [ "$DRY_RUN" = "1" ]; then
    echo "+ curl -fsSL https://bun.sh/install | bash"
  else
    curl -fsSL https://bun.sh/install | bash
    export PATH="$HOME/.bun/bin:$PATH"
  fi
fi
command -v bun >/dev/null 2>&1 && echo "bun $(bun --version)"

# --- OpenClaw ---
if [ "${PILIH_OPENCLAW:-pasang}" != "lewati" ]; then
  if command -v openclaw >/dev/null 2>&1; then
    echo "== OpenClaw sudah ada: $(openclaw --version 2>/dev/null | head -1) =="
  else
    echo "== Pasang OpenClaw lewat bun (bun add -g --trust openclaw@latest) =="
    jalan bun add -g --trust openclaw@latest
    if [ "$DRY_RUN" != "1" ]; then
      command -v openclaw >/dev/null 2>&1 || export PATH="$HOME/.bun/bin:$PATH"
      openclaw --version || { echo "GAGAL: openclaw terpasang tapi tidak jalan"; exit 1; }
    fi
  fi
fi

# --- n8n ---
PILIH_N8N="${PILIH_N8N:-otomatis}"
if [ "$PILIH_N8N" = "otomatis" ]; then
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    PILIH_N8N="docker"
  else
    PILIH_N8N="npm"
  fi
fi
echo "== n8n lewat: $PILIH_N8N =="
case "$PILIH_N8N" in
  docker)
    jalan docker pull n8nio/n8n
    [ "$DRY_RUN" = "1" ] || echo docker > .run/n8n-mode
    ;;
  npm)
    echo "Catatan: n8n npm makan disk sekitar 3 GB dan jalur npm ditandai usang"
    echo "untuk n8n 3.0 (nanti wajib container). Di codespace tanpa daemon docker"
    echo "ini pintu yang jalan sekarang; data tetap di .data/n8n-home."
    if [ -x .tools/n8n/node_modules/.bin/n8n ]; then
      echo "n8n lokal sudah ada: $(.tools/n8n/node_modules/.bin/n8n --version 2>/dev/null | head -1)"
    else
      jalan npm install --prefix .tools/n8n n8n@latest
    fi
    [ "$DRY_RUN" = "1" ] || echo npm > .run/n8n-mode
    ;;
  lewati) echo "n8n dilewati atas pilihan PILIH_N8N=lewati" ;;
  *) echo "GAGAL: PILIH_N8N tidak dikenal: $PILIH_N8N"; exit 1 ;;
esac

# --- ffmpeg (opsional, untuk beban media Hermes ringan) ---
if ! command -v ffmpeg >/dev/null 2>&1; then
  if [ "${PASANG_FFMPEG:-0}" = "1" ]; then
    jalan sudo apt-get update -qq
    jalan sudo apt-get install -y -qq ffmpeg
  else
    echo "ffmpeg belum ada (tidak wajib). Pasang dengan: PASANG_FFMPEG=1 ./pasang-semua.sh"
  fi
fi

echo "== Selesai pasang. Lanjut: ./jalankan-hermes.sh && ./jalankan-n8n.sh && ./jalankan-openclaw.sh =="
