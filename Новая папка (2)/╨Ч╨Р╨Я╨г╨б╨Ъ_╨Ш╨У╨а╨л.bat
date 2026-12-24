@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set "RUNTIME=%~dp0.runtime"
set "ENGINE=%RUNTIME%\Godot_v4.8-stable_win64.exe"
set "ZIP=%RUNTIME%\godot-runtime.zip"
if not exist "%ENGINE%" (
  echo ================================================
  echo   KOCH CITY 5.6.6 - first launch
  echo ================================================
  echo Portable game engine is not present yet.
  echo It will be downloaded automatically from the official Godot site.
  echo You do NOT need to install Godot or open an editor.
  echo.
  if not exist "%RUNTIME%" mkdir "%RUNTIME%"
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; Invoke-WebRequest -Uri 'https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_win64.exe.zip' -OutFile '%ZIP%'"
  if errorlevel 1 (
    echo.
    echo Download failed. Check your internet connection and try again.
    pause
    exit /b 1
  )
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%ZIP%' -DestinationPath '%RUNTIME%' -Force"
  if errorlevel 1 (
    echo Could not unpack the game engine.
    pause
    exit /b 1
  )
  del "%ZIP%" >nul 2>&1
)
if not exist "%ENGINE%" (
  echo The engine file was not found after extraction.
  pause
  exit /b 1
)
start "KOCH CITY 5.6.6" "%ENGINE%" --path "%~dp0"
endlocal
