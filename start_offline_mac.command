#!/bin/bash
cd "$(dirname "$0")"
PORT=8787

(sleep 1 && open -a Safari "http://127.0.0.1:${PORT}/") &

if command -v python3 >/dev/null 2>&1; then
  PORT=${PORT} python3 "./offline_server.py"
elif command -v python >/dev/null 2>&1; then
  echo "使用系統內建 Python 啟動本機伺服器..."
  python -m SimpleHTTPServer ${PORT}
else
  echo "找不到 Python，改以 Safari 直接開啟 index.html"
  open -a Safari "./index.html"
fi
