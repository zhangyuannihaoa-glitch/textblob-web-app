@echo off
rem --- make sure Windows system tools are reachable even if PATH is trimmed ---
set "PATH=%SystemRoot%\System32;%SystemRoot%;%PATH%"
"%SystemRoot%\System32\chcp.com" 65001 >nul 2>&1
cd /d "%~dp0"

rem --- 定位 docker 命令：先查 PATH，再试常见安装位置 ---
set "DOCKER="
for /f "delims=" %%i in ('where docker 2^>nul') do if not defined DOCKER set "DOCKER=%%i"
if not defined DOCKER if exist "%LOCALAPPDATA%\Programs\DockerDesktop\resources\bin\docker.exe" set "DOCKER=%LOCALAPPDATA%\Programs\DockerDesktop\resources\bin\docker.exe"
if not defined DOCKER if exist "%ProgramFiles%\Docker\Docker\resources\bin\docker.exe" set "DOCKER=%ProgramFiles%\Docker\Docker\resources\bin\docker.exe"
if not defined DOCKER (
  echo     [错误] 未找到 docker 命令，请先安装 Docker Desktop。
  pause
  exit /b 1
)

rem --- 定位 Docker Desktop 主程序，用于自动拉起引擎 ---
set "DOCKER_DESKTOP="
if exist "%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe" set "DOCKER_DESKTOP=%LOCALAPPDATA%\Programs\DockerDesktop\Docker Desktop.exe"
if not defined DOCKER_DESKTOP if exist "%ProgramFiles%\Docker\Docker\Docker Desktop.exe" set "DOCKER_DESKTOP=%ProgramFiles%\Docker\Docker\Docker Desktop.exe"

echo [1/3] 检查 Docker 引擎...
"%DOCKER%" version --format "{{.Server.Version}}" >nul 2>&1
if errorlevel 1 (
  echo     Docker 没在运行，正在启动 Docker Desktop...
  if defined DOCKER_DESKTOP (
    start "" "%DOCKER_DESKTOP%"
  ) else (
    echo     没找到 Docker Desktop 主程序，请手动启动。
  )
  echo     等待引擎就绪（最多 90 秒）...
  for /l %%i in (1,1,18) do (
    "%SystemRoot%\System32\timeout.exe" /t 5 /nobreak >nul
    "%DOCKER%" version --format "{{.Server.Version}}" >nul 2>&1
    if not errorlevel 1 goto engine_ok
  )
  echo 启动失败：请手动打开 Docker Desktop，等左下角显示 Engine running 后再试。
  pause
  exit /b 1
)
:engine_ok
echo     Docker 引擎正常。

echo [2/3] 启动容器 textblob-web...
rem --- 用 inspect 的退出码判断容器是否存在（比 ps + findstr 稳） ---
"%DOCKER%" inspect --type container textblob-web >nul 2>&1
if errorlevel 1 goto create
rem --- 容器已存在：先看是不是已经在跑 ---
set "RUNNING="
for /f "tokens=*" %%s in ('"%DOCKER%" inspect -f "{{.State.Running}}" textblob-web 2^>nul') do set "RUNNING=%%s"
if /i "%RUNNING%"=="true" (
  echo     容器已经在运行，无需重复启动。
  goto started
)
"%DOCKER%" start textblob-web
if not errorlevel 1 goto started
echo.
echo     -- 容器已存在，但启动失败。上面那行 docker 的输出才是真实原因。
"%DOCKER%" start textblob-web 2>&1 | "%SystemRoot%\System32\findstr.exe" /i /c:"port" >nul 2>&1
if not errorlevel 1 (
  echo     -- 原因是 8501 端口已被别的程序占用。当前占用情况：
  "%SystemRoot%\System32\netstat.exe" -ano | "%SystemRoot%\System32\findstr.exe" ":8501" | "%SystemRoot%\System32\findstr.exe" "LISTENING"
  echo     -- 常见情况：本地 Python 版网页（streamlit run app.py）正在占用 8501。
  echo     -- 想用 Docker 版，请先关掉那个窗口/进程，再双击本脚本；只想看网页则忽略这条。
)
goto openurl

:create
echo     容器不存在，正在创建...
"%DOCKER%" run -d --name textblob-web -p 8501:8501 --env-file docker.env textblob-web
if errorlevel 1 (
  echo.
  echo     创建失败：多半是镜像还没构建。请在本目录执行：
  echo         docker build -t textblob-web .
  pause
  exit /b 1
)
goto started

:started
"%DOCKER%" ps --filter "name=textblob-web" --format "     状态: {{.Status}}"

:openurl
echo [3/3] 打开浏览器 http://localhost:8501
if "%NOBROWSER%"=="1" goto end
start "" "http://localhost:8501"
:end
echo.
echo 关闭本窗口不会停止服务；停止服务执行 docker stop textblob-web
pause