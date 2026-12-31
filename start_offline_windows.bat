@echo off
cd /d "%~dp0"
set PORT=8787
echo ==========================================
echo   WINTER Bday Desktop Offline Server
echo   Starting local server on port %PORT%...
echo   Keep this window open while browsing.
echo ==========================================

py -3 -c "import sys" >nul 2>&1
if %errorlevel%==0 (
  start "" cmd /c "timeout /t 2 /nobreak >nul && start http://127.0.0.1:%PORT%/"
  py -3 offline_server.py
  goto :end
)

python -c "import sys; assert sys.version_info[0]>=3" >nul 2>&1
if %errorlevel%==0 (
  start "" cmd /c "timeout /t 2 /nobreak >nul && start http://127.0.0.1:%PORT%/"
  python offline_server.py
  goto :end
)

echo Python 3 not found. Using built-in Windows PowerShell server...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0offline_server.ps1" -Port %PORT%

:end
pause
