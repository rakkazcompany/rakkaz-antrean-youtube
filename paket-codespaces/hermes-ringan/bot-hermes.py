#!/usr/bin/env python3
"""Hermes ringan RAKKAZ untuk codespace: pustaka standar saja.

Hermes penuh (profil 4,7 GB + login TikTok + kunci model) SENGAJA tidak
dibawa ke codespace. Yang jalan di sini beban ringannya: penerima paket
tugas HQ, hitungan, dan bukti tertulis ke outbox-hq/.
GET  /sehat -> detak
POST /tugas {"kg":7,"harga_per_kg":7770} -> {"selesai":true,"total_rupiah":54390,...}
Tanpa kredensial, tanpa data pribadi/pelanggan. Bind bawaan 127.0.0.1.
"""
import json
import os
import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

OUTBOX = Path(os.environ.get("HERMES_OUTBOX", Path(__file__).parent / "outbox-hq"))


class H(BaseHTTPRequestHandler):
    def _json(self, code, obj):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/sehat":
            self._json(200, {"cabang": "hermes-ringan-codespaces", "sehat": True})
        elif self.path == "/":
            self._json(200, {"cabang": "hermes-ringan-codespaces",
                             "pintu": ["GET /sehat", "POST /tugas"]})
        else:
            self._json(404, {"error": "tidak ada"})

    def do_POST(self):
        if self.path != "/tugas":
            return self._json(404, {"error": "tidak ada"})
        try:
            data = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
            kg = float(data["kg"])
            harga = int(data["harga_per_kg"])
            total = round(kg * harga)
            hasil = {"selesai": True, "total_rupiah": total,
                     "bukti": f"{kg} kg x Rp{harga} = Rp{total}"}
            try:
                OUTBOX.mkdir(parents=True, exist_ok=True)
                (OUTBOX / f"tugas-{int(time.time())}.json").write_text(
                    json.dumps({"masukan": data, "hasil": hasil}, ensure_ascii=False))
            except OSError:
                pass  # bukti berkas gagal tidak menggagalkan hitungan
            self._json(200, hasil)
        except Exception as e:
            self._json(400, {"selesai": False, "error": str(e)})

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8080"))
    bind = os.environ.get("BIND", "127.0.0.1")
    print(f"hermes-ringan dengar di {bind}:{port}", flush=True)
    HTTPServer((bind, port), H).serve_forever()
