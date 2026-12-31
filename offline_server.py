#!/usr/bin/env python3
"""
Local offline server for WINTER Bday Desktop on old iMac.
- Serves all static files with ZERO internet required.
- Implements POST/GET /.netlify/functions/photo so Photobooth QR code
  download works completely offline over local Wi-Fi / macOS Internet Sharing.
"""
import os
import sys
import json
import uuid
import socket
import urllib.parse
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

PORT = int(os.environ.get("PORT", "8787"))
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
PHOTO_DIR = os.path.join(BASE_DIR, "saved_photos")
os.makedirs(PHOTO_DIR, exist_ok=True)


def get_lan_ip():
    """Return the iMac's local Wi-Fi / LAN IP so phones can scan the QR code."""
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("10.255.255.255", 1))
        ip = s.getsockname()[0]
        s.close()
        if ip and not ip.startswith("127."):
            return ip
    except Exception:
        pass
    try:
        hostname = socket.gethostname()
        for info in socket.getaddrinfo(hostname, None, socket.AF_INET):
            ip = info[4][0]
            if ip and not ip.startswith("127."):
                return ip
    except Exception:
        pass
    return "127.0.0.1"


class OfflineHandler(SimpleHTTPRequestHandler):
    def translate_path(self, path):
        # Serve relative to BASE_DIR regardless of current working directory
        parsed = urllib.parse.urlsplit(path).path
        rel = urllib.parse.unquote(parsed).lstrip("/")
        full = os.path.normpath(os.path.join(BASE_DIR, rel))
        if not full.startswith(BASE_DIR):
            return BASE_DIR
        return full

    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        super().end_headers()

    def do_OPTIONS(self):
        self.send_response(204)
        self.end_headers()

    def do_POST(self):
        parsed = urllib.parse.urlsplit(self.path)
        if parsed.path.rstrip("/") == "/.netlify/functions/photo":
            try:
                length = int(self.headers.get("Content-Length", "0"))
                if length <= 0 or length > 20 * 1024 * 1024:
                    self.send_error(400, "Invalid image size")
                    return
                data = self.rfile.read(length)
                photo_id = uuid.uuid4().hex[:12]
                out_path = os.path.join(PHOTO_DIR, f"{photo_id}.jpg")
                with open(out_path, "wb") as f:
                    f.write(data)

                lan_ip = get_lan_ip()
                url = f"http://{lan_ip}:{PORT}/.netlify/functions/photo?id={photo_id}"
                body = json.dumps({"id": photo_id, "url": url}).encode("utf-8")
                self.send_response(200)
                self.send_header("Content-Type", "application/json; charset=utf-8")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
            except Exception as e:
                msg = json.dumps({"error": str(e)}).encode("utf-8")
                self.send_response(500)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(msg)))
                self.end_headers()
                self.wfile.write(msg)
            return
        self.send_error(404)

    def do_GET(self):
        parsed = urllib.parse.urlsplit(self.path)
        if parsed.path.rstrip("/") == "/.netlify/functions/photo":
            qs = urllib.parse.parse_qs(parsed.query)
            photo_id = (qs.get("id") or [""])[0]
            # Strict hex validation
            if not photo_id or not all(c in "0123456789abcdef" for c in photo_id):
                self.send_error(400, "Invalid photo id")
                return
            img_path = os.path.join(PHOTO_DIR, f"{photo_id}.jpg")
            if not os.path.isfile(img_path):
                self.send_error(404, "Photo not found")
                return
            if (qs.get("dl") or ["0"])[0] == "1":
                with open(img_path, "rb") as f:
                    data = f.read()
                self.send_response(200)
                self.send_header("Content-Type", "image/jpeg")
                self.send_header("Content-Disposition", f'attachment; filename="happy-winter-day-{photo_id}.jpg"')
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)
                return
            # Mobile-friendly save page (long-press image or click Download)
            html = f"""<!doctype html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Happy Winter Day Photo</title>
<style>
  body{{margin:0;padding:20px;background:#1a1917;color:#f5f0e6;font-family:-apple-system,sans-serif;text-align:center}}
  img{{max-width:100%;height:auto;border-radius:8px;box-shadow:0 8px 30px rgba(0,0,0,.5)}}
  .tip{{margin:14px 0;font-size:15px;opacity:.9}}
  a.btn{{display:inline-block;margin-top:8px;padding:12px 24px;background:#c84b31;color:#fff;text-decoration:none;border-radius:999px;font-weight:700}}
</style>
</head>
<body>
  <div class="tip">長按下方照片即可儲存到手機，或點擊按鈕下載</div>
  <img src="/.netlify/functions/photo?id={photo_id}&dl=1" alt="Happy Winter Day">
  <div><a class="btn" href="/.netlify/functions/photo?id={photo_id}&dl=1" download="happy-winter-day-{photo_id}.jpg">下載照片</a></div>
</body>
</html>""".encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
            return
        super().do_GET()


if __name__ == "__main__":
    lan_ip = get_lan_ip()
    print("==========================================")
    print("  WINTER Bday Desktop 離線伺服器已啟動！")
    print(f"  本機網址: http://127.0.0.1:{PORT}/")
    print(f"  區網網址: http://{lan_ip}:{PORT}/")
    print("  拍貼照片儲存位置: saved_photos/")
    print("  (展覽期間請保持此視窗開啟，結束後再關閉)")
    print("==========================================", flush=True)
    server = ThreadingHTTPServer(("0.0.0.0", PORT), OfflineHandler)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
