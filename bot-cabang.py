#!/usr/bin/env python3
"""Bot cabang RAKKAZ ringan, pustaka standar saja. Dipakai Railway/Render/serv00.
GET /sehat -> detak. POST /tugas {"kg":7,"harga_per_kg":7770} -> hitungan + bukti.
Tanpa kredensial, tanpa data pribadi/pelanggan."""
import json, os
from http.server import BaseHTTPRequestHandler, HTTPServer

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
            self._json(200, {"cabang": os.environ.get("NAMA_CABANG", "bot-cabang"), "sehat": True})
        else:
            self._json(404, {"error": "tidak ada"})
    def do_POST(self):
        if self.path != "/tugas":
            return self._json(404, {"error": "tidak ada"})
        try:
            data = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
            kg = float(data["kg"]); harga = int(data["harga_per_kg"])
            total = round(kg * harga)
            self._json(200, {"selesai": True, "total_rupiah": total,
                             "bukti": f"{kg} kg x Rp{harga} = Rp{total}"})
        except Exception as e:
            self._json(400, {"selesai": False, "error": str(e)})
    def log_message(self, *a):
        pass

if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8080"))
    HTTPServer(("0.0.0.0", port), H).serve_forever()
