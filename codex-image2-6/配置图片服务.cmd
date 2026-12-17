@echo off
setlocal
set "IMAGE2_ARCH=amd64"
if /I "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "IMAGE2_ARCH=arm64"
if /I "%PROCESSOR_ARCHITEW6432%"=="ARM64" set "IMAGE2_ARCH=arm64"
set "IMAGE2_EXE=%~dp0bin\codex-image2-windows-%IMAGE2_ARCH%.exe"
if not exist "%IMAGE2_EXE%" (
  echo Missing executable: "%IMAGE2_EXE%"
  pause
  exit /b 1
)

rem Use the current Windows identity. Never collect an account password.
if "%CODEX_IMAGE2_STORAGE%"=="plaintext" goto configure
for /f "tokens=2 delims=\" %%I in ('whoami') do if /I "%%I"=="CodexSandboxOffline" (
  echo For DPAPI, open this launcher in File Explorer under your Windows account.
  pause
  exit /b 1
)

:configure
"%IMAGE2_EXE%" configure
if errorlevel 1 pause
