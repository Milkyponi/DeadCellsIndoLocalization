@echo off
chcp 65001 >nul
title Dead Cells - Lokalisasi Bahasa Indonesia (Installer Windows)
setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
set "PATCH_DIR=%SCRIPT_DIR%patch_data"
set "PS_SCRIPT=%SCRIPT_DIR%patch_res_pak.ps1"

echo ==============================================================
echo   DEAD CELLS - LOKALISASI BAHASA INDONESIA (v1.0.0)
echo   Base Game + Full DLC (English UI / Indonesian Dialogue)
echo ==============================================================
echo.

REM Deteksi otomatis folder game Dead Cells
set "GAME_DIR="
for %%D in (
    "%SCRIPT_DIR%"
    "C:\Program Files (x86)\Steam\steamapps\common\Dead Cells"
    "D:\SteamLibrary\steamapps\common\Dead Cells"
    "E:\SteamLibrary\steamapps\common\Dead Cells"
    "F:\SteamLibrary\steamapps\common\Dead Cells"
    "C:\Program Files\Epic Games\DeadCells"
    "C:\GOG Games\Dead Cells"
    "D:\GOG Games\Dead Cells"
) do (
    if exist "%%~D\res.pak" (
        set "GAME_DIR=%%~D"
        goto :FOUND_GAME
    )
)

:ASK_DIR
echo Folder instalasi Dead Cells (yang berisi file res.pak) tidak terdeteksi otomatis.
echo Silakan drag-and-drop atau ketik path folder Dead Cells di bawah ini:
set /p "GAME_DIR=Path folder Dead Cells: "
set "GAME_DIR=%GAME_DIR:"=%"
if not exist "%GAME_DIR%\res.pak" (
    echo.
    echo [ERROR] File res.pak tidak ditemukan di "%GAME_DIR%". Coba lagi.
    echo.
    goto :ASK_DIR
)

:FOUND_GAME
echo Folder game terdeteksi: "%GAME_DIR%"
echo.
echo Pilih aksi:
echo   [1] Pasang / Update Mod Bahasa Indonesia (otomatis backup res.pak.orig.bak)
echo   [2] Uninstall / Kembalikan ke Bahasa Inggris Original
echo   [3] Cek / Verifikasi Integritas res.pak
echo   [4] Keluar
echo.
set /p "CHOICE=Masukkan pilihan (1-4): "

if "%CHOICE%"=="1" (
    echo.
    powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" -Action install -GameDir "%GAME_DIR%" -PatchDir "%PATCH_DIR%"
    echo.
    echo Catatan: Mod langsung aktif di slot bahasa English ^(tanpa ganti menu^).
    pause
    exit /b %ERRORLEVEL%
)
if "%CHOICE%"=="2" (
    echo.
    powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" -Action uninstall -GameDir "%GAME_DIR%"
    echo.
    pause
    exit /b %ERRORLEVEL%
)
if "%CHOICE%"=="3" (
    echo.
    powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" -Action verify -GameDir "%GAME_DIR%"
    echo.
    pause
    exit /b %ERRORLEVEL%
)
exit /b 0
