@echo off
setlocal enabledelayedexpansion

set "REMOTE_HOSTNAME=wsl2"
set "REMOTE_PORT=2222"

for /f %%A in ('ssh -p%REMOTE_PORT% %REMOTE_HOSTNAME% "${HOME}/.local/bin/hc ls --table | grep -v finished | grep -v WHERE | grep -o \"t.*\""') do (
	herdr-app do terminal.keep --terminal %REMOTE_HOSTNAME%/"%%A" --place right
)

endlocal
