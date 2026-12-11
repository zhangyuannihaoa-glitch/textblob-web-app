@echo off
title TextBlob Web App (local venv)
rem --- make sure Windows system tools are reachable even if PATH is trimmed ---
set "PATH=%SystemRoot%\System32;%SystemRoot%;%PATH%"
cd /d "D:\pythonproject\textblob-web-app"
set "PY=D:\pythonproject\TextBlob-dev\TextBlob-dev\.venv\Scripts\python.exe"
set "NETSTAT=%SystemRoot%\System32\netstat.exe"
set "FINDSTR=%SystemRoot%\System32\findstr.exe"

rem --- pick the first free port starting from 8501 ---
set "PORT=8500"
:tryport
set /a PORT+=1
if %PORT% GTR 8510 (
  echo No free port between 8501 and 8510.
  pause
  exit /b 1
)
"%NETSTAT%" -ano | "%FINDSTR%" /c:":%PORT% " | "%FINDSTR%" /i "LISTENING" >nul 2>&1
if not errorlevel 1 goto tryport

echo ==========================================
echo  Starting TextBlob web app ^(local venv^)
echo  URL: http://localhost:%PORT%
echo  Keep this window OPEN. Close it = stop app.
echo ==========================================
echo.
"%PY%" -m streamlit run app.py --server.port %PORT%
echo.
echo App stopped. You can close this window now.
pause