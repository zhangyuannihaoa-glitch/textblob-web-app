@echo off
title TextBlob Web App (local venv)
rem --- make sure Windows system tools are reachable even if PATH is trimmed ---
set "PATH=%SystemRoot%\System32;%SystemRoot%;%PATH%"
cd /d "%~dp0"

rem --- Python interpreter: project-local .venv, override with TEXTBLOB_PY if needed ---
set "PY=%~dp0.venv\Scripts\python.exe"
if defined TEXTBLOB_PY set "PY=%TEXTBLOB_PY%"
if not exist "%PY%" (
  echo [ERROR] Python virtual environment not found:
  echo         %PY%
  echo.
  echo Create it in this folder first:
  echo     python -m venv .venv
  echo     .venv\Scripts\pip install -r requirements.txt
  echo.
  echo If the venv lives elsewhere, set TEXTBLOB_PY to its python.exe.
  pause
  exit /b 1
)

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