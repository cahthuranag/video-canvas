@echo off
chcp 65001 >nul
setlocal EnableExtensions

rem Docker 开发环境启动脚本（Windows）
for %%I in ("%~dp0..") do set "ROOT=%%~fI\"
set "COMPOSE_FILE=%ROOT%docker-compose.dev.yml"
set "BUILD="
set "DETACH="

if not exist "%COMPOSE_FILE%" (
  echo [错误] 未找到 %COMPOSE_FILE%
  exit /b 1
)

where docker >nul 2>nul
if errorlevel 1 (
  echo [错误] 未找到 Docker，请先安装 Docker Desktop。
  exit /b 1
)

docker info >nul 2>nul
if errorlevel 1 (
  echo [错误] Docker daemon 未运行，请先启动 Docker Desktop。
  exit /b 1
)

for %%A in (%*) do (
  if /I "%%A"=="--build" set "BUILD=--build"
  if /I "%%A"=="--no-build" set "BUILD=--no-build"
  if /I "%%A"=="-d" set "DETACH=-d"
  if /I "%%A"=="--detach" set "DETACH=-d"
  if /I "%%A"=="-h" goto :help
  if /I "%%A"=="--help" goto :help
)

echo ==^> 启动 video-canvas Docker 开发环境
docker compose -f "%COMPOSE_FILE%" up -d %BUILD% --remove-orphans
if errorlevel 1 exit /b %errorlevel%

echo ==^> 清理 video-canvas 悬空开发镜像
docker image prune --force --filter label=io.video-canvas.dev=true
if errorlevel 1 echo [提示] 未能清理悬空开发镜像。

if not defined DETACH goto :attach
if defined DETACH (
  echo.
  echo 前端：http://localhost:5173
  echo 后端：http://localhost:8080/health
  echo 日志：docker compose -f docker-compose.dev.yml logs -f backend web
)
exit /b 0

:attach
docker compose -f "%COMPOSE_FILE%" up --no-build --no-recreate
exit /b %errorlevel%

:help
echo 用法：start-docker.bat [选项]
echo.
echo 选项：
echo   -d, --detach   后台启动
echo   --build        启动前显式构建镜像
echo   --no-build     仅使用已有镜像
echo   -h, --help     显示帮助
echo.
echo 默认复用本地开发镜像，缺少镜像时自动构建。
exit /b 0
