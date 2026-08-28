@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Disable incompatible SFM tf_fix mount
set "SFM_ROOT=%~1"
if not defined SFM_ROOT set "SFM_ROOT=%ProgramFiles(x86)%\Steam\steamapps\common\SourceFilmmaker"
echo This removes only the Game "tf_fix" search-path line from SFM.
echo It keeps the tf_fix folder and creates a backup of gameinfo.txt.
echo.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Disable_TF_Fix_In_SFM.ps1" -SfmRoot "%SFM_ROOT%"
set "RESULT=%ERRORLEVEL%"
echo.
if not "%RESULT%"=="0" echo ERROR: SFM gameinfo.txt was not repaired.
pause
exit /b %RESULT%
