#!/bin/bash
cd "$(dirname "$0")"
PORT=8787

(sleep 1 && open -a Safari "http://127.0.0.1:${PORT}/") &

if command -v python3 >/dev/null 2>&1; then
  PORT=${PORT} python3 "./offline_server.py"
else
  echo "找不到 Python 3，改以預設瀏覽器開啟 index.html（注意：離線 QR 下載需要 Python 3）"
  open -a Safari "./index.html"
fi
