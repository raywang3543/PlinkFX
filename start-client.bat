@echo off
setlocal EnableExtensions DisableDelayedExpansion
if /i "%~1"=="-h" goto usage
if /i "%~1"=="--help" goto usage
goto start

:usage
echo Usage: %~nx0 [plinkfx-workbench://editor/#sound=...]
exit /b 0

:start
if not "%~2"=="" goto invalid
set "sound_link=%~1"
if defined sound_link (
    node -e "if (!process.env.sound_link.startsWith('plinkfx-workbench://editor/#sound=')) process.exit(2)"
    if errorlevel 1 goto invalid
)
pushd "%~dp0" || exit /b 1
if not exist "node_modules\electron\shared-runtime.cjs" goto install
if not exist "node_modules\.bin\electron.cmd" goto install
if exist "node_modules\.bin\vite.cmd" goto launch
:install
call pnpm install --frozen-lockfile --prod=false
if errorlevel 1 goto failed
:launch
call pnpm run gallery:build
if errorlevel 1 goto failed
node "node_modules\electron\cli.js" desktop %*
set "rc=%errorlevel%"
popd
exit /b %rc%

:failed
popd
exit /b 1

:invalid
echo Expected one plinkfx-workbench://editor/#sound= link or no arguments. 1>&2
exit /b 2
