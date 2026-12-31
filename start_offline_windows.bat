@echo off
chcp 65001 >nul
cd /d "%~dp0"
set PORT=8787

echo ==========================================
echo   WINTER Bday Desktop 離線伺服器啟動中...
echo   網址: http://127.0.0.1:%PORT%/
echo   (展覽期間請保持此視窗開啟，結束後再關閉)
echo ==========================================

start "" cmd /c "timeout /t 2 /nobreak >nul && start http://127.0.0.1:%PORT%/"

where py >nul 2>&1
if %errorlevel%==0 (
  py -3 offline_server.py
  goto :eof
)

where python3 >nul 2>&1
if %errorlevel%==0 (
  python3 offline_server.py
  goto :eof
)

where python >nul 2>&1
if %errorlevel%==0 (
  python offline_server.py
  goto :eof
)

echo 找不到 Python，改為直接用瀏覽器開啟 index.html（注意：離線 QR Code 下載需要 Python 3）
start "" "%~dp0index.html"
pause
