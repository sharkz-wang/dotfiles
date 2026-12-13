@echo off
setlocal EnableDelayedExpansion

REM script file search paths
set "SCRIPT_DIR[0]=%~dp0"
REM set "SCRIPT_DIR[1]=C:\path\to\more\scripts"

if "%~1"=="--list" goto :list_scripts

set "SELECTED="
for /f "delims=" %%S in ('call "%~f0" --list ^| fzf --height^=70%% --margin^=0^,15%% --border --tiebreak^=length --exact') do (
    set "SELECTED=%%S"
)

if not defined SELECTED exit /b 0

for %%F in ("%SELECTED%") do set "EXT=%%~xF"
if /i "%EXT%"==".ps1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%SELECTED%"
) else (
    call "%SELECTED%"
)
exit /b %ERRORLEVEL%

:list_scripts
for /f "tokens=1,* delims==" %%A in ('set SCRIPT_DIR[ 2^>nul') do (
    if exist "%%B" (
        for /f "delims=" %%F in ('dir /b /a-d "%%B" 2^>nul') do (
            set "DIR=%%B"
            if "!DIR:~-1!"=="\" set "DIR=!DIR:~0,-1!"
            echo !DIR!\%%F
        )
    )
)
exit /b 0
