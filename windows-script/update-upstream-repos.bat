@echo off
setlocal enabledelayedexpansion

REM Global array of target directories.
REM Case (1): A git repository directory -> synced directly.
REM Case (2): A parent directory -> each level-1 subdirectory is synced as a git repo.
REM Example:
REM set "REPOS[0]=C:\Users\you\projects\single-repo"
REM set "REPOS[1]=C:\Users\you\projects\repo-group"

set "FAILED=0"

for /f "tokens=1* delims==" %%A in ('set REPOS[ 2^>nul') do (
    call :process_entry "%%B"
)

if !FAILED! neq 0 (
    echo.
    echo Completed with !FAILED! failure(s^).
    exit /b 1
)

echo.
echo All repositories synced successfully.
exit /b 0

:process_entry
set "TARGET=%~1"
if not exist "%TARGET%\" (
    echo [WARN] Directory not found: "%TARGET%"
    set /a FAILED+=1
    exit /b 1
)

if exist "%TARGET%\.git" (
    call :sync_repo "%TARGET%"
) else (
    for /d %%S in ("%TARGET%\*") do (
        call :sync_repo "%%~fS"
    )
)
exit /b 0

:sync_repo
set "REPO_DIR=%~1"
echo.
echo === Syncing: "%REPO_DIR%" ===
pushd "%REPO_DIR%" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Failed to enter directory: "%REPO_DIR%"
    set /a FAILED+=1
    exit /b 1
)

git fetch && git rebase
if errorlevel 1 (
    echo [ERROR] Sync failed for: "%REPO_DIR%"
    set /a FAILED+=1
)

popd
exit /b 0
