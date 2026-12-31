#!/bin/bash
cd "$(dirname "$0")"
PORT=8787
echo "=========================================="
echo "  WINTER Bday Desktop 離線伺服器啟動中..."
echo "  網址: http://127.0.0.1:${PORT}/"
echo "  (請勿關閉此終端機視窗，結束展覽時再關閉)"
echo "=========================================="

(sleep 1 && open -a Safari "http://127.0.0.1:${PORT}/") &

if command -v python3 >/dev/null 2>&1; then
  python3 -m http.server ${PORT} --bind 127.0.0.1
elif command -v python >/dev/null 2>&1; then
  python -m SimpleHTTPServer ${PORT}
else
  echo "找不到 Python，請直接雙擊 index.html 開啟。"
  open -a Safari "./index.html"
fi
