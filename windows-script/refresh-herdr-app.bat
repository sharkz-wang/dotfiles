@echo off
setlocal enabledelayedexpansion

for /f %%A in ('ssh wsl-server "${HOME}/.local/bin/hc ls --table | grep -v finished | grep -v WHERE | grep -o \"t.*\""') do (
	herdr-app do terminal.keep --terminal wsl-server/"%%A" --place right
)

endlocal
