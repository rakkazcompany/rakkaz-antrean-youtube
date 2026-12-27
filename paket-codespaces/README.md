# Paket Beban Berat GitHub Codespaces RAKKAZ

Sasaran: codespace akun kantor `rakkazcompany` (2-core, RAM 8 GB, kuota
120 jam-inti/bulan = ±60 jam dinding pada 2-core), repo publik
`rakkazcompany/rakkaz-antrean-youtube`. Bot tugas di sana sudah terbukti
jalan dan hitungan 7 kg × Rp7.770 = Rp54.390 benar. Paket ini menaikkan
bebannya: n8n + OpenClaw + Hermes ringan jalan bersamaan di satu codespace.

Perkiraan RAM: n8n ±547 MB (terukur di HQ), OpenClaw puncak 806 MB
(terukur, tugas 37,8 dtk otak Kilo gratis), Hermes ringan ±30 MB,
VS Code server ±1–2 GB. Total ±3 GB dari 8 GB — muat, asal tidak ditambah
beban besar lain bersamaan.

Tanpa kredensial dan tanpa data pribadi/pelanggan di seluruh paket.
Hermes penuh (profil 4,7 GB + login TikTok + kunci model) sengaja TIDAK
dibawa; yang jalan versi ringannya (penerima paket tugas HQ + bukti
outbox). OpenClaw dipasang lewat bun (pintu yang terbukti di HQ); otak
modelnya belum dikonfigurasi di paket ini — lihat langkah 6.

## Isi paket

| Berkas | Fungsi |
|---|---|
| `.devcontainer/devcontainer.json` | Mesin 2-core/8 GB/32 GB, Node 24, docker-in-docker, port 5678/8080/18789 private. Hanya berlaku bila disalin ke `.devcontainer/` di akar repo sebelum codespace dibuat/dibangun ulang. |
| `cek-mesin.sh` | Cek inti/RAM/disk/alat. Tidak memasang apa pun. |
| `pasang-semua.sh` | Pasang bun (bila belum ada), OpenClaw (`bun add -g --trust openclaw@latest`), n8n (container `n8nio/n8n` bila daemon docker hidup, selain itu npm lokal di `.tools/`). |
| `jalankan-hermes.sh` | Hermes ringan di port 8080. |
| `jalankan-n8n.sh` | n8n di port 5678, batas container 1 GB/1 inti atau heap npm 768 MB. |
| `jalankan-openclaw.sh` | Gateway OpenClaw di port 18789. |
| `uji-paket-hq.sh` / `.py` | Uji paket HQ `{"kg":7,"harga_per_kg":7770}` harus 54390 + status n8n/OpenClaw + sumber daya; bukti JSON ke `bukti/`. |
| `status.sh` / `berhenti-semua.sh` | Lihat status / hentikan hanya proses paket ini. |
| `hermes-ringan/bot-hermes.py` | Bot python pustaka standar: `GET /sehat`, `POST /tugas`, bukti ke `hermes-ringan/outbox-hq/`. |
| `bukti/UJI-LOKAL.md` | Bukti uji lokal di HQ dan batasnya. |

## Langkah persis di browser hidup

1. Buka github.com, masuk akun kantor `rakkazcompany`, buka repo
   `rakkazcompany/rakkaz-antrean-youtube`.
2. Bawa paket ini ke repo (pilih satu):
   - Dari HQ: commit folder `paket-codespaces/` ke akar repo, dan salin
     `paket-codespaces/.devcontainer/devcontainer.json` menjadi
     `.devcontainer/devcontainer.json` di akar repo. Lalu buat codespace
     baru (tombol **Code → Codespaces → … → New with options**, pilih
     mesin 2-core/8 GB) atau bangun ulang codespace lama
     (**Command Palette → Codespaces: Rebuild Container**) supaya
     devcontainer berlaku.
   - Atau di codespace yang sudah jalan: seret folder `paket-codespaces`
     ke panel Explorer VS Code. Tanpa devcontainer paket tetap jalan;
     bedanya n8n kemungkinan lewat npm (daemon docker tidak ada) dan
     Node mengikuti bawaan codespace.
3. Di terminal codespace, persis:
   ```bash
   cd "$(git rev-parse --show-toplevel)/paket-codespaces"
   chmod +x *.sh hermes-ringan/bot-hermes.py uji-paket-hq.py
   ./cek-mesin.sh
   ```
   Harapan: inti 2, RAM ±8 GB, node v24.x, python3 ada.
4. Pasang (beberapa menit; n8n npm ±3 GB disk, container lebih ringan):
   ```bash
   ./pasang-semua.sh
   ```
   Pilihan bila perlu: `PILIH_N8N=npm ./pasang-semua.sh`,
   `PILIH_OPENCLAW=lewati ./pasang-semua.sh`,
   `PASANG_FFMPEG=1 ./pasang-semua.sh`.
5. Jalankan tiga-tiganya:
   ```bash
   ./jalankan-hermes.sh
   ./jalankan-n8n.sh
   ./jalankan-openclaw.sh
   ./status.sh
   ```
6. Bila `jalankan-openclaw.sh` gagal dan log menyebut belum onboard,
   jalankan interaktif di terminal yang sama:
   ```bash
   openclaw onboard
   ```
   Pilih setup lokal. Jangan masukkan kredensial pribadi. Bila pilihan
   model Kilo anonim (`https://ai-gateway.kilo.ai/api/v1`, model
   `kilo-auto/free`, tanpa Authorization) tidak tersedia sebagai
   endpoint kustom, berhenti di situ dan lapor HQ — jangan asal pilih
   provider berbayar. Sesudah onboard: `./jalankan-openclaw.sh` lagi.
7. Uji paket HQ, semua wajib hidup:
   ```bash
   ./uji-paket-hq.sh --wajib-semua
   ```
   Harapan: `"total_rupiah": 54390`, `"benar": true`, n8n dan gateway
   OpenClaw `"hidup": true`, baris terakhir `LULUS`, dan berkas bukti
   `bukti/uji-<waktu>.json`. Kirim isi bukti itu ke HQ.
8. Melihat antarmuka: tab **Ports** di VS Code codespace — 5678 (n8n),
   8080 (Hermes ringan), 18789 (OpenClaw). Visibilitas wajib **private**,
   jangan pernah diubah ke public. Pertama kali membuka n8n ia meminta
   membuat akun pemilik: pakai email kantor dan kata sandi khusus yang
   disimpan di vault HQ, bukan kata sandi pribadi; bila hanya uji beban,
   langkah ini boleh dilewati (healthz sudah membuktikan n8n hidup).
9. Selesai kerja, hemat kuota:
   ```bash
   ./berhenti-semua.sh
   ```
   Lalu **Stop codespace** (menu codespace di GitHub / Command Palette →
   Codespaces: Stop Current Codespace). Kuota 120 jam-inti/bulan habis
   ±60 jam dinding pada 2-core bila dibiarkan jalan; atur idle timeout
   codespace ke 30 menit di Settings → Codespaces akun kantor.

## Bila macet

- Port sudah dipakai: `N8N_PORT=15678 ./jalankan-n8n.sh`,
  `PORT=18080 ./jalankan-hermes.sh`,
  `OPENCLAW_PORT=28789 ./jalankan-openclaw.sh`, lalu uji dengan
  `HERMES_URL=http://127.0.0.1:18080 N8N_URL=http://127.0.0.1:15678 OPENCLAW_URL=http://127.0.0.1:28789 ./uji-paket-hq.sh --wajib-semua`.
- Daemon docker tidak hidup: itu normal tanpa devcontainer;
  `pasang-semua.sh` otomatis memakai n8n npm lokal. Catatan: jalur npm
  n8n ditandai usang untuk n8n 3.0, jadi untuk jangka panjang pakai
  devcontainer paket ini supaya n8n jalan sebagai container.
- RAM sesak: jalankan n8n dan OpenClaw bergantian, atau turunkan beban
  lain di codespace; cek `./status.sh` (RSS per proses).
- Log: `.run/hermes.log`, `.run/n8n.log` (mode npm) atau
  `docker logs rakkaz-n8n` (mode docker), `.run/openclaw.log`.

## Batas paket ini

- Belum terbukti di codespace sungguhan dari paket ini; bukti lokal ada
  di `bukti/UJI-LOKAL.md`. Pembuktian akhir = langkah 7 `LULUS` di
  codespace akun kantor.
- Data `.data/`, `.tools/`, `.run/` tidak ikut git (`.gitignore`) dan
  hilang bila codespace dihapus; data kanonik tetap di HQ.
- Codespace bukan server 24 jam: mati saat idle/stop dan kuota bulanan
  terbatas. Beban tetap jangka panjang tetap sasaran Oracle.
