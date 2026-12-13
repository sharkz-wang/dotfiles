@echo off
setlocal EnableExtensions

REM Global array of search root directories
set "SEARCH_DIRS[0]=%USERPROFILE%\Desktop"
set "SEARCH_DIRS[1]=%USERPROFILE%\Documents"

if "%~1"=="--list" (
    for /f "tokens=1* delims==" %%A in ('set SEARCH_DIRS[ 2^>nul') do (
        if exist "%%B\" dir /b /s /ad "%%B" 2>nul
    )
    exit /b 0
)

set "SELECTED="
for /f "usebackq delims=" %%S in (`""%~f0" --list | fzf --height^=70%% --margin^=0^,10%% --border --tiebreak^=length --exact"`) do (
    set "SELECTED=%%S"
)

if defined SELECTED (
    start "" explorer.exe "%SELECTED%"
)

endlocal
