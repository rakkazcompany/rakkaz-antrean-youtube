#!/usr/bin/env python3
"""Uji paket tugas HQ di codespace RAKKAZ.

Wajib lulus: Hermes ringan POST /tugas {"kg":7,"harga_per_kg":7770} = 54390.
Dilaporkan: n8n /healthz, gateway OpenClaw, versi alat, RAM/disk/inti.
Dengan --wajib-semua, n8n dan OpenClaw yang mati ikut menggagalkan uji.
Hasil ditulis ke bukti/uji-<waktu>.json dan dicetak.
"""
import argparse
import json
import os
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

PAKET = {"kg": 7, "harga_per_kg": 7770}
HARAPAN = 54390


def ambil(url, data=None, timeout=5):
    req = urllib.request.Request(
        url,
        data=json.dumps(data).encode() if data is not None else None,
        headers={"Content-Type": "application/json"},
        method="POST" if data is not None else "GET",
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, r.read().decode(errors="replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode(errors="replace")
    except Exception as e:
        return 0, str(e)


def versi(alat):
    jalur = shutil.which(alat) or str(Path.home() / ".bun/bin" / alat)
    if not Path(jalur).exists():
        return None
    try:
        out = subprocess.run([jalur, "--version"], capture_output=True,
                             text=True, timeout=15)
        return (out.stdout or out.stderr).strip().splitlines()[0] if (out.stdout or out.stderr).strip() else "?"
    except Exception as e:
        return f"gagal cek: {e}"


def sumber_daya():
    info = {"inti_cpu": os.cpu_count()}
    try:
        for baris in Path("/proc/meminfo").read_text().splitlines():
            if baris.startswith(("MemTotal:", "MemAvailable:")):
                kunci, nilai = baris.split(":", 1)
                info[kunci] = nilai.strip()
    except OSError:
        pass
    pakai = shutil.disk_usage(Path(__file__).parent)
    info["disk_bebas_gb"] = round(pakai.free / 1e9, 1)
    info["disk_total_gb"] = round(pakai.total / 1e9, 1)
    return info


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--hermes-url", default=os.environ.get("HERMES_URL", "http://127.0.0.1:8080"))
    ap.add_argument("--n8n-url", default=os.environ.get("N8N_URL", "http://127.0.0.1:5678"))
    ap.add_argument("--openclaw-url", default=os.environ.get("OPENCLAW_URL", "http://127.0.0.1:18789"))
    ap.add_argument("--wajib-semua", action="store_true")
    args = ap.parse_args()

    hasil = {"waktu": time.strftime("%Y-%m-%d %H:%M:%S %Z"), "paket_hq": PAKET,
             "harapan_total_rupiah": HARAPAN, "sumber_daya": sumber_daya(),
             "versi": {a: versi(a) for a in ("node", "bun", "python3", "openclaw")}}

    kode, isi = ambil(args.hermes_url + "/sehat")
    hasil["hermes_sehat"] = {"http": kode, "isi": isi[:200]}
    kode, isi = ambil(args.hermes_url + "/tugas", PAKET)
    try:
        total = json.loads(isi).get("total_rupiah")
    except Exception:
        total = None
    hasil["hermes_tugas"] = {"http": kode, "isi": isi[:300], "total_rupiah": total,
                             "benar": total == HARAPAN}

    kode, isi = ambil(args.n8n_url + "/healthz/readiness")
    if kode == 0:
        kode, isi = ambil(args.n8n_url + "/healthz")
    hasil["n8n"] = {"http": kode, "isi": isi[:200], "hidup": kode == 200}

    kode, isi = ambil(args.openclaw_url + "/")
    hasil["openclaw_gateway"] = {"http": kode, "hidup": kode != 0}

    lulus = hasil["hermes_tugas"]["benar"]
    if args.wajib_semua:
        lulus = lulus and hasil["n8n"]["hidup"] and hasil["openclaw_gateway"]["hidup"]
    hasil["lulus"] = lulus
    hasil["wajib_semua"] = args.wajib_semua

    folder_bukti = Path(__file__).parent / "bukti"
    folder_bukti.mkdir(exist_ok=True)
    berkas = folder_bukti / f"uji-{time.strftime('%Y%m%d-%H%M%S')}.json"
    berkas.write_text(json.dumps(hasil, indent=2, ensure_ascii=False))
    print(json.dumps(hasil, indent=2, ensure_ascii=False))
    print(f"Bukti ditulis: {berkas}")
    print("LULUS" if lulus else "GAGAL")
    return 0 if lulus else 1


if __name__ == "__main__":
    sys.exit(main())
