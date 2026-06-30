@echo off
setlocal
title Kiro Batch Login (CloakBrowser)

echo.
echo  ===================================================
echo     Kiro Auto-Login for 9router - Batch Mode
echo  ===================================================
echo.

python "%~dp0kiro_autologin.py" --batch "%~dp0accounts.txt" --interactive %*

echo.
echo  ===================================================
echo  Script finished. Window will stay open.
echo  ===================================================
echo.
cmd /k
