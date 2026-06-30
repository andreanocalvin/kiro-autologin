@echo off
setlocal
title Kiro Auto-Login Setup (CloakBrowser)

echo.
echo  ===================================================
echo     Kiro Auto-Login - First Time Setup (CloakBrowser)
echo  ===================================================
echo.

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo  [ERROR] Python not found!
    echo  Install from: https://www.python.org/downloads/
    echo.
    pause
    exit /b 1
)

for /f "tokens=2" %%v in ('python --version 2^>^&1') do set PYVER=%%v
echo  [OK] Python %PYVER%

REM Install dependencies
echo.
echo  Installing Python dependencies...
pip install -r requirements.txt
if errorlevel 1 (
    echo  [ERROR] pip install failed!
    pause
    exit /b 1
)

REM Install CloakBrowser stealth Chromium binary
echo.
echo  Pre-downloading CloakBrowser stealth Chromium binary (~535MB)...
python -m cloakbrowser install
if errorlevel 1 (
    echo  [WARNING] CloakBrowser binary download failed.
    echo  It will auto-download on first run instead.
)

REM Install Playwright system dependencies
echo.
echo  Installing Playwright system dependencies...
python -m playwright install-deps chromium 2>nul

echo.
echo  ===================================================
echo     Setup complete!
echo.
echo  Next steps:
echo    1. Edit accounts.txt - add email:password per line
echo    2. Double-click run-batch.bat to start
echo.
echo  CloakBrowser binary: ~/.cloakbrowser\
echo  ===================================================
echo.
pause
